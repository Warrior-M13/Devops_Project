# STDE202 DevOps 1 Project
Ubuntu 24.04 LTS deployment with `appuser`, `systemd`, Nginx reverse proxy, UFW, SSH key auth, and `healthcheck.sh`.

## Security & Hardening
- SSH key-only authentication (`PasswordAuthentication no`, `PermitRootLogin no`).
- UFW active with default deny incoming and allow on 22/tcp, 80/tcp, and 443/tcp.
