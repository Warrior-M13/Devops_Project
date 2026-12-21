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
