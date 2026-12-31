"""Glow Blocks account and progress sync API.

OAuth uses the device authorization flow, so the game never receives a
Google or GitHub password and does not need a redirect URI.
"""

from __future__ import annotations

import hashlib
import json
import math
import os
import secrets
import sqlite3
import time

import requests
from flask import Flask, g, jsonify, request

DB_PATH = os.environ.get("GLOW_DB_PATH", "/var/lib/glowblocks-api/glow.db")
SESSION_DAYS = int(os.environ.get("GLOW_SESSION_DAYS", "180"))
MAX_BEST = 1_000_000_000
CURRENT_LEVEL_STRUCTURE = 4
MAX_LEVEL_PROGRESS = 68
MAX_RUN_BYTES = 64 * 1024

GITHUB_CLIENT_ID = os.environ.get("GLOW_GITHUB_CLIENT_ID", "").strip()
GOOGLE_CLIENT_ID = os.environ.get("GLOW_GOOGLE_CLIENT_ID", "").strip()
GOOGLE_CLIENT_SECRET = os.environ.get("GLOW_GOOGLE_CLIENT_SECRET", "").strip()
MOCK_OAUTH = os.environ.get("GLOW_MOCK_OAUTH", "0") == "1"

app = Flask(__name__)
app.config["MAX_CONTENT_LENGTH"] = 128 * 1024


def _now() -> int:
    return int(time.time())


def _connect() -> sqlite3.Connection:
    os.makedirs(os.path.dirname(DB_PATH), exist_ok=True)
    con = sqlite3.connect(DB_PATH, timeout=15)
    con.row_factory = sqlite3.Row
    con.execute("PRAGMA foreign_keys = ON")
    return con


def _db() -> sqlite3.Connection:
    if "db" not in g:
        g.db = _connect()
    return g.db


@app.teardown_appcontext
def _close_db(_exc=None) -> None:
    con = g.pop("db", None)
    if con is not None:
        con.close()


def _init_db() -> None:
    con = _connect()
    con.executescript(
        """
        CREATE TABLE IF NOT EXISTS accounts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            provider TEXT NOT NULL,
            provider_user_id TEXT NOT NULL,
            login TEXT NOT NULL,
            display_name TEXT NOT NULL,
            avatar_url TEXT NOT NULL DEFAULT '',
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL,
            UNIQUE(provider, provider_user_id)
        );
        CREATE TABLE IF NOT EXISTS sessions (
            token_hash TEXT PRIMARY KEY,
            account_id INTEGER NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
            created_at INTEGER NOT NULL,
            expires_at INTEGER NOT NULL
        );
        CREATE TABLE IF NOT EXISTS progress (
            account_id INTEGER PRIMARY KEY REFERENCES accounts(id) ON DELETE CASCADE,
            best INTEGER NOT NULL DEFAULT 0,
            level_progress INTEGER NOT NULL DEFAULT 0,
            level_structure INTEGER NOT NULL DEFAULT 4,
            run_state TEXT NOT NULL DEFAULT '',
            run_saved_at REAL NOT NULL DEFAULT 0,
            updated_at INTEGER NOT NULL
        );
        CREATE TABLE IF NOT EXISTS device_logins (
            login_id TEXT PRIMARY KEY,
            provider TEXT NOT NULL,
            device_code TEXT NOT NULL,
            user_code TEXT NOT NULL,
            verification_uri TEXT NOT NULL,
            interval INTEGER NOT NULL,
            created_at INTEGER NOT NULL,
            expires_at INTEGER NOT NULL
        );
        """
    )
    columns = {row[1] for row in con.execute("PRAGMA table_info(progress)")}
    if "level_progress" not in columns:
        con.execute("ALTER TABLE progress ADD COLUMN level_progress INTEGER NOT NULL DEFAULT 0")
    if "level_structure" not in columns:
        con.execute("ALTER TABLE progress ADD COLUMN level_structure INTEGER NOT NULL DEFAULT 4")
    if "run_state" not in columns:
        con.execute("ALTER TABLE progress ADD COLUMN run_state TEXT NOT NULL DEFAULT ''")
    if "run_saved_at" not in columns:
        con.execute("ALTER TABLE progress ADD COLUMN run_saved_at REAL NOT NULL DEFAULT 0")
    con.commit()
    con.close()


def _normalize_level_progress(progress: int, structure: int) -> int:
    progress = max(0, min(MAX_LEVEL_PROGRESS, progress))
    if structure < 2 and progress > 0:
        progress = min(MAX_LEVEL_PROGRESS, progress + 10)
    if structure < 3 and progress > 0:
        progress = min(MAX_LEVEL_PROGRESS, progress + 3)
    if structure < 4 and progress > 0:
        if progress > 13:
            if progress <= 33:
                progress = 28 + 2 * (progress - 13)
            else:
                progress = MAX_LEVEL_PROGRESS
        progress = max(0, min(MAX_LEVEL_PROGRESS, progress))
    return progress


def _provider_configured(provider: str) -> bool:
    if MOCK_OAUTH:
        return provider in ("github", "google")
    if provider == "github":
        return bool(GITHUB_CLIENT_ID)
    if provider == "google":
        return bool(GOOGLE_CLIENT_ID and GOOGLE_CLIENT_SECRET)
    return False


def _providers() -> list[str]:
    return [p for p in ("google", "github") if _provider_configured(p)]


def _json(data, status: int = 200):
    response = jsonify(data)
    response.status_code = status
    response.headers["Cache-Control"] = "no-store"
    return response


def _decode_run_state(text: str | None) -> dict | None:
    if not text:
        return None
    try:
        value = json.loads(text)
    except (TypeError, ValueError):
        return None
    return value if isinstance(value, dict) else None


def _run_fields(row) -> dict:
    if row is None:
        return {"run": None, "run_saved_at": 0.0}
    run_state = row["run_state"] if "run_state" in row.keys() else ""
    run_saved_at = row["run_saved_at"] if "run_saved_at" in row.keys() else 0.0
    return {
        "run": _decode_run_state(str(run_state or "")),
        "run_saved_at": float(run_saved_at or 0.0),
    }


def _token_hash(token: str) -> str:
    return hashlib.sha256(token.encode("utf-8")).hexdigest()


def _bootstrap() -> None:
    _init_db()


def _current_account() -> dict | None:
    header = request.headers.get("Authorization", "")
    if not header.startswith("Bearer "):
        return None
    token = header[7:].strip()
    if not token:
        return None
    con = _db()
    row = con.execute(
        """
        SELECT a.*, s.expires_at
        FROM sessions s JOIN accounts a ON a.id = s.account_id
        WHERE s.token_hash = ?
        """,
        (_token_hash(token),),
    ).fetchone()
    if row is None:
        return None
    if int(row["expires_at"]) <= _now():
        con.execute("DELETE FROM sessions WHERE token_hash = ?", (_token_hash(token),))
        con.commit()
        return None
    return {
        "id": int(row["id"]),
        "provider": row["provider"],
        "login": row["login"],
        "display_name": row["display_name"],
        "avatar_url": row["avatar_url"],
    }


def _create_session(account_id: int) -> str:
    token = secrets.token_urlsafe(32)
    now = _now()
    con = _db()
    con.execute(
        "INSERT INTO sessions(token_hash, account_id, created_at, expires_at) VALUES(?,?,?,?)",
        (_token_hash(token), account_id, now, now + SESSION_DAYS * 86400),
    )
    con.commit()
    return token


def _upsert_account(provider: str, identity: dict) -> dict:
    provider_user_id = str(identity["provider_user_id"])
    login = str(identity.get("login") or provider_user_id)
    display_name = str(identity.get("display_name") or login)
    avatar_url = str(identity.get("avatar_url") or "")
    now = _now()
    con = _db()
    row = con.execute(
        "SELECT id FROM accounts WHERE provider = ? AND provider_user_id = ?",
        (provider, provider_user_id),
    ).fetchone()
    if row is None:
        cur = con.execute(
            """
            INSERT INTO accounts(provider, provider_user_id, login, display_name, avatar_url, created_at, updated_at)
            VALUES(?,?,?,?,?,?,?)
            """,
            (provider, provider_user_id, login, display_name, avatar_url, now, now),
        )
        account_id = int(cur.lastrowid)
    else:
        account_id = int(row["id"])
        con.execute(
            "UPDATE accounts SET login = ?, display_name = ?, avatar_url = ?, updated_at = ? WHERE id = ?",
            (login, display_name, avatar_url, now, account_id),
        )
    con.commit()
    return {
        "id": account_id,
        "provider": provider,
        "login": login,
        "display_name": display_name,
        "avatar_url": avatar_url,
    }


def _github_identity(access_token: str) -> dict:
    response = requests.get(
        "https://api.github.com/user",
        headers={
            "Authorization": f"Bearer {access_token}",
            "Accept": "application/vnd.github+json",
            "User-Agent": "GlowBlocksGame/2.0",
        },
        timeout=15,
    )
    response.raise_for_status()
    data = response.json()
    return {
        "provider_user_id": str(data["id"]),
        "login": data.get("login") or str(data["id"]),
        "display_name": data.get("name") or data.get("login") or str(data["id"]),
        "avatar_url": data.get("avatar_url") or "",
    }


def _google_identity(access_token: str) -> dict:
    response = requests.get(
        "https://openidconnect.googleapis.com/v1/userinfo",
        headers={"Authorization": f"Bearer {access_token}"},
        timeout=15,
    )
    response.raise_for_status()
    data = response.json()
    email = str(data.get("email") or "")
    display = str(data.get("name") or email or data.get("sub") or "")
    return {
        "provider_user_id": str(data["sub"]),
        "login": email or str(data["sub"]),
        "display_name": display,
        "avatar_url": data.get("picture") or "",
    }


def _start_github() -> dict:
    response = requests.post(
        "https://github.com/login/device/code",
        headers={"Accept": "application/json"},
        data={"client_id": GITHUB_CLIENT_ID, "scope": "read:user"},
        timeout=15,
    )
    response.raise_for_status()
    data = response.json()
    return {
        "device_code": str(data["device_code"]),
        "user_code": str(data["user_code"]),
        "verification_uri": str(data["verification_uri"]),
        "interval": int(data.get("interval", 5)),
        "expires_in": int(data.get("expires_in", 900)),
    }


def _start_google() -> dict:
    response = requests.post(
        "https://oauth2.googleapis.com/device/code",
        data={
            "client_id": GOOGLE_CLIENT_ID,
            "scope": "openid email profile",
        },
        timeout=15,
    )
    response.raise_for_status()
    data = response.json()
    return {
        "device_code": str(data["device_code"]),
        "user_code": str(data["user_code"]),
        "verification_uri": str(data.get("verification_url") or data.get("verification_uri")),
        "interval": int(data.get("interval", 5)),
        "expires_in": int(data.get("expires_in", 900)),
    }


def _poll_github(device_code: str) -> tuple[str, str | dict]:
    response = requests.post(
        "https://github.com/login/oauth/access_token",
        headers={"Accept": "application/json"},
        data={
            "client_id": GITHUB_CLIENT_ID,
            "device_code": device_code,
            "grant_type": "urn:ietf:params:oauth:grant-type:device_code",
        },
        timeout=15,
    )
    response.raise_for_status()
    data = response.json()
    if data.get("error"):
        return "error", str(data["error"])
    if data.get("access_token"):
        return "ok", str(data["access_token"])
    return "error", "provider_error"


def _poll_google(device_code: str) -> tuple[str, str | dict]:
    response = requests.post(
        "https://oauth2.googleapis.com/token",
        data={
            "client_id": GOOGLE_CLIENT_ID,
            "client_secret": GOOGLE_CLIENT_SECRET,
            "device_code": device_code,
            "grant_type": "urn:ietf:params:oauth:grant-type:device_code",
        },
        timeout=15,
    )
    data = response.json()
    if response.status_code >= 400 or data.get("error"):
        return "error", str(data.get("error") or "provider_error")
    if data.get("access_token"):
        return "ok", str(data["access_token"])
    return "error", "provider_error"


@app.get("/health")
def health():
    return _json({"ok": True, "providers": _providers()})


@app.get("/auth/providers")
def auth_providers():
    return _json({"providers": _providers()})


@app.post("/auth/<provider>/start")
def auth_start(provider: str):
    if provider not in ("github", "google"):
        return _json({"error": "unsupported_provider"}, 400)
    if not _provider_configured(provider):
        return _json({"error": "provider_not_configured"}, 503)
    try:
        if MOCK_OAUTH:
            data = {
                "device_code": "mock-device-code",
                "user_code": "MOCK-1234",
                "verification_uri": "https://github.com/login/device" if provider == "github" else "https://www.google.com/device",
                "interval": 1,
                "expires_in": 900,
            }
        elif provider == "github":
            data = _start_github()
        else:
            data = _start_google()
    except Exception:
        return _json({"error": "provider_unreachable"}, 502)
    login_id = secrets.token_urlsafe(24)
    now = _now()
    con = _db()
    con.execute(
        """
        INSERT INTO device_logins(login_id, provider, device_code, user_code, verification_uri, interval, created_at, expires_at)
        VALUES(?,?,?,?,?,?,?,?)
        """,
        (
            login_id,
            provider,
            data["device_code"],
            data["user_code"],
            data["verification_uri"],
            int(data["interval"]),
            now,
            now + int(data["expires_in"]),
        ),
    )
    con.commit()
    return _json(
        {
            "login_id": login_id,
            "user_code": data["user_code"],
            "verification_uri": data["verification_uri"],
            "interval": int(data["interval"]),
            "expires_in": int(data["expires_in"]),
            "provider": provider,
        }
    )


@app.get("/auth/poll/<login_id>")
def auth_poll(login_id: str):
    con = _db()
    row = con.execute("SELECT * FROM device_logins WHERE login_id = ?", (login_id,)).fetchone()
    if row is None:
        return _json({"status": "error", "error": "unknown_login"})
    provider = str(row["provider"])
    now = _now()
    if int(row["expires_at"]) <= now:
        con.execute("DELETE FROM device_logins WHERE login_id = ?", (login_id,))
        con.commit()
        return _json({"status": "error", "error": "expired_token"})
    if not _provider_configured(provider) and not MOCK_OAUTH:
        con.execute("DELETE FROM device_logins WHERE login_id = ?", (login_id,))
        con.commit()
        return _json({"status": "error", "error": "provider_not_configured"})
    try:
        if MOCK_OAUTH:
            state, value = "ok", "mock-access-token"
            identity = {
                "provider_user_id": f"mock-{provider}",
                "login": f"mock_{provider}",
                "display_name": f"Mock {provider.title()}",
                "avatar_url": "",
            }
        else:
            if provider == "github":
                state, value = _poll_github(str(row["device_code"]))
            else:
                state, value = _poll_google(str(row["device_code"]))
            if state == "ok":
                if provider == "github":
                    identity = _github_identity(str(value))
                else:
                    identity = _google_identity(str(value))
    except Exception:
        return _json({"status": "pending", "interval": int(row["interval"])})
    if state == "error":
        error = str(value)
        if error in ("authorization_pending", "slow_down"):
            new_interval = int(row["interval"])
            if error == "slow_down":
                new_interval = min(new_interval + 5, 30)
                con.execute("UPDATE device_logins SET interval = ? WHERE login_id = ?", (new_interval, login_id))
                con.commit()
            return _json({"status": "pending", "interval": new_interval})
        con.execute("DELETE FROM device_logins WHERE login_id = ?", (login_id,))
        con.commit()
        mapped = "expired_token" if error == "expired_token" else ("access_denied" if error == "access_denied" else "provider_error")
        return _json({"status": "error", "error": mapped})
    if state != "ok":
        return _json({"status": "pending", "interval": int(row["interval"])})
    account = _upsert_account(provider, identity)
    token = _create_session(int(account["id"]))
    con.execute("DELETE FROM device_logins WHERE login_id = ?", (login_id,))
    con.commit()
    return _json({"status": "ok", "token": token, "account": account})


@app.get("/auth/me")
def auth_me():
    account = _current_account()
    if account is None:
        return _json({"error": "unauthorized"}, 401)
    con = _db()
    row = con.execute(
        "SELECT best, level_progress, level_structure, run_state, run_saved_at "
        "FROM progress WHERE account_id = ?",
        (account["id"],),
    ).fetchone()
    response = {
        "account": account,
        "best": int(row["best"]) if row is not None else 0,
        "level_progress": int(row["level_progress"]) if row is not None else 0,
        "level_structure": int(row["level_structure"]) if row is not None else CURRENT_LEVEL_STRUCTURE,
    }
    response.update(_run_fields(row))
    return _json(response)


@app.post("/auth/logout")
def auth_logout():
    header = request.headers.get("Authorization", "")
    if header.startswith("Bearer "):
        token = header[7:].strip()
        if token:
            con = _db()
            con.execute("DELETE FROM sessions WHERE token_hash = ?", (_token_hash(token),))
            con.commit()
    return _json({"ok": True})


@app.post("/sync")
def sync():
    account = _current_account()
    if account is None:
        return _json({"error": "unauthorized"}, 401)
    payload = request.get_json(silent=True)
    if not isinstance(payload, dict):
        return _json({"error": "bad_request"}, 400)
    try:
        incoming = int(payload.get("best", 0))
    except (TypeError, ValueError):
        return _json({"error": "bad_request"}, 400)
    incoming = max(0, min(MAX_BEST, incoming))
    has_level_progress = "level_progress" in payload
    incoming_level = 0
    incoming_structure = CURRENT_LEVEL_STRUCTURE
    if has_level_progress:
        try:
            incoming_level = int(payload.get("level_progress", 0))
            incoming_structure = int(payload.get("level_structure", CURRENT_LEVEL_STRUCTURE))
        except (TypeError, ValueError):
            return _json({"error": "bad_request"}, 400)
        incoming_level = max(0, min(MAX_LEVEL_PROGRESS, incoming_level))
    has_run = "run" in payload
    incoming_run: dict | None = None
    incoming_run_text = ""
    incoming_run_saved_at = 0.0
    if has_run:
        raw_run = payload.get("run")
        if raw_run is not None and not isinstance(raw_run, dict):
            return _json({"error": "bad_request"}, 400)
        try:
            incoming_run_saved_at = float(payload.get("run_saved_at", 0))
        except (TypeError, ValueError):
            return _json({"error": "bad_request"}, 400)
        if not math.isfinite(incoming_run_saved_at):
            return _json({"error": "bad_request"}, 400)
        incoming_run_saved_at = max(0.0, min(incoming_run_saved_at, 10_000_000_000.0))
        if raw_run is not None and not raw_run:
            raw_run = None
        if raw_run is not None:
            incoming_run = raw_run
            incoming_run_text = json.dumps(
                incoming_run, ensure_ascii=False, separators=(",", ":")
            )
            if len(incoming_run_text.encode("utf-8")) > MAX_RUN_BYTES:
                return _json({"error": "run_too_large"}, 413)
    now = _now()
    con = _db()
    row = con.execute(
        "SELECT best, level_progress, level_structure, run_state, run_saved_at "
        "FROM progress WHERE account_id = ?",
        (account["id"],),
    ).fetchone()
    run_applied = False
    if row is None:
        best = incoming
        level_progress = _normalize_level_progress(incoming_level, incoming_structure) if has_level_progress else 0
        if has_run:
            run_state = incoming_run_text
            run_saved_at = incoming_run_saved_at
            run_applied = True
        else:
            run_state = ""
            run_saved_at = 0.0
        con.execute(
            "INSERT INTO progress(account_id, best, level_progress, level_structure, "
            "run_state, run_saved_at, updated_at) VALUES(?,?,?,?,?,?,?)",
            (
                account["id"],
                best,
                level_progress,
                CURRENT_LEVEL_STRUCTURE,
                run_state,
                run_saved_at,
                now,
            ),
        )
    else:
        best = max(int(row["best"]), incoming)
        level_progress = int(row["level_progress"] or 0)
        level_structure = int(row["level_structure"] or CURRENT_LEVEL_STRUCTURE)
        level_progress = _normalize_level_progress(level_progress, level_structure)
        level_structure = CURRENT_LEVEL_STRUCTURE
        if has_level_progress:
            level_progress = max(
                _normalize_level_progress(level_progress, level_structure),
                _normalize_level_progress(incoming_level, incoming_structure),
            )
            level_structure = CURRENT_LEVEL_STRUCTURE
        run_state = str(row["run_state"] or "")
        run_saved_at = float(row["run_saved_at"] or 0.0)
        if has_run:
            if incoming_run_saved_at > run_saved_at:
                run_state = incoming_run_text
                run_saved_at = incoming_run_saved_at
                run_applied = True
            elif incoming_run_saved_at == run_saved_at and incoming_run_text == run_state:
                run_applied = True
        con.execute(
            "UPDATE progress SET best = ?, level_progress = ?, level_structure = ?, "
            "run_state = ?, run_saved_at = ?, updated_at = ? WHERE account_id = ?",
            (best, level_progress, level_structure, run_state, run_saved_at, now, account["id"]),
        )
    con.commit()
    response = {
        "best": best,
        "level_progress": level_progress,
        "level_structure": CURRENT_LEVEL_STRUCTURE,
        "updated_at": now,
        "run": _decode_run_state(run_state),
        "run_saved_at": run_saved_at,
    }
    if has_run:
        response["run_applied"] = run_applied
    return _json(response)


_bootstrap()


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=int(os.environ.get("GLOW_API_PORT", "8790")))
