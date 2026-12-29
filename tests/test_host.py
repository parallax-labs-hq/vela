"""ANIMUS host sensor tests (detego/host/vela_host.py) and the store's ANIMUS rules.
osquery is never called: a fake answers each question with made-up rows
(role-code names and example paths only, never data from a real machine)."""
import os
import shutil
import sys
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "detego", "host"))
sys.path.insert(0, os.path.join(ROOT, "detego", "store"))
os.environ.setdefault("VELA_DATA_DIR", tempfile.mkdtemp(prefix="vela-host-store-"))
os.environ.setdefault("VELA_MODE", "TEST")
import vela_host as vh  # noqa: E402
import vela_store as vs  # noqa: E402

STARTUP = [{"name": "ExampleSync", "path": r"C:\Program Files\Example\sync.exe", "source": "HKLM Run", "type": "Startup Item"}]
USERS = [{"username": "analyst", "uid": "1001", "description": "", "directory": r"C:\Users\analyst"}]


class FakeOsquery:
    def __init__(self):
        self.answers = {"startup_items": list(STARTUP), "users": list(USERS)}
        self.fail = set()

    def __call__(self, sql):
        for q in vh.QUESTIONS:
            if sql == vh.sql_for(q, "windows"):
                if q["id"] in self.fail:
                    raise RuntimeError("table not available")
                return list(self.answers.get(q["id"], []))
        return [{"name": "Example OS", "version": "1.0", "platform": "windows"}]


class Settings(unittest.TestCase):
    def test_needs_animus_mode(self):
        for mode in ("", "TEST", "LIVE"):
            with self.assertRaises(vh.Refuse):
                vh.check_settings({"VELA_MODE": mode, "VELA_ANIMUS_ACK": vh.ACK})

    def test_needs_consent_ack(self):
        with self.assertRaises(vh.Refuse) as c:
            vh.check_settings({"VELA_MODE": "ANIMUS"})
        self.assertIn("consent", str(c.exception))
        vh.check_settings({"VELA_MODE": "animus", "VELA_ANIMUS_ACK": vh.ACK})

    def test_main_refuses_before_running_anything(self):
        old = dict(os.environ)
        try:
            os.environ["VELA_MODE"] = "LIVE"
            self.assertEqual(vh.main(["--once"]), 2)
        finally:
            os.environ.clear(); os.environ.update(old)

    def test_every_platform_has_questions(self):
        for plat in ("windows", "linux", "darwin"):
            self.assertEqual(len([q for q in vh.QUESTIONS if vh.sql_for(q, plat)]), 5, plat)

    def test_every_rule_has_an_explanation(self):
        for q in vh.QUESTIONS:
            self.assertIn(q["rule"][0], vs.EXPLAIN["rules"], q["id"])
        for (rid, _, _), _, _ in vh.WATCH_RULES.values():
            self.assertIn(rid, vs.EXPLAIN["rules"])


class WatchedFiles(unittest.TestCase):
    """The watch list (Campaigns 12 and 15): reads, changes, deletions and new files."""
    def setUp(self):
        self.dir = tempfile.mkdtemp(prefix="vela-watch-")
        self.addCleanup(shutil.rmtree, self.dir, True)
        self.files, self.paths = {}, ["/vault/roadmap.txt", "/vault/box"]
        self.put("/vault/roadmap.txt"); self.put("/vault/box", type="directory"); self.put("/vault/box/a.txt")
        self.col = self.new()

    def put(self, path, **kw):
        old = self.files.get(path) or {"path": path, "directory": os.path.dirname(path), "type": "regular", "size": "10", "mtime": "100",
                                       "atime": "50", "ctime": "100", "inode": str(len(self.files)), "uid": "0", "mode": "0644"}
        self.files[path] = dict(old, **{k: str(v) for k, v in kw.items()})

    def ask(self, sql):
        return [dict(r) for r in self.files.values()] if " FROM file WHERE path IN (" in sql and "/vault/" in sql else []

    def new(self):
        return vh.Collector(self.dir, "ep-02", self.ask, plat="linux", watch=lambda: self.paths)

    def round(self):
        return [(r["event"]["action"], r["file"]["path"], r["rule"]["id"]) for r in self.col.round() if r["event"]["dataset"] == "osquery.watched_files"]

    def test_first_look_is_the_baseline(self):
        self.assertEqual(self.round(), [])
        self.assertEqual(self.round(), [])

    def test_read_change_delete_and_new(self):
        self.round()
        self.put("/vault/roadmap.txt", atime=200)
        self.assertEqual(self.round(), [("read", "/vault/roadmap.txt", "1200006")])
        self.assertEqual(self.round(), [])
        self.put("/vault/box/a.txt", mtime=300, atime=300, size=11)
        self.assertEqual(self.round(), [("changed", "/vault/box/a.txt", "1200007")])
        self.put("/vault/box/b.txt"); del self.files["/vault/roadmap.txt"]
        self.put("/vault/box", mtime=400, atime=400)            # the folder itself moves too: not a second alert
        self.assertEqual(self.round(), [("added", "/vault/box/b.txt", "1200009"), ("removed", "/vault/roadmap.txt", "1200008")])

    def test_arming_and_listing_a_folder_are_not_reads(self):
        self.round()
        self.put("/vault/roadmap.txt", atime=10, ctime=500)     # vela-watch arm sets the time back
        self.put("/vault/box", atime=900)
        self.assertEqual(self.round(), [])
        self.put("/vault/roadmap.txt", atime=60)
        self.assertEqual(self.round(), [("read", "/vault/roadmap.txt", "1200006")])

    def test_joining_and_leaving_the_list_raise_nothing(self):
        self.round()
        self.put("/vault/new.txt"); self.paths.append("/vault/new.txt")
        self.assertEqual(self.round(), [])
        self.paths[:] = ["/vault/new.txt"]
        self.assertEqual(self.round(), [])
        self.paths.clear()
        self.assertEqual(self.round(), [])

    def test_a_restart_still_notices(self):
        self.round()
        self.put("/vault/roadmap.txt", atime=200)
        self.col = self.new()
        self.assertEqual([a for a, _, _ in self.round()], ["read"])

    def test_the_store_takes_it(self):
        saved = dict(vs.CFG); vs.CFG.update(mode="ANIMUS", role="sensor")
        try:
            r = vs.normalize(vh.watch_record(self.files["/vault/roadmap.txt"], "read", "ep-02"))
            self.assertEqual((r["event"]["kind"], vs.explain(r)["source"], r["threat"]["technique"]["id"]), ("alert", "rule", "T1005"))
        finally:
            vs.CFG.clear(); vs.CFG.update(saved)

    def test_the_list_file(self):
        f = os.path.join(self.dir, "watch.txt")
        with open(f, "w") as h:
            h.write("# comment\n/a/b.txt\n\nrelative.txt\n/a/b.txt\n/c/\n/it's/x\n")
        self.assertEqual(vh.watch_list(f), ["/a/b.txt", "/c", "/it's/x"])
        self.assertEqual(vh.watch_list(f + ".none"), [])
        self.assertIn("'/it''s/x'", vh.watch_sql(vh.watch_list(f)))


class Changes(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp(prefix="vela-host-")
        self.osq = FakeOsquery()
        self.col = vh.Collector(self.dir, "ep-01", self.osq, plat="windows")

    def tearDown(self):
        shutil.rmtree(self.dir, ignore_errors=True)

    def test_first_round_is_baseline_only(self):
        recs = self.col.round()
        self.assertEqual({r["event"]["dataset"] for r in recs}, {"vela.host_baseline"})
        self.assertEqual(len(recs), len(vh.QUESTIONS))
        self.assertFalse(any(r["event"]["kind"] == "alert" for r in recs))

    def test_new_startup_item_is_an_alert_with_technique(self):
        self.col.round()
        self.osq.answers["startup_items"].append(
            {"name": "vela-hello", "path": r"C:\Users\analyst\hello.cmd", "source": "HKCU Run", "type": "Startup Item"})
        recs = self.col.round()
        self.assertEqual(len(recs), 1)
        a = recs[0]
        self.assertEqual(a["event"]["kind"], "alert")
        self.assertEqual(a["event"]["action"], "added")
        self.assertEqual(a["rule"]["id"], "1200001")
        self.assertEqual(a["threat"]["technique"]["id"], "T1547")
        self.assertEqual(a["vela"]["mode"], "ANIMUS")
        self.assertIn("vela-hello", a["message"])
        self.assertEqual(vs.explain(a)["source"], "rule")

    def test_removed_row_is_an_event_not_an_alert(self):
        self.col.round()
        self.osq.answers["users"] = []
        recs = self.col.round()
        self.assertEqual([(r["event"]["kind"], r["event"]["action"]) for r in recs], [("event", "removed")])

    def test_changed_path_counts_as_new(self):
        self.col.round()
        self.osq.answers["startup_items"] = [dict(STARTUP[0], path=r"C:\Users\analyst\AppData\Local\Temp\sync.exe")]
        actions = sorted(r["event"]["action"] for r in self.col.round())
        self.assertEqual(actions, ["added", "removed"])

    def test_baseline_survives_restart(self):
        self.col.round()
        again = vh.Collector(self.dir, "ep-01", self.osq, plat="windows")
        self.assertEqual(again.round(), [])

    def test_failed_question_does_not_stop_the_round(self):
        self.osq.fail.add("services")
        recs = self.col.round()
        self.assertIn("vela.host_error", [r["event"]["dataset"] for r in recs])
        self.assertEqual(sum(r["event"]["dataset"] == "vela.host_baseline" for r in recs), len(vh.QUESTIONS) - 1)

    def test_facts(self):
        f = self.col.facts()
        self.assertEqual(f["event"]["dataset"], "vela.host_facts")
        self.assertIn("disk", f["vela"]["host"])


class StoreInAnimus(unittest.TestCase):
    def setUp(self):
        self.saved = dict(vs.CFG)
        vs.CFG.update(mode="ANIMUS", role="sensor")

    def tearDown(self):
        vs.CFG.clear(); vs.CFG.update(self.saved)

    def test_accepts_host_records(self):
        rec = vh.change_record(vh.QUESTIONS[0], STARTUP[0], "added", "ep-01")
        self.assertIsNotNone(vs.normalize(rec))

    def test_rejects_network_records(self):
        net = {"event": {"kind": "alert", "dataset": "suricata.alert"}, "vela": {"mode": "ANIMUS"}}
        self.assertIsNone(vs.normalize(net))
        self.assertIsNone(vs.normalize({"event": {"kind": "event", "dataset": "zeek.conn"}}))

    def test_host_report_lists_changes_and_triage(self):
        import json as _j
        store = vs.Store(os.path.join(tempfile.mkdtemp(prefix="vela-host-rep-"), "r.sqlite3"))
        a = vh.change_record(vh.QUESTIONS[0], STARTUP[0], "added", "ep-01")
        a["event"]["id"] = "host-a1"
        g = vh.change_record(vh.QUESTIONS[3], USERS[0], "removed", "ep-01")
        self.assertEqual(vs.ingest([a, g], store, forward=False), 2)
        store.set_triage(["host-a1"], "resolved", "benign", "analyst", "installed on purpose")
        md = vs.host_report(store)
        self.assertIn("## Changes since the baseline", md)
        self.assertIn("New startup item: ExampleSync", md)
        self.assertIn("T1547", md)
        self.assertIn("resolved (benign)", md)
        self.assertIn("installed on purpose", md)
        self.assertIn("Removed user account: analyst", md)
        self.assertIn("no network traffic was captured", md)

    def test_ephemeral_udp_ports_are_not_watched(self):
        q = [q for q in vh.QUESTIONS if q["id"] == "listening_ports"][0]
        self.assertIn("l.port >= 32768", vh.sql_for(q, "linux"))

    def test_check_now_reaches_the_collector(self):
        import socket, threading, urllib.request
        sk = socket.socket(); sk.bind(("127.0.0.1", 0)); port = sk.getsockname()[1]; sk.close()
        vs.Handler.store = vs.Store(os.path.join(tempfile.mkdtemp(prefix="vela-host-chk-"), "c.sqlite3"))
        srv = vs.ThreadingHTTPServer(("127.0.0.1", port), vs.Handler)
        threading.Thread(target=srv.serve_forever, daemon=True).start()
        try:
            url = "http://127.0.0.1:%d/api/ingest" % port
            before = vs.time.time()
            self.assertFalse(vh.check_requested(url, before + 1))
            urllib.request.urlopen(urllib.request.Request(url.replace("ingest", "host/check"), data=b"", method="POST"), timeout=3).read()
            self.assertTrue(vh.check_requested(url, before))
            self.assertFalse(vh.check_requested("http://127.0.0.1:1/api/ingest", 0))   # store down: no crash
        finally:
            srv.shutdown()

    def test_server_keeps_accepting_lab_records(self):
        vs.CFG["role"] = "server"
        self.assertIsNotNone(vs.normalize({"event": {"kind": "event", "dataset": "osquery.users"}, "vela": {"mode": "ANIMUS"}}))


if __name__ == "__main__":
    unittest.main()
