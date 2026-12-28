#!/usr/bin/env python3
"""
Left Coast Boardshop (sandbox target). A deliberately vulnerable practice web app for the
TEST sandbox only. It runs on the sandbox network, which has no route to the
lab, the host or the internet (hard rule 2). All data is synthetic.

  :80  web app: /, /login (SQL injection on purpose), /search (the same),
       /board/<n>, pages nobody linked to (/staff-notes.txt, /old-login),
       and /admin/export (the scenario's objective)
  :22  an SSH practice server. It checks real SSH logins against the same
       made-up accounts, so Hydra works on it, but there is no shell behind it:
       a correct login gets one line of text and is closed.

Python standard library plus Paramiko (Debian's python3-paramiko). About 40 MB
of RAM. Runs as a normal user with a read-only disk; everything is in memory.
"""
import json
import socket
import sqlite3
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

DB = sqlite3.connect(":memory:", check_same_thread=False)
LOCK = threading.Lock()
DB.executescript("""
CREATE TABLE users(id INTEGER PRIMARY KEY, username TEXT, password TEXT, email TEXT);
INSERT INTO users VALUES (1, 'admin', 'Winter2026!', 'admin@leftcoastboardshop.example');
INSERT INTO users VALUES (2, 'mira', 'sunflower7', 'mira@leftcoastboardshop.example');
INSERT INTO users VALUES (3, 'jun', 'p4ssw0rd', 'jun@leftcoastboardshop.example');
CREATE TABLE boards(id INTEGER PRIMARY KEY, body TEXT);
INSERT INTO boards VALUES (1, 'Palm Coast snowboard: a whole sunset, nose to tail'), (2, 'Neon Street skate deck: the city at night');
""")

PAGE = """<!doctype html><title>Left Coast Boardshop</title><h1>Left Coast Boardshop</h1><p>%s</p>
<form method=post action=/login><input name=username><input name=password type=password><button>Log in</button></form>
<p><a href=/board/1>Palm Coast</a> <a href=/board/2>Neon Street</a> <a href="/search?q=sunset">search</a> <a href=/about>about</a></p>"""

# Fixed pages. Only /about is linked from the front page; robots.txt gives one away.
PAGES = {
    "/about": ("text/html", "<!doctype html><title>About</title><p>Left Coast Boardshop is a made-up company for practice."),
    "/robots.txt": ("text/plain", "User-agent: *\nDisallow: /staff-notes.txt\n"),
    "/staff-notes.txt": ("text/plain", "To do\n- take down /old-login\n- stop building the search query out of raw text\n- ask mira and jun to pick longer passwords\n"),
    "/old-login": ("text/html", "<!doctype html><title>Old sign-in</title><p>This page has moved to /login."),
}


class Web(BaseHTTPRequestHandler):
    server_version = "LeftCoast/0.1"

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
            return self.send(200, PAGE % "Bad weather is good news.")
        if u.path in PAGES:
            return self.send(200, PAGES[u.path][1], PAGES[u.path][0])
        if u.path == "/login":
            return self.send(200, PAGE % "Log in to see your orders.")
        if u.path == "/search":
            term = q.get("q", [""])[0]
            with LOCK:
                try:   # vulnerable on purpose: string-built SQL
                    rows = DB.execute("SELECT body FROM boards WHERE body LIKE '%" + term + "%'").fetchall()
                except sqlite3.Error as e:
                    return self.send(500, "database error: %s" % e)
            return self.send(200, json.dumps([r[0] for r in rows]), "application/json")
        if u.path.startswith("/board/"):
            return self.send(200, json.dumps({"id": u.path.rsplit("/", 1)[-1], "in_stock": True}), "application/json")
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
        # 200 either way, like most sign-in forms: only the words on the page say whether it worked.
        return self.send(200, PAGE % ("Welcome back, %s." % row[0] if row else "Wrong username or password."))


def ssh_password_ok(user, password):
    """The made-up accounts again. A normal query with parameters: SSH is not the injectable part."""
    with LOCK:
        return DB.execute("SELECT 1 FROM users WHERE username=? AND password=?", (user, password)).fetchone() is not None


def ssh_server():
    import paramiko   # here, so the web app and its tests do not need it
    import logging
    logging.getLogger("paramiko").setLevel(logging.CRITICAL)
    host_key = paramiko.ECDSAKey.generate()   # new at every start, never stored

    class Door(paramiko.ServerInterface):
        def get_allowed_auths(self, username):
            return "password"

        def check_auth_password(self, username, password):
            return paramiko.AUTH_SUCCESSFUL if ssh_password_ok(username, password) else paramiko.AUTH_FAILED

        def check_channel_request(self, kind, chanid):
            return paramiko.OPEN_SUCCEEDED if kind == "session" else paramiko.OPEN_FAILED_ADMINISTRATIVELY_PROHIBITED

        def check_channel_pty_request(self, *a):
            return True

        def check_channel_shell_request(self, channel):
            return True

        def check_channel_exec_request(self, channel, command):
            return True   # accepted, never run

    def serve(conn):
        t = None
        try:
            conn.settimeout(10)
            t = paramiko.Transport(conn)
            t.local_version = "SSH-2.0-OpenSSH_10.0"
            t.add_server_key(host_key)
            t.start_server(server=Door())
            ch = t.accept(20)
            if ch is not None:
                time.sleep(0.3)
                ch.sendall(b"Signed in to Left Coast Boardshop. This practice server has no shell.\r\n")
                ch.send_exit_status(0)
                ch.close()
        except (paramiko.SSHException, EOFError, OSError):
            pass   # port scans and half-finished logins are expected here
        finally:
            if t is not None:
                t.close()
            conn.close()
            SLOTS.release()

    srv = socket.socket()
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(("0.0.0.0", 22))
    srv.listen(64)
    while True:
        c, _ = srv.accept()
        if SLOTS.acquire(blocking=False):
            threading.Thread(target=serve, args=(c,), daemon=True).start()
        else:
            c.close()   # full, like a busy real server


SLOTS = threading.BoundedSemaphore(24)

if __name__ == "__main__":
    threading.Thread(target=ssh_server, daemon=True).start()
    print("leftcoast: web on :80, ssh on :22 (sandbox only)", flush=True)
    ThreadingHTTPServer(("0.0.0.0", 80), Web).serve_forever()
