"""Sign-in tests: off by default (an update never locks anyone out), sensors
always get in, levels are enforced by the server, and a broken accounts file
refuses instead of opening up. Runs the real HTTP server.
  python3 -m unittest discover -s tests
"""
import http.client
import json
import os
import subprocess
import sys
import tempfile
import threading
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.environ.setdefault("VELA_DATA_DIR", tempfile.mkdtemp(prefix="vela-accounts-test-"))
os.environ.setdefault("VELA_UI_DIR", os.path.join(ROOT, "ui"))
sys.path.insert(0, os.path.join(ROOT, "detego", "store"))
import vela_accounts as va  # noqa: E402
import vela_store as vs  # noqa: E402

ALERT = {"event": {"kind": "alert", "dataset": "suricata.alert", "severity": 3, "id": "acc-1"},
         "rule": {"id": "1", "name": "t"}, "vela": {"mode": "TEST", "sensor": "sen-N1"}}


class SignIn(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp(prefix="vela-accounts-")
        self.acc = va.Accounts(self.dir)
        store = vs.Store(os.path.join(self.dir, "vela.sqlite3"))
        # A handler of its own, so test_store.py's shared one keeps sign-in off.
        handler = type("H", (vs.Handler,), {"store": store, "accounts": self.acc})
        self.srv = vs.ThreadingHTTPServer(("127.0.0.1", 0), handler)
        self.srv.daemon_threads = True
        threading.Thread(target=self.srv.serve_forever, daemon=True).start()
        self.addCleanup(self.srv.server_close)
        self.addCleanup(self.srv.shutdown)

    def call(self, method, path, body=None, cookie=None, **headers):
        c = http.client.HTTPConnection("127.0.0.1", self.srv.server_address[1], timeout=10)
        if cookie:
            headers["Cookie"] = "vela_session=" + cookie
        c.request(method, path, json.dumps(body) if body is not None else None, headers)
        r = c.getresponse()
        raw = r.read()
        c.close()
        try:
            data = json.loads(raw)
        except ValueError:
            data = raw.decode("utf-8", "replace")
        return r.status, data, dict(r.getheaders())

    def login(self, name, password):
        code, _, h = self.call("POST", "/api/login", {"name": name, "password": password})
        self.assertEqual(code, 200)
        return h["Set-Cookie"].split(";")[0].split("=", 1)[1]

    def people(self):
        self.acc.add("boss", "admin", "correct-horse")
        self.acc.add("ana", "analyst", "analyst-pass")
        self.acc.add("student-01", "viewer", "viewer-pass")

    def test_off_until_the_first_admin(self):
        self.assertEqual(self.call("GET", "/")[0], 200)
        self.assertEqual(self.call("GET", "/api/alerts")[0], 200)
        self.assertEqual(self.call("POST", "/api/cases", {"title": "x", "analyst": "me"})[1]["analyst"], "me")
        self.assertEqual(self.call("GET", "/api/me")[1], {"sign_in": False, "user": None})
        with self.assertRaises(ValueError):
            self.acc.add("student-01", "viewer", "viewer-pass")
        self.assertFalse(self.acc.sign_in_on())
        self.assertTrue(self.acc.add("boss", "admin", "correct-horse"))
        self.assertTrue(self.acc.sign_in_on())
        self.assertEqual(self.call("GET", "/api/alerts")[0], 401)

    def test_nothing_leaks_without_a_sign_in(self):
        self.people()
        for p in ("/", "/index.html", "/map/", "/map/index.html", "/./index.html"):
            code, _, h = self.call("GET", p)
            self.assertEqual((code, h.get("Location")), (302, "/login.html"), p)
        for p in ("/api/config.js", "/api/config", "/api/events", "/api/alerts", "/api/cases", "/api/stream", "/api/assets",
                  "/api/pcaps", "/api/host", "/api/host/report", "/api/coverage", "/api/lookup", "/api/explain", "/api"):
            self.assertEqual(self.call("GET", p)[0], 401, p)
        for p in ("//api/cases", "/x/cases", "/x/alerts", "/login.html/../../x/cases"):
            self.assertIn(self.call("GET", p)[0], (401, 403, 404), p)
        for p in ("/api/triage", "/api/cases", "/api/pcaps/keep", "/api/host/check", "/x/cases", "//api/triage"):
            self.assertEqual(self.call("POST", p, {"title": "x"})[0], 401, p)
        self.assertEqual(self.call("GET", "/login.html")[0], 200)
        self.assertEqual(self.call("GET", "/styles.css")[0], 200)
        self.assertEqual(self.call("GET", "/api/alerts", cookie="made-up")[0], 401)

    def test_sensors_and_checks_need_no_sign_in(self):
        self.people()
        self.assertEqual(self.call("POST", "/api/ingest", [ALERT])[1], {"accepted": 1})
        self.assertTrue(self.call("GET", "/api/health")[1]["ok"])
        self.assertEqual(self.call("GET", "/api/host/check")[0], 200)

    def test_viewer_looks_only(self):
        self.people()
        self.call("POST", "/api/ingest", [ALERT])
        c = self.login("Student-01", "viewer-pass")
        self.assertEqual(self.call("GET", "/", cookie=c)[0], 200)
        self.assertEqual(len(self.call("GET", "/api/alerts", cookie=c)[1]), 1)
        self.assertIn('"level": "viewer"', self.call("GET", "/api/config.js", cookie=c)[1])
        for p, b in (("/api/triage", {"ids": ["acc-1"], "state": "investigating"}), ("/api/cases", {"title": "x"}),
                     ("/api/pcaps/keep", {"name": "a.pcap"}), ("/api/host/check", {})):
            self.assertEqual(self.call("POST", p, b, cookie=c)[0], 403, p)
        self.assertEqual(self.call("GET", "/api/cases", cookie=c)[1], [])

    def test_analyst_signs_with_own_name(self):
        self.people()
        c = self.login("ana", "analyst-pass")
        code, case, _ = self.call("POST", "/api/cases", {"title": "x", "analyst": "boss"}, cookie=c)
        self.assertEqual((code, case["analyst"]), (201, "ana"))

    def test_another_page_cannot_post(self):
        self.people()
        c = self.login("ana", "analyst-pass")
        self.assertEqual(self.call("POST", "/api/cases", {"title": "x"}, cookie=c, Origin="http://10.44.0.70")[0], 403)
        own = "http://127.0.0.1:%d" % self.srv.server_address[1]
        self.assertEqual(self.call("POST", "/api/cases", {"title": "x"}, cookie=c, Origin=own)[0], 201)

    def test_wrong_passwords_wait(self):
        self.people()
        for _ in range(va.MAX_TRIES):
            self.assertEqual(self.call("POST", "/api/login", {"name": "ana", "password": "nope"})[0], 401)
        self.assertEqual(self.call("POST", "/api/login", {"name": "ana", "password": "analyst-pass"})[0], 429)
        self.login("boss", "correct-horse")   # others are not held up
        self.assertEqual(self.call("POST", "/api/login", {"name": "nobody", "password": "x"})[0], 401)

    def test_signed_out_for_good(self):
        self.people()
        c = self.login("ana", "analyst-pass")
        self.call("POST", "/api/logout", {}, cookie=c)
        self.assertEqual(self.call("GET", "/api/alerts", cookie=c)[0], 401)
        for change in (lambda: self.acc.set_password("ana", "another-pass"), lambda: self.acc.set_level("ana", "viewer"),
                       lambda: self.acc.remove("ana")):
            c = self.acc.sign_in("ana", "analyst-pass") or self.acc.sign_in("ana", "another-pass")
            self.assertEqual(self.call("GET", "/api/alerts", cookie=c)[0], 200)
            change()
            self.assertEqual(self.call("GET", "/api/alerts", cookie=c)[0], 401)

    def test_sessions_end(self):
        self.people()
        now = va.time.time()
        tokens = {n: self.acc.sign_in(n, p) for n, p in (("ana", "analyst-pass"), ("student-01", "viewer-pass"))}
        real = va.time.time
        try:
            for h in range(1, 14):    # both screens stay open and in use
                va.time.time = lambda: now + h * 3600
                found = {n: self.acc.session(t) for n, t in tokens.items()}
        finally:
            va.time.time = real
        self.assertIsNone(found["ana"])
        self.assertEqual(found["student-01"]["level"], "viewer")

    def test_open_stream_ends_after_removal(self):
        self.people()
        token = self.login("student-01", "viewer-pass")
        old, vs.STREAM_RECHECK = vs.STREAM_RECHECK, 0
        try:
            c = http.client.HTTPConnection("127.0.0.1", self.srv.server_address[1], timeout=10)
            c.request("GET", "/api/stream", headers={"Cookie": "vela_session=" + token})
            r = c.getresponse()
            self.assertEqual(r.status, 200)
            self.acc.remove("student-01")
            vs.publish("rate", {}); vs.publish("rate", {})
            r.read()                 # returns only when the server closes the stream
        finally:
            vs.STREAM_RECHECK = old

    def test_never_without_an_admin(self):
        self.people()
        for f in (lambda: self.acc.remove("boss"), lambda: self.acc.set_level("boss", "viewer")):
            with self.assertRaises(ValueError):
                f()
        self.acc.switch(False)
        self.assertEqual(self.call("GET", "/api/alerts")[0], 200)
        self.acc.switch(True)
        self.assertEqual(self.call("GET", "/api/alerts")[0], 401)

    def test_damaged_file_refuses(self):
        self.people()
        with open(self.acc.path, "wb") as f:
            f.write(b"not a database, not at all" * 100)
        self.assertEqual(self.call("GET", "/api/alerts")[0], 401)
        self.assertEqual(self.call("POST", "/api/login", {"name": "boss", "password": "correct-horse"})[0], 503)
        self.assertEqual(self.call("POST", "/api/ingest", [ALERT])[0], 200)

    def test_file_and_command(self):
        def run(*a, stdin=""):
            return subprocess.run([sys.executable, va.__file__, *a], input=stdin, capture_output=True, text=True,
                                  env=dict(os.environ, VELA_DATA_DIR=self.dir))
        self.assertIn("OFF", run("list").stdout)
        self.assertNotEqual(run("seats", "2").returncode, 0)
        self.assertNotEqual(run("add", "boss", "--level", "admin", stdin="short\n").returncode, 0)
        self.assertIn("asks everyone", run("add", "Boss", "--level", "admin", stdin="correct-horse\n").stdout)
        self.assertEqual(os.stat(self.acc.path).st_mode & 0o777, 0o600)
        out = run("seats", "2").stdout
        name, pw = [l.split() for l in out.splitlines() if l.startswith("student-")][0]
        self.assertTrue(self.login(name, pw))
        self.assertIn("2 already existed", run("seats", "3").stdout)
        with open(self.acc.path, "rb") as f:
            self.assertNotIn(pw.encode(), f.read())


if __name__ == "__main__":
    unittest.main()
