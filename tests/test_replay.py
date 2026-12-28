"""Unit tests for detego/replay (run: python3 -m unittest discover -s tests)."""
import os
import sys
import tempfile
import time
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "detego", "replay"))

try:
    import replay  # needs scapy
except ImportError:  # pragma: no cover
    replay = None


@unittest.skipIf(replay is None, "scapy not installed")
class PruneInbox(unittest.TestCase):
    def test_old_step_files_are_removed_new_ones_kept(self):
        with tempfile.TemporaryDirectory() as d:
            replay.INBOX = d
            old, new, other = (os.path.join(d, n) for n in ("step-1-1.pcap", "step-2-2.pcap", "keep.txt"))
            for p in (old, new, other):
                open(p, "w").close()
            past = time.time() - 3600
            os.utime(old, (past, past)); os.utime(other, (past, past))
            self.assertEqual(replay.prune_inbox(600), 1)
            self.assertFalse(os.path.exists(old))
            self.assertTrue(os.path.exists(new))
            self.assertTrue(os.path.exists(other))



@unittest.skipIf(replay is None, "scapy not installed")
class Scenarios(unittest.TestCase):
    def test_every_scenario_file_loads_and_generates_packets(self):
        folder = os.path.join(ROOT, "scenarios")
        files = [f[:-5] for f in os.listdir(folder) if f.endswith(".yaml")]
        self.assertIn("001-left-coast-port-scan", files)
        for sid in files:
            got_id, steps = replay.load_scenario(sid, folder)
            self.assertEqual(got_id, sid, "id inside the file matches the file name")
            for label, text, hint, fn, expect in steps:
                self.assertTrue(label and hint)
                self.assertTrue(set(expect) <= {"techniques", "rules"}, expect)
                pkts = fn(replay.gen.Clock(1797000000.0))
                self.assertGreater(len(pkts), 0)
                for p in pkts:   # data rule: documentation addresses only
                    if p.haslayer("IP"):
                        for ip in (p["IP"].src, p["IP"].dst):
                            self.assertTrue(ip.startswith(("192.0.2.", "198.51.100.", "203.0.113.")), ip)

    def test_unknown_generator_is_refused(self):
        import tempfile
        d = tempfile.mkdtemp()
        open(os.path.join(d, "x.yaml"), "w").write("id: x\nsteps:\n  - {label: A, hint: h, generator: os.system}\n")
        with self.assertRaises(ValueError):
            replay.load_scenario("x", d)

    def test_sandbox_progress_file(self):
        d = tempfile.mkdtemp()
        path = os.path.join(d, "progress.json")
        self.assertIsNone(replay.read_progress(path))           # missing
        open(path, "w").write('{"step": 2, "lab')               # half-written
        self.assertIsNone(replay.read_progress(path))
        open(path, "w").write('{"step": 0}')
        self.assertIsNone(replay.read_progress(path))
        open(path, "w").write('{"step": 3, "label": "Password guessing", "started": 1.5}')
        self.assertEqual(replay.read_progress(path)["step"], 3)

    def test_attacker_steps_match_scenario_generators(self):
        """One scenario file drives both replay and the live sandbox attacker."""
        src = open(os.path.join(ROOT, "sandbox", "attacker", "attacker.py")).read()
        _, steps = replay.load_scenario("001-left-coast-port-scan", os.path.join(ROOT, "scenarios"))
        for _, _, _, fn, _ in steps:
            if fn.__name__ != "step_quiet":
                self.assertIn("def %s(" % fn.__name__, src)


if __name__ == "__main__":
    unittest.main()
