#!/usr/bin/env python3
"""Tests for the hardware check: vela-hardware, check-hardware.sh (the install USB) and vela-store.
Run: python3 tests/test_hardware.py    A folder stands in for the device; no real drive is touched."""
import importlib.machinery
import importlib.util
import json
import os
import re
import subprocess
import sys
import tempfile
import time
import unittest
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
_l = importlib.machinery.SourceFileLoader("vela_hardware", os.path.join(ROOT, "scripts", "vela-hardware"))
vh = importlib.util.module_from_spec(importlib.util.spec_from_loader("vela_hardware", _l))
_l.exec_module(vh)
REAL_RUN = vh.run
sys.path.insert(0, os.path.join(ROOT, "detego", "store"))
os.environ.setdefault("VELA_DATA_DIR", tempfile.mkdtemp())
import vela_store as vs

SLOT = "0000:00:1b.4"
NVME = "/sys/devices/pci0000:00/%s/0000:01:00.0" % SLOT
SATA = "/sys/devices/pci0000:00/0000:00:17.0/ata2/host1/target1:0:0/1:0:0:0"
# Kernel messages as Linux 6.12 writes them. (drive, line)
TROUBLE = [
    ("nvme0n1", "nvme nvme0: controller is down; will reset: CSTS=0xffffffff, PCI_STATUS=0xffff"),
    ("nvme0n1", "nvme nvme0: I/O tag 129 (d081) opcode 0x2 (I/O Cmd) QID 3 timeout, aborting req_op:READ(0) size:131072"),
    ("nvme0n1", "nvme nvme0: Device not ready; aborting reset, CSTS=0x1"),
    ("nvme0n1", "nvme nvme0: Disabling device after reset failure: -19"),
    ("nvme0n1", "pcieport %s: pciehp: Slot(4): Link Down" % SLOT),
    ("nvme0n1", "pcieport %s: pciehp: Slot(4): Card not present" % SLOT),
    ("nvme0n1", "I/O error, dev nvme0n1, sector 2048 op 0x0:(READ) flags 0x80700 phys_seg 1 prio class 2"),
    ("nvme0n1", "EXT4-fs error (device nvme0n1p2): ext4_find_entry:1683: inode #2: comm bash: reading directory lblock 0"),
    ("sda", "ata2.00: exception Emask 0x10 SAct 0x40 SErr 0x400100 action 0x6 frozen"),
    ("sda", "ata2.00: failed command: READ FPDMA QUEUED"),
    ("sda", "critical medium error, dev sda, sector 99 op 0x0:(READ) flags 0x0 phys_seg 1 prio class 2"),
]
HEALTHY = [
    "nvme nvme0: pci function 0000:01:00.0", "nvme nvme0: 8/0/0 default/read/poll queues", " nvme0n1: p1 p2 p3",
    "nvme nvme0: allocated 64 MiB host memory buffer.", "pcieport 0000:00:1c.0: pciehp: Slot(8): Link Down",
    "ata2: SATA max UDMA/133 abar m2048@0xf7d3a000 port 0xf7d3a180 irq 125", "ata2: SATA link up 6.0 Gbps (SStatus 133 SControl 300)",
    "ata2.00: ATA-10: Example SSD, 1.0, max UDMA/133", "ata2.00: configured for UDMA/133", "ata5: SATA link down (SStatus 4 SControl 300)",
    "I/O error, dev sdb, sector 0 op 0x0:(READ) flags 0x0 phys_seg 1 prio class 2",       # a USB stick
    "EXT4-fs (nvme0n1p2): mounted filesystem ro with ordered data mode. Quota mode: none.",
    "ata22.00: failed command: IDENTIFY DEVICE",
]


class Device:
    """A made-up device in a folder: one NVMe drive, one SATA drive, one network port."""
    def __init__(self):
        self.dir = tempfile.mkdtemp()
        self.smart = {"nvme0n1": self.nvme(), "sda": self.sata()}
        self.tools = {}
        for d, where, model in (("nvme0n1", NVME + "/nvme/nvme0/nvme0n1", "Example NVMe"), ("sda", SATA + "/block/sda", "Example SATA")):
            self.put(where + "/size", 500118192)
            self.put(where + "/removable", 0)
            os.makedirs(self.dir + "/sys/block", exist_ok=True)
            os.symlink(self.dir + where, self.dir + "/sys/block/" + d)
            self.put(where + "/device/model", model + "   ")
            self.put(where + "/device/serial", "SECRET-" + d)
        for w in ("current_link_width", "max_link_width"):
            self.put(NVME + "/" + w, 4)
        self.put(os.path.dirname(NVME) + "/max_link_width", 4)
        self.put("/proc/meminfo", "MemTotal:       16292116 kB")
        self.put("/proc/mounts", "/dev/nvme0n1p2 / ext4 rw,relatime 0 0")
        self.put("/etc/fstab", "")
        self.put("/etc/vela/lab-role", "NAME=ep-01\nROLE=endpoint\nADDRESS=10.44.0.61\nLAB_IFACE=eno1")
        self.port(eno1={})
        self.log()

    @staticmethod
    def nvme(**n):
        return {"smart_status": {"passed": True}, "temperature": {"current": 40}, "nvme_smart_health_information_log":
                dict({"critical_warning": 0, "media_errors": 0, "percentage_used": 3, "available_spare": 100, "available_spare_threshold": 10}, **n)}

    @staticmethod
    def sata(**raw):
        ids = {"moved": 5, "pending": 197, "unreadable": 198, "cable": 199}
        return {"smart_status": {"passed": True}, "ata_smart_attributes": {"table": [{"id": n, "raw": {"value": raw.get(k, 0)}} for k, n in ids.items()]}}

    def put(self, path, value):
        os.makedirs(os.path.dirname(self.dir + path), exist_ok=True)
        with open(self.dir + path, "w") as f:
            f.write(str(value))

    def port(self, **ports):
        for n, more in ports.items():
            for k, v in dict({"device/x": 1, "type": 1, "carrier": 1, "speed": 1000, "duplex": "full", "carrier_down_count": 1,
                              "statistics/rx_crc_errors": 0, "statistics/rx_packets": 1000000}, **more).items():
                self.put("/sys/class/net/%s/%s" % (n, k), v)

    def log(self, *lines, ago=3600):
        self.put("/test/kernel.log", "\n".join("%d.123456 ep-01 kernel: %s" % (time.time() - ago, l) for l in lines))

    def pull(self, d):
        os.unlink(self.dir + "/sys/block/" + d)

    def run(self, cmd, wait=30):
        if cmd[0] == "smartctl":
            s = self.smart.get(cmd[-1][5:], "")
            return s if s is None else json.dumps(s) if s else ""
        return self.tools.get(cmd[0], "")

    def check(self, state):
        vh.ROOT, vh.run = self.dir, self.run
        return vh.check(state)

    def bad(self, state=None):
        return [(i["area"], i["level"], i["what"]) for i in self.check({} if state is None else state)["items"] if i["level"] != "ok"]


class Check(unittest.TestCase):
    def setUp(self):
        self.d, self.state = Device(), {}
        self.disk = vh.os.statvfs
        class Fs:
            f_bavail, f_frsize, f_blocks, f_files, f_favail = 50 * 10**6, 4096, 60 * 10**6, 100, 90
        self.fs = Fs
        vh.os.statvfs = lambda path: Fs

    def tearDown(self):
        vh.os.statvfs = self.disk

    def one(self, level, words, area="Drive"):
        got = self.d.bad(self.state)
        self.assertEqual(len(got), 1, got)
        self.assertEqual(got[0][:2], (area, level))
        self.assertIn(words, got[0][2])

    def test_a_healthy_device_has_nothing_to_look_at(self):
        self.d.log(*HEALTHY)
        self.assertEqual(self.d.bad(self.state), [])
        self.assertEqual(self.d.bad(self.state), [])

    def test_the_loose_ssd(self):          # Jupiter, 2026-12-24
        self.d.log(*[TROUBLE[4][1], TROUBLE[5][1]] * 3)
        self.one("fail", "nvme0n1 (Example NVMe, 256 GB) stopped answering (6 times")
        vh.forget(self.state)              # put back in: old log lines no longer count
        self.assertEqual(self.d.bad(self.state), [])

    def test_every_kind_of_trouble_names_its_drive(self):
        for dev, line in TROUBLE:
            self.d.log(line)
            self.one("warn", dev)

    def test_old_log_lines_do_not_count(self):
        self.d.log(TROUBLE[0][1], ago=9 * 86400)
        self.assertEqual(self.d.bad(self.state), [])

    def test_a_drive_that_is_gone(self):
        self.d.bad(self.state)
        self.d.pull("sda")
        self.one("fail", "sda (Example SATA, 256 GB) is gone")
        self.one("fail", "is gone")        # and it stays on the list
        vh.forget(self.state)
        self.assertEqual(self.d.bad(self.state), [])

    def test_a_drive_that_vanishes_during_the_install(self):
        """Some drives drop out without a line of their own in the log."""
        d = Device()
        d.put("/dmesg", "#!/bin/sh\n"), os.chmod(d.dir + "/dmesg", 0o755)
        env = dict(os.environ, VELA_SYS=d.dir + "/sys", VELA_DMESG=d.dir + "/dmesg", VELA_HW_WORK=d.dir + "/work",
                   VELA_CDROM=d.dir + "/none", VELA_TTY=d.dir + "/tty6")
        p = subprocess.Popen(["sh", os.path.join(ROOT, "scripts/auto-usb/check-hardware.sh"), "watch", "nvme0n1"], env=env,
                             stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            time.sleep(6.5)
            self.assertFalse(os.path.exists(d.dir + "/tty6"), "a healthy drive must not raise the screen")
            os.rename(d.dir + "/sys/block/nvme0n1", d.dir + "/gone")
            time.sleep(6)
            screen = open(d.dir + "/tty6").read()
        finally:
            p.kill(), p.wait()
        self.assertIn("this computer's drive is not answering", screen)
        self.assertIn("nvme0n1 is gone", screen)

    def test_the_drives_own_report(self):
        for smart, level, words in ((self.d.nvme(critical_warning=4), "fail", "says it is failing"),
                                    (self.d.nvme(available_spare=5), "fail", "says it is failing"),
                                    (self.d.nvme(media_errors=2), "warn", "lost data 2 times"),
                                    (self.d.nvme(percentage_used=95), "warn", "95%"),
                                    (None, "fail", "did not answer")):
            self.d.smart["nvme0n1"] = smart
            self.one(level, words)

    def test_sata_counters(self):
        for more, level, words in (({"pending": 8}, "fail", "8 spots"), ({"moved": 3}, "warn", "3 replaced")):
            self.d.smart["sda"] = self.d.sata(**more)
            self.one(level, words)

    def test_damaged_transfers_count_from_the_first_check(self):
        self.d.smart["sda"] = self.d.sata(cable=900)
        self.assertEqual(self.d.bad(self.state), [])
        self.d.smart["sda"] = self.d.sata(cable=950)
        self.one("warn", "50 damaged transfers")
        self.one("warn", "50 damaged transfers")   # a second look does not hide it
        vh.forget(self.state)
        self.assertEqual(self.d.bad(self.state), [])

    def test_a_drive_that_cannot_be_read(self):
        self.d.put("/test/read-sda", "could not be read (Input/output error)")
        self.one("fail", "could not be read")

    def test_a_drive_on_too_few_lanes(self):
        self.d.put(NVME + "/current_link_width", 1)
        self.one("warn", "1 of its slot's 4")
        self.d.put(os.path.dirname(NVME) + "/max_link_width", 1)   # a slot that only has one
        self.assertEqual(self.d.bad(self.state), [])

    def test_the_second_drive_is_not_mounted(self):
        self.d.put("/etc/fstab", "LABEL=vela-data /srv/vela ext4 defaults,nofail 0 2")
        self.one("fail", "nothing is mounted at /srv/vela")

    def test_space(self):
        self.fs.f_bavail = 10**5
        self.one("fail", "/: 0 of 246 GB free", "Space")

    def test_memory(self):
        self.d.bad(self.state)
        self.d.put("/proc/meminfo", "MemTotal:        8092116 kB")
        self.one("fail", "Only 8 GB left of 16 GB", "Memory")
        self.d.put("/proc/meminfo", "MemTotal:       16292116 kB")
        self.d.log("mce: [Hardware Error]: Machine check events logged")
        self.one("warn", "memory or processor errors", "Memory")

    def test_temperature(self):
        self.d.put("/sys/class/hwmon/hwmon1/name", "coretemp")
        for t, want in ((60000, []), (88000, ["warn"]), (97000, ["fail"])):
            self.d.put("/sys/class/hwmon/hwmon1/temp1_input", t)
            self.assertEqual([b[1] for b in self.d.bad(self.state)], want)

    ETHTOOL = "Settings for eno1:\n\tSupported link modes:   10baseT/Half 10baseT/Full\n\t                        1000baseT/Full\n\tSupported pause frame use: No\n\tLink partner advertised link modes:  %s\n\tSpeed: 100Mb/s\n"

    def test_network(self):
        self.d.port(eno1={"speed": 100})
        self.d.tools["ethtool"] = self.ETHTOOL % "100baseT/Full\n\t                                     1000baseT/Full"
        self.one("warn", "eno1 (lab port) runs at 100 Mb/s and could do 1000", "Network")
        self.d.tools["ethtool"] = self.ETHTOOL % "100baseT/Full"       # the other end is a 100 Mb/s port
        self.assertEqual(self.d.bad(self.state), [])
        self.d.port(eno1={"carrier_down_count": 40})
        self.one("warn", "40 times", "Network")
        self.d.port(eno1={"statistics/rx_crc_errors": 5000})
        self.one("warn", "5000 damaged packets", "Network")
        self.d.port(eno1={"carrier": 0, "speed": -1})                  # no cable is not a fault
        self.assertEqual(self.d.bad(self.state), [])
        self.d.put("/etc/vela/lab-role", "NAME=ep-01\nLAB_IFACE=eno2")
        self.one("fail", "eno2 is gone", "Network")

    def test_weak_power_supply(self):
        self.d.tools["vcgencmd"] = "throttled=0x50005"
        self.one("fail", "too weak right now", "Power")

    def test_a_real_command_that_hangs(self):
        self.assertIsNone(REAL_RUN(["sleep", "30"], 1))
        self.assertEqual(REAL_RUN(["no-such-command-here"]), "")
        self.assertEqual(REAL_RUN(["echo", "hi"]), "hi\n")

    def test_nothing_personal_leaves_the_device(self):
        self.d.log(TROUBLE[0][1])
        self.assertNotIn("SECRET", json.dumps(self.d.check(self.state)))


class Installer(unittest.TestCase):
    """check-hardware.sh must recognize the same trouble as vela-hardware."""
    def problems(self, dev, line="", meminfo="MemTotal: 1 kB", smart="", image=True):
        d = Device()
        d.put("/dev/nvme0n1", ""), d.put("/dev/sda", "")
        if not image:
            os.unlink(d.dir + "/dev/" + dev)
        d.put("/log", line), d.put("/mem", meminfo)
        d.put("/dmesg", "#!/bin/sh\ncat %s/log\n" % d.dir)
        if smart:                                  # stands in for the loader that starts smartctl
            d.put("/work/smart/smartctl", ""), d.put("/work/smart/ld.so", "#!/bin/sh\ncat <<'END'\n%s\nEND\n" % smart)
            os.chmod(d.dir + "/work/smart/ld.so", 0o755)
        os.chmod(d.dir + "/dmesg", 0o755)
        env = dict(os.environ, VELA_SYS=d.dir + "/sys", VELA_DEV=d.dir + "/dev", VELA_DMESG=d.dir + "/dmesg", VELA_MEMINFO=d.dir + "/mem",
                   VELA_HW_WORK=d.dir + "/work", VELA_CDROM=d.dir + "/none")
        r = subprocess.run(["sh", os.path.join(ROOT, "scripts/auto-usb/check-hardware.sh"), "test"] + ([dev] if dev else []),
                           env=env, capture_output=True, text=True, timeout=60)
        self.assertNotIn("not found", r.stderr)
        return r.stdout

    def test_healthy(self):
        for dev in ("nvme0n1", "sda"):
            self.assertEqual(self.problems(dev, "\n".join("[    1.234567] " + l for l in HEALTHY)), "")

    def test_same_trouble_as_vela_hardware(self):
        with ThreadPoolExecutor(6) as pool:            # each run waits a second for its read test
            got = list(pool.map(lambda t: self.problems(t[0], "[   99.123456] " + t[1]), TROUBLE))
        for (dev, line), out in zip(TROUBLE, got):
            self.assertIn("stopped answering, or had errors", out, line)

    def test_unreadable_missing_and_bad_memory(self):
        self.assertIn("could not be read", self.problems("sda", image=False))
        self.assertIn("No internal drive", self.problems(""))
        self.assertIn("memory has bad spots", self.problems("sda", meminfo="EarlyMemtestBad:       4 kB"))
        self.assertEqual(self.problems("sda", meminfo="EarlyMemtestBad:       0 kB"), "")

    def test_a_drive_that_vanishes_during_the_install(self):
        """Some drives drop out without a line of their own in the log."""
        d = Device()
        d.put("/dmesg", "#!/bin/sh\n"), os.chmod(d.dir + "/dmesg", 0o755)
        env = dict(os.environ, VELA_SYS=d.dir + "/sys", VELA_DMESG=d.dir + "/dmesg", VELA_HW_WORK=d.dir + "/work",
                   VELA_CDROM=d.dir + "/none", VELA_TTY=d.dir + "/tty6")
        p = subprocess.Popen(["sh", os.path.join(ROOT, "scripts/auto-usb/check-hardware.sh"), "watch", "nvme0n1"], env=env,
                             stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            time.sleep(6.5)
            self.assertFalse(os.path.exists(d.dir + "/tty6"), "a healthy drive must not raise the screen")
            os.rename(d.dir + "/sys/block/nvme0n1", d.dir + "/gone")
            time.sleep(6)
            screen = open(d.dir + "/tty6").read()
        finally:
            p.kill(), p.wait()
        self.assertIn("this computer's drive is not answering", screen)
        self.assertIn("nvme0n1 is gone", screen)

    def test_the_drives_own_report(self):
        nvme = "SMART overall-health self-assessment test result: %s\nCritical Warning:                   0x00\nAvailable Spare:                    100%%\nAvailable Spare Threshold:          10%%\nMedia and Data Integrity Errors:    %s"
        ata = "ID# ATTRIBUTE_NAME          FLAG     VALUE WORST THRESH TYPE      UPDATED  WHEN_FAILED RAW_VALUE\n  5 Reallocated_Sector_Ct   0x0033   100   100   010    Pre-fail  Always       -       0\n197 Current_Pending_Sector  0x0012   100   100   000    Old_age   Always       -       %d"
        self.assertEqual(self.problems("nvme0n1", smart=nvme % ("PASSED", "0")), "")
        self.assertIn("says it is failing", self.problems("nvme0n1", smart=nvme % ("FAILED!", "0")))
        self.assertIn("1204 times", self.problems("nvme0n1", smart=nvme % ("PASSED", "1,204")))
        self.assertEqual(self.problems("sda", smart=ata % 0), "")
        self.assertIn("8 spots", self.problems("sda", smart=ata % 8))


class Store(unittest.TestCase):
    def setUp(self):
        self.s = vs.Store(os.path.join(tempfile.mkdtemp(), "t.sqlite3"))

    def report(self, device="ep-01", level="fail", checked=None, items=None):
        h = {"checked": checked or time.time(), "result": "ok", "items": items or [{"area": "Drive", "level": level, "what": "w", "fix": "f", "serial": "x"}]}
        vs.ingest([{"event": {"kind": "state", "dataset": "vela.hardware"}, "vela": {"sensor": device, "hardware": h}}], self.s, forward=False)

    def test_latest_report_per_device(self):
        self.report(level="fail"), self.report(level="ok"), self.report("ep-02", "warn")
        got = self.s.hardware()
        self.assertEqual([(d["device"], d["result"]) for d in got], [("ep-01", "ok"), ("ep-02", "warn")])
        self.assertNotIn("serial", got[0]["items"][0])
        self.assertEqual(self.s.count(), 0)            # state, not an event: it never fills the alert or event lists

    def test_junk_old_and_floods(self):
        before = vs.STATS["rejected"]
        for junk in (None, [], {"items": 3}, {"items": [], "checked": "now"}):
            vs.ingest([{"event": {"dataset": "vela.hardware"}, "vela": {"sensor": "x", "hardware": junk}}], self.s, forward=False)
        self.assertEqual((vs.STATS["rejected"] - before, self.s.hardware()), (4, []))
        self.report("gone", checked=time.time() - 40 * 86400)
        self.assertEqual(self.s.hardware(), [])
        for i in range(vs.HARDWARE_DEVICES + 5):
            self.report("d%d" % i)
        self.assertEqual(len(self.s.hardware()), vs.HARDWARE_DEVICES)


if __name__ == "__main__":
    unittest.main()
