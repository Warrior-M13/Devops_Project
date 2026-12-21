#!/usr/bin/env bash
set -euo pipefail
APP_USER="appuser"; APP_ROOT="/opt/devops-app"
sudo apt-get update -y
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y nginx openssh-server curl jq python3 ufw
id -u "$APP_USER" >/dev/null 2>&1 || sudo useradd --system --no-create-home --shell /usr/sbin/nologin "$APP_USER"
sudo mkdir -p "$APP_ROOT"/{app,config,logs}
sudo tee "$APP_ROOT/config/app.conf" >/dev/null <<'CONF'
HOST=127.0.0.1
PORT=8000
APP_ENV=prod
CONF
sudo tee "$APP_ROOT/app/server.py" >/dev/null <<'PY'
import json, os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
HOST, PORT = os.getenv("HOST", "127.0.0.1"), int(os.getenv("PORT", "8000"))
APP_ENV = os.getenv("APP_ENV", "dev")
class H(BaseHTTPRequestHandler):
    def do_GET(self):
        body = json.dumps({"status": "ok", "env": APP_ENV}).encode() if self.path == "/health" else b"ok\n"
        self.send_response(200 if self.path in ("/health", "/") else 404)
        self.end_headers()
        if self.path in ("/health", "/"): self.wfile.write(body)
    def log_message(self, *a): return
ThreadingHTTPServer((HOST, PORT), H).serve_forever()
PY
sudo tee /etc/systemd/system/devops-app.service >/dev/null <<'UNIT'
[Unit]
Description=STDE202 App
After=network.target
[Service]
User=appuser
Group=appuser
EnvironmentFile=/opt/devops-app/config/app.conf
ExecStart=/usr/bin/python3 /opt/devops-app/app/server.py
Restart=always
[Install]
WantedBy=multi-user.target
UNIT
sudo chown -R "$APP_USER:$APP_USER" "$APP_ROOT"
sudo chmod 750 "$APP_ROOT" "$APP_ROOT/config" "$APP_ROOT/logs" && sudo chmod 640 "$APP_ROOT/config/app.conf"
sudo systemctl daemon-reload && sudo systemctl enable --now devops-app && sudo systemctl restart devops-app
