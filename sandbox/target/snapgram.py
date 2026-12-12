#!/usr/bin/env python3
"""
Snapgram (sandbox target). A deliberately vulnerable practice web app for the
TEST sandbox only. It runs on the sandbox network, which has no route to the
lab, the host or the internet (hard rule 2). All data is synthetic.

  :80  web app: /, /login (SQL injection on purpose), /search, /profile/<n>,
       /admin/export (the scenario's objective)
  :22  an SSH look-alike that sends a banner and refuses every login, so
       password guessing is visible on the wire without a real SSH server

Python standard library only. About 20 MB of RAM.
"""
import json
import socket
import sqlite3
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

DB = sqlite3.connect(":memory:", check_same_thread=False)
LOCK = threading.Lock()
DB.executescript("""
CREATE TABLE users(id INTEGER PRIMARY KEY, username TEXT, password TEXT, email TEXT);
INSERT INTO users VALUES (1, 'admin', 'Winter2026!', 'admin@snapgram.example');
INSERT INTO users VALUES (2, 'mira', 'sunflower7', 'mira@snapgram.example');
INSERT INTO users VALUES (3, 'jun', 'p4ssw0rd', 'jun@snapgram.example');
CREATE TABLE posts(id INTEGER PRIMARY KEY, user_id INTEGER, body TEXT);
INSERT INTO posts VALUES (1, 2, 'First sunset of the season'), (2, 3, 'New skate park is open');
""")

PAGE = """<!doctype html><title>Snapgram</title><h1>Snapgram</h1><p>%s</p>
<form method=post action=/login><input name=username><input name=password type=password><button>Log in</button></form>"""


class Web(BaseHTTPRequestHandler):
    server_version = "Snapgram/0.1"

    def log_message(self, *a):
        pass

    def send(self, code, body, ctype="text/html"):
        b = body.encode()
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(b)))
        self.end_headers()
        self.wfile.write(b)

    def do_GET(self):
        u = urlparse(self.path)
        q = parse_qs(u.query)
        if u.path == "/":
            return self.send(200, PAGE % "Share moments with friends.")
        if u.path == "/search":
            term = q.get("q", [""])[0]
            with LOCK:
                try:   # vulnerable on purpose: string-built SQL
                    rows = DB.execute("SELECT body FROM posts WHERE body LIKE '%" + term + "%'").fetchall()
                except sqlite3.Error as e:
                    return self.send(500, "database error: %s" % e)
            return self.send(200, json.dumps([r[0] for r in rows]), "application/json")
        if u.path.startswith("/profile/"):
            return self.send(200, json.dumps({"id": u.path.rsplit("/", 1)[-1], "posts": 1}), "application/json")
        if u.path == "/admin/export":
            with LOCK:
                rows = DB.execute("SELECT username, email FROM users").fetchall()
            return self.send(200, json.dumps(rows), "application/json")
        return self.send(404, "not found")

    def do_POST(self):
        n = int(self.headers.get("Content-Length") or 0)
        form = parse_qs(self.rfile.read(n).decode("utf-8", "replace"))
        user, pw = form.get("username", [""])[0], form.get("password", [""])[0]
        with LOCK:
            try:   # vulnerable on purpose: ' OR 1=1 -- logs in
                row = DB.execute("SELECT username FROM users WHERE username='" + user + "' AND password='" + pw + "'").fetchone()
            except sqlite3.Error as e:
                return self.send(500, "database error: %s" % e)
        return self.send(200 if row else 401, PAGE % ("Welcome back, %s." % row[0] if row else "Wrong username or password."))


def fake_ssh():
    srv = socket.socket()
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(("0.0.0.0", 22))
    srv.listen(64)
    while True:
        c, _ = srv.accept()
        try:
            c.sendall(b"SSH-2.0-OpenSSH_9.6\r\n")
            c.settimeout(2)
            c.recv(256)
        except OSError:
            pass
        finally:
            c.close()


if __name__ == "__main__":
    threading.Thread(target=fake_ssh, daemon=True).start()
    print("snapgram: web on :80, ssh look-alike on :22 (sandbox only)", flush=True)
    ThreadingHTTPServer(("0.0.0.0", 80), Web).serve_forever()
