# STDE202 (DevOps 1) — Automated Web App Deployment & Hardening

![Ubuntu](https://img.shields.io/badge/OS-Ubuntu_24.04.1_LTS-E95420?style=flat-square&logo=ubuntu&logoColor=white)
![VirtualBox](https://img.shields.io/badge/Platform-VirtualBox_NAT-183A61?style=flat-square&logo=virtualbox&logoColor=white)
![Nginx](https://img.shields.io/badge/Proxy-Nginx-009639?style=flat-square&logo=nginx&logoColor=white)
![Python](https://img.shields.io/badge/Runtime-Python_3.12+-3776AB?style=flat-square&logo=python&logoColor=white)
![Release](https://img.shields.io/badge/Release-v1.0_%7C_v1.1-blue?style=flat-square)

End-to-end **DevOps 1 (STDE202)** project for **Vijaybhoomi School of Science and Technology**, deploying a hardened Python HTTP service with a `/health` endpoint on **Ubuntu 24.04.1 LTS** inside **VirtualBox**, managed by `systemd`, reverse-proxied through Nginx, protected by SSH key-only authentication and UFW, automated via `setup.sh`, monitored by `healthcheck.sh`, and version-controlled in GitHub.

---

## Table of Contents
- [Architecture & Request Flow](#architecture--request-flow)
- [Repository Structure](#repository-structure)
- [Runtime Stack & Permissions](#runtime-stack--permissions)
- [Phase-by-Phase Implementation](#phase-by-phase-implementation)
- [How an HTTP Request Travels](#how-an-http-request-travels)
- [Automation & Monitoring](#automation--monitoring)
- [Security Hardening](#security-hardening)
- [Break-Fix Incident Log](#break-fix-incident-log)
- [Git Workflow & Release History](#git-workflow--release-history)
- [Quick Start & Verification](#quick-start--verification)
- [Key Operational Lessons](#key-operational-lessons)

---

## Architecture & Request Flow

```text
[Host / Client]
       |
       |  VirtualBox NAT Port Forwarding (2222 -> 22, 8080 -> 80)
       v
[UFW Firewall]  (default deny incoming; allow 22/tcp, 80/tcp, 443/tcp)
       |
       +---> [OpenSSH Server :22]
       |       Key-only authentication | PermitRootLogin no | PasswordAuthentication no
       |
       +---> [Nginx Reverse Proxy :80]
               proxy_pass http://127.0.0.1:8000
                     |
                     v
             [systemd: devops-app.service]  (User=appuser, /usr/sbin/nologin)
                     |
                     v
             [Python HTTP Server @ 127.0.0.1:8000]
               GET /health  ->  200 OK  {"status": "ok", "env": "prod"}
               GET /        ->  200 OK  ok
```

---

## Repository Structure

```text
Devops_Project/
├── README.md                          # Project overview, architecture, runbooks & verification
├── .gitignore                         # Excludes *.log, __pycache__/, *.pyc, .DS_Store
├── app/
│   ├── server.py                      # Standard-library Python HTTP server (/ and /health)
│   └── requirements.txt               # Runtime specification (Python 3.12+ stdlib)
├── config/
│   └── app.env.example                # Environment variable template (HOST, PORT, APP_ENV)
├── configs/
│   ├── nginx-devops-app.conf          # Nginx reverse-proxy site configuration
│   ├── devops-app.service             # systemd unit file for background execution
│   └── 99-hardening.conf              # OpenSSH hardening drop-in configuration
├── docs/
│   ├── architecture.md                # Architecture flow & port layout
│   ├── deployment.md                  # VM provisioning & service deployment notes
│   ├── monitoring.md                  # Healthcheck metrics, thresholds & log path
│   ├── merge-conflict-resolution.md   # Documented README.md conflict resolution
│   └── troubleshooting.md             # 502 Bad Gateway break-fix incident write-up
└── scripts/
    ├── setup.sh                       # Reproducible VM provisioning script
    └── healthcheck.sh                 # Threshold-based monitoring & logging script
```

---

## Runtime Stack & Permissions

| Path / Component | Owner / Group | Permissions | Purpose |
| :--- | :--- | :---: | :--- |
| `/opt/devops-app` | `appuser:appuser` | `750` | Application root directory (least privilege) |
| `/opt/devops-app/app/server.py` | `appuser:appuser` | `644` | Python HTTP service bound to `127.0.0.1:8000` |
| `/opt/devops-app/config/app.conf` | `appuser:appuser` | `640` | Runtime environment (`HOST`, `PORT`, `APP_ENV`) |
| `/opt/devops-app/logs` | `mayuresh:appuser` | `770` | Directory storing `healthcheck.log` |
| `/etc/systemd/system/devops-app.service` | `root:root` | `644` | Manages service lifecycle & `Restart=always` |
| `/etc/nginx/sites-available/devops-app` | `root:root` | `644` | Reverse proxy from `:80` to `127.0.0.1:8000` |
| `/etc/ssh/sshd_config.d/99-hardening.conf` | `root:root` | `644` | Enforces SSH key-only login |

---

## Phase-by-Phase Implementation

### Phase 1 — VM Provisioning & Application Stack
- Provisioned an **Ubuntu 24.04.1 LTS** virtual machine in VirtualBox with NAT networking and port forwarding (`2222 -> 22`, `8080 -> 80`).
- Created dedicated non-login system user `appuser` (`/usr/sbin/nologin`) to isolate the application process.
- Deployed `/opt/devops-app/{app,config,logs}` with `app.conf` loaded via `systemd` `EnvironmentFile`.
- Enabled `devops-app.service` with `Restart=always` serving JSON health responses on `127.0.0.1:8000`.

### Phase 2 — Networking & Reverse Proxy
- Configured Nginx on port `80` as a reverse proxy forwarding traffic to `[http://127.0.0.1:8000](http://127.0.0.1:8000)`.
- Validated listening sockets (`ss -tulpn`), DNS resolution (`dig`), connectivity (`ping`), and HTTP health (`curl`).

### Phase 3 — Security Hardening
- Hardened OpenSSH via `/etc/ssh/sshd_config.d/99-hardening.conf` and verified effective settings with `sudo sshd -T`.
- Configured **UFW** with default-deny incoming rules and explicit allow rules for `22/tcp`, `80/tcp`, and `443/tcp` (IPv4 & IPv6).

### Phase 4 — Automation, Monitoring & Break-Fix
- Built `scripts/setup.sh` (`set -euo pipefail`) to install packages, create `appuser`, deploy `server.py` and `devops-app.service`, set permissions, and reload services.
- Built `scripts/healthcheck.sh` to sample disk, memory, CPU, and `/health` HTTP status, writing structured `level=OK|WARN` logs.
- Passed `bash -n` syntax checks on both scripts and executed a controlled `502` break-fix drill.

### Phase 5 — Git Workflow, PRs & Release Tagging
- Initialized [Warrior-M13/Devops_Project](https://github.com/Warrior-M13/Devops_Project) with **10+ commits**, `.gitignore`, `configs/`, `scripts/`, and `docs/`.
- Completed two feature-branch Pull Requests (`feat/monitoring-docs` #1 and `feat/security-notes` #2).
- Resolved a deliberate merge conflict in `README.md` (`7f1e11c`) and tagged baseline release **`v1.0`** (`ff990a0`).

---

## How an HTTP Request Travels

1. **Resolution & Forwarding:** Client targets host port `8080` (forwarded by VirtualBox NAT to guest port `80`) or resolves a hostname via DNS (`dig`) to an IP address.
2. **Firewall (Network/Transport Layer):** UFW (`netfilter`) evaluates inbound TCP packets against allow rules (`22`, `80`, `443`).
3. **TCP Handshake:** Client completes a 3-way TCP handshake with Nginx listening on `:80`.
4. **Reverse Proxy:** Nginx forwards the HTTP request upstream to `127.0.0.1:8000` over loopback.
5. **Application Response:** `devops-app` (`appuser`) returns `HTTP 200 OK` with `{"status": "ok", "env": "prod"}` for `/health`.

---

## Automation & Monitoring

- **`scripts/setup.sh`**: Idempotent provisioning for packages (`nginx`, `openssh-server`, `curl`, `jq`, `python3`, `ufw`), `appuser`, `/opt/devops-app`, `server.py`, and `systemd`.
- **`scripts/healthcheck.sh`**: Logs timestamped status lines to `/opt/devops-app/logs/healthcheck.log`.

**Sample verified output:**
```text
2026-12-21T01:25:10Z level=OK disk=45% mem=25% cpu=2% health_http=200 warnings=none
```

---

## Security Hardening

| Control | Setting | Verified Via |
| :--- | :--- | :--- |
| Root SSH Login | `permitrootlogin no` | `sudo sshd -T` |
| Password Login | `passwordauthentication no` | `sudo sshd -T` |
| Public Key Auth | `pubkeyauthentication yes` | `sudo sshd -T` |
| Firewall Policy | Active, default deny incoming (`22`, `80`, `443` allowed) | `sudo ufw status verbose` |
| Service Account | `appuser` with `/usr/sbin/nologin` | `id appuser` / `systemd` unit |

---

## Break-Fix Incident Log

- **Simulated Fault:** Stopped the backend service (`sudo systemctl stop devops-app`).
- **Observed Symptom:** `curl [http://127.0.0.1/health](http://127.0.0.1/health)` returned **`HTTP 502 Bad Gateway`** while Nginx remained `active`.
- **Root Cause:** Nginx could not connect to upstream `127.0.0.1:8000` because `devops-app` was stopped.
- **Resolution:** Restarted the unit (`sudo systemctl start devops-app`) and verified `HTTP 200 OK` (`{"status": "ok", "env": "prod"}`).

---

## Git Workflow & Release History

- **Branches & Pull Requests:**
  - `feat/monitoring-docs` -> Merged via **PR #1** (`80c5836`)
  - `feat/security-notes` -> Merged via **PR #2** (`55f7102`)
- **Conflict Resolution:** Resolved `README.md` conflict in commit **`7f1e11c`**.
- **Release Tags:**
  - **`v1.0`** (`ff990a0`) — Baseline rubric-complete submission.
  - **`v1.1`** — Expanded repository layout (`app/`, `config/`, detailed `README.md`, and runbooks).

---

## Quick Start & Verification

```bash
# 1. Provision or re-verify stack
bash scripts/setup.sh

# 2. Syntax check scripts
bash -n scripts/setup.sh scripts/healthcheck.sh

# 3. Check service state and health endpoint
systemctl is-active devops-app nginx
curl -fsS http://127.0.0.1/health && echo

# 4. Run healthcheck (with appuser group active)
sg appuser -c './scripts/healthcheck.sh'

# 5. Verify SSH hardening and firewall
sudo sshd -T | grep -E 'permitrootlogin|passwordauthentication|pubkeyauthentication'
sudo ufw status verbose

# 6. Verify Git history and tags
git log -n 10 --oneline --decorate
git ls-remote --tags origin
```

---

## Key Operational Lessons

- **Parent Directory Traversal (`750`):** Because `/opt/devops-app` is `750` (`appuser:appuser`), adding `mayuresh` to the `appuser` group (`sudo usermod -aG appuser mayuresh`) applies to *new* login shells. In an already-open terminal, run `sg appuser -c './scripts/healthcheck.sh'` to avoid `Permission denied`.
- **Least-Privilege Config (`640`):** `/opt/devops-app/config/app.conf` cannot be sourced directly by `mayuresh`; `systemd` reads it before dropping privileges to `appuser`.
- **Tag Discipline:** `v1.0` stays pinned to `ff990a0` to preserve the grading snapshot, while documentation and layout expansions ship on `main` / `v1.1`.
