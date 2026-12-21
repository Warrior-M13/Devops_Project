# STDE202 (DevOps 1) - Automated Web App Deployment & Hardening

End-to-end DevOps 1 project for STDE202 (Vijaybhoomi School of Science and Technology), deploying a Python HTTP service with a /health endpoint on Ubuntu 24.04.1 LTS in VirtualBox.

## Architecture
Host/Client --(NAT 2222->22, 8080->80)--> UFW (22, 80, 443)
  |-- sshd :22 (key-only, PermitRootLogin no)
  +-- Nginx :80 -> proxy_pass [http://127.0.0.1:8000](http://127.0.0.1:8000) -> systemd devops-app (appuser)

## Directory Tree
devops-stde202/
|-- README.md
|-- .gitignore
|-- app/
|-- config/
|-- configs/
|-- docs/
+-- scripts/

## How the Project Was Built (Phases 1-5)

### Phase 1 - VM Provisioning & Application Stack
- Ubuntu 24.04.1 LTS VM in VirtualBox with NAT networking (2222->22, 8080->80).
- Dedicated system user appuser (/usr/sbin/nologin) for least privilege.
- /opt/devops-app/{app,config,logs} owned by appuser:appuser (750 dirs, 640 app.conf).
- systemd unit devops-app.service with EnvironmentFile and Restart=always.
- Python HTTP server on 127.0.0.1:8000 returning {"status": "ok", "env": "prod"} on /health.

### Phase 2 - Networking & Reverse Proxy
- Nginx reverse proxy on :80 forwarding requests to http://127.0.0.1:8000.
- Verified sockets and connectivity using ss -tulpn, curl, ping, and dig.

### Phase 3 - Security Hardening
- SSH hardened via /etc/ssh/sshd_config.d/99-hardening.conf.
- PermitRootLogin no, PasswordAuthentication no, PubkeyAuthentication yes (verified via sshd -T).
- UFW enabled with default deny incoming and allow rules for 22/tcp, 80/tcp, and 443/tcp.

### Phase 4 - Automation, Monitoring & Break-Fix
- scripts/setup.sh provisions packages, appuser, dirs, server.py, and devops-app.service.
- scripts/healthcheck.sh checks disk, mem, cpu, and /health HTTP status, logging level=OK|WARN.
- Break-fix drill: stopped devops-app -> HTTP 502 via Nginx -> restarted -> 200 OK restored.

### Phase 5 - Git Workflow, PRs, Conflict Resolution & Tagging
- GitHub repo: https://github.com/Warrior-M13/Devops_Project
- 10+ commits on main with .gitignore, app/, config/, configs/, scripts/, and docs/.
- Two feature branches merged via PRs: feat/monitoring-docs (#1) and feat/security-notes (#2).
- Resolved README.md merge conflict in commit 7f1e11c.
- Tagged baseline release v1.0 at ff990a0; expanded repo docs/snapshots under v1.1.

## Key Operational Lessons
- /opt/devops-app is 750 (appuser:appuser). Adding mayuresh to appuser applies on new logins; use sg appuser -c './scripts/healthcheck.sh' in an already-open shell.
- /opt/devops-app/config/app.conf is 640 (appuser:appuser), so systemd reads it before dropping privileges.

## Verification Commands
- bash -n scripts/setup.sh scripts/healthcheck.sh
- systemctl is-active devops-app nginx
- curl -fsS http://127.0.0.1/health
- sg appuser -c './scripts/healthcheck.sh'
- sudo sshd -T | grep -E 'permitrootlogin|passwordauthentication|pubkeyauthentication'
- sudo ufw status verbose
- git log -n 10 --oneline --decorate && git ls-remote --tags origin
