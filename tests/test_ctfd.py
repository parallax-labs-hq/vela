"""The CTFd panel, the challenge editor and the students' door (ADR 0010).
  python3 -m unittest tests.test_ctfd
Runs against a small stand-in for CTFd. To run the same tests against a real, empty one:
  VELA_TEST_CTFD=http://ADDRESS:8000 VELA_TEST_CTFD_TOKEN=ctfd_... python3 -m unittest tests.test_ctfd
"""
import base64
import datetime
import http.client
import json
import os
import re
import shutil
import sys
import tempfile
import threading
import time
import unittest
import urllib.parse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from unittest import mock

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.environ.setdefault("VELA_DATA_DIR", tempfile.mkdtemp(prefix="vela-ctfd-test-"))
os.environ.setdefault("VELA_UI_DIR", os.path.join(ROOT, "ui"))
sys.path.insert(0, os.path.join(ROOT, "detego", "store"))
import vela_accounts as va  # noqa: E402
import vela_ctfd as vc  # noqa: E402
import vela_store as vs  # noqa: E402

REAL = os.environ.get("VELA_TEST_CTFD")
T0 = 1798000000


class StandIn(BaseHTTPRequestHandler):
    """The parts of CTFd 3.8.9's API that Vela uses, with its rules: one solve per team and
    challenge, no joining a second team, and solves forgotten when someone leaves a team."""
    db = None

    def log_message(self, *a):
        pass

    @classmethod
    def clear(cls):
        cls.db = {k: {} for k in ("users", "teams", "challenges", "submissions", "flags", "hints", "pages")}
        cls.db["configs"], cls.db["seen"], cls.db["files"] = {}, [], []
        cls.db["users"][1] = {"id": 1, "name": "vela", "type": "admin", "team_id": None}

    def say(self, data, code=200, **more):
        body = json.dumps(dict({"success": code < 400, "data": data}, **more)).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Set-Cookie", "session=abc; HttpOnly; Path=/")
        self.send_header("Set-Cookie", "vela_session=stolen; Path=/")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def handle_any(self):
        db, (path, _, q) = self.db, self.path.partition("?")
        n = int(self.headers.get("Content-Length") or 0)
        raw = self.rfile.read(n)
        if not path.startswith("/api/v1/"):
            db["seen"].append((self.command, path, dict(self.headers), raw))
            return self.say("page")
        assert self.headers["Authorization"] == "Token t"
        if path == "/api/v1/files":                                  # the one address that takes a form
            assert self.headers["Content-Type"].startswith("multipart/form-data; boundary=")
            name = re.search(rb'filename="([^"]+)"', raw).group(1).decode()
            db["files"].append((name, raw))
            return self.say([{"id": len(db["files"]), "location": "abc/" + name}])
        assert self.headers["Content-Type"] == "application/json"
        body, q = json.loads(raw) if raw and raw != b"null" else {}, dict(urllib.parse.parse_qsl(q))
        kind, *rest = path[len("/api/v1/"):].split("/")
        if kind == "configs":
            if self.command == "PATCH":
                db["configs"].update(body)
            return self.say([{"key": k, "value": v} for k, v in db["configs"].items()])
        rows = db[kind]
        if not rest:
            if self.command == "POST":
                if kind == "submissions" and any(s["type"] == "correct" and s["team_id"] == body["team_id"] and s["challenge_id"] == body["challenge_id"] for s in rows.values()):
                    return self.say(None, 500, errors={"": ["already solved"]})
                i = max(rows, default=0) + 1
                rows[i] = dict({"id": i, "date": datetime.datetime.now(datetime.timezone.utc).isoformat()}, **body)
                if kind == "users":
                    rows[i]["team_id"] = None
                return self.say(rows[i])
            hit = [r for r in rows.values() if all(str(r.get(k)) == v for k, v in q.items() if k in ("state", "type", "user_id", "team_id"))]
            if kind == "users":                                      # like CTFd, the list leaves this out
                hit = [{k: v for k, v in r.items() if k != "type"} for r in hit]
            return self.say(hit, meta={"pagination": {"next": None}})
        if rest[0] == "me":
            return self.say({"id": 1})
        i = int(rest[0])
        if i not in rows:
            return self.say(None, 404)
        if len(rest) > 1 and rest[1] == "members":
            u = db["users"][body["user_id"]]
            if self.command == "POST":
                if u["team_id"]:
                    return self.say(None, 400, errors={"id": ["User has already joined a team"]})
                u["team_id"] = i
            else:
                u["team_id"] = None
                db["submissions"] = {k: s for k, s in db["submissions"].items() if s["user_id"] != u["id"]}
            return self.say([])
        if len(rest) > 1:
            return self.say([r for r in db[rest[1]].values() if r["challenge_id"] == i])
        if self.command == "PATCH":
            rows[i].update(body)
        if self.command == "DELETE":
            row = rows.pop(i)
            if kind in ("users", "challenges"):
                k = kind[:-1] + "_id"
                for t in ("submissions", "flags", "hints"):
                    db[t] = {j: s for j, s in db[t].items() if s.get(k) != i}
            return self.say(row)
        return self.say(rows[i])

    do_GET = do_POST = do_PATCH = do_DELETE = handle_any


def serve(test, handler):
    s = ThreadingHTTPServer(("127.0.0.1", 0), handler)
    s.daemon_threads = True
    threading.Thread(target=s.serve_forever, daemon=True).start()
    test.addCleanup(s.server_close)
    test.addCleanup(s.shutdown)
    return s.server_address[1]


class Base(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp(prefix="vela-ctfd-")
        self.addCleanup(shutil.rmtree, self.dir, True)
        self.url, token = REAL, os.environ.get("VELA_TEST_CTFD_TOKEN", "t")
        if not REAL:
            StandIn.clear()
            self.url = "http://127.0.0.1:%d" % serve(self, StandIn)
        self.c = vc.CTFd(self.url, token, self.dir)
        p = mock.patch("builtins.print")
        p.start()
        self.addCleanup(p.stop)
        if REAL:
            for kind in ("challenges", "users", "teams"):
                for r in self.c.pages("/%s?view=admin" % kind):
                    if r["name"] != "vela":
                        self.c.call("DELETE", "/%s/%d" % (kind, r["id"]))

    def do(self, do, **body):
        return self.c.change(dict(body, do=do), "boss")

    def question(self, title="Which layer?", **more):
        return dict({"title": title, "tool": "question", "points": 10, "story": "Ping fails.", "hints": ["Start low"], "answers": ["Layer 1"], "standards": ["netplus:1.1"]}, **more)

    def store(self, title="Zero Stars", points=20):
        return {"title": title, "tool": "juice-shop", "built_in": title, "points": points, "story": "Leave a review."}

    def add(self, c, show=True):
        i = self.do("save", challenge=c)["id"]
        if show:
            self.do("show", id=i)
        return i

    def scores(self):
        return {r["name"]: (r["solved"], r["points"]) for r in self.c.view()["teams"]}


class Editor(Base):
    def test_write_change_and_hide_a_question(self):
        i = self.add(self.question())
        c = self.c.challenge(i)
        self.assertEqual((c["title"], c["group"], c["points"], c["story"], c["hints"], c["answers"], c["standards"], c["hidden"], c["capitals"]),
                         ("Which layer?", "Question", 10, "Ping fails.", ["Start low"], ["Layer 1"], ["netplus:1.1"], False, False))
        self.do("save", id=i, challenge=self.question(points=15, hints="One\n\nTwo", answers="Layer 1\nPhysical", capitals=True, group="Week 1"))
        c = self.c.challenge(i)
        self.assertEqual((c["points"], c["hints"], c["answers"], c["capitals"], c["group"]), (15, ["One", "Two"], ["Layer 1", "Physical"], True, "Week 1"))
        self.do("hide", id=i)
        self.assertTrue(self.c.view()["challenges"][0]["hidden"])
        self.assertNotIn("Layer 1", json.dumps(self.c.view()))                   # the list never holds answers
        self.do("delete", id=i)
        self.assertEqual(self.c.view()["challenges"], [])

    def test_a_question_without_an_answer_stays_hidden(self):
        i = self.do("save", challenge=self.question(answers=""))["id"]
        with self.assertRaisesRegex(vc.Problem, "answer first"):
            self.do("show", id=i)
        self.do("save", id=i, challenge=self.question())
        self.do("show", id=i)
        self.do("save", id=i, challenge=self.question(answers=""))
        self.assertTrue(self.c.challenge(i)["hidden"])

    def test_store_challenge_says_it_marks_itself(self):
        i = self.add(self.store())
        raw = self.c.call("GET", "/challenges/%d" % i)["data"]["description"]
        self.assertIn("marked here by itself", raw)
        self.assertEqual(self.c.challenge(i)["story"], "Leave a review.")        # and the editor shows only what was written

    def test_bad_input(self):
        for bad in (self.question(title=""), self.question(points="lots"), self.question(points=-1), self.question(tool="docker"), self.question(standards="rm -rf"),
                    self.question(title="x" * 81), {"title": "a", "tool": "juice-shop", "points": 1}, self.question(hints=["x"] * 6), "no"):
            with self.assertRaises((vc.Problem, AttributeError)):
                self.do("save", challenge=bad)
        self.add(self.question())
        with self.assertRaisesRegex(vc.Problem, "already has that title"):
            self.do("save", challenge=self.question("which LAYER?"))
        with self.assertRaises(vc.Problem):
            self.do("drop_tables")
        with self.assertRaises(vc.Problem):
            self.do("hide", id=99999)

    def test_file_has_no_answers_and_loads_again(self):
        self.add(self.question()); self.add(self.store())
        f = self.c.file()
        self.assertNotIn("Layer 1", json.dumps(f))
        for c in self.c.view()["challenges"]:
            self.do("delete", id=c["id"])
        self.assertEqual(self.do("load", file=f), {"added": 2, "skipped": 0, "need_answers": 1})
        self.assertEqual(self.do("load", file=f)["added"], 0)
        self.assertTrue(all(c["hidden"] for c in self.c.view()["challenges"]))
        f["challenges"][1]["points"] = "?"
        f["challenges"][0]["title"] = "New"
        with self.assertRaisesRegex(vc.Problem, "challenge 2 in the file"):
            self.do("load", file=f)
        self.assertEqual(len(self.c.view()["challenges"]), 2)                    # all or nothing

    def test_a_private_file_brings_answers_and_evidence(self):
        pic, log = b"RIFF\x00\x01--vela\r\n", b"one\ntwo\n"
        files = [{"name": "wall.webp", "base64": base64.b64encode(pic).decode(), "alt": "A [wall] of screens"}, {"name": "log.txt", "base64": base64.b64encode(log).decode()}]
        f = {"format": vc.FORMAT, "challenges": [self.question(title="One", group="Green", files=files), self.question(title="Two", group="Green", answers=[])]}
        self.assertEqual(self.do("load", file=f), {"added": 2, "skipped": 0, "need_answers": 1})
        one = next(c for c in self.c.view()["challenges"] if c["title"] == "One")
        c = self.c.challenge(one["id"])
        self.assertEqual(c["answers"], ["Layer 1"])
        self.assertRegex(c["story"], r"^!\[A  wall  of screens\]\(/files/\S+/wall\.webp\)\n\nPing fails\.$")
        self.assertEqual(self.c.file()["challenges"][0]["story"], "Ping fails.")   # shared files keep neither answers nor dead pictures
        if not REAL:
            self.assertEqual([n for n, _ in StandIn.db["files"]], ["wall.webp", "log.txt"])
            self.assertIn(b"\r\n\r\n" + pic + b"\r\n--", StandIn.db["files"][0][1])
        self.assertEqual(self.do("show", group="Green"), {"need_answers": 1})
        self.assertEqual({c["title"]: c["hidden"] for c in self.c.view()["challenges"]}, {"One": False, "Two": True})
        self.do("hide", group="Green")
        self.assertTrue(all(c["hidden"] for c in self.c.view()["challenges"]))
        with self.assertRaisesRegex(vc.Problem, "no such group"):
            self.do("show", group="Blue")

    def test_bad_evidence_loads_nothing(self):
        ok = base64.b64encode(b"x").decode()
        for bad in ([{"name": "../x.txt", "base64": ok}], [{"name": "x.html", "base64": ok}], [{"name": "x.svg", "base64": ok}], [{"name": "x.txt", "base64": "%%"}],
                    [{"name": "x.txt", "base64": ""}], [{"name": "x.txt", "base64": ok}] * 7, "x", [3]):
            with self.assertRaises(vc.Problem):
                self.do("load", file={"format": vc.FORMAT, "challenges": [self.question(files=bad)]})
        self.assertEqual(self.c.view()["challenges"], [])
        with mock.patch.object(self.c, "upload", side_effect=vc.Problem("away")), self.assertRaises(vc.Problem):
            self.do("load", file={"format": vc.FORMAT, "challenges": [self.question(files=[{"name": "x.txt", "base64": ok}])]})
        self.assertEqual(self.c.view()["challenges"], [])                        # no half challenge stays behind

    def test_starter_file_is_good(self):
        with open(os.path.join(ROOT, "ui", "challenges", "starter-challenges.json")) as f:
            n = self.do("load", file=json.load(f))
        self.assertGreaterEqual(n["added"], 6)
        self.assertEqual(n["need_answers"], 0)


class Scores(Base):
    def setUp(self):
        super().setUp()
        self.made = self.do("accounts", kind="student", count=4)["made"]
        self.a, self.b = self.add(self.store()), self.add(self.store("Score Board", 5))

    def solved(self, *rows, at=T0, finished=()):
        return self.c.credit([(who, "juice-shop", what, at) for who, what in rows], finished)

    def test_accounts(self):
        self.assertEqual([m["name"] for m in self.made], ["student-01", "student-02", "student-03", "student-04"])
        self.assertTrue(all(re.fullmatch(r"[a-z2-9]{5}-[a-z2-9]{5}", m["password"]) for m in self.made))
        self.assertEqual(self.do("accounts", kind="student", count=5)["kept"], 4)
        self.assertEqual(self.do("password", name="student-01")["made"][0]["name"], "student-01")
        self.do("remove", name="student-05")
        self.assertEqual(sorted(self.scores()), ["student-01", "student-02", "student-03", "student-04"])   # alone = a team of one
        for bad in ({"kind": "student", "count": 41}, {"kind": "admin", "count": 1}, {"kind": "team", "count": 0}):
            with self.assertRaises(vc.Problem):
                self.do("accounts", **bad)

    def test_solves_count_once_per_team(self):
        self.assertTrue(self.solved(("student-01", "Zero Stars"), ("nobody", "Zero Stars"), ("student-02", "Not Set Up")))
        self.assertFalse(self.solved(("student-01", "Zero Stars")))              # reports repeat; points don't
        self.assertEqual(self.scores()["student-01"], (1, 20))
        self.do("deal", size=2)
        self.solved(("student-01", "Zero Stars"), ("student-02", "Zero Stars"), ("student-02", "Score Board"), ("student-03", "Zero Stars"))
        self.assertEqual(self.scores(), {"team-1": (2, 25), "team-2": (1, 20)})

    def test_a_teams_store_scores_for_the_students_in_it(self):
        self.assertFalse(self.solved(("team-1", "Zero Stars")))                  # nobody plays as team-1 yet
        self.do("deal", size=2)
        self.assertTrue(self.solved(("team-1", "Zero Stars")))
        self.assertFalse(self.solved(("team-1", "Zero Stars")))
        self.assertEqual(self.scores(), {"team-1": (1, 20), "team-2": (0, 0)})
        self.do("reset", name="team-1")
        self.assertFalse(self.solved(("team-1", "Zero Stars")))                  # solved before the reset
        self.assertTrue(self.solved(("team-1", "Zero Stars"), at=time.time() + 5))

    def test_changing_teams_keeps_what_each_student_solved(self):
        self.solved(("student-01", "Zero Stars"), ("student-02", "Zero Stars"), ("student-02", "Score Board"))
        self.do("team", name="student-01", team="team-3")
        self.do("team", name="student-02", team="team-3")
        self.assertEqual(self.scores()["team-3"], (2, 25))
        self.do("team", name="student-01", team="alone")                         # both had it, so both keep it
        self.assertEqual((self.scores()["student-01"], self.scores()["team-3"]), ((1, 20), (2, 25)))
        self.do("deal", size=1)
        self.assertEqual((self.scores()["student-02"], "team-3" in self.scores()), ((2, 25), False))
        with self.assertRaises(vc.Problem):
            self.do("team", name="student-01", team="team-13")

    def test_reset_and_undo(self):
        self.solved(("student-01", "Zero Stars"), ("student-02", "Zero Stars"))
        self.do("reset", name="student-01")
        self.assertEqual((self.scores()["student-01"], self.scores()["student-02"]), ((0, 0), (1, 20)))
        self.assertFalse(self.solved(("student-01", "Zero Stars")))              # the old solve is reported again: it must not come back
        self.assertTrue(self.solved(("student-01", "Zero Stars"), at=time.time() + 5))
        self.do("reset", name="everyone")
        self.assertEqual({p for _, p in self.scores().values()}, {0})
        self.do("reset", name="everyone")                                        # nothing to clear: the save stays
        self.do("undo")
        self.assertEqual((self.scores()["student-01"], self.scores()["student-02"]), ((1, 20), (1, 20)))
        with self.assertRaisesRegex(vc.Problem, "no reset"):
            self.do("undo")

    def test_hidden_challenges_give_no_points_until_shown(self):
        self.do("hide", id=self.a)
        self.assertFalse(self.solved(("student-01", "Zero Stars")))
        self.do("show", id=self.a)
        self.assertTrue(self.solved(("student-01", "Zero Stars")))

    def test_freeze(self):
        self.do("freeze"); self.assertTrue(self.c.view()["frozen"])
        self.do("unfreeze"); self.assertFalse(self.c.view()["frozen"])

    def test_door(self):
        self.assertFalse(self.c.door("student-01"))
        self.assertFalse(self.c.door(" Student-01@seat.example"))
        self.assertTrue(self.c.door("vela"))
        self.solved(finished=[("student-01", T0)])
        self.assertTrue(self.c.door("student-01"))
        self.do("door", name="student-02", to="open")
        self.assertTrue(self.c.door("student-02@seat.example"))
        self.do("door", name="student-01", to="shut")
        self.solved(finished=[("student-01", T0)])
        self.assertFalse(self.c.door("student-01"))                              # an old finish does not reopen it
        self.do("door", name="everyone", to="open"); self.assertTrue(self.c.door("student-04"))
        self.do("door", name="everyone", to="shut")                              # back to the rule: student-02 was let in alone
        self.assertTrue(self.c.door("student-02")); self.assertFalse(self.c.door("student-04"))
        self.do("door", name="everyone", to="shut"); self.assertFalse(self.c.door("student-02"))
        self.solved(finished=[("student-04", time.time() + 5)]); self.assertTrue(self.c.door("student-04"))
        self.assertEqual({p["name"] for t in self.c.view()["teams"] for p in t["members"] if p["open"]}, {"student-04"})

    def test_levels_become_challenges_once(self):
        lv = [{"key": "lock-10", "title": "Lock 10", "points": 10}, {"key": "lock-09", "title": "Lock 9", "points": 10}]
        self.c.levels(vc.GAME, "The dare", lv)
        rows = [c for c in self.c.view()["challenges"] if c["tool"] == vc.GAME]
        self.assertEqual([(c["title"], c["group"], c["hidden"]) for c in rows], [("Lock 10", "The dare", False), ("Lock 9", "The dare", False)])
        self.do("delete", id=rows[0]["id"])
        self.c.levels(vc.GAME, "The dare", lv + [{"key": "two-1", "title": "Lock 9", "points": 5}])
        self.assertEqual(sorted(c["title"] for c in self.c.view()["challenges"] if c["tool"] == vc.GAME), ["Lock 9", "The dare: Lock 9"])
        self.c.credit([("student-03", vc.GAME, "lock-09", T0)])
        self.assertEqual(self.scores()["student-03"], (1, 10))

    def test_survives_a_restart(self):
        self.solved(("student-01", "Zero Stars"), finished=[("student-01", T0)])
        again = vc.CTFd(self.url, self.c.token, self.dir)
        self.assertTrue(again.door("student-01"))
        self.assertFalse(again.credit([("student-01", "juice-shop", "Zero Stars", T0)]))
        self.assertEqual(os.stat(self.c.path).st_mode & 0o777, 0o600)


class Doorway(Base):
    """What a student's browser can and cannot reach."""
    def setUp(self):
        super().setUp()
        gate = type("G", (vc.Gate,), {"ctfd": self.c, "look_dir": Path(ROOT) / "ui" / "null"})
        self.port = serve(self, gate)
        self.do("accounts", kind="student", count=1)

    def ask(self, method, path, body=None, **headers):
        c = http.client.HTTPConnection("127.0.0.1", self.port, timeout=10)
        c.request(method, path, body, headers)
        r = c.getresponse()
        out = r.status, r.read(), r.msg
        c.close()
        return out

    def test_locked_until_opened(self):
        for path in ("/login", "/login?next=/x", "/%6Cogin", "//login/"):
            code, body, _ = self.ask("POST", path, "name=student-01&password=x", **{"Content-Type": "application/x-www-form-urlencoded"})
            self.assertEqual((code, b"Locked." in body), (403, True), path)
        self.do("door", name="student-01", to="open")
        self.assertNotEqual(self.ask("POST", "/login", "name=student-01&password=x", **{"Content-Type": "application/x-www-form-urlencoded"})[1].count(b"Locked."), 1)

    def test_look_folder_only(self):
        self.assertEqual(self.ask("GET", "/null/look.css")[0], 200)
        for p in ("/null/../app.js", "/null/%2e%2e/app.js", "/null/", "/null/look.js"):
            self.assertEqual(self.ask("GET", p)[0], 404, p)

    @unittest.skipUnless(REAL, "needs CTFd's own sign-in")
    def test_no_way_around_the_lock(self):
        def sign_in(how):
            _, page, h = self.ask("GET", "/login")
            cookie, nonce = h["Set-Cookie"].split(";")[0], re.search(rb'name="nonce"[^>]*value="(\w+)"', page).group(1).decode()
            if how == "form":
                body, kind = urllib.parse.urlencode({"name": "student-01", "password": pw, "nonce": nonce}), "application/x-www-form-urlencoded"
            else:                                                                # a form the first check does not read
                body = "".join('--b\r\nContent-Disposition: form-data; name="%s"\r\n\r\n%s\r\n' % x for x in (("name", "student-01"), ("password", pw), ("nonce", nonce))) + "--b--\r\n"
                kind = "multipart/form-data; boundary=b"
            code, _, h = self.ask("POST", "/login", body, Cookie=cookie, **{"Content-Type": kind})
            now = (h.get("Set-Cookie") or cookie).split(";")[0]
            return code, self.ask("GET", "/api/v1/users/me", Cookie=now, Accept="application/json")[0]
        pw = self.do("password", name="student-01")["made"][0]["password"]
        self.assertEqual([sign_in("form"), sign_in("multipart")], [(403, 302), (403, 302)])
        self.do("door", name="student-01", to="open")
        self.assertEqual([sign_in("form"), sign_in("multipart")], [(302, 200), (302, 200)])

    @unittest.skipIf(REAL, "looks inside the stand-in")
    def test_velas_sign_in_never_reaches_ctfd(self):
        code, _, h = self.ask("GET", "/challenges", Cookie="a=1; vela_session=SECRET; session=x", **{"X-Forwarded-For": "6.6.6.6"})
        sent = StandIn.db["seen"][-1][2]
        self.assertEqual((code, sent["Cookie"], sent["X-Forwarded-For"], sent["X-Forwarded-Proto"]), (200, "a=1; session=x", "127.0.0.1", "https"))
        self.assertEqual(h.get_all("Set-Cookie"), ["session=abc; HttpOnly; Path=/; Secure"])

    def test_ctfd_away(self):
        self.c.port = 9
        self.assertEqual(self.ask("GET", "/")[0], 502)


@unittest.skipIf(REAL, "the store itself, not CTFd")
class Store(Base):
    def setUp(self):
        super().setUp()
        self.acc = va.Accounts(self.dir)
        h = type("H", (vs.Handler,), {"store": vs.Store(os.path.join(self.dir, "v.sqlite3")), "accounts": self.acc})
        self.port = serve(self, h)
        p = mock.patch.object(vs, "CTFD", self.c); p.start(); self.addCleanup(p.stop)
        vs.INSTANCES.clear(); self.addCleanup(vs.INSTANCES.clear)

    def ask(self, method, path, body=None, cookie="", host="localhost"):
        c = http.client.HTTPConnection("127.0.0.1", self.port, timeout=10)
        c.request(method, path, json.dumps(body) if body is not None else None, {"Host": host, "Cookie": "vela_session=" + cookie})
        r = c.getresponse()
        return r.status, json.loads(r.read())

    def test_admins_only(self):
        for path in ("/api/ctfd", "/api/ctfd/challenge?id=1", "/api/ctfd/file"):
            self.assertEqual(self.ask("GET", path)[0], 403)                      # sign-in is off
        self.acc.add("boss", "admin", "correct-horse"); self.acc.add("ana", "analyst", "analyst-pass")
        boss, ana = self.acc.sign_in("boss", "correct-horse", "x"), self.acc.sign_in("ana", "analyst-pass", "x")
        self.assertEqual(self.ask("GET", "/api/ctfd")[0], 401)
        self.assertEqual(self.ask("GET", "/api/ctfd", cookie=ana)[0], 403)
        self.assertEqual(self.ask("POST", "/api/ctfd", {"do": "freeze"}, cookie=ana)[0], 403)
        self.assertEqual(self.ask("GET", "/api/ctfd", cookie=boss, host="10.44.0.10")[0], 403)   # plain http
        self.assertEqual(self.ask("GET", "/api/ctfd", cookie=boss)[0], 200)
        self.assertEqual(self.ask("POST", "/api/ctfd", {"do": "save", "challenge": self.question()}, cookie=boss)[0], 200)
        self.assertEqual(self.ask("POST", "/api/ctfd", {"do": "nope"}, cookie=boss)[0], 409)
        self.assertEqual(self.ask("POST", "/api/ctfd", {"do": "save", "challenge": "x"}, cookie=boss)[0], 409)

    def test_only_a_paired_machine_earns_points(self):
        self.do("accounts", kind="team", count=2)
        self.add(self.store())
        game = {"name": "null-society", "tool": "null-society", "title": "The dare", "state": "up", "port": 2200,
                "levels": [{"key": "lock-02", "title": "Two", "points": 10}, {"key": "lock-01", "title": "One", "points": 10}],
                "seats": [{"name": "team-2", "done": {"lock-02": T0, "lock-01": T0, "hack": T0}}, {"name": "root", "done": {}}]}
        doc = {"store": "WorstBuy", "now": time.time(), "instances": [
            {"name": "team-1", "state": "up", "port": 3001, "solved": 1, "usable": 94, "done": {"Zero Stars": T0}}, game]}
        self.ask("POST", "/api/ingest", {"event": {"kind": "state", "dataset": "vela.instances"}, "vela": {"sensor": "ep-10", "instances": doc}})
        self.assertEqual(len(vs.INSTANCES["ep-10"]["instances"]), 2)             # shown
        self.assertEqual(self.scores()["team-1"], (0, 0))                        # but anyone could have sent it
        vs.credit(vs.instances_doc(doc))
        self.assertEqual(self.scores(), {"team-1": (1, 20), "team-2": (2, 20)})
        self.assertTrue(self.c.door("team-2"))
        self.assertFalse(self.c.door("team-1"))
        self.assertNotIn("done", json.dumps(vs.instances_view()[0]["instances"][0]))
        self.assertEqual([s["name"] for s in vs.instances_view()[0]["instances"][1]["seats"]], ["team-2"])
        vs.INSTANCES["ep-10"]["sure"] = True                                     # a paired machine has spoken: http can't override it
        fake = dict(doc, instances=[{"name": "team-1", "state": "stopped", "port": 1}])
        self.ask("POST", "/api/ingest", {"event": {"kind": "state", "dataset": "vela.instances"}, "vela": {"sensor": "ep-10", "instances": fake}})
        self.assertEqual(len(vs.INSTANCES["ep-10"]["instances"]), 2)


if __name__ == "__main__":
    unittest.main()
