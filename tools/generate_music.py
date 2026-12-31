#!/usr/bin/env python3
"""Generate original looping background music for Glow Blocks."""
from __future__ import annotations

import math
import subprocess
import sys
import tempfile
import wave
from pathlib import Path

import numpy as np

SR = 44100
TAU = math.tau
OUT = Path(__file__).resolve().parent.parent / "assets" / "sounds"

INTERVALS = {
    "maj": (0, 4, 7),
    "min": (0, 3, 7),
    "maj7": (0, 4, 7, 11),
    "min7": (0, 3, 7, 10),
    "sus2": (0, 2, 7),
    "sus4": (0, 5, 7),
}


def hz(note: float) -> float:
    return 440.0 * 2.0 ** ((note - 69.0) / 12.0)


def fade_edges(sig: np.ndarray, attack: float = 0.005, release: float = 0.04) -> np.ndarray:
    n = len(sig)
    na = max(1, min(n, int(attack * SR)))
    nr = max(1, min(n, int(release * SR)))
    env = np.ones(n)
    env[:na] = np.linspace(0.0, 1.0, na)
    env[-nr:] *= np.linspace(1.0, 0.0, nr)
    return sig * env


def pluck(note: float, dur: float, amp: float, harm=(1.0, 0.3, 0.1), decay: float = 5.0) -> np.ndarray:
    n = max(1, int(dur * SR))
    t = np.arange(n) / SR
    f = hz(note)
    sig = np.zeros(n)
    for k, h in enumerate(harm, 1):
        sig += h * np.sin(TAU * f * k * t + (k - 1) * 0.25)
    sig *= np.exp(-decay * t)
    return fade_edges(amp * sig, attack=0.004, release=0.06)


def pad_note(note: float, dur: float, amp: float, harm=(1.0, 0.2, 0.08)) -> np.ndarray:
    n = max(1, int(dur * SR))
    t = np.arange(n) / SR
    f = hz(note)
    sig = np.zeros(n)
    for k, h in enumerate(harm, 1):
        sig += h * np.sin(TAU * f * k * t) * 0.5
        sig += 0.4 * h * np.sin(TAU * f * k * 1.004 * t + 0.8 * k)
    attack = min(0.35, dur * 0.3)
    release = min(0.45, dur * 0.3)
    env = np.clip(t / max(attack, 0.005), 0.0, 1.0)
    env *= np.clip((dur - t) / max(release, 0.005), 0.0, 1.0)
    return amp * sig * env


def square_lead(note: float, dur: float, amp: float) -> np.ndarray:
    n = max(1, int(dur * SR))
    t = np.arange(n) / SR
    f = hz(note)
    sig = np.zeros(n)
    for k in range(1, 7):
        sig += np.sin(TAU * f * k * t) / k
    env = np.exp(-2.0 * t) * np.clip(t / 0.008, 0.0, 1.0)
    return fade_edges(amp * sig * env, attack=0.003, release=0.04)


def saw_lead(note: float, dur: float, amp: float, decay: float = 3.0) -> np.ndarray:
    """Bright detuned saw-like lead for the boss battle theme."""
    n = max(1, int(dur * SR))
    t = np.arange(n) / SR
    f = hz(note)
    sig = np.zeros(n)
    for k in range(1, 9):
        sig += np.sin(TAU * f * k * t + (k - 1) * 0.35) / k
    sig += 0.5 * np.sin(TAU * f * 1.006 * t + 0.4)
    env = np.exp(-decay * t) * np.clip(t / 0.006, 0.0, 1.0)
    return fade_edges(amp * sig * env, attack=0.003, release=0.05)


def kick(amp=0.34, dur=0.32, f0=130.0, f1=46.0) -> np.ndarray:
    n = int(dur * SR)
    t = np.arange(n) / SR
    f = f1 + (f0 - f1) * np.exp(-t * 28.0)
    phase = np.cumsum(f) / SR * TAU
    sig = np.sin(phase) * np.exp(-t * 12.0) + 0.22 * np.sin(phase * 0.5) * np.exp(-t * 20.0)
    return fade_edges(amp * sig, attack=0.002, release=0.03)


def snare(amp=0.18, dur=0.16, rng=None) -> np.ndarray:
    n = int(dur * SR)
    t = np.arange(n) / SR
    noise = rng.standard_normal(n) if rng is not None else np.random.default_rng(1).standard_normal(n)
    # Brighten the noise a little.
    noise = np.diff(noise, prepend=noise[0])
    sig = noise * np.exp(-t * 34.0) + 0.35 * np.sin(TAU * 185.0 * t) * np.exp(-t * 28.0)
    return fade_edges(amp * sig, attack=0.001, release=0.03)


def hat(amp=0.09, dur=0.06, rng=None) -> np.ndarray:
    n = int(dur * SR)
    t = np.arange(n) / SR
    noise = rng.standard_normal(n) if rng is not None else np.random.default_rng(2).standard_normal(n)
    noise = np.diff(noise, prepend=noise[0])
    return fade_edges(amp * noise * np.exp(-t * 85.0), attack=0.001, release=0.02)


def shaker(amp=0.055, dur=0.10, rng=None) -> np.ndarray:
    n = int(dur * SR)
    t = np.arange(n) / SR
    noise = rng.standard_normal(n) if rng is not None else np.random.default_rng(3).standard_normal(n)
    noise = np.diff(noise, prepend=noise[0])
    env = (1.0 - np.exp(-t * 160.0)) * np.exp(-t * 26.0)
    return amp * noise * env


def crash(amp=0.15, dur=0.9, rng=None) -> np.ndarray:
    n = int(dur * SR)
    t = np.arange(n) / SR
    noise = rng.standard_normal(n) if rng is not None else np.random.default_rng(4).standard_normal(n)
    noise = np.diff(noise, prepend=noise[0])
    return fade_edges(amp * noise * np.exp(-t * 5.0), attack=0.001, release=0.08)


def tom(amp=0.22, dur=0.18, f0=140.0, rng=None) -> np.ndarray:
    n = int(dur * SR)
    t = np.arange(n) / SR
    f = f0 * (0.7 + 0.3 * np.exp(-t * 18.0))
    phase = np.cumsum(f) / SR * TAU
    sig = np.sin(phase) * np.exp(-t * 14.0)
    noise = rng.standard_normal(n) if rng is not None else np.random.default_rng(5).standard_normal(n)
    sig += 0.2 * noise * np.exp(-t * 40.0)
    return fade_edges(amp * sig, attack=0.002, release=0.03)


def rain_bed(length: int, rng: np.random.Generator, amp: float = 0.035) -> np.ndarray:
    noise = rng.standard_normal(length)
    # One-pole high-pass plus a second difference keeps it airy instead of rumbling.
    x = noise - np.concatenate(([0.0], noise[:-1]))
    x = x - np.concatenate(([0.0, 0.0], x[:-2]))
    t = np.arange(length) / SR
    env = 0.75 + 0.25 * np.sin(TAU * 0.17 * t)
    return amp * x * env


def chord_notes(root: int, quality: str, octave: int) -> list[int]:
    base = 12 * (octave + 1) + root
    return [base + i for i in INTERVALS[quality]]


def add(buf: np.ndarray, sig: np.ndarray, start: float, gain: float = 1.0) -> None:
    i = int(start * SR)
    if i >= len(buf):
        return
    n = min(len(sig), len(buf) - i)
    if n > 0:
        buf[i : i + n] += sig[:n] * gain


def make_track(
    name: str,
    bpm: float,
    bars: int,
    progression: list[tuple[int, str]],
    style: str,
    seed: int,
) -> np.ndarray:
    beat = 60.0 / bpm
    bar_len = 4.0 * beat
    length = int(round(bars * bar_len * SR))
    buf = np.zeros(length, dtype=np.float64)
    rng = np.random.default_rng(seed)
    swing = 0.0

    for b in range(bars):
        bar_start = b * bar_len
        root, quality = progression[b % len(progression)]
        chord_hi = chord_notes(root, quality, 4)
        chord_lead = chord_notes(root, quality, 5)
        bass_root = 12 * (2 + 1) + root  # octave 3, comfortably low
        if quality.startswith("min"):
            fifth = bass_root + 7
        else:
            fifth = bass_root + 7

        # Soft chord bed.
        pad_amp = 0.055 if style in ("garden", "night", "rain") else 0.07
        if style == "space":
            pad_amp = 0.095
        if style == "boss":
            pad_amp = 0.045
        for i, note in enumerate(chord_hi):
            add(buf, pad_note(note, bar_len * 0.98, pad_amp, (1.0, 0.18, 0.06)), bar_start + i * 0.008)

        # Bass line.
        if style in ("garden", "night"):
            add(buf, pluck(bass_root, beat * 1.6, 0.22, (1.0, 0.22, 0.06), 2.5), bar_start)
            add(buf, pluck(fifth if b % 2 else bass_root, beat * 0.9, 0.14, (1.0, 0.2, 0.06), 2.8), bar_start + beat * 2.0)
            if b % 2:
                add(buf, pluck(fifth, beat * 0.45, 0.10, (1.0, 0.15, 0.04), 3.0), bar_start + beat * 3.25)
        elif style == "space":
            add(buf, pluck(bass_root, beat * 2.0, 0.22, (1.0, 0.1), 1.7), bar_start)
            add(buf, pluck(bass_root, beat * 1.2, 0.13, (1.0, 0.1), 2.0), bar_start + beat * 2.5)
        elif style == "retro":
            for beat_i in range(4):
                n = bass_root + (12 if beat_i in (1, 3) else 0)
                add(buf, pluck(n, beat * 0.48, 0.18, (1.0, 0.3, 0.14, 0.05), 3.5), bar_start + beat_i * beat)
        elif style == "boss":
            for beat_i in range(8):
                n = bass_root + (12 if beat_i in (3, 7) else 0)
                add(buf, pluck(n, beat * 0.42, 0.26, (1.0, 0.5, 0.28, 0.15, 0.08), 2.0), bar_start + beat_i * beat * 0.5)
        else:
            add(buf, pluck(bass_root, beat * 1.6, 0.19, (1.0, 0.2, 0.05), 2.5), bar_start)
            add(buf, pluck(fifth, beat * 1.1, 0.12, (1.0, 0.15, 0.05), 3.0), bar_start + beat * 2.0)

        # Arpeggio / rhythmic plucks.
        arp_notes = chord_hi + [n + 12 for n in chord_hi]
        if style in ("garden", "rain"):
            pattern = [0, None, 2, 1, 0, 3, 2, None]
            step = 0.5
            amp = 0.115
            for i, p in enumerate(pattern):
                if p is None:
                    continue
                t = bar_start + i * step * beat + swing
                add(buf, pluck(arp_notes[p % len(arp_notes)], step * beat * 1.5, amp, (1.0, 0.3, 0.08), 4.5), t)
        elif style == "night":
            pattern = [0, None, 2, None, 1, 2, None, 2]
            step = 0.5
            for i, p in enumerate(pattern):
                if p is None:
                    continue
                t = bar_start + i * step * beat
                add(buf, pluck(arp_notes[p % len(arp_notes)] + 12, step * beat * 1.6, 0.10, (1.0, 0.2, 0.06), 4.0), t)
        elif style == "space":
            pattern = [0, 2, 1, 3, 2, 1, 0, 2, 1, 3, 2, 1, 0, 2, None, None]
            step = 0.25
            for i, p in enumerate(pattern):
                if p is None:
                    continue
                t = bar_start + i * step * beat
                add(buf, pluck(arp_notes[p % len(arp_notes)] + 12, step * beat * 1.8 + 0.2, 0.085, (1.0, 0.25, 0.08), 3.0), t)
                add(buf, pluck(arp_notes[p % len(arp_notes)] + 12, step * beat * 1.8 + 0.2, 0.028, (1.0, 0.1), 2.0), t + beat * 0.75)
                add(buf, pluck(arp_notes[p % len(arp_notes)] + 12, step * beat * 1.8 + 0.2, 0.015, (1.0, 0.1), 2.0), t + beat * 1.5)
        elif style == "retro":
            pattern = [0, 1, 2, 1, 0, 1, 2, 1, 0, 1, 2, 1, 3, 2, 1, 0]
            step = 0.25
            for i, p in enumerate(pattern):
                t = bar_start + i * step * beat
                add(buf, square_lead(arp_notes[p % len(arp_notes)] + 12, step * beat * 0.9, 0.045), t)
            # Melody on top, with a simple anthem-like contour.
            melody = [
                (0, 0.5, chord_lead[0] + 12),
                (0.75, 0.25, chord_lead[1] + 12),
                (1.0, 0.5, chord_lead[2] + 12),
                (1.5, 0.25, chord_lead[1] + 12),
                (2.0, 0.5, chord_lead[0] + 12),
                (2.75, 0.25, chord_lead[2] + 12),
                (3.0, 0.5, chord_lead[1] + 12),
                (3.5, 0.5, chord_lead[2] + 12),
            ]
            for pos, dur, note in melody:
                add(buf, square_lead(note, dur * beat, 0.095), bar_start + pos * beat)
        elif style == "boss":
            pattern = [0, 0, 2, 0, 1, 0, 2, 1, 0, 0, 2, 0, 1, 0, 3, 2]
            step = 0.25
            for i, p in enumerate(pattern):
                t = bar_start + i * step * beat
                add(buf, saw_lead(arp_notes[p % len(arp_notes)] + 12, step * beat * 0.85, 0.035, 2.5), t)
        else:
            pattern = [0, 2, 1, 3, 0, 2, 1, 3]
            step = 0.5
            for i, p in enumerate(pattern):
                t = bar_start + i * step * beat
                add(buf, pluck(arp_notes[p % len(arp_notes)], step * beat * 1.4, 0.11, (1.0, 0.25, 0.08), 4.0), t)

        # A gentle lead motif on the calm tracks.
        if style == "garden":
            motif = [
                (0.0, 1.0, chord_lead[1] + 12),
                (1.5, 0.5, chord_lead[2] + 12),
                (2.0, 0.75, chord_lead[0] + 12),
                (3.0, 0.5, chord_lead[1] + 12),
            ]
            for pos, dur, note in motif:
                add(buf, pluck(note, dur * beat, 0.065, (1.0, 0.15, 0.04), 2.2), bar_start + pos * beat)
        elif style == "night":
            motif = [
                (0.0, 1.5, chord_lead[0] + 12),
                (2.0, 1.0, chord_lead[1] + 12),
                (3.25, 0.5, chord_lead[2] + 12),
            ]
            for pos, dur, note in motif:
                add(buf, pluck(note, dur * beat, 0.055, (1.0, 0.12, 0.04), 1.7), bar_start + pos * beat)
        elif style == "rain":
            motif = [
                (0.0, 1.25, chord_lead[1] + 12),
                (1.5, 0.75, chord_lead[2] + 12),
                (2.5, 0.75, chord_lead[0] + 12),
            ]
            for pos, dur, note in motif:
                add(buf, pluck(note, dur * beat, 0.06, (1.0, 0.18, 0.05), 2.0), bar_start + pos * beat)
        elif style == "space":
            motif = [
                (0.0, 2.5, chord_lead[1] + 12),
                (2.5, 1.5, chord_lead[2] + 12),
            ]
            for pos, dur, note in motif:
                add(buf, pad_note(note, dur * beat, 0.04, (1.0, 0.15, 0.05)), bar_start + pos * beat)
        elif style == "boss":
            motif = [
                (0.0, 0.75, chord_lead[0]),
                (0.75, 0.25, chord_lead[1]),
                (1.0, 0.5, chord_lead[2]),
                (1.5, 0.5, chord_lead[1]),
                (2.0, 0.75, chord_lead[0]),
                (2.75, 0.25, chord_lead[2]),
                (3.0, 1.0, chord_lead[1]),
            ]
            for pos, dur, note in motif:
                add(buf, saw_lead(note, dur * beat, 0.075, 2.2), bar_start + pos * beat)

        # Drum layer.
        if style == "garden":
            add(buf, kick(0.28), bar_start)
            add(buf, kick(0.20), bar_start + beat * 2.0)
            add(buf, shaker(0.055, rng=rng), bar_start + beat * 0.5)
            add(buf, shaker(0.045, rng=rng), bar_start + beat * 1.5)
            add(buf, snare(0.06, rng=rng), bar_start + beat * 2.0)
        elif style == "night":
            add(buf, kick(0.25), bar_start)
            add(buf, shaker(0.045, rng=rng), bar_start + beat * 1.0)
            add(buf, shaker(0.035, rng=rng), bar_start + beat * 3.0)
            add(buf, snare(0.045, rng=rng), bar_start + beat * 2.0)
        elif style == "space":
            add(buf, kick(0.32, 0.5, 100.0, 38.0), bar_start)
            if b % 2:
                add(buf, kick(0.18, 0.5, 90.0, 38.0), bar_start + beat * 2.5)
            add(buf, shaker(0.03, rng=rng), bar_start + beat * 2.0)
        elif style == "retro":
            add(buf, kick(0.34), bar_start)
            add(buf, kick(0.24), bar_start + beat * 2.0)
            add(buf, snare(0.13, rng=rng), bar_start + beat * 1.0)
            add(buf, snare(0.13, rng=rng), bar_start + beat * 3.0)
            for e in range(8):
                add(buf, hat(0.07 if e % 2 else 0.045, rng=rng), bar_start + e * beat * 0.5)
        elif style == "rain":
            add(buf, kick(0.23), bar_start)
            add(buf, kick(0.16), bar_start + beat * 2.0)
            add(buf, snare(0.04, rng=rng), bar_start + beat * 2.0)
            add(buf, shaker(0.04, rng=rng), bar_start + beat * 0.5)
            add(buf, shaker(0.035, rng=rng), bar_start + beat * 1.5)
        elif style == "boss":
            for beat_i in range(4):
                add(buf, kick(0.42), bar_start + beat_i * beat)
            add(buf, kick(0.30), bar_start + beat * 2.5)
            add(buf, snare(0.22, rng=rng), bar_start + beat)
            add(buf, snare(0.24, rng=rng), bar_start + beat * 3)
            for e in range(16):
                amp = 0.085 if e % 4 == 2 else (0.055 if e % 2 == 0 else 0.032)
                add(buf, hat(amp, rng=rng), bar_start + e * beat * 0.25)
            if b % 4 == 0:
                add(buf, crash(0.16, 0.9, rng), bar_start)
            if b % 8 == 7:
                for ti in range(4):
                    add(buf, tom(0.22, 0.18, 150.0 - ti * 30.0, rng), bar_start + beat * 3.0 + ti * beat * 0.25)

    if style == "rain":
        buf += rain_bed(length, rng, amp=0.04)

    # Space and night get a soft echo that stays inside the loop.
    if style in ("space", "night"):
        echo = np.zeros_like(buf)
        for delay, gain in ((beat * 0.75, 0.22), (beat * 1.5, 0.10)):
            shift = int(delay * SR)
            if 0 < shift < length:
                echo[shift:] += buf[:-shift] * gain
        buf += echo

    # Keep the loop click-free and comfortably below clipping.
    fade_n = int(0.025 * SR)
    buf[:fade_n] *= np.linspace(0.0, 1.0, fade_n)
    buf[-fade_n:] *= np.linspace(1.0, 0.0, fade_n)
    peak = float(np.max(np.abs(buf))) or 1.0
    buf = buf * (0.82 / peak)
    buf = np.tanh(buf * 1.05) / np.tanh(1.05) * 0.82
    return buf


def write_ogg(name: str, buf: np.ndarray) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    wav_path = OUT / f"_{name}.wav"
    ogg_path = OUT / f"music_{name}.ogg"
    pcm = np.clip(buf, -1.0, 1.0)
    data = np.round(pcm * 32767.0).astype("<i2")
    with wave.open(str(wav_path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())
    subprocess.run(
        [
            "ffmpeg", "-y", "-loglevel", "error",
            "-i", str(wav_path),
            "-c:a", "libvorbis", "-q:a", "5",
            "-ac", "1",
            str(ogg_path),
        ],
        check=True,
    )
    wav_path.unlink()
    print(f"{ogg_path.name}: {len(buf) / SR:.1f}s, {ogg_path.stat().st_size / 1024:.0f} KiB")


def main() -> None:
    tracks = [
        (
            "morning", 100, 8, "garden", 11,
            [(0, "maj"), (9, "min"), (5, "maj"), (7, "maj"), (0, "maj"), (4, "min"), (5, "maj"), (7, "maj")],
        ),
        (
            "night", 84, 8, "night", 23,
            [(9, "min"), (5, "maj"), (0, "maj"), (7, "maj"), (9, "min"), (5, "maj"), (2, "min"), (4, "maj")],
        ),
        (
            "space", 92, 8, "space", 37,
            [(2, "min"), (10, "maj"), (5, "maj"), (0, "maj"), (2, "min"), (10, "maj"), (7, "min"), (9, "maj")],
        ),
        (
            "retro", 118, 16, "retro", 49,
            [(5, "maj"), (0, "maj"), (2, "min"), (10, "maj")],
        ),
        (
            "rain", 88, 8, "rain", 61,
            [(4, "min"), (0, "maj"), (7, "maj"), (2, "maj"), (4, "min"), (0, "maj"), (9, "min"), (11, "maj")],
        ),
        (
            "boss", 150, 16, "boss", 73,
            [(9, "min"), (9, "min"), (5, "maj"), (5, "maj"), (7, "maj"), (7, "maj"), (9, "min"), (4, "maj")],
        ),
    ]
    wanted = {name.lower() for name in sys.argv[1:]}
    for name, bpm, bars, style, seed, progression in tracks:
        if wanted and name.lower() not in wanted:
            continue
        buf = make_track(name, bpm, bars, progression, style, seed)
        write_ogg(name, buf)


if __name__ == "__main__":
    main()
