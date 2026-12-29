"""vela-media tests in a scratch folder: no Samba, no root.
The class steps with a real Samba were run by hand (docs/labs/apnet/range-pack/project-05-office-upgrade.md).
  python3 -m unittest tests.test_media
"""
import contextlib
import importlib.machinery
import importlib.util
import io
import os
import struct
import tempfile
import unittest
import wave
from unittest import mock

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


class Media(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        cls.addClassCleanup(cls.tmp.cleanup)
        os.makedirs(cls.tmp.name + "/etc/samba")
        os.makedirs(cls.tmp.name + "/etc/vela")
        with open(cls.tmp.name + "/etc/samba/smb.conf", "w") as f:
            f.write("[homes]\n   read only = no\n")
        loader = importlib.machinery.SourceFileLoader("vela_media", os.path.join(ROOT, "scripts", "vela-media"))
        with mock.patch.dict(os.environ, VELA_MEDIA_ROOT=cls.tmp.name, LAB_IFACE="eno1"):
            cls.vm = importlib.util.module_from_spec(importlib.util.spec_from_loader("vela_media", loader))
            loader.exec_module(cls.vm)
            cls.run_it("install")

    @classmethod
    def run_it(cls, *args):
        with mock.patch.dict(os.environ, LAB_IFACE="eno1"), mock.patch.object(cls.vm.os, "geteuid", lambda: 0), \
                mock.patch.object(cls.vm, "systemctl", lambda *a: ""), contextlib.redirect_stdout(io.StringIO()):
            return cls.vm.main(list(args))

    def test_nothing_is_shared_and_only_the_lab_port_answers(self):
        with open(self.vm.CONF) as f:
            conf = f.read()
        self.assertEqual(self.vm.shares(), [])
        self.assertNotIn("[homes]", conf)
        self.assertIn("interfaces = lo eno1", conf)
        self.assertIn("bind interfaces only = yes", conf)
        self.assertTrue(os.path.exists(self.vm.CONF + ".debian"))

    def test_the_sample_files_are_real_files(self):
        files = os.listdir(self.vm.MEDIA)
        for n in files:
            path = os.path.join(self.vm.MEDIA, n)
            with open(path, "rb") as f:
                head = f.read(12)
            if n.endswith(".png"):
                self.assertEqual(head[:8], b"\x89PNG\r\n\x1a\n")
            elif n.endswith(".avi"):
                self.assertEqual((head[:4], head[8:], struct.unpack("<I", head[4:8])[0]), (b"RIFF", b"AVI ", os.path.getsize(path) - 8))
            elif n.endswith(".wav"):
                with wave.open(path) as w:
                    self.assertGreater(w.getnframes(), 0)
        self.assertGreaterEqual(len(files), 8)

    def test_reset_removes_the_share_and_unsorts_the_files(self):
        before = sorted(os.listdir(self.vm.MEDIA))
        os.makedirs(self.vm.MEDIA + "/Music")
        os.rename(self.vm.MEDIA + "/track01.wav", self.vm.MEDIA + "/Music/ferry.wav")
        with open(self.vm.CONF, "a") as f:
            f.write("\n[media]\n   path = /srv/media\n")
        self.assertEqual(self.vm.shares(), ["media"])
        self.run_it("reset")
        self.assertEqual((self.vm.shares(), sorted(os.listdir(self.vm.MEDIA))), ([], before))


if __name__ == "__main__":
    unittest.main()
