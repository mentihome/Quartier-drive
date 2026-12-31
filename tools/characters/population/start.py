"""Run the existing NEIGHBORS Web pack on loopback, no external server."""
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from functools import partial

if __name__ == "__main__":
    files = Path(__file__).resolve().parent
    for name in ["godot.pck","godot.wasm","godot.js","index.html"]:
        if not (files/name).is_file():
            raise SystemExit(name+" fehlt im Webordner.")
    print("NEIGHBORS · http://127.0.0.1:8093/ · Strg+C beendet den lokalen Server",flush=True)
    with ThreadingHTTPServer(("127.0.0.1",8093),
                             partial(SimpleHTTPRequestHandler, directory=files)) as server:
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass
