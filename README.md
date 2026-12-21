# STDE202 DevOps 1 — Automated Web App Deployment

Deploys a Python HTTP service with a `/health` endpoint on Ubuntu 24.04 LTS (VirtualBox) under a dedicated `appuser` (`nologin`), managed by `systemd`, reverse-proxied by Nginx, hardened with SSH key-only auth + UFW, and monitored by `healthcheck.sh`.

## Architecture
`Client` -> `UFW (22, 80, 443)` -> `Nginx (:80)` -> `systemd (devops-app @ 127.0.0.1:8000 as appuser)`

## Repo Layout
- `app/server.py` & `app/requirements.txt` — HTTP service & runtime notes
- `config/app.env.example` — Environment template
- `configs/` — Captured Nginx, `systemd`, and SSH hardening configs
- `scripts/setup.sh` & `scripts/healthcheck.sh` — Provisioning & threshold healthcheck
- `docs/` — Deployment, monitoring, troubleshooting, and merge-conflict notes

## Quick Start
1. Run `bash scripts/setup.sh`
2. Verify `curl -fsS http://127.0.0.1/health`
3. Run `sg appuser -c './scripts/healthcheck.sh'`
