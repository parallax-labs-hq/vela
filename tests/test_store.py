"""vela-store tests: ingest, Phase 2 triage, cases, explanations, report.
Runs the real HTTP server on a free port with a temporary data folder.
  python3 -m unittest discover -s tests
"""
import json
import os
import socket
import sys
import tempfile
import threading
import time
import unittest
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TMP = tempfile.mkdtemp(prefix="vela-store-test-")
os.environ.update(VELA_DATA_DIR=TMP, VELA_ROLE="sensor", VELA_MODE="TEST", VELA_SENSOR="sen-N1",
                  VELA_UI_DIR=os.path.join(ROOT, "ui"))
sys.path.insert(0, os.path.join(ROOT, "detego", "store"))
import vela_store as vs  # noqa: E402


def free_port():
    s = socket.socket(); s.bind(("127.0.0.1", 0)); p = s.getsockname()[1]; s.close(); return p


def alert(eid, sid="1100002", tech="T1046", sev=3, src="203.0.113.2", ts="2026-12-12T08:00:00Z"):
    return {"@timestamp": ts, "event": {"kind": "alert", "dataset": "suricata.alert", "severity": sev, "id": eid},
            "rule": {"id": sid, "name": "VELA test rule " + sid, "category": "Attempted Information Leak"},
            "threat": {"framework": "MITRE ATT&CK", "technique": {"id": tech, "name": "Test"}},
            "source": {"ip": src, "port": 40000}, "destination": {"ip": "203.0.113.5", "port": 22},
            "vela": {"schema_version": "0.1.0", "mode": "TEST", "sensor": "sen-N1", "source": "suricata"}}


class StoreAPI(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.store = vs.Store(os.path.join(TMP, "vela.sqlite3"))
        vs.Handler.store = cls.store
        cls.port = free_port()
        cls.srv = vs.ThreadingHTTPServer(("127.0.0.1", cls.port), vs.Handler)
        threading.Thread(target=cls.srv.serve_forever, daemon=True).start()

    @classmethod
    def tearDownClass(cls):
        cls.srv.shutdown()

    def call(self, method, path, body=None, raw=False):
        data = None if body is None else (body if isinstance(body, bytes) else json.dumps(body).encode())
        req = urllib.request.Request("http://127.0.0.1:%d%s" % (self.port, path), data=data, method=method,
                                     headers={"Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=5) as r:
                txt = r.read().decode()
                return r.status, (txt if raw else json.loads(txt))
        except urllib.error.HTTPError as e:
            return e.code, json.loads(e.read().decode() or "{}")

    def test_instances_report(self):
        def rep(doc, sensor="ep-10"):
            return self.ingest({"event": {"kind": "state", "dataset": "vela.instances"}, "vela": {"source": "vela-instances", "sensor": sensor, "instances": doc}})
        old = time.time() - 86400                      # ep-10's clock is a day behind
        rep({"store": "WorstBuy", "now": old, "extra": "x", "instances": [
            {"name": "team-2", "tool": "juice-shop", "port": 3002, "state": "up", "solved": 2, "usable": 94, "reset": 0, "flag": "secret",
             "recent": [{"name": "Privacy Policy", "stars": 1, "at": old - 60, "flag": "secret"}, "junk"]},
            {"name": "dvwa", "tool": "dvwa", "port": 80, "state": "up"},
            {"name": "team-13", "state": "up"}, {"name": "<b>", "state": "up"}, {"name": "team-1", "state": "??"}, 7]})
        code, d = self.call("GET", "/api/instances")
        self.assertEqual((code, [d["devices"][0]["device"], [i["name"] for i in d["devices"][0]["instances"]]]), (200, ["ep-10", ["team-2", "dvwa"]]))
        self.assertAlmostEqual(d["devices"][0]["instances"][0]["recent"][0]["at"], time.time() - 60, delta=5)
        self.assertNotIn("secret", json.dumps(d))
        for bad in (None, [], {"instances": 4}, "x"):
            rep(bad, "ep-11")
        self.assertEqual(len(self.call("GET", "/api/instances")[1]["devices"]), 1)

    def ingest(self, *events):
        return self.call("POST", "/api/ingest", "\n".join(json.dumps(e) for e in events).encode())

    def test_ingest_attaches_plain_language_explanation(self):
        self.ingest(alert("ex-1", sid="1100003", tech="T1110"))
        a = [x for x in self.call("GET", "/api/alerts?limit=50")[1] if x["event"]["id"] == "ex-1"][0]
        self.assertEqual(a["vela"]["explain"]["source"], "rule")
        self.assertIn("SSH", a["vela"]["explain"]["what"])
        self.assertEqual(a["vela"]["triage"]["state"], "new")

    def test_explain_falls_back_by_technique_then_category(self):
        e = alert("x", sid="9999999", tech="T1110")
        self.assertEqual(vs.explain(e)["source"], "technique")
        e = alert("x", sid="9999999", tech="T9999")
        self.assertEqual(vs.explain(e)["source"], "category")
        e["rule"]["category"] = "Something new"
        self.assertEqual(vs.explain(e)["source"], "fallback")

    def test_triage_flow_and_validation(self):
        self.ingest(alert("t-1"), alert("t-2"))
        code, _ = self.call("POST", "/api/triage", {"ids": ["t-1"], "state": "bogus"})
        self.assertEqual(code, 400)
        code, _ = self.call("POST", "/api/triage", {"ids": ["t-1"], "state": "resolved"})
        self.assertEqual(code, 400, "resolved needs a disposition")
        code, res = self.call("POST", "/api/triage", {"ids": ["t-1", "t-2"], "state": "investigating", "analyst": "analyst-1", "note": "looking"})
        self.assertEqual(code, 200)
        self.assertEqual(res["t-1"]["state"], "investigating")
        code, res = self.call("POST", "/api/triage", {"ids": ["t-1"], "state": "resolved", "disposition": "false_positive"})
        self.assertEqual(res["t-1"]["note"], "looking", "empty note keeps the earlier note")
        resolved = self.call("GET", "/api/alerts?state=resolved")[1]
        self.assertEqual([a["event"]["id"] for a in resolved if a["event"]["id"].startswith("t-")], ["t-1"])
        self.assertEqual(resolved[0]["vela"]["triage"]["disposition"], "false_positive")

    def test_case_lifecycle_and_report(self):
        self.ingest(alert("c-2", sid="1100005", tech="T1190", ts="2026-12-12T08:05:00Z"),
                    alert("c-1", sid="1100002", tech="T1046", ts="2026-12-12T08:01:00Z"))
        code, c = self.call("POST", "/api/cases", {"title": "Scan then SQL injection", "severity": 3, "event_ids": ["c-2"]})
        self.assertEqual(code, 201)
        cid = c["id"]
        self.call("POST", "/api/cases/%d/alerts" % cid, {"event_ids": ["c-1", "c-1"]})
        self.call("POST", "/api/cases/%d/notes" % cid, {"text": "Same source as the scan.", "analyst": "analyst-1"})
        code, c = self.call("POST", "/api/cases/%d" % cid, {"status": "investigating", "summary": "Recon then web attack."})
        self.assertEqual(c["status"], "investigating")
        self.assertEqual([e["event"]["id"] for e in c["timeline"]], ["c-1", "c-2"], "timeline sorted by time")
        self.assertEqual(c["techniques"], ["T1046", "T1190"])
        self.assertEqual(len(c["notes"]), 1)
        code, _ = self.call("POST", "/api/cases/%d" % cid, {"status": "bogus"})
        self.assertEqual(code, 400)
        cases = self.call("GET", "/api/cases")[1]
        self.assertEqual([x["alert_count"] for x in cases if x["id"] == cid], [2])
        code, md = self.call("GET", "/api/cases/%d/report" % cid, raw=True)
        self.assertEqual(code, 200)
        self.assertIn("# Case %d: Scan then SQL injection" % cid, md)
        self.assertIn("attack.mitre.org/techniques/T1190", md)
        self.assertIn("Same source as the scan.", md)
        self.assertEqual(self.call("GET", "/api/cases/9999")[0], 404)

    def test_case_needs_title(self):
        self.assertEqual(self.call("POST", "/api/cases", {"title": " "})[0], 400)

    def test_ingest_still_rejects_bad_mode(self):
        e = alert("bad"); e["vela"]["mode"] = "PROD"
        self.assertEqual(self.ingest(e)[1]["accepted"], 0)


    def test_disk_protection_rate_and_cap(self):
        old = vs.CFG["store_events_per_sec"]
        vs.CFG["store_events_per_sec"] = 5
        try:
            flows = [{"event": {"kind": "event", "dataset": "suricata.flow"}, "vela": {"mode": "TEST"}} for _ in range(50)]
            before = vs.STATS["not_stored"]
            self.ingest(*(flows + [alert("keep-me")]))
            self.assertGreaterEqual(vs.STATS["not_stored"] - before, 40)
            self.assertTrue(any(a["event"]["id"] == "keep-me" for a in self.call("GET", "/api/alerts?limit=500")[1]), "alerts always stored")
        finally:
            vs.CFG["store_events_per_sec"] = old
        n = self.store.count()
        removed = self.store.cap(max(1, n - 3))
        self.assertEqual(self.store.count(), max(1, n - 3))
        self.assertEqual(removed, n - max(1, n - 3))


    def test_passive_discovery(self):
        ev = lambda ds, src, dst, port, extra=None: dict({"@timestamp": "2026-12-12T08:00:00Z",
            "event": {"kind": "event", "dataset": ds}, "source": {"ip": src, "port": 50000},
            "destination": {"ip": dst, "port": port}, "network": {"transport": "tcp"},
            "vela": {"mode": "TEST", "sensor": "sen-N1", "source": "t"}}, **(extra or {}))
        self.ingest(
            ev("suricata.http", "198.51.100.10", "198.51.100.20", 80, {"network": {"transport": "tcp", "protocol": "http"}, "url": {"domain": "leftcoastboardshop.example"}}),
            ev("zeek.conn", "198.51.100.10", "198.51.100.20", 22, {"zeek": {"conn_state": "SF"}}),
            ev("zeek.conn", "198.51.100.10", "198.51.100.21", 23, {"zeek": {"conn_state": "REJ"}}),
            alert("d-1", src="198.51.100.10"))
        assets = {a["ip"]: a for a in self.call("GET", "/api/assets")[1]["assets"]}
        srv, cli, closed = assets["198.51.100.20"], assets["198.51.100.10"], assets["198.51.100.21"]
        self.assertEqual(sorted(srv["services"]), ["tcp/22", "tcp/80"])
        self.assertEqual(srv["services"]["tcp/80"]["name"], "http")
        self.assertEqual(srv["services"]["tcp/22"]["name"], "ssh")
        self.assertEqual(srv["role"], "server")
        self.assertIn("leftcoastboardshop.example", srv["names"])
        self.assertEqual(cli["role"], "endpoint")
        self.assertEqual(cli["alerts"], 1)
        self.assertEqual(closed["services"], {}, "a rejected connection is not a service")


    def test_detection_coverage_gap_report(self):
        def step(n, label, expect, started):
            return {"event": {"kind": "event", "dataset": "vela.scenario"},
                    "vela": {"mode": "TEST", "sensor": "sen-N9", "source": "scenario", "scenario_id": "001-test",
                             "story": {"step": n, "steps": 3, "label": label, "run": "sen-N9-1", "scenario_id": "001-test",
                                       "expect": expect, "started": started, "all": [{}, {}, {}]}}}
        import datetime
        base = time.time() - 300
        vs.PIPELINE_LAG = 10 ** 6   # this test ingests a "past" run all at once
        iso = lambda t: datetime.datetime.fromtimestamp(t, datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.%f+0000")
        def a(eid, tech, t):
            e = alert(eid, tech=tech, ts=iso(t)); e["vela"]["sensor"] = "sen-N9"; return e
        self.ingest(step(1, "Quiet", {}, base))
        self.ingest(step(2, "Recon", {"techniques": ["T1046", "T1018"]}, base + 40))
        self.ingest(step(3, "Password guessing", {"techniques": ["T1110"]}, base + 80))
        # arrives late (after step 3 began) but its packet time is in step 2
        self.ingest(a("cov-1", "T1046", base + 45), a("cov-2", "T1595", base + 85))
        self.call("POST", "/api/triage", {"ids": ["cov-1"], "state": "investigating"})
        cov = self.call("GET", "/api/coverage?run=sen-N9-1")[1]["coverage"]
        st = {x["label"]: x for x in cov["steps"]}
        self.assertIsNone(st["Quiet"]["detected"])
        self.assertTrue(st["Recon"]["detected"])
        self.assertEqual(st["Recon"]["missing"], ["T1018"])
        self.assertEqual(st["Recon"]["triaged"], 1)
        self.assertFalse(st["Password guessing"]["detected"])
        self.assertEqual(st["Password guessing"]["missing"], ["T1110"], "ended over a minute ago: a real gap")
        self.assertEqual((cov["detected"], cov["expected"], cov["score_pct"]), (1, 2, 50))
        # a step that just started is "waiting", not a gap
        now_run = step(2, "Recon", {"techniques": ["T1046"]}, time.time() - 5)
        now_run["vela"]["story"]["run"] = "sen-N9-2"
        q = step(1, "Quiet", {}, time.time() - 45); q["vela"]["story"]["run"] = "sen-N9-2"
        self.ingest(q); self.ingest(now_run)
        live = self.call("GET", "/api/coverage?run=sen-N9-2")[1]["coverage"]
        self.assertTrue(live["steps"][1]["pending"])
        self.assertEqual(live["expected"], 0)
        cls = {x["sensor"]: x for x in self.call("GET", "/api/coverage/sensors")[1]["sensors"]}
        self.assertEqual(cls["sen-N9"]["last_full"]["score_pct"], 50)
        self.assertEqual([x["pending"] for x in cls["sen-N9"]["current_steps"]], [False, True])
        code, md = self.call("GET", "/api/coverage/report?run=sen-N9-1", raw=True)
        self.assertIn("Detected 1 of 2", md)
        self.assertIn("| 3 Password guessing | T1110 | **no** |", md)


if __name__ == "__main__":
    unittest.main()
