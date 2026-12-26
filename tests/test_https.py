"""Https and orders (ADR 0009), with the real servers, a real certificate and the real vela-instances client.
  python3 -m unittest tests.test_https
"""
import contextlib
import http.client
import importlib.machinery
import importlib.util
import io
import json
import os
import shutil
import ssl
import sys
import tempfile
import threading
import time
import unittest
from unittest import mock

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.environ.setdefault("VELA_DATA_DIR", tempfile.mkdtemp(prefix="vela-https-test-"))
os.environ.setdefault("VELA_UI_DIR", os.path.join(ROOT, "ui"))
sys.path.insert(0, os.path.join(ROOT, "detego", "store"))
import vela_accounts as va  # noqa: E402
import vela_https as vh  # noqa: E402
import vela_store as vs  # noqa: E402

VI_ROOT = tempfile.mkdtemp(prefix="vela-https-ep-")
with mock.patch.dict(os.environ, VELA_INSTANCES_ROOT=VI_ROOT):
    loader = importlib.machinery.SourceFileLoader("vela_instances_https", os.path.join(ROOT, "scripts", "vela-instances"))
    vi = importlib.util.module_from_spec(importlib.util.spec_from_loader("vela_instances_https", loader))
    loader.exec_module(vi)


@unittest.skipUnless(shutil.which("openssl"), "needs openssl")
class Https(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp(prefix="vela-https-")
        self.addCleanup(shutil.rmtree, self.dir, True)
        self.tls = os.path.join(self.dir, "tls")
        env = {"VELA_HTTPS_NAME": "vela-01", "VELA_HTTPS_ADDRESS": "10.44.0.10", "VELA_DATA_DIR": self.dir}
        for p in (mock.patch.dict(os.environ, env), mock.patch.dict(vs.CFG, tls_dir=self.tls),
                  mock.patch.multiple(vh, TLS_DIR=self.tls, CERT=self.tls + "/vela.crt", KEY=self.tls + "/vela.key", OFF=self.tls + "/off")):
            p.start(); self.addCleanup(p.stop)
        self.acc = va.Accounts(self.dir)
        handler = type("H", (vs.Handler,), {"store": vs.Store(os.path.join(self.dir, "vela.sqlite3")), "accounts": self.acc})
        self.ports = []
        for kind in (vs.ThreadingHTTPServer, vs.HttpsServer):
            srv = kind(("127.0.0.1", 0), handler)
            srv.daemon_threads = True
            threading.Thread(target=srv.serve_forever, daemon=True).start()
            self.addCleanup(srv.server_close); self.addCleanup(srv.shutdown)
            self.ports.append(srv.server_address[1])
        vs.CFG["https_port"] = self.ports[1]
        vs.INSTANCES.clear(); vs.ORDERS.clear(); vs.MACHINES_SEEN.clear()
        self.addCleanup(vs.INSTANCES.clear)
        self.cli("on")

    def cli(self, *args):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            vh.main(list(args))
        return out.getvalue()

    def call(self, method, path, body=None, cookie=None, secure=True, host="10.44.0.10", **headers):
        if secure:
            ctx = ssl.create_default_context(cafile=vh.CERT)
            ctx.check_hostname = False
            c = http.client.HTTPSConnection("127.0.0.1", self.ports[1], timeout=10, context=ctx)
        else:
            c = http.client.HTTPConnection("127.0.0.1", self.ports[0], timeout=10)
        headers["Host"] = "%s:%d" % (host, self.ports[int(secure)])
        if cookie:
            headers["Cookie"] = "vela_session=" + cookie
        c.request(method, path, json.dumps(body) if body is not None else None, headers)
        r = c.getresponse(); raw = r.read(); c.close()
        try:
            return r.status, json.loads(raw), dict(r.getheaders())
        except ValueError:
            return r.status, raw, dict(r.getheaders())

    def login(self, name, password, **kw):
        code, body, h = self.call("POST", "/api/login", {"name": name, "password": password}, **kw)
        return code, h.get("Set-Cookie", ""), body

    def token(self, name, password):
        code, c, _ = self.login(name, password)
        self.assertEqual(code, 200)
        return c.split(";")[0].split("=", 1)[1]

    def people(self):
        self.acc.add("boss", "admin", "correct-horse"); self.acc.add("ana", "analyst", "analyst-pass")

    def report(self, device="ep-10"):
        doc = {"store": "WorstBuy", "now": time.time(), "instances": [{"name": n, "state": "up", "port": 3000, "solved": 0, "usable": 94} for n in ("store", "team-1", "dvwa")]}
        self.call("POST", "/api/ingest", {"event": {"kind": "state", "dataset": "vela.instances"}, "vela": {"sensor": device, "instances": doc}}, secure=False)

    def test_http_stays_as_it_was_until_people_sign_in(self):
        self.assertEqual(self.call("GET", "/", secure=False)[0], 200)
        self.assertEqual(self.call("GET", "/api/alerts")[0], 200)

    def test_no_password_or_session_over_http(self):
        self.people()
        code, _, h = self.call("GET", "/", secure=False)
        self.assertEqual((code, h["Location"]), (302, "https://10.44.0.10:%d/" % self.ports[1]))
        self.assertEqual(self.call("GET", "/login.html", secure=False)[0], 302)
        code, cookie, _ = self.login("boss", "correct-horse", secure=False)
        self.assertEqual((code, cookie), (403, ""))
        code, cookie, _ = self.login("boss", "correct-horse")
        self.assertIn("; Secure", cookie)
        t = cookie.split(";")[0].split("=", 1)[1]
        self.assertEqual(self.call("GET", "/api/alerts", cookie=t)[0], 200)
        self.assertEqual(self.call("GET", "/api/alerts", cookie=t, secure=False)[0], 401)
        self.report(); self.assertIn("ep-10", vs.INSTANCES)                     # sensors keep reporting over http
        self.assertEqual(self.login("boss", "correct-horse", secure=False, host="localhost")[0], 200)   # the server's own screen

    def test_off_puts_http_back(self):
        self.people(); self.cli("off")
        self.assertEqual(self.login("boss", "correct-horse", secure=False)[0], 200)
        with self.assertRaises(OSError):
            self.call("GET", "/")
        self.cli("on")
        self.assertEqual(self.call("GET", "/login.html")[0], 200)

    def test_certificate_names_only_this_server(self):
        self.assertEqual(os.stat(vh.KEY).st_mode & 0o777, 0o600)
        self.assertTrue(vh.fits("vela-01", "10.44.0.10"))
        self.assertFalse(vh.fits("vela-01", "10.44.0.1")); self.assertFalse(vh.fits("vela", "10.44.0.10"))
        before = vh.fingerprint(); self.cli("on"); self.assertEqual(before, vh.fingerprint())
        with mock.patch.dict(os.environ, VELA_HTTPS_ADDRESS="10.44.0.110"):
            self.cli("on")
        self.assertNotEqual(before, vh.fingerprint())

    def test_who_may_order(self):
        self.report(); vs.MACHINES_SEEN["ep-10"] = time.monotonic()
        o = {"device": "ep-10", "order": "reset", "target": "team-1"}
        self.assertEqual(self.call("POST", "/api/orders", o)[0], 403)            # sign-in is off
        self.people(); boss, ana = self.token("boss", "correct-horse"), self.token("ana", "analyst-pass")
        self.assertEqual(self.call("POST", "/api/orders", o)[0], 401)
        self.assertEqual(self.call("POST", "/api/orders", o, cookie=ana)[0], 403)
        self.assertEqual(self.call("POST", "/api/orders", o, cookie=boss, secure=False)[0], 401)
        self.assertEqual(self.call("POST", "/api/orders", o, cookie=boss, Origin="https://evil.example")[0], 403)
        for bad in (dict(o, order="teams"), dict(o, target="team-2"), dict(o, device="ep-11"), dict(o, target="dvwa")):
            self.assertEqual(self.call("POST", "/api/orders", bad, cookie=boss)[0], 409, bad)
        self.assertEqual(self.call("POST", "/api/orders", o, cookie=boss)[0], 202)
        self.assertEqual(self.call("POST", "/api/orders", o, cookie=boss)[0], 409)   # one at a time
        vs.ORDERS[0]["at"] -= 60                                                 # not picked up: it must not run later
        self.assertIsNone(vs.order_next("ep-10", 0))
        self.assertEqual(vs.ORDERS[0]["state"], "failed")
        vs.MACHINES_SEEN["ep-10"] -= 100
        self.assertEqual(self.call("POST", "/api/orders", o, cookie=boss)[0], 409)   # not connected

    def pair(self, code=None, name="ep-10"):
        code = code or self.cli("pair", name).split("pair ")[-1].strip()
        os.makedirs(VI_ROOT + "/etc/vela", exist_ok=True)
        with open(VI_ROOT + "/etc/vela/lab-role", "w") as f:
            f.write("NAME=ep-10\n")
        with mock.patch.dict(os.environ, VELA_INSTANCES_SERVER="127.0.0.1"), mock.patch.object(vi, "ORDERS_PORT", self.ports[1]), contextlib.redirect_stdout(io.StringIO()):
            vi.pair(code)
        return code

    def ask(self, path, **body):
        p = vi.read_json(vi.PAIRED, {})
        with mock.patch.object(vi, "ORDERS_PORT", self.ports[1]):
            return vi.ask("127.0.0.1", p["cert"], path, dict({"name": p["name"], "key": p["key"]}, **body))

    def test_pairing_and_an_order_end_to_end(self):
        self.people(); self.report()
        code = self.pair()
        with self.assertRaises(vi.Problem):
            self.pair(code)                                                      # works once
        self.assertEqual(os.stat(vi.PAIRED).st_mode & 0o777, 0o600)
        got = {}
        t = threading.Thread(target=lambda: got.update(self.ask("/api/orders/next"))); t.start()
        for _ in range(100):
            if vs.machine_here("ep-10"):
                break
            time.sleep(0.02)
        boss = self.token("boss", "correct-horse")
        self.assertEqual(self.call("POST", "/api/orders", {"device": "ep-10", "order": "reset", "target": "team-1"}, cookie=boss)[0], 202)
        t.join(5)
        self.assertEqual((got["order"]["order"], got["order"]["target"], got["order"]["by"]), ("reset", "team-1", "boss"))
        self.assertTrue(self.ask("/api/orders/result", id=got["order"]["id"], ok=True, text="clean")["ok"])
        self.assertEqual(self.call("GET", "/api/instances", cookie=boss)[1]["devices"][0]["orders"][0]["state"], "done")
        self.cli("unpair", "ep-10")
        with self.assertRaises(OSError):
            self.ask("/api/orders/next")

    def test_wrong_codes(self):
        good = self.cli("pair", "ep-10").split("pair ")[-1].strip()
        with self.assertRaisesRegex(vi.Problem, "does not match the server"):
            self.pair("AAAA-AAAA-AAAA" + good[14:])
        wrong = good[:15] + ("AAAA-AAAA-AAAA" if good[15:] != "AAAA-AAAA-AAAA" else "BBBB-BBBB-BBBB")
        for _ in range(5):
            with self.assertRaisesRegex(vi.Problem, "did not take the code"):
                self.pair(wrong)
        with self.assertRaises(vi.Problem):
            self.pair(good)                                                      # five wrong tries end it

    def test_machine_refuses_another_certificate(self):
        self.pair(); self.cli("new")
        with self.assertRaises(OSError):
            self.ask("/api/orders/next")
        self.assertEqual(self.acc.machines(), [])

    def test_a_dead_connection_never_takes_an_order(self):
        self.report()
        old = []
        t = threading.Thread(target=lambda: old.append(vs.order_next("ep-10", 5))); t.start()
        time.sleep(0.1)
        new = threading.Thread(target=lambda: old.append(vs.order_next("ep-10", 5))); new.start()
        t.join(2)
        self.assertEqual(old, [None])
        self.assertIsNone(vs.order_new("ep-10", "reset", "store", "boss")[1])
        new.join(2)
        self.assertEqual(old[1]["target"], "store")

    def test_orders_the_machine_will_not_do(self):
        for order, target in (("teams", "0"), ("setup", "gg"), ("reset", "../x"), ("reset", "vela-red"), (None, None)):
            self.assertFalse(vi.obey(order, target, "boss")[0])


if __name__ == "__main__":
    unittest.main()
