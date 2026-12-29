"""vela-trials tests, with a made-up Docker and a made-up two-lock game: nothing real is started.
The real game was played through by hand (docs/range-tools.md, vela-trials).
  python3 -m unittest tests.test_trials
"""
import contextlib
import importlib.machinery
import importlib.util
import io
import json
import os
import re
import shutil
import tarfile
import tempfile
import unittest
from unittest import mock

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TMP = tempfile.mkdtemp(prefix="vela-trials-test-")
with mock.patch.dict(os.environ, VELA_TRIALS_ROOT=TMP):
    loader = importlib.machinery.SourceFileLoader("vela_trials", os.path.join(ROOT, "scripts", "vela-trials"))
    vt = importlib.util.module_from_spec(importlib.util.spec_from_loader("vela_trials", loader))
    loader.exec_module(vt)

GAME = {"game": "test-game", "title": "Test game", "first_password": "nothing", "last_user": "zero",
        "locks": [{"key": "lock-02", "user": "lock2", "title": "Lock 2", "points": 5},
                  {"key": "lock-01", "user": "lock1", "title": "Lock 1", "points": 10}]}


def text_of(path):
    with open(path) as f:
        return f.read()


def pack(game=GAME, extra=None):
    """A game pack like make-pack.sh builds, as a file."""
    path = os.path.join(TMP, "pack.tar.gz")
    with tarfile.open(path, "w:gz") as tar:
        for name, text in {"trial.json": json.dumps(game), "build.sh": "", "site/index.html": "page"}.items():
            m = tarfile.TarInfo(name)
            m.size = len(text)
            tar.addfile(m, io.BytesIO(text.encode()))
        if extra:
            tar.addfile(extra)
    return path


class Trials(unittest.TestCase):
    def setUp(self):
        for d in os.listdir(TMP):
            shutil.rmtree(os.path.join(TMP, d), ignore_errors=True)
        self.up, self.calls, self.guard = {}, [], True
        for name, fake in {"docker": self.docker, "guard_ok": lambda: self.guard, "wait_up": lambda *a: None,
                           "ensure_host_key": self.host_key}.items():
            p = mock.patch.object(vt, name, fake)
            p.start()
            self.addCleanup(p.stop)
        p = mock.patch.object(vt.os, "geteuid", lambda: 0)
        p.start()
        self.addCleanup(p.stop)

    def host_key(self):
        vt.write(vt.HOST_KEY, "made up")

    def docker(self, *a, check=True):
        self.calls.append(a)
        code, out = 0, ""
        if a[0] == "run":
            self.up[a[a.index("--name") + 1]] = True
        elif a[0] == "rm":
            self.up.pop(a[-1], None)
        elif a[0] in ("start", "stop"):
            self.up[a[-1]] = a[0] == "start"
        elif a[0] == "ps":
            out = "\n".join(self.up)
        elif a[:2] == ("image", "inspect"):
            pass
        elif a[0] == "inspect":
            code, out = (0 if a[-1] in self.up else 1), str(self.up.get(a[-1])).lower()
        else:
            raise AssertionError("unexpected docker order: %s" % (a,))
        return mock.Mock(returncode=code, stdout=out, stderr="")

    def run_it(self, *args):
        out, err = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            code = vt.main(list(args))
        return code, out.getvalue() + err.getvalue()

    def ok(self, *args):
        code, said = self.run_it(*args)
        self.assertEqual(code, 0, said)
        return said

    def signs_in(self, seat, *users):
        path = "%s/%s/link/sign-ins.log" % (vt.SEATS, seat)
        with open(path, "a") as f:
            f.writelines("Accepted password for %s from UNKNOWN port 65535 ssh2\n" % u for u in users)

    def vela(self):
        return json.loads(text_of(vt.GAMES + "/test-game.json"))

    def done(self, seat):
        return sorted(next(s for s in self.vela()["seats"] if s["name"] == seat)["done"])

    def ready(self, students=2):
        self.ok("install", pack())
        self.ok("students", str(students))

    def test_every_seat_gets_its_own_keys_and_the_same_first_password(self):
        self.ready()
        one, two = (dict(line.split("=") for line in text_of("%s/student-0%d/trial/keys" % (vt.SEATS, i)).splitlines()) for i in (1, 2))
        self.assertEqual([*one], ["lock2", "lock1", "zero"])
        self.assertEqual((one["lock2"], two["lock2"]), ("nothing", "nothing"))
        self.assertRegex(one["lock1"], r"^[a-z]+-[a-z]+-\d{4}$")
        self.assertNotEqual((one["lock1"], one["zero"]), (two["lock1"], two["zero"]))

    def test_seats_are_sealed(self):
        self.ready(1)
        run = next(c for c in self.calls if c[0] == "run")
        for pair in (("--network", "none"), ("--cap-drop", "ALL"), ("--security-opt", "no-new-privileges"), ("--pids-limit", "200")):
            self.assertIn(pair, list(zip(run, run[1:])))
        self.assertIn("--read-only", run)
        self.assertFalse([a for a in run if a in ("-p", "--publish", "--privileged") or "docker.sock" in a])

    def test_guard_covers_every_port_the_game_uses(self):
        low, high = map(int, vt.GUARD.split("-"))
        ports = [vt.WEB_PORT] + [vt.port("team-%d" % i) for i in range(1, 13)] + [vt.port("student-%02d" % i) for i in range(1, 41)]
        self.assertEqual((min(ports), max(ports), len(set(ports))), (low, high, 53))
        self.assertIn(vt.GUARD, re.search(r"tcp dport \{([^}]*)\} drop", text_of(os.path.join(ROOT, "scripts/vela-setup.sh"))).group(1))

    def test_no_seats_without_the_guard(self):
        self.ok("install", pack())
        self.guard = False
        code, said = self.run_it("students", "3")
        self.assertEqual((code, self.up), (1, {}), said)
        self.assertIn("target guard", said)

    def test_a_lock_opens_when_its_key_signs_in_to_the_next_one(self):
        self.ready()
        self.signs_in("student-01", "lock2")
        self.ok()
        self.assertEqual(self.done("student-01"), [])
        self.signs_in("student-01", "lock1", "zero", "root")
        self.ok()
        self.assertEqual((self.done("student-01"), self.done("student-02")), (["lock-01", "lock-02"], []))

    def test_vela_gets_no_keys(self):
        self.ready()
        said, keys = json.dumps(self.vela()), text_of(vt.SEATS + "/student-01/trial/keys")
        self.assertFalse([k for k in re.findall(r"=(.+-\d{4})", keys) if k in said])
        self.assertNotIn(vt.state()["seats"]["student-01"]["seed"], said)

    def test_reset_empties_undo_brings_back(self):
        self.ready()
        self.signs_in("student-01", "lock1")
        self.ok()
        before = text_of(vt.SEATS + "/student-01/trial/keys")
        self.ok("reset", "student-01")
        self.assertEqual(self.done("student-01"), [])
        self.assertNotEqual(text_of(vt.SEATS + "/student-01/trial/keys"), before)
        self.ok("undo", "student-01")
        self.assertEqual((self.done("student-01"), text_of(vt.SEATS + "/student-01/trial/keys")), (["lock-02"], before))

    def test_repair_keeps_keys_and_progress(self):
        self.ready()
        before = text_of(vt.SEATS + "/student-01/trial/keys")
        self.signs_in("student-01", "lock1")
        self.ok("repair", "student-01")
        self.assertEqual((self.done("student-01"), text_of(vt.SEATS + "/student-01/trial/keys")), (["lock-02"], before))

    def test_rebuild_after_a_restore_keeps_keys_and_progress(self):
        self.ready()
        before = text_of(vt.SEATS + "/student-01/trial/keys")
        self.signs_in("student-01", "lock1")
        self.ok()                                      # vela-backup lists the seats first: the newest sign-ins are saved
        saved = text_of(vt.STATE)
        self.ok("students", "0")                       # the new device: other keys, other sign-ins
        self.ok("students", "2")
        self.signs_in("student-02", "lock1", "zero")
        with open(vt.STATE, "w") as f:
            f.write(saved)
        self.ok("rebuild")
        self.assertEqual((self.done("student-01"), self.done("student-02")), (["lock-02"], []))
        self.assertEqual(text_of(vt.SEATS + "/student-01/trial/keys"), before)

    def test_a_new_pack_keeps_progress(self):
        self.ready()
        self.signs_in("student-01", "lock1")
        more = {**GAME, "locks": [{"key": "lock-03", "user": "lock3", "title": "Lock 3", "points": 5}, *GAME["locks"]]}
        self.ok("install", pack(more))
        self.assertEqual((self.done("student-01"), len(self.vela()["levels"])), (["lock-02"], 3))

    def test_fewer_seats_stops_the_extra_ones(self):
        self.ready(3)
        self.ok("students", "1")
        self.assertEqual([*self.up], ["vela-trials-student-01"])
        self.assertEqual(len(self.vela()["seats"]), 1)

    def test_wrong_orders_change_nothing(self):
        self.ready()
        for order in (("reset", "student-03"), ("reset", "../x"), ("repair", "all"), ("students", "41"), ("teams", "13"), ("students", "-1"), ("nope",)):
            code, said = self.run_it(*order)
            self.assertEqual(code, 1, "%s: %s" % (order, said))
        self.assertEqual(len(self.up), 2)

    def test_packs_with_links_or_odd_names_are_refused(self):
        link = tarfile.TarInfo("site/link")
        link.type, link.linkname = tarfile.SYMTYPE, "/etc/shadow"
        bad = {**GAME, "locks": [{**GAME["locks"][0], "user": "root"}]}
        for p in (dict(extra=link), dict(game=bad), dict(game={**GAME, "first_password": "x; rm"})):
            code, said = self.run_it("install", pack(**p))
            self.assertEqual(code, 1, said)
        self.assertFalse(os.path.exists(vt.PACK))


if __name__ == "__main__":
    unittest.main()
