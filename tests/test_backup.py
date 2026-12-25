#!/usr/bin/env python3
"""Tests for picking the USB drive in vela-backup and vela-restore (scripts/vela-usb.sh).
Run: python3 tests/test_backup.py   (needs bash; no root, no drives)
The full backup and restore needs root and a device: docs/setup/gear-tests.md, Test 1."""
import json
import os
import subprocess
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EFI = "c12a7328-f81f-11d2-ba4b-00a0c93ec93b"


def part(path, fstype, label=None, mounts=(), parttype="0xc"):
    return {"name": path[5:], "path": path, "type": "part", "tran": None, "fstype": fstype, "size": "28G",
            "label": label, "parttype": parttype, "mountpoints": list(mounts) or [None]}


def disk(path, tran, *parts, fstype=None):
    d = part(path, fstype, parttype=None)
    d.update(type="disk", tran=tran, children=list(parts))
    return d


SYSTEM = disk("/dev/nvme0n1", "nvme", part("/dev/nvme0n1p1", "vfat", mounts=["/boot/efi"], parttype=EFI),
              part("/dev/nvme0n1p2", "ext4", mounts=["/"]))
STICK = disk("/dev/sdb", "usb", part("/dev/sdb1", "exfat", "KINGSTON"))


class UsbPick(unittest.TestCase):
    def pick(self, *disks, want=""):
        with tempfile.TemporaryDirectory() as t:
            with open(os.path.join(t, "lsblk"), "w") as f:
                f.write("#!/bin/sh\ncat <<'JSON'\n%s\nJSON\n" % json.dumps({"blockdevices": list(disks)}))
            os.chmod(os.path.join(t, "lsblk"), 0o755)
            r = subprocess.run(["bash", "-c", 'die() { echo "$*" >&2; exit 1; }; . "$1"; usb_pick "$2"; echo "$USB_DEV $USB_FS"',
                                "_", os.path.join(ROOT, "scripts", "vela-usb.sh"), want],
                               env=dict(os.environ, PATH=t + ":" + os.environ["PATH"]), capture_output=True, text=True)
        return r.returncode, r.stdout.strip(), r.stderr

    def test_the_only_stick(self):
        self.assertEqual(self.pick(SYSTEM, STICK)[:2], (0, "/dev/sdb1 exfat"))

    def test_internal_drives_never(self):
        sata = disk("/dev/sda", "sata", part("/dev/sda1", "ext4", "spare"))
        rc, _, err = self.pick(SYSTEM, sata)
        self.assertEqual(rc, 1)
        self.assertIn("no USB drive found", err)
        self.assertEqual(self.pick(SYSTEM, sata, want="/dev/sda1")[0], 1)

    def test_install_usb_never(self):
        usb = disk("/dev/sdc", "usb", part("/dev/sdc1", "iso9660", "Debian"), part("/dev/sdc2", "vfat", "X"), fstype="iso9660")
        self.assertEqual(self.pick(SYSTEM, usb)[0], 1)
        self.assertEqual(self.pick(SYSTEM, usb, STICK)[1], "/dev/sdb1 exfat")

    def test_usb_drive_this_device_runs_from_never(self):
        pi = disk("/dev/sda", "usb", part("/dev/sda1", "vfat", "bootfs", ["/boot/firmware"]), part("/dev/sda2", "ext4", "rootfs", ["/"]))
        data = disk("/dev/sdd", "usb", part("/dev/sdd1", "ext4", "data", ["/srv/vela"]))
        unplugged_data = disk("/dev/sde", "usb", part("/dev/sde1", "ext4", "vela-data"))
        self.assertEqual(self.pick(pi, data, unplugged_data)[0], 1)

    def test_stick_opened_by_the_desktop(self):
        s = disk("/dev/sdb", "usb", part("/dev/sdb1", "vfat", "K", ["/media/labadmin/K"]))
        self.assertEqual(self.pick(SYSTEM, s)[1], "/dev/sdb1 vfat")

    def test_two_sticks_must_be_named(self):
        two = disk("/dev/sdc", "usb", part("/dev/sdc1", "vfat"))
        rc, _, err = self.pick(SYSTEM, STICK, two)
        self.assertEqual(rc, 1)
        self.assertIn("KINGSTON", err)
        self.assertIn("no label", err)
        self.assertEqual(self.pick(SYSTEM, STICK, two, want="/dev/sdc1")[1], "/dev/sdc1 vfat")


if __name__ == "__main__":
    unittest.main()
