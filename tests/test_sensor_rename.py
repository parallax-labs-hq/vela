"""The per-device word changed from "station" to "sensor" (2026-12-16).
Old events, old stores and old settings must keep working."""
import os
import sqlite3
import sys
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "detego", "store"))
import vela_store as vs  # noqa: E402


class SensorRename(unittest.TestCase):
    def test_old_event_field_becomes_sensor(self):
        e = vs.normalize({"event": {"kind": "alert"}, "vela": {"mode": "TEST", "station": "sen-N7",
                                                               "story": {"station": "sen-N7"}}})
        self.assertEqual(e["vela"]["sensor"], "sen-N7")
        self.assertNotIn("station", e["vela"])
        self.assertEqual(e["vela"]["story"]["sensor"], "sen-N7")

    def test_old_store_column_is_renamed(self):
        path = os.path.join(tempfile.mkdtemp(prefix="vela-rename-"), "vela.db")
        db = sqlite3.connect(path)
        db.execute("CREATE TABLE events(id INTEGER PRIMARY KEY, ts TEXT, received REAL, kind TEXT, dataset TEXT,"
                   " severity INTEGER, station TEXT, mode TEXT, doc TEXT)")
        db.execute("CREATE TABLE scenario_runs(run TEXT PRIMARY KEY, station TEXT, scenario_id TEXT, started REAL, doc TEXT)")
        db.execute("INSERT INTO scenario_runs VALUES('r1','sen-N2','001-x',1.0,'{\"run\":\"r1\",\"station\":\"sen-N2\"}')")
        db.commit(); db.close()
        store = vs.Store(path)
        cols = [r[1] for r in store.db.execute("PRAGMA table_info(events)")]
        self.assertIn("sensor", cols)
        self.assertNotIn("station", cols)
        self.assertEqual(store.runs()[0]["sensor"], "sen-N2")


if __name__ == "__main__":
    unittest.main()
