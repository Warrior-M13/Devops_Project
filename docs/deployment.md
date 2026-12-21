# Deployment Guide
- OS: Ubuntu 24.04.1 LTS in VirtualBox (NAT port forwarding: 2222->22, 8080->80).
- Service account: `appuser` (`/usr/sbin/nologin`), root `/opt/devops-app` (`750`).
- Units: `devops-app.service` (`127.0.0.1:8000`) behind Nginx reverse proxy (`:80`).
