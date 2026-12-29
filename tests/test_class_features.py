"""Search, detections, the anomaly threshold, the red vs blue score, the AI
triage helper (with a made-up model) and the classroom controls. Runs the real
HTTP server where a sign-in level matters.
  python3 -m unittest tests/test_class_features.py
"""
import http.client
import json
import os
import random
import sys
import tempfile
import threading
import time
import unittest
import urllib.parse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.environ.setdefault("VELA_DATA_DIR", tempfile.mkdtemp(prefix="vela-class-test-"))
os.environ.setdefault("VELA_UI_DIR", os.path.join(ROOT, "ui"))
sys.path.insert(0, os.path.join(ROOT, "detego", "store"))
import vela_accounts as va  # noqa: E402
import vela_detect as vd  # noqa: E402
import vela_helper as vh  # noqa: E402
import vela_score as vsc  # noqa: E402
import vela_store as vs  # noqa: E402


def iso(t):
    return time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(t))


def web(path, ip="192.0.2.10", status=200, t=1_790_000_000, agent="Mozilla/5.0", **vela):
    return {"@timestamp": iso(t), "event": {"kind": "event", "dataset": "web.access"}, "source": {"ip": ip}, "url": {"path": path},
            "http": {"request": {"method": "GET"}, "response": {"status_code": status, "body": {"bytes": 10}}},
            "user_agent": {"original": agent}, "vela": dict({"mode": "TEST", "sensor": "ep-10"}, **vela)}


def conn(ip="192.0.2.66", t=1_790_000_000, ds="suricata.flow", port=22, sensor="sen-N1"):
    return {"@timestamp": iso(t), "event": {"kind": "event", "dataset": ds}, "source": {"ip": ip, "port": 50000},
            "destination": {"ip": "192.0.2.20", "port": port}, "network": {"transport": "tcp"}, "vela": {"mode": "TEST", "sensor": sensor}}


def alert(rule="1100002", tech="T1046", ip="192.0.2.66", dst="192.0.2.20", name="VELA port scan"):
    return {"event": {"kind": "alert", "dataset": "suricata.alert", "severity": 3}, "rule": {"id": rule, "name": name, "category": "Recon"},
            "source": {"ip": ip, "port": 5000}, "destination": {"ip": dst, "port": 22},
            "threat": {"technique": {"id": tech, "name": tech}}, "vela": {"mode": "TEST", "sensor": "sen-N1"}}


class Base(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp(prefix="vela-class-")
        self.store = vs.Store(os.path.join(self.dir, "v.sqlite3"))
        saved, cfg = (vs.DETECTIONS, vs.SCORES, vs.HELPER), dict(vs.CFG)
        vs.DETECTIONS, vs.SCORES, vs.HELPER = vd.Detections(self.store), vsc.Scores(self.store), None
        vs.CFG.update(mode="TEST", role="server", forward_url="")
        def back():
            vs.DETECTIONS, vs.SCORES, vs.HELPER = saved
            vs.CFG.clear(); vs.CFG.update(cfg)
        self.addCleanup(back)

    def add(self, *events):
        return vs.ingest(list(events), self.store, forward=False, bulk=True)

    def alerts(self):
        return self.store.alerts()


class Searching(Base):
    def test_words_fields_and_numbers(self):
        self.add(web("/search?q=boots"), web("/search?q=x%27%20UNION%20SELECT%20password", ip="198.51.100.7"),
                 web("/../../etc/passwd", ip="198.51.100.8", status=404), web("/a" * 300, ip="198.51.100.9"),
                 web("/health", agent="kube probe"), conn())
        def hits(q):
            return sorted(e["source"]["ip"] for e in vd.search(self.store, q)["events"])
        self.assertEqual(hits("union select"), ["198.51.100.7"])
        self.assertEqual(hits("%27|../"), ["198.51.100.7", "198.51.100.8"])
        self.assertEqual(hits("path:.."), ["198.51.100.8"])
        self.assertEqual(hits("status>=400"), ["198.51.100.8"])
        self.assertEqual(hits("status:40"), [])                  # a status is the whole number
        self.assertEqual(hits("length(path)>500"), ["198.51.100.9"])
        self.assertEqual(hits("from:198.51.100.*"), ["198.51.100.7", "198.51.100.8", "198.51.100.9"])
        self.assertEqual(hits('dataset:web -health -"union" -length(path)>500 -..'), ["192.0.2.10"])
        self.assertEqual(hits("is:connection"), ["192.0.2.66"])
        self.assertEqual(hits("agent:kube path:/health"), ["192.0.2.10"])
        self.assertEqual(hits('"kube probe"'), ["192.0.2.10"])
        self.assertEqual(hits('"probe kube"'), [])

    def test_totals_times_and_addresses(self):
        t = 1_790_000_000
        self.add(*[web("/x?id=1%27", ip="198.51.100.%d" % (i % 3), t=t + i * 60) for i in range(150)])
        r = vd.search(self.store, "%27")
        self.assertEqual((r["total"], len(r["events"]), r["address_count"], r["complete"]), (150, 100, 3, True))
        self.assertEqual((r["first"], r["last"]), (iso(t), iso(t + 149 * 60)))
        self.assertEqual(r["addresses"][0]["count"], 50)

    def test_alerts_are_not_search_results(self):
        self.add(alert())
        self.assertEqual(vd.search(self.store, "192.0.2.66")["total"], 0)

    def test_bad_searches_say_why(self):
        for q in ("", '"open', "status>many", "length(path>5", "is:evil", "path:", "x" * 500):
            with self.assertRaises(vd.BadSearch, msg=q) as c:
                vd.Search(q)
            self.assertTrue(str(c.exception))

    def test_odd_events_do_not_break_a_search(self):
        self.add({"event": {"kind": "event"}, "url": "not a dict", "tags": [1, {"a": 2}], "source": {"ip": None}})
        self.assertEqual(vd.search(self.store, "path:x")["total"], 0)
        self.assertEqual(vd.search(self.store, "url:x")["total"], 0)

    def test_stops_when_out_of_time(self):
        self.add(web("/a"))
        r = vd.search(self.store, "a", seconds=-1)
        self.assertFalse(r["complete"])


class Detecting(Base):
    def test_a_saved_search_raises_one_alert_per_address_per_minute(self):
        vs.DETECTIONS.save({"name": "SQL injection", "query": "%27", "severity": 3, "technique": "t1190"}, "ana")
        self.add(web("/?q=%27"), web("/?q=%27"), web("/?q=%27", ip="192.0.2.11"), web("/?q=ok", ip="192.0.2.12"), web("/?q=%27", t=1_790_000_060))
        a = self.alerts()
        self.assertEqual(len(a), 3)
        self.assertEqual({x["rule"]["name"] for x in a}, {"SQL injection"})
        self.assertEqual(a[0]["threat"]["technique"]["id"], "T1190")
        self.assertEqual(a[0]["event"]["dataset"], "vela.detection")
        self.assertTrue(a[0]["event"]["id"] and a[0]["vela"]["explain"]["what"])
        self.assertEqual(vs.DETECTIONS.all()[-1]["alerts"], 3)

    def test_threshold_is_off_until_turned_on_and_fires_over_the_limit(self):
        self.add(*[conn() for _ in range(150)])
        self.assertEqual(self.alerts(), [])
        vs.DETECTIONS.save({"id": vd.RATE_ID, "enabled": True, "per_minute": 100})
        t = 1_790_000_100 // 60 * 60
        self.add(*[conn(t=t) for _ in range(100)])
        self.assertEqual(self.alerts(), [])                  # 100 is the limit, not over it
        self.add(*[conn(t=t) for _ in range(50)])
        self.assertEqual(len(self.alerts()), 1)
        self.assertIn("more than 100 connections", self.alerts()[0]["message"])

    def test_a_connection_seen_by_suricata_and_zeek_counts_once(self):
        vs.DETECTIONS.save({"id": vd.RATE_ID, "enabled": True, "per_minute": 10})
        self.add(*[c for _ in range(9) for c in (conn(), conn(ds="zeek.conn"))])
        self.assertEqual(self.alerts(), [])
        self.add(*[conn(ds="zeek.conn", sensor="sen-N2", ip="192.0.2.70") for _ in range(11)])
        self.assertEqual(len(self.alerts()), 1)              # a Zeek-only sensor still counts

    def test_detections_see_events_the_store_drops(self):
        vs.CFG["store_events_per_sec"] = 5
        vs.DETECTIONS.save({"id": vd.RATE_ID, "enabled": True, "per_minute": 100})
        vs.ingest([conn() for _ in range(150)], self.store, forward=False)
        self.assertEqual(len(self.alerts()), 1)

    def test_edit_disable_delete_and_survive_a_restart(self):
        did = vs.DETECTIONS.save({"name": "x", "query": "%27"})
        vs.DETECTIONS.save({"id": did, "enabled": False})
        self.add(web("/?%27"))
        self.assertEqual(self.alerts(), [])
        again = vd.Detections(self.store)
        self.assertEqual([d["enabled"] for d in again.all()], [False, False])
        self.assertTrue(vs.DETECTIONS.delete(did))
        with self.assertRaises(vd.BadSearch):
            vs.DETECTIONS.delete(vd.RATE_ID)
        with self.assertRaises(vd.BadSearch):
            vs.DETECTIONS.save({"id": did, "enabled": True})

    def test_bad_detections_are_refused(self):
        for b in ({"name": "", "query": "x"}, {"name": "x", "query": ""}, {"name": "x", "query": "x", "technique": "SQLi"},
                  {"name": "x", "query": "x", "severity": 9}, {"name": "x", "query": "x", "per_minute": "lots"}, {"id": vd.RATE_ID, "per_minute": 0}):
            with self.assertRaises(vd.BadSearch, msg=str(b)):
                vs.DETECTIONS.save(b)
        for i in range(vd.MAX_DETECTIONS - 1):
            vs.DETECTIONS.save({"name": "n%d" % i, "query": "x"})
        with self.assertRaises(vd.BadSearch):
            vs.DETECTIONS.save({"name": "one more", "query": "x"})


class Scoring(Base):
    def test_a_whole_round(self):
        S = vs.SCORES
        with self.assertRaises(vsc.Problem):
            S.call({"text": "scan"}, "team-a")
        S.change({"do": "start", "blue": "Team A", "red": "Team B"})
        S.change({"do": "step", "round": 1, "text": "ping sweep", "technique": "T1018"})
        S.change({"do": "step", "round": 1, "text": "port scan", "technique": "T1046", "target": "192.0.2.20"})
        S.change({"do": "step", "round": 1, "text": "sign in", "technique": "T1078"})
        self.add(alert())
        S.call({"text": "port scan from .66"}, "team-a")
        S.change({"do": "match", "round": 1, "step": 2, "call": 1})
        S.change({"do": "objective", "round": 1, "objective": 0, "result": "reached"})
        S.change({"do": "objective", "round": 1, "objective": 1, "result": "stopped"})
        r = S.view(True)["rounds"][0]
        self.assertEqual([s["result"] for s in r["steps"]], ["gap", "called", "gap"])
        self.assertEqual((r["points"]["red"], r["points"]["blue"]), (3, 3))
        S.change({"do": "off", "round": 1, "points": 1, "why": "blocked the whole subnet"})
        # While the round is open, the blue team sees its own calls and nothing about red.
        hidden = S.view(False)["rounds"][0]
        self.assertEqual((hidden["steps"], hidden["points"], hidden["hidden"], len(hidden["calls"])), ([], None, True, 1))
        self.assertNotIn("used", hidden["calls"][0])
        self.assertNotIn("ping sweep", json.dumps(S.view(False)))
        self.assertNotIn("ping sweep", S.report())
        with self.assertRaises(vsc.Problem):
            S.change({"do": "delete", "round": 1})
        S.change({"do": "end", "round": 1})
        t = {t["team"]: t for t in S.view(False)["teams"]}
        self.assertEqual((t["Team A"]["blue"], t["Team A"]["coverage_pct"], t["Team B"]["red"]), (2, 33, 3))
        self.assertIn("ping sweep", S.report())
        S.change({"do": "start", "blue": "team b", "red": "team a"})          # the same teams, swapped
        S.change({"do": "end", "round": 2})
        self.assertEqual({t["team"] for t in S.view(True)["teams"]}, {"Team A", "Team B"})

    def test_a_late_call_scores_nothing(self):
        S = vs.SCORES
        r = S.change({"do": "start", "blue": "A", "red": "B"})
        r["started"] -= 1000; S._put(r)
        S.change({"do": "step", "round": 1, "text": "scan", "at": time.time() - 400})
        S.call({"text": "scan"}, "a")
        S.change({"do": "match", "round": 1, "step": 1, "call": 1})
        r = S.view(True)["rounds"][0]
        self.assertEqual((r["steps"][0]["result"], r["points"]["blue"]), ("late", 0))

    def test_refuses_nonsense(self):
        S = vs.SCORES
        for b in ({"do": "start", "blue": "A", "red": "a"}, {"do": "start", "blue": "", "red": "a"}, {"do": "end", "round": 9}, {"do": "nope"}):
            with self.assertRaises(vsc.Problem):
                S.change(b)
        S.change({"do": "start", "blue": "A", "red": "B"})
        for b in ({"do": "start", "blue": "C", "red": "D"}, {"do": "step", "round": 1, "text": ""}, {"do": "step", "round": 1, "text": "x", "at": 5},
                  {"do": "match", "round": 1, "step": 1, "call": 1}, {"do": "objective", "round": 1, "objective": 99, "result": "reached"},
                  {"do": "off", "round": 1, "points": -5, "why": "x"}):
            with self.assertRaises(vsc.Problem, msg=str(b)):
                S.change(b)


class FakeModel(BaseHTTPRequestHandler):
    """Answers like llama-server, always right for a port scan unless told a stage."""
    stage, broken, asked = "recon", False, []

    def do_POST(self):
        b = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        FakeModel.asked.append(b)
        props = b["response_format"]["json_schema"]["schema"]["properties"]
        stage = props["stage"]["enum"][0] if len(props["stage"]["enum"]) == 1 else self.stage
        out = json.dumps({"choices": [{"message": {"content": "nonsense" if self.broken else json.dumps(
            {"reason": "Many ports.", "stage": stage, "evidence": ["A1", "A1"], "priority": 2, "confidence": 70})}}]}).encode()
        self.send_response(200); self.send_header("Content-Length", str(len(out))); self.end_headers(); self.wfile.write(out)

    def log_message(self, *a):
        pass


class Helping(Base):
    def setUp(self):
        super().setUp()
        FakeModel.stage, FakeModel.broken, FakeModel.asked = "recon", False, []
        srv = ThreadingHTTPServer(("127.0.0.1", 0), FakeModel)
        threading.Thread(target=srv.serve_forever, daemon=True).start()
        self.addCleanup(srv.server_close); self.addCleanup(srv.shutdown)
        self.h = vs.HELPER = vh.Helper(self.store, "http://127.0.0.1:%d" % srv.server_address[1], rng=random.Random(1))

    def work(self, after=vh.SETTLE + 1):
        while self.h.step(time.time() + after):
            pass

    def test_off_until_switched_on(self):
        self.add(alert()); self.work()
        self.assertEqual((self.h.view(True)["calls"], FakeModel.asked), ([], []))

    def test_one_wrong_call_is_planted_when_the_model_makes_none(self):
        self.h.switch(True, "boss")
        self.add(*[alert(ip="192.0.2.%d" % i) for i in range(60, 65)])
        self.work()
        v = self.h.view(True)["calls"]
        self.assertEqual(len(v), 5)
        self.assertEqual(sum(c["secret"]["wrong"] for c in v), 1)
        bad = next(c for c in v if c["secret"]["wrong"])
        self.assertEqual((bad["stage"], bad["secret"]["planted"], bad["secret"]["right"]), ("action", True, "recon"))
        self.assertNotIn('"secret"', json.dumps(self.h.view(False)))
        self.assertNotIn("planted", json.dumps(self.h.view(False)))
        self.assertEqual({a["vela"]["triage"]["state"] if a["vela"].get("triage") else "new" for a in self.alerts()}, {"new"})     # it never triages

    def test_a_real_mistake_is_enough(self):
        FakeModel.stage = "access"
        self.h.switch(True)
        self.add(*[alert(ip="192.0.2.%d" % i) for i in range(60, 64)]); self.work()
        self.assertFalse(any(c["secret"]["planted"] for c in self.h.view(True)["calls"]))

    def test_a_single_group_still_gets_its_mistake_when_the_run_goes_quiet(self):
        self.h.switch(True)
        self.add(alert()); self.work()
        self.assertFalse(self.h.view(True)["calls"][0]["secret"]["wrong"])
        self.work(after=vh.QUIET + 5)
        self.assertTrue(self.h.view(True)["calls"][0]["secret"]["wrong"])

    def test_never_rewrites_a_call_people_answered(self):
        self.h.switch(True)
        self.add(alert()); self.work()
        self.h.answer({"call": 1, "verdict": "agree", "proof": "many ports"}, "ana")
        self.work(after=vh.QUIET + 5)
        self.assertFalse(self.h.view(True)["calls"][0]["secret"]["wrong"])

    def test_answers_need_proof_and_the_last_one_counts(self):
        self.h.switch(True)
        self.add(alert()); self.work()
        for b in ({"call": 1, "verdict": "agree"}, {"call": 9, "verdict": "agree", "proof": "x"}, {"call": 1, "verdict": "maybe", "proof": "x"}):
            with self.assertRaises(ValueError):
                self.h.answer(b, "ana")
        self.h.answer({"call": 1, "verdict": "agree", "proof": "x"}, "ana")
        self.h.answer({"call": 1, "verdict": "disagree", "proof": "y"}, "ana")
        self.assertEqual([a["verdict"] for a in self.h.view(False)["calls"][0]["answers"]], ["disagree"])

    def test_a_broken_model_says_so_and_recovers(self):
        self.h.switch(True)
        FakeModel.broken = True
        sleep, vh.time.sleep = vh.time.sleep, lambda s: None
        self.addCleanup(setattr, vh.time, "sleep", sleep)
        self.add(alert())
        self.assertFalse(self.h.step(time.time() + 20))
        self.assertTrue(self.h.view(False)["trouble"])
        FakeModel.broken = False
        self.work()
        self.assertEqual((self.h.view(False)["trouble"], len(self.h.view(False)["calls"])), ("", 1))

    def test_a_new_run_starts_empty_and_a_restart_keeps_the_run(self):
        self.h.switch(True, "boss")
        self.add(alert()); self.work()
        again = vh.Helper(self.store, "http://127.0.0.1:1")
        self.assertEqual((again.on, len(again.calls())), (True, 1))
        self.h.switch(False)
        self.assertEqual(len(self.h.calls()), 1)
        self.h.switch(True)
        self.assertEqual(self.h.calls(), [])


class OverHttp(Base):
    def setUp(self):
        super().setUp()
        self.acc = va.Accounts(self.dir)
        handler = type("H", (vs.Handler,), {"store": self.store, "accounts": self.acc})
        self.srv = vs.ThreadingHTTPServer(("127.0.0.1", 0), handler)
        self.srv.daemon_threads = True
        threading.Thread(target=self.srv.serve_forever, daemon=True).start()
        self.addCleanup(self.srv.server_close); self.addCleanup(self.srv.shutdown)

    def call(self, method, path, body=None, cookie=None):
        c = http.client.HTTPConnection("127.0.0.1", self.srv.server_address[1], timeout=20)
        raw = body if isinstance(body, bytes) else json.dumps(body).encode() if body is not None else None
        c.request(method, path, raw, {"Cookie": "vela_session=" + cookie} if cookie else {})
        r = c.getresponse(); data = r.read(); c.close()
        try:
            data = json.loads(data)
        except ValueError:
            data = data.decode()
        self.cookie = (r.getheader("Set-Cookie") or "").split(";")[0].partition("=")[2]
        return r.status, data

    def people(self):
        out = {}
        for n, lvl in (("boss", "admin"), ("ana", "analyst"), ("vic", "viewer")):
            self.acc.add(n, lvl, n + "-password")
        for n in ("boss", "ana", "vic"):
            self.assertEqual(self.call("POST", "/api/login", {"name": n, "password": n + "-password"})[0], 200)
            out[n] = self.cookie
        return out

    def test_bulk_load_search_and_remove(self):
        lines = b"\n".join(json.dumps(web("/p%d" % i, batch="web-week")).encode() for i in range(5000))
        self.assertEqual(self.call("POST", "/api/ingest?bulk=1", lines), (200, {"accepted": 5000}))
        self.add(web("/keep"), web("/also-keep", batch="other"))
        code, r = self.call("GET", "/api/search?q=" + urllib.parse.quote_plus("path:/p4999"))
        self.assertEqual((code, r["total"], r["looked"], r["rows"][0]["src"]), (200, 1, 5002, "192.0.2.10"))
        self.assertEqual(self.call("POST", "/api/ingest?bulk=1", lines + b"\n" + lines)[0], 413)
        self.assertEqual(self.call("POST", "/api/ingest?remove=web-week"), (200, {"removed": 5000}))
        self.assertEqual(self.call("GET", "/api/search?q=keep")[1]["total"], 2)
        self.assertEqual(self.call("POST", "/api/ingest?remove=x'%20OR%201")[0], 400)

    def test_levels(self):
        p = self.people()
        self.assertEqual(self.call("GET", "/api/search?q=x")[0], 401)
        self.assertEqual(self.call("GET", "/api/search?q=x", cookie=p["vic"])[0], 200)
        self.assertEqual(self.call("POST", "/api/detections", {"name": "a", "query": "b"}, p["vic"])[0], 403)
        code, r = self.call("POST", "/api/detections", {"name": "a", "query": "b"}, p["ana"])
        self.assertEqual((code, r["detections"][-1]["analyst"]), (200, "ana"))
        self.assertEqual(self.call("POST", "/api/score", {"do": "start", "blue": "A", "red": "B"}, p["ana"])[0], 403)
        self.assertEqual(self.call("POST", "/api/score", {"do": "start", "blue": "A", "red": "B"}, p["boss"])[0], 200)
        self.assertEqual(self.call("POST", "/api/score", {"do": "step", "round": 1, "text": "secret sweep"}, p["boss"])[0], 200)
        code, r = self.call("POST", "/api/score", {"do": "call", "text": "I see a sweep"}, p["ana"])
        self.assertEqual((code, r["admin"], r["rounds"][0]["steps"], r["rounds"][0]["calls"][0]["by"]), (200, False, [], "ana"))
        self.assertNotIn("secret sweep", str(self.call("GET", "/api/score/report", cookie=p["ana"])))
        self.assertEqual(self.call("POST", "/api/classroom", {"clear": True}, p["ana"])[0], 403)
        self.assertEqual(self.call("GET", "/api/helper", cookie=p["ana"])[1]["installed"], False)

    def test_helper_answers_are_for_signed_in_admins_only(self):
        vs.HELPER = h = vh.Helper(self.store, "http://127.0.0.1:1")
        h._put({"at": 1, "src": "192.0.2.66", "rule": "r", "rule_id": "1", "stage": "action", "priority": 1, "confidence": 90, "reason": "x", "evidence": [],
                "looked": 1, "text": "", "labels": {}, "right": "recon", "wrong": True, "planted": True, "answers": []})
        self.assertNotIn("secret", str(self.call("GET", "/api/helper")[1]["calls"]))        # sign-in off: everyone is "admin", so nobody sees it
        p = self.people()
        self.assertNotIn("secret", str(self.call("GET", "/api/helper", cookie=p["ana"])[1]["calls"]))
        self.assertTrue(self.call("GET", "/api/helper", cookie=p["boss"])[1]["calls"][0]["secret"]["wrong"])
        self.assertEqual(self.call("POST", "/api/helper", {"on": True}, p["ana"])[0], 403)
        self.assertEqual(self.call("POST", "/api/helper", {"call": 1, "verdict": "disagree", "proof": "only one step"}, p["ana"])[0], 200)
        self.assertEqual(self.call("POST", "/api/helper", {"on": True}, p["boss"])[1]["on"], True)

    def test_clear_the_queue_hides_and_brings_back(self):
        self.add(alert())
        time.sleep(0.02)
        self.assertEqual(self.call("POST", "/api/classroom", {"clear": True})[0], 200)
        self.assertEqual(self.call("GET", "/api/alerts")[1], [])
        self.add(alert(ip="192.0.2.9"))
        self.assertEqual(len(self.call("GET", "/api/alerts")[1]), 1)
        self.call("POST", "/api/classroom", {"clear": False})
        self.assertEqual(len(self.call("GET", "/api/alerts")[1]), 2)

    def test_mistakes_get_a_sentence(self):
        for path, body in (("/api/detections", {"name": "x", "query": '"x'}), ("/api/detections", [1]), ("/api/score", {"do": "call", "text": "x"}), ("/api/detections", b"{"),
                           ("/api/detections", {"id": [1]}), ("/api/detections", {"do": "delete", "id": [1]}), ("/api/score", {"do": "step", "round": {}})):
            code, r = self.call("POST", path, body)
            self.assertEqual(code, 400, (path, body, r))
            self.assertTrue(r["error"][0].isupper() or r["error"][0] in '"0123456789', r)
        self.assertEqual(self.call("GET", "/api/search?q=")[0], 400)


if __name__ == "__main__":
    unittest.main()
