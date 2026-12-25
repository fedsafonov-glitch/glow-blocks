# Glow Blocks sync API

Small Flask service for optional Google/GitHub device-flow sign-in and
syncing the player's best score and task progress between devices.

The game connects to:

    https://109-248-161-218.sslip.io:8443/glow-api/

Nginx proxies `/glow-api/` on the existing HTTPS vhost to the Gunicorn
service on `127.0.0.1:8790`.

## Required secrets

These belong only in `/etc/glowblocks-api.env` on the server and must never
be committed:

    GLOW_GITHUB_CLIENT_ID=...
    GLOW_GOOGLE_CLIENT_ID=...
    GLOW_GOOGLE_CLIENT_SECRET=...
    GLOW_DB_PATH=/var/lib/glowblocks-api/glow.db

For GitHub, register an OAuth App with **Enable Device Flow** turned on. A
client secret is not needed for the device flow.

For Google, create an OAuth client ID of type **TVs and Limited Input
devices**. Publish the OAuth consent screen for use by the public. The
client secret is required for the device-token exchange.

## Local development

    python -m venv venv
    venv/bin/pip install -r requirements.txt
    GLOW_DB_PATH=/tmp/glow.db GLOW_MOCK_OAUTH=1 venv/bin/python glow_api.py

The mock provider is for tests only. Never run a production service with
`GLOW_MOCK_OAUTH=1`.
