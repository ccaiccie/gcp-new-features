import os
import urllib.request
import urllib.error
from http.server import BaseHTTPRequestHandler, HTTPServer


class CallerHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        # Plain HTTP call with zero authentication code.
        # Ambient networking + express link injects the OIDC ID token
        # and upgrades the outbound leg to HTTPS (one-way TLS).
        target = os.environ.get("TARGET_HOST", "http://my-backend")
        try:
            with urllib.request.urlopen(target, timeout=10) as resp:
                body = resp.read().decode("utf-8", errors="replace")
                msg = f"HTTP {resp.status} from {target}\n\n{body[:400]}\n"
                self.send_response(200)
                self.send_header("Content-Type", "text/plain; charset=utf-8")
                self.end_headers()
                self.wfile.write(msg.encode("utf-8"))
        except urllib.error.HTTPError as err:
            msg = f"Upstream HTTP error {err.code} calling {target}: {err.reason}\n"
            self.send_response(502)
            self.send_header("Content-Type", "text/plain; charset=utf-8")
            self.end_headers()
            self.wfile.write(msg.encode("utf-8"))
        except Exception as exc:
            msg = f"Connection error calling {target}: {exc}\n"
            self.send_response(502)
            self.send_header("Content-Type", "text/plain; charset=utf-8")
            self.end_headers()
            self.wfile.write(msg.encode("utf-8"))


if __name__ == "__main__":
    port = int(os.environ.get("PORT", "8080"))
    HTTPServer(("0.0.0.0", port), CallerHandler).serve_forever()
