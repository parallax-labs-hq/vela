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


if __name__ == "__main__":
    unittest.main()
