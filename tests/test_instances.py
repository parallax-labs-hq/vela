"""vela-instances tests, with a made-up Docker and made-up stores: nothing real is started.
Real Juice Shop copies were tested by hand (docs/setup/gear-tests.md).
  python3 -m unittest tests.test_instances
"""
import contextlib
import importlib.machinery
import importlib.util
import io
import json
import os
import re
import shutil
import tempfile
import unittest
from unittest import mock

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TMP = tempfile.mkdtemp(prefix="vela-instances-test-")
with mock.patch.dict(os.environ, VELA_INSTANCES_ROOT=TMP):
    loader = importlib.machinery.SourceFileLoader("vela_instances", os.path.join(ROOT, "scripts", "vela-instances"))
    vi = importlib.util.module_from_spec(importlib.util.spec_from_loader("vela_instances", loader))
    loader.exec_module(vi)


def text_of(path):
    with open(path) as f:
        return f.read()


class Lab:
    """Stores that remember which challenges are solved, and a Docker that only knows run, rm, start, stop, inspect."""
    def __init__(self):
        self.up, self.solved, self.restarts, self.calls, self.boot = {}, {}, {}, [], "boot-1"

    def docker(self, *a, check=True):
        self.calls.append(a)
        code, out, name = 0, "", a[-1]
        if a[0] == "run":
            name = a[a.index("--name") + 1]
            self.up[name], self.solved[name], self.restarts[name] = True, set(), 0
        elif a[0] == "rm":
            self.up.pop(name, None)
        elif a[0] in ("start", "stop"):
            self.up[name] = a[0] == "start"
            self.solved[name] = set()
        elif a[0] == "inspect":
            code = 0 if name in self.up else 1
            out = "%s %d" % (str(self.up.get(name)).lower(), self.restarts.get(name, 0))
        else:
            raise AssertionError("unexpected docker order: %s" % (a,))
        return mock.Mock(returncode=code, stdout=out, stderr="")

    def web(self, name, path, method="GET", data=None, timeout=5):
        c = vi.container(name)
        if not self.up.get(c):
            raise OSError("no answer")
        s = self.solved[c]
        if path.startswith("/api/Challenges"):
            return json.dumps({"data": [
                {"name": "Challenge %d" % i, "key": "c%d" % i, "difficulty": 1, "solved": i in s, "disabledEnv": None} for i in range(1, 6)] + [
                {"name": "Off in Docker", "key": "off", "difficulty": 5, "solved": False, "disabledEnv": "Docker"},
                {"name": "Needs the internet", "key": "nftMintChallenge", "difficulty": 3, "solved": False, "disabledEnv": None}]})
        m = re.fullmatch(r"/rest/(continue-code[-A-Za-z]*)(?:/apply/(\w+))?", path)
        if m.group(2):
            s.update(int(x) for x in m.group(2).split("x") if m.group(1) == "continue-code")
            return "{}"
        return json.dumps({"continueCode": "x".join(map(str, sorted(s)))} if s and m.group(1) == "continue-code" else {})


class Instances(unittest.TestCase):
    def setUp(self):
        shutil.rmtree(TMP, ignore_errors=True)
        shutil.copytree(os.path.join(ROOT, "deploy", "targets"), TMP + "/etc/vela/targets")
        with open(TMP + "/etc/vela/lab-role", "w") as f:
            f.write("NAME=ep-10\nADDRESS=10.44.0.70\n")
        self.lab, self.guard = Lab(), True
        for name, fake in (("docker", self.lab.docker), ("web", self.lab.web), ("boot_id", lambda: self.lab.boot),
                           ("guard_ok", lambda: self.guard), ("wait_clean", lambda n, seconds=90: True)):
            p = mock.patch.object(vi, name, fake); p.start(); self.addCleanup(p.stop)
        p = mock.patch("os.geteuid", return_value=0); p.start(); self.addCleanup(p.stop)

    @classmethod
    def tearDownClass(cls):
        shutil.rmtree(TMP, ignore_errors=True)

    def run_it(self, *args, answer=""):
        out = io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(out), mock.patch("sys.stdin", io.StringIO(answer)):
            code = vi.main(list(args))
        return code, out.getvalue()

    def tick(self):
        c, s = vi.conf(), vi.state()
        vi.look_after(c, s)
        doc = vi.report(c, s)
        vi.save_state(s)
        return {i["name"]: i for i in doc["instances"]}

    def solve(self, name, *ids):
        self.lab.solved[vi.container(name)].update(ids)

    def has(self, name):
        return self.lab.solved[vi.container(name)]

    def ready(self, n=2):
        self.assertEqual(self.run_it("setup", "worstbuy")[0], 0)
        self.assertEqual(self.run_it("teams", str(n))[0], 0)

    def test_every_store_starts_with_its_look(self):
        self.ready(1)
        for call in [a for a in self.lab.calls if a[0] == "run"]:
            self.assertIn("VELA_STORE=worstbuy", call)
            self.assertIn("%s/look:/juice-shop/frontend/dist/frontend/assets/public/look:ro" % vi.TARGETS, call)
            self.assertEqual(call[-2:], (vi.JS_IMAGE, "/juice-shop/frontend/dist/frontend/assets/public/look/start.js"))

    def test_without_the_look_the_old_store_is_left_running(self):
        self.ready(1)
        self.solve("store", 3)
        shutil.rmtree(vi.TARGETS + "/look")
        code, out = self.run_it("setup", "worstbuy")
        self.assertEqual((code, self.has("store")), (1, {3}))
        self.assertIn("nothing was changed", out)

    def test_store_files_name_only_pictures_that_exist(self):
        targets = os.path.join(ROOT, "deploy", "targets")
        for store in vi.STORES:
            text = text_of("%s/juice-shop-%s.yml" % (targets, store))
            pictures = re.findall(r"[ /](look/%s/\S+)" % store, text)
            self.assertGreater(len(pictures), 10)
            pictures += ["look/%s/%s" % (store, f) for f in ("brand.css", "brand.js")]
            pictures += ["look/%s/%s" % (store, u) for u in re.findall(r"url\((\S+?)\)", text_of("%s/look/%s/brand.css" % (targets, store)))]
            for f in pictures:
                self.assertTrue(os.path.isfile(os.path.join(targets, f)), f)
            # Challenges need these, in these places (the official guide counts from the top).
            names = re.findall(r"(?m)^  - name: '(.+)'$", text)
            self.assertEqual(names[8:11], ["OWASP SSL Advanced Forensic Tool (O-Saft)", "Christmas Super-Surprise-Box (2014 Edition)", "Rippertuer Special Juice"])
            for key in ("urlForProductTamperingChallenge", "useForChristmasSpecialChallenge", "keywordsForPastebinDataLeakChallenge", "fileForRetrieveBlueprintChallenge"):
                self.assertEqual(text.count("    %s:" % key), 1, key)

    def test_reset_touches_one_team_and_can_be_undone(self):
        self.ready()
        self.solve("team-1", 1); self.solve("team-2", 2, 3)
        self.assertEqual(self.run_it("reset", "team-2")[0], 0)
        self.assertEqual((self.has("team-1"), self.has("team-2")), ({1}, set()))
        self.tick()                                    # the service must not bring back what a reset cleared
        self.assertEqual(self.has("team-2"), set())
        self.run_it("reset", "team-2")                 # resetting an empty store must not lose the save
        self.assertEqual(self.run_it("undo", "team-2")[0], 0)
        self.assertEqual(self.has("team-2"), {2, 3})
        self.assertIn("reset team-2 (2 solved, saved)", text_of(vi.LOG))

    def test_progress_survives_a_power_cut_and_a_crash(self):
        self.ready()
        self.solve("team-1", 1, 4); self.tick()
        self.lab.boot, self.lab.solved["vela-juice-shop-team-1"] = "boot-2", set()
        self.tick(); self.assertEqual(self.has("team-1"), {1, 4})
        self.lab.restarts["vela-juice-shop-team-1"], self.lab.solved["vela-juice-shop-team-1"] = 1, set()
        self.tick(); self.assertEqual(self.has("team-1"), {1, 4})

    def test_a_restart_by_hand_stays_clean_but_can_be_undone(self):
        self.ready()
        self.solve("store", 5); self.tick()
        self.lab.solved["vela-juice-shop"] = set()
        self.tick(); self.assertEqual(self.has("store"), set())
        self.run_it("undo", "store"); self.assertEqual(self.has("store"), {5})

    def test_stop_and_start_keep_progress(self):
        self.ready()
        self.solve("team-1", 2)
        self.run_it("stop", "team-1"); self.assertEqual(self.tick()["team-1"]["state"], "stopped")
        self.run_it("start", "team-1"); self.assertEqual(self.has("team-1"), {2})

    def test_setup_again_keeps_progress_but_a_new_store_starts_clean(self):
        self.ready()
        self.solve("team-1", 2)
        self.run_it("setup", "worstbuy"); self.assertEqual(self.has("team-1"), {2})
        self.run_it("setup", "gg"); self.assertEqual(self.has("team-1"), set())

    def test_whole_class_reset_asks(self):
        self.ready()
        self.solve("team-1", 1); self.solve("store", 1)
        self.assertEqual(self.run_it("reset", "teams", answer="no\n")[0], 1); self.assertEqual(self.has("team-1"), {1})
        self.assertEqual(self.run_it("reset", "teams")[0], 1); self.assertEqual(self.has("team-1"), {1})
        self.assertEqual(self.run_it("reset", "teams", answer="yes\n")[0], 0)
        self.assertEqual((self.has("team-1"), self.has("store")), (set(), {1}))

    def test_only_names_on_the_list(self):
        self.ready()
        before = len(self.lab.calls)
        for bad in ("team-3", "team-0", "vela-red", "../x", "--all", "team-1;id", ""):
            for order in ("reset", "stop", "start", "undo"):
                self.assertEqual(self.run_it(order, bad)[0], 1, (order, bad))
        self.assertEqual(len(self.lab.calls), before)
        self.assertEqual(self.run_it("teams", "13")[0], 1)
        self.assertEqual(self.run_it("teams", "-1")[0], 1)

    def test_no_store_opens_without_the_guard(self):
        self.ready(1)
        self.guard = False
        self.assertEqual(self.run_it("teams", "2")[0], 1)
        self.assertNotIn("vela-juice-shop-team-2", self.lab.up)

    def test_guard_and_setup_match_the_ports_and_version(self):
        setup = text_of(os.path.join(ROOT, "scripts", "vela-setup.sh"))
        self.assertIn("{ 80, 2200-2260, %d-%d, 3306, 5201, 8088 }" % (vi.FIRST_PORT, vi.FIRST_PORT + vi.MAX_TEAMS), setup)
        self.assertNotIn("juice-shop:latest", setup)
        self.assertRegex(vi.JS_IMAGE, r"juice-shop:v\d+\.\d+\.\d+$")

    def test_report_leaves_out_what_cannot_be_solved(self):
        self.ready(1)
        self.solve("team-1", 3)
        r = self.tick()["team-1"]
        self.assertEqual((r["solved"], r["usable"], r["recent"][0]["name"]), (1, 5, "Challenge 3"))

    def test_team_store_says_its_team(self):
        self.ready(1)
        text = text_of(TMP + "/etc/vela/targets/juice-shop-worstbuy-team-1.yml")
        self.assertIn("  name: 'WorstBuy, Team 1'", text)

    def test_terminal_game(self):
        """A game's own file is passed on, and its reset takes only seats that can exist."""
        os.makedirs(vi.GAME_DIR, exist_ok=True)
        path = vi.GAME_DIR + "/null-society.json"
        self.addCleanup(os.remove, path)
        with open(path, "w") as f:
            json.dump({"game": "null-society", "title": "The Open Door", "port": 2200, "state": "up", "levels": [], "seats": [], "secret": "x"}, f)
        self.assertEqual(vi.games(), [{"title": "The Open Door", "port": 2200, "state": "up", "levels": [], "seats": [],
                                       "name": "null-society", "tool": "null-society"}])
        tool = os.path.join(TMP, "game")
        with open(tool, "w") as f:
            f.write('#!/bin/sh\necho "OK $1 $2"\n[ "$2" != student-02 ]\n')
        os.chmod(tool, 0o755)
        with mock.patch.dict(vi.GAMES, {"null-society": tool}):
            self.assertEqual(vi.obey("reset", "null-society:student-01", "admin1"), (True, "reset student-01"))
            self.assertTrue(vi.obey("reset", "null-society:all", "admin1")[0])
            self.assertFalse(vi.obey("reset", "null-society:student-02", "admin1")[0])
            for bad in ("null-society:student-99", "null-society:all; reboot", "other:all", "null-society:"):
                self.assertFalse(vi.obey("reset", bad, "admin1")[0], bad)
            self.assertFalse(vi.obey("stop", "null-society:all", "admin1")[0])


if __name__ == "__main__":
    unittest.main()
