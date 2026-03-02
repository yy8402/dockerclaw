# dockerclaw

Run OpenClaw inside Docker and expose:
- OpenClaw TUI over SSH on port **2222**
- Web TUI (browser terminal) on port **7681**
- Web file manager (upload/download) on port **8080**.

## What this does

- Starts an SSH server in the container on port `2222`
- Forces SSH logins for user `claw` directly into `openclaw tui`
- Auto-starts an internal OpenClaw gateway bound to `127.0.0.1`
- Starts `ttyd` on `7681` to present TUI directly in browser
- Starts `filebrowser` on `8080` for upload/download in `/workspace`
- Uses env-driven auth for both gateway and model providers
- Passes provider API key(s) and optional model env vars into TUI sessions

## Files

- `Dockerfile` — image definition
- `sshd_config` — SSH daemon config (ForceCommand to TUI)
- `entrypoint.sh` — container startup, keys/password setup
- `openclaw-tui-shell` — login shell that starts gateway + TUI
- `docker-compose.yml` — optional compose setup

## Quick start (Docker Compose)

```bash
cd dockerclaw
docker compose up -d --build
```

Then connect:

```bash
ssh claw@localhost -p 2222
```

Or open web apps:

- Web TUI: `http://localhost:7681`
- File manager (upload/download): `http://localhost:8080`

Default SSH password is `claw` unless you set `SSH_PASSWORD`.
Default filebrowser login is `claw / claw` unless overridden.

## Recommended auth (SSH key)

Set your public key via env:

```yaml
environment:
  - SSH_PASSWORD=disable-or-randomize
  - OPENCLAW_OPENAI_API_KEY=sk-xxxx # or OPENAI_API_KEY=sk-xxxx
  - OPENCLAW_MODEL=openai/gpt-5.1-codex
  - SSH_AUTHORIZED_KEY=ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAA... you@host
```

Then connect with your private key:

```bash
ssh -i ~/.ssh/id_ed25519 claw@localhost -p 2222
```

## Raw docker commands

Build:

```bash
docker build -t dockerclaw:latest .
```

Run:

```bash
docker run -d \
  --name dockerclaw \
  -p 2222:2222 \
  -e SSH_PASSWORD='change-me-now' \
  -v "$(pwd)/workspace:/workspace" \
  -v "$(pwd)/openclaw-home:/home/claw" \
  dockerclaw:latest
```

## Notes

- Gateway auth env vars:
  - `OPENCLAW_GATEWAY_AUTH` = `none` | `token` | `password` | `trusted-proxy`
  - `OPENCLAW_GATEWAY_TOKEN` (when auth=`token`)
  - `OPENCLAW_GATEWAY_PASSWORD` (when auth=`password`)

- Web app env vars:
  - `OPENCLAW_WEB_ENABLE` = `true|false` (default `true`)
  - `OPENCLAW_WEB_TTYD_PORT` (default `7681`)
  - `OPENCLAW_WEB_FILES_PORT` (default `8080`)
  - `OPENCLAW_FILEBROWSER_USER` (default `claw`)
  - `OPENCLAW_FILEBROWSER_PASSWORD` (default `claw`)
  - `OPENCLAW_FILEBROWSER_NOAUTH=true` (optional, not recommended)

- Provider auth env vars passed to the TUI session (examples):
  - `OPENCLAW_OPENAI_API_KEY` / `OPENAI_API_KEY`
  - `OPENCLAW_ANTHROPIC_API_KEY` / `ANTHROPIC_API_KEY`
  - `OPENCLAW_OPENROUTER_API_KEY` / `OPENROUTER_API_KEY`
  - `OPENCLAW_GOOGLE_API_KEY` / `GOOGLE_API_KEY`
  - `OPENCLAW_MISTRAL_API_KEY` / `MISTRAL_API_KEY`
  - `OPENCLAW_TOGETHER_API_KEY` / `TOGETHER_API_KEY`
  - `OPENCLAW_XAI_API_KEY` / `XAI_API_KEY`
  - `OPENCLAW_GROQ_API_KEY` / `GROQ_API_KEY`
  - `OPENCLAW_HUGGINGFACE_TOKEN` / `HUGGINGFACE_TOKEN`
  - `OPENCLAW_MODEL` (persisted to `agents.defaults.model.primary` on login)

This works with official provider model refs (`provider/model`) listed in OpenClaw provider docs.

> Note: `openai-codex/gpt-5.3-codex` uses OpenAI Codex OAuth in this OpenClaw version. For plain API-key auth, use models like `openai/gpt-5.1-codex`.
- This setup is best for local/LAN use unless you harden SSH settings.
- If exposing to the internet, prefer key-only auth and firewall allowlists.
- Your OpenClaw state persists in `./openclaw-home` when using compose.
