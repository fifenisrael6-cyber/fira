#!/usr/bin/env python3
"""FIRA local network dashboard — read-only, loopback-only."""

from __future__ import annotations

import json
import os
import socket
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]
WEB_DIR = ROOT / "web"
HOST = "127.0.0.1"
PORT = int(os.environ.get("FIRA_PORT", "8765"))


def _local_ip() -> str | None:
    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        # UDP connect selects the outgoing interface; it sends no packet.
        sock.connect(("192.0.2.1", 80))
        return sock.getsockname()[0]
    except OSError:
        return None
    finally:
        sock.close()


def _default_gateway() -> str | None:
    route_file = Path("/proc/net/route")
    try:
        lines = route_file.read_text(encoding="utf-8").splitlines()[1:]
        for line in lines:
            fields = line.split()
            if len(fields) > 3 and fields[1] == "00000000":
                return socket.inet_ntoa(bytes.fromhex(fields[2])[::-1])
    except (OSError, ValueError):
        pass
    return None


def _arp_cache() -> list[dict[str, str]]:
    entries: list[dict[str, str]] = []
    arp_file = Path("/proc/net/arp")
    try:
        lines = arp_file.read_text(encoding="utf-8").splitlines()[1:]
        for line in lines:
            fields = line.split()
            if len(fields) >= 6 and fields[3] != "00:00:00:00:00:00":
                entries.append({"ip": fields[0], "mac": fields[3], "interface": fields[5]})
    except OSError:
        pass
    return entries[:100]


def network_snapshot() -> dict:
    return {
        "hostname": socket.gethostname(),
        "local_ip": _local_ip(),
        "gateway": _default_gateway(),
        "arp_cache": _arp_cache(),
        "note": "Le cache ARP est passif, parfois vide ou incomplet. Aucun scan réseau n'est effectué.",
    }


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(WEB_DIR), **kwargs)

    def do_GET(self):
        path = urlparse(self.path).path
        if path == "/api/network":
            body = json.dumps(network_snapshot(), ensure_ascii=False).encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.send_header("Cache-Control", "no-store")
            self.end_headers()
            self.wfile.write(body)
            return
        if path == "/":
            self.path = "/index.html"
        return super().do_GET()

    def log_message(self, format, *args):
        print("[FIRA] " + format % args)


def main():
    server = ThreadingHTTPServer((HOST, PORT), Handler)
    print(f"FIRA est disponible sur http://{HOST}:{PORT}")
    print("Serveur limité à cet appareil (127.0.0.1). Arrêt : Ctrl+C")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nArrêt de FIRA.")
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
