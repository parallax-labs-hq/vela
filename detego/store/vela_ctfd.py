"""
CTFd for Vela (ADR 0010): the scoreboard and the challenge editor's back end.
Python standard library only.

- CTFd runs next to vela-store on a network of its own with no way out. Vela
  talks to it with a key; students reach it only through the Gate below, over
  https on port 8444.
- CTFd holds the challenges, answers, accounts and scores. Vela keeps only what
  CTFd has no place for: which built-in challenge an entry stands for, course
  standards, and the last score reset, so it can be undone.
- A solve reported by a paired machine (vela-instances on ep-10) becomes a
  solve for the CTFd account of the same name.
- CTFd runs in its own teams mode, so a challenge counts once per team. A
  student who plays alone is a team of one.
- The door: a student's sign-in works once they finish the terminal game
  (The Open Door), or once an admin opens it.
"""
import base64
import binascii
import http.client
import html
import json
import os
import re
import secrets
import threading
import time
import urllib.parse
from datetime import datetime
from http.server import BaseHTTPRequestHandler
from pathlib import Path

NAME = "Platform Zero"           # what students see CTFd called; change it here and raise LOOK
LOOK = 2                        # raise it when the pages below change, and Vela dresses CTFd again
GAME, GAME_TITLE = "null-society", "The Open Door"   # the terminal game that opens the door, and its name in the pages below
SEAT = re.compile(r"team-([1-9]|1[0-2])|student-(0[1-9]|[1-3][0-9]|40)")
KEY = re.compile(r"[^\x00-\x1f<>]{1,80}")
STANDARD = re.compile(r"[a-z0-9]{2,12}:[A-Za-z0-9.\-]{1,20}")
# tool -> (name, is it marked by Vela itself?)
TOOLS = {"question": ("Question", False), "juice-shop": ("Juice Shop", True), "dvwa": ("DVWA", False), GAME: (GAME_TITLE, True)}
AUTO_NOTE = {"juice-shop": "Solve it in your own team's store. It is marked here by itself, within a minute.",
             GAME: "Solve it in the terminal game. It is marked here by itself, within a minute."}
LIMITS = {"title": 80, "group": 60, "story": 8000, "hint": 1000, "answer": 200}
MAX_CHALLENGES, MAX_POINTS, MAX_FILE = 300, 10000, 6 * 1024 * 1024
FILES = {".webp": "image/webp", ".png": "image/png", ".txt": "text/plain"}   # what a challenge file may bring along
OWN_PICTURE = re.compile(r"!\[[^\]\n]*\]\(/files/[^)\s]*\)\n*")               # a picture that only this CTFd has
FORMAT = "vela-challenges"


class Problem(Exception):
    """Something to tell the person, in their words."""


def text(value, limit, what, need=False):
    v = str(value if value is not None else "").replace("\r\n", "\n").strip()
    if len(v) > limit:
        raise Problem("%s is too long: %d characters at most" % (what, limit))
    if need and not v:
        raise Problem("%s is empty" % what)
    return v


def lines(value, limit, what, most):
    rows = value if isinstance(value, list) else str(value or "").split("\n")
    rows = [text(r, limit, what) for r in rows]
    rows = [r for r in rows if r]
    if len(rows) > most:
        raise Problem("%s: %d at most" % (what, most))
    return rows


def clean(d):
    """One challenge from the editor or a file, checked. Answers are kept apart, because a file never holds them."""
    if not isinstance(d, dict):
        raise Problem("that is not a challenge")
    tool = d.get("tool")
    if tool not in TOOLS:
        raise Problem("there is no such tool")
    built_in = text(d.get("built_in"), 80, "The built-in challenge", need=tool != "question")
    if tool == "question":
        built_in = ""
    elif not KEY.fullmatch(built_in):
        raise Problem("that is not a built-in challenge")
    try:
        points = int(d.get("points"))
    except (TypeError, ValueError):
        raise Problem("Points must be a whole number") from None
    if not 0 <= points <= MAX_POINTS:
        raise Problem("Points must be from 0 to %d" % MAX_POINTS)
    standards = lines(d.get("standards") if isinstance(d.get("standards"), list) else str(d.get("standards") or "").replace(",", "\n"), 40, "Standards", 12)
    for s in standards:
        if not STANDARD.fullmatch(s):
            raise Problem("%s is not a standard. Write it like apcyb:5.6" % s)
    return {"title": text(d.get("title"), LIMITS["title"], "The title", need=True), "tool": tool, "built_in": built_in,
            "group": text(d.get("group"), LIMITS["group"], "The group") or TOOLS[tool][0], "points": points,
            "story": text(d.get("story"), LIMITS["story"], "The story"), "hints": lines(d.get("hints"), LIMITS["hint"], "Hints", 5),
            "standards": standards}


def evidence(d):
    """The files a challenge brings along, checked: [(name, bytes, what the picture shows)]."""
    out = []
    rows = d.get("files") or []
    if not isinstance(rows, list) or len(rows) > 6:
        raise Problem("a challenge has 6 files at most")
    for f in rows:
        name = f.get("name") if isinstance(f, dict) else None
        if not isinstance(name, str) or not re.fullmatch(r"[a-z0-9][a-z0-9-]{0,60}\.[a-z]{3,4}", name) or os.path.splitext(name)[1] not in FILES:
            raise Problem("its files must be webp or png pictures or txt, with plain small-letter names")
        try:
            data = base64.b64decode(str(f.get("base64") or ""), validate=True)
        except (binascii.Error, ValueError):
            raise Problem("%s is damaged" % name) from None
        if not data or len(data) > 2 * 1024 * 1024:
            raise Problem("%s is empty or larger than 2 MB" % name)
        out.append((name, data, re.sub(r"[\[\]\n]", " ", text(f.get("alt"), 300, "A picture's description"))))
    return out


def when(iso):
    try:
        return datetime.fromisoformat(iso).timestamp()
    except (TypeError, ValueError):
        return 0


class CTFd:
    def __init__(self, url, token, data_dir):
        u = urllib.parse.urlsplit(url)
        self.host, self.port, self.token = u.hostname, u.port or 80, token
        self.path = os.path.join(data_dir, "ctfd-extra.json")
        self.lock = threading.RLock()      # one change at a time
        self.seen, self.seen_at, self.kinds = None, 0, {}
        try:
            with open(self.path) as f:
                self.extra = json.load(f)
        except (OSError, ValueError):
            self.extra = {}
        for k, v in (("challenges", {}), ("resets", {}), ("undo", None), ("log", []), ("spare", {}), ("levels", []),
                     ("door", "trials"), ("opened", {}), ("shut", {}), ("look", 0)):
            self.extra.setdefault(k, v)

    # ---- plumbing ----
    def save(self):
        with open(self.path + ".new", "w") as f:
            json.dump(self.extra, f)
            f.flush()
            os.fsync(f.fileno())
        os.chmod(self.path + ".new", 0o600)
        os.replace(self.path + ".new", self.path)

    def note(self, who, what):
        self.extra["log"] = (self.extra["log"] + [{"at": time.time(), "by": who, "what": what}])[-50:]
        self.save()
        print("vela-store: ctfd: %s, by %s" % (what, who), flush=True)

    def call(self, method, path, body=None, timeout=15, kind="application/json"):
        c = http.client.HTTPConnection(self.host, self.port, timeout=timeout)
        try:
            c.request(method, "/api/v1" + path, body if body is None or isinstance(body, bytes) else json.dumps(body),
                      {"Authorization": "Token " + self.token, "Content-Type": kind})
            r = c.getresponse()
            raw = r.read()
        except (OSError, http.client.HTTPException) as ex:
            raise Problem("CTFd does not answer yet. Try again in a minute") from ex
        finally:
            c.close()
        try:
            d = json.loads(raw)
        except ValueError:
            raise Problem("CTFd gave no readable answer (code %d)" % r.status) from None
        if r.status >= 400 or not d.get("success", True):
            e = d.get("errors") or d.get("message") or r.status
            e = "; ".join("%s: %s" % (k, " ".join(map(str, v)) if isinstance(v, list) else v) for k, v in e.items()) if isinstance(e, dict) else str(e)
            raise Problem("CTFd refused: " + e[:300])
        return d

    def upload(self, cid, name, data):
        """Give a challenge a file. Returns its address in CTFd."""
        edge = "vela" + secrets.token_hex(16)
        body = b"".join(('--%s\r\nContent-Disposition: form-data; name="%s"\r\n\r\n%s\r\n' % (edge, k, v)).encode() for k, v in (("challenge_id", cid), ("type", "challenge")))
        body += ('--%s\r\nContent-Disposition: form-data; name="file"; filename="%s"\r\nContent-Type: %s\r\n\r\n' % (edge, name, FILES[os.path.splitext(name)[1]])).encode()
        d = self.call("POST", "/files", body + data + ("\r\n--%s--\r\n" % edge).encode(), timeout=60, kind="multipart/form-data; boundary=" + edge)
        return "/files/" + d["data"][0]["location"]

    def pages(self, path):
        out, page = [], 1
        while page:
            d = self.call("GET", "%s%sper_page=100&page=%d" % (path, "&" if "?" in path else "?", page))
            out += d["data"]
            page = d.get("meta", {}).get("pagination", {}).get("next")
        return out

    # ---- looking ----
    def look(self, age=4):
        """Everything the panels show, at most a few seconds old. Never holds an answer."""
        with self.lock:
            if self.seen and time.monotonic() - self.seen_at < age:
                return self.seen
            if self.extra["look"] != LOOK:
                self.dress()
            teams = {t["id"]: t["name"] for t in self.pages("/teams?view=admin")}
            users = {u["id"]: u for u in self.pages("/users?view=admin") if SEAT.fullmatch(u["name"]) or not self.staff(u["id"])}
            for u in users.values():                       # someone made in CTFd itself: alone until told otherwise
                if u.get("team_id") not in teams:
                    u["team_id"] = self.join(u["id"], u["name"], teams)
            entries = self.call("GET", "/challenges?view=admin")["data"]
            solves = self.pages("/submissions?type=correct")
            cfg = {c["key"]: c["value"] for c in self.call("GET", "/configs")["data"]}
            # A challenge deleted in CTFd itself leaves nothing behind here.
            ids = {str(c["id"]) for c in entries}
            if set(self.extra["challenges"]) - ids:
                self.extra["challenges"] = {k: v for k, v in self.extra["challenges"].items() if k in ids}
                self.save()
            hidden = {str(c["id"]) for c in self.call("GET", "/challenges?view=admin&state=hidden")["data"]}
            value, title = {c["id"]: c["value"] for c in entries}, {c["id"]: c["name"] for c in entries}
            people = {i: {"name": u["name"], "solved": 0, "open": self.is_open(u["name"], teams[u["team_id"]])} for i, u in users.items()}
            rows = {t: {"name": n, "solved": 0, "points": 0, "last": 0, "last_title": "", "members": []} for t, n in teams.items()}
            count = dict.fromkeys(value, 0)
            for i, u in users.items():
                rows[u["team_id"]]["members"].append(people[i])
            for s in solves:
                row, cid = rows.get(s["team_id"]), s["challenge_id"]
                if not row or cid not in value or s["user_id"] not in people:
                    continue
                t = when(s["date"])
                people[s["user_id"]]["solved"] += 1
                row["solved"] += 1
                row["points"] += value[cid]
                count[cid] += 1
                if t >= row["last"]:
                    row.update(last=t, last_title=title[cid])

            def natural(n):
                return [int(p) if p.isdigit() else p for p in re.split(r"(\d+)", n)]
            for r in rows.values():
                r["members"].sort(key=lambda m: natural(m["name"]))
            self.seen = {
                "teams": sorted((r for r in rows.values() if r["members"]), key=lambda r: (-r["points"], r["last"] or 1e12, natural(r["name"]))),
                "challenges": [dict({"tool": "question", "built_in": "", "standards": []}, **self.extra["challenges"].get(str(c["id"]), {}),
                                    id=c["id"], title=c["name"], group=c["category"], points=c["value"], hidden=str(c["id"]) in hidden, solves=count[c["id"]]) for c in entries],
                "frozen": bool(cfg.get("freeze")), "undo": bool(self.extra["undo"]) and {"at": self.extra["undo"]["at"], "who": self.extra["undo"]["who"]},
                "door": self.extra["door"], "game": GAME_TITLE, "log": self.extra["log"][-8:][::-1],
                "ids": {u["name"]: i for i, u in users.items()}, "team_of": {u["name"]: u["team_id"] for u in users.values()},
                "team_ids": {n: t for t, n in teams.items()}, "solves": {(s["team_id"], s["challenge_id"]) for s in solves}}
            self.seen_at = time.monotonic()
            return self.seen

    def view(self):
        v = self.look()
        return {k: v[k] for k in ("teams", "challenges", "frozen", "undo", "door", "game", "log")}

    def staff(self, uid):
        """Is this one of CTFd's admins? Its user list does not say, so ask once for each name that is not a seat."""
        if uid not in self.kinds:
            self.kinds[uid] = self.call("GET", "/users/%d" % uid)["data"].get("type")
        return self.kinds[uid] == "admin"

    def dress(self):
        """CTFd's own pages in the Null Society look. The files come from the Gate."""
        self.call("PATCH", "/configs", {"ctf_name": NAME, "challenge_ratings": "disabled", "ctf_description": "A training game by Parallax Labs",
                                        "theme_header": '<script>localStorage.setItem("theme","dark")</script><link rel="stylesheet" href="/null/look.css"><link rel="icon" href="/null/emblem.svg">'})
        page = {"title": NAME, "route": "index", "format": "html", "draft": False, "hidden": True, "auth_required": False,
                "content": '<div class="ns-hero"><img src="/null/lettering.webp" alt="Null Society"><p>Welcome to %s. You opened the door. That was the easy part.</p>'
                           '<p>Kestrel Bay hands its secrets to anyone with a login form. Prove you can see what we see.</p>'
                           '<a class="btn btn-primary" href="/challenges">Show us</a></div>' % NAME}
        have = next((p for p in self.call("GET", "/pages")["data"] if p["route"] == "index"), None)
        self.call("PATCH" if have else "POST", "/pages/%d" % have["id"] if have else "/pages", page)
        self.call("PATCH", "/users/%d" % self.call("GET", "/users/me")["data"]["id"], {"hidden": True})   # Vela's own account is not a player
        self.extra["look"] = LOOK
        self.save()

    # ---- the door ----
    def is_open(self, name, team=""):
        """May this person sign in to CTFd? Names that are not seats have no game to finish, so they may."""
        return self.extra["door"] == "open" or not SEAT.fullmatch(name) or name in self.extra["opened"] or team in self.extra["opened"]

    def door(self, typed):
        """The same, for what was typed on the sign-in page: a name or its email address."""
        name = re.sub(r"@seat\.example$", "", str(typed).strip().lower())
        try:
            v = self.look(age=30)
            team = v["team_of"].get(name)
            return self.is_open(name, next((n for n, i in v["team_ids"].items() if i == team), ""))
        except Problem:
            return self.is_open(name)

    def do_door(self, body, who):
        """Open or shut: one person, or everyone."""
        name, to = body.get("name"), body.get("to")
        if to not in ("open", "shut"):
            raise Problem("the door opens or shuts")
        if name == "everyone":
            was, self.extra["door"] = self.extra["door"], "open" if to == "open" else "trials"
            if was == "open" and to == "shut":             # back to: whoever finished, or was let in alone, stays in
                self.note(who, "stopped letting everyone into CTFd")
                return {}
            if to == "shut":                               # a new start: what was finished before now no longer opens it
                self.extra["opened"], self.extra["shut"] = {}, {"everyone": time.time()}
        else:
            self.account(name)
            if to == "open":
                self.extra["opened"][name] = time.time()
            else:
                self.extra["opened"].pop(name, None)
                self.extra["shut"][name] = time.time()
        self.note(who, "%s CTFd for %s" % ("opened" if to == "open" else "locked", name))
        return {}

    def challenge(self, cid):
        """One challenge for the editor, with its answers."""
        cid = int(cid)
        c = self.call("GET", "/challenges/%d" % cid)["data"]
        extra = self.extra["challenges"].get(str(cid), {})
        tool = extra.get("tool", "question")
        story = c.get("description") or ""
        note = "\n\n*%s*" % AUTO_NOTE.get(tool, "")
        flags = self.call("GET", "/challenges/%d/flags" % cid)["data"]
        return {"id": cid, "title": c["name"], "tool": tool, "built_in": extra.get("built_in", ""), "group": c["category"], "points": c["value"],
                "story": story[:-len(note)] if tool in AUTO_NOTE and story.endswith(note) else story, "standards": extra.get("standards", []),
                "hints": [h["content"] for h in self.call("GET", "/challenges/%d/hints" % cid)["data"] if h.get("content")],
                "answers": [f["content"] for f in flags if f["type"] == "static"], "other_answers": sum(f["type"] != "static" for f in flags),
                "capitals": bool(flags) and all(f.get("data") != "case_insensitive" for f in flags if f["type"] == "static"), "hidden": c["state"] == "hidden"}

    # ---- changing ----
    def change(self, body, who):
        """One order from the Challenges view. Returns what to tell the browser."""
        do = str(body.get("do", ""))
        if do not in ("save", "show", "hide", "delete", "load", "accounts", "password", "remove", "team", "deal", "door", "reset", "undo", "freeze", "unfreeze"):
            raise Problem("Vela has no such order")
        with self.lock:
            try:
                return getattr(self, "do_" + do)(body, who)
            finally:
                self.seen = None

    def known(self, cid):
        try:
            return next(c for c in self.look()["challenges"] if c["id"] == int(cid))
        except (StopIteration, TypeError, ValueError):
            raise Problem("that challenge is gone. Reload the page") from None

    def do_save(self, body, who):
        c = clean(body.get("challenge"))
        answers = lines(body["challenge"].get("answers"), LIMITS["answer"], "Answers", 10)
        cid = body.get("id")
        old = self.known(cid) if cid else None
        if any(x["title"].lower() == c["title"].lower() and x is not old for x in self.look()["challenges"]):
            raise Problem("another challenge already has that title")
        cid = self.write(c, answers, body["challenge"].get("capitals") is True, old["id"] if old else None)
        # A question nobody can answer must not stay in front of students.
        if old and not old["hidden"] and not self.ready(cid):
            self.call("PATCH", "/challenges/%d" % cid, {"state": "hidden"})
        self.note(who, "%s %s" % ("changed" if old else "added", c["title"]))
        return {"id": cid}

    def write(self, c, answers, capitals, cid=None):
        if not cid and len(self.look()["challenges"]) >= MAX_CHALLENGES:
            raise Problem("%d challenges is the most Vela keeps" % MAX_CHALLENGES)
        story = c["story"] + ("\n\n*%s*" % AUTO_NOTE[c["tool"]] if c["tool"] in AUTO_NOTE else "")
        body = {"name": c["title"], "category": c["group"], "description": story, "value": c["points"]}
        if cid:
            self.call("PATCH", "/challenges/%d" % cid, body)
        else:
            cid = self.call("POST", "/challenges", dict(body, type="standard", state="hidden"))["data"]["id"]
        self.extra["challenges"][str(cid)] = {"tool": c["tool"], "built_in": c["built_in"], "standards": c["standards"]}
        self.save()
        have = self.call("GET", "/challenges/%d/hints" % cid)["data"]
        if [h.get("content") for h in have] != c["hints"]:
            for h in have:
                self.call("DELETE", "/hints/%d" % h["id"])
            for h in c["hints"]:
                self.call("POST", "/hints", {"challenge_id": cid, "content": h, "cost": 0})
        flags = [f for f in self.call("GET", "/challenges/%d/flags" % cid)["data"] if f["type"] == "static"]
        want = [] if TOOLS[c["tool"]][1] else [(a, "" if capitals else "case_insensitive") for a in answers]
        if [(f["content"], f.get("data") or "") for f in flags] != want:
            for f in flags:
                self.call("DELETE", "/flags/%d" % f["id"])
            for a, how in want:
                self.call("POST", "/flags", {"challenge_id": cid, "content": a, "type": "static", "data": how})
        return cid

    def ready(self, cid):
        tool = self.extra["challenges"].get(str(cid), {}).get("tool", "question")
        return TOOLS[tool][1] or bool(self.call("GET", "/challenges/%d/flags" % cid)["data"])

    def group(self, name, to, who):
        """Show or hide everything under one heading. A question without an answer stays hidden."""
        rows = [c for c in self.look()["challenges"] if c["group"] == name]
        if not rows:
            raise Problem("there is no such group")
        left = 0
        for c in rows:
            if to == "visible" and not self.ready(c["id"]):
                left += 1
            elif c["hidden"] == (to == "visible"):
                self.call("PATCH", "/challenges/%d" % c["id"], {"state": to})
        self.note(who, "%s %s" % ("showed students all of" if to == "visible" else "hid all of", name))
        return {"need_answers": left}

    def do_show(self, body, who):
        if "group" in body:
            return self.group(body["group"], "visible", who)
        c = self.known(body.get("id"))
        if not self.ready(c["id"]):
            raise Problem("give it an answer first, or nobody can solve it")
        self.call("PATCH", "/challenges/%d" % c["id"], {"state": "visible"})
        self.note(who, "showed %s to students" % c["title"])
        return {"id": c["id"]}

    def do_hide(self, body, who):
        if "group" in body:
            return self.group(body["group"], "hidden", who)
        c = self.known(body.get("id"))
        self.call("PATCH", "/challenges/%d" % c["id"], {"state": "hidden"})
        self.note(who, "hid %s from students" % c["title"])
        return {"id": c["id"]}

    def do_delete(self, body, who):
        c = self.known(body.get("id"))
        self.call("DELETE", "/challenges/%d" % c["id"])
        self.extra["challenges"].pop(str(c["id"]), None)
        self.note(who, "deleted %s" % c["title"])
        return {}

    def file(self):
        """Every challenge as one text file to share. Answers never leave Vela this way."""
        out = []
        for c in self.look()["challenges"]:
            d = self.challenge(c["id"])
            d["story"] = OWN_PICTURE.sub("", d["story"])   # another CTFd does not have the picture
            out.append({k: d[k] for k in ("title", "tool", "built_in", "group", "points", "story", "hints", "standards")})
        return {"format": FORMAT, "version": 1, "note": "Made by Vela. Answers are left out on purpose.", "challenges": out}

    def do_load(self, body, who):
        f = body.get("file")
        if not isinstance(f, dict) or f.get("format") != FORMAT or not isinstance(f.get("challenges"), list):
            raise Problem("that is not a Vela challenge file")
        todo = []
        for n, d in enumerate(f["challenges"], 1):         # check all of it before adding any of it
            try:
                todo.append((clean(d), lines(d.get("answers"), LIMITS["answer"], "Answers", 10), evidence(d)))
            except Problem as ex:
                raise Problem("challenge %d in the file: %s" % (n, ex)) from None
        have = {c["title"].lower() for c in self.look(0)["challenges"]}    # ask CTFd now: two quick clicks must not add everything twice
        added = need = 0
        for c, answers, files in todo:
            if c["title"].lower() in have:
                continue
            have.add(c["title"].lower())
            cid = self.write(c, answers, False)
            try:
                shown = ""
                for name, data, alt in files:
                    at = self.upload(cid, name, data)
                    if not name.endswith(".txt"):
                        shown += "![%s](%s)\n\n" % (alt, at)
                if shown:                                  # the pictures go above the story
                    self.write(dict(c, story=shown + c["story"]), answers, False, cid)
            except Problem:                                # no half challenge, so loading the file again can finish the job
                self.call("DELETE", "/challenges/%d" % cid)
                self.extra["challenges"].pop(str(cid), None)
                self.save()
                raise
            added += 1
            need += not TOOLS[c["tool"]][1] and not answers
        self.note(who, "loaded %d challenges from a file" % added)
        return {"added": added, "skipped": len(todo) - added, "need_answers": need}

    # ---- accounts ----
    @staticmethod
    def password():
        c = "".join(secrets.choice("abcdefghjkmnpqrstuvwxyz23456789") for _ in range(10))
        return c[:5] + "-" + c[5:]

    def account(self, name):
        i = self.look()["ids"].get(str(name))
        if not i:
            raise Problem("there is no account called %s" % str(name)[:40])
        return i

    def do_accounts(self, body, who):
        kind, most = body.get("kind"), {"team": 12, "student": 40}
        try:
            n = int(body.get("count"))
        except (TypeError, ValueError):
            n = 0
        if kind not in most or not 1 <= n <= most[kind]:
            raise Problem("Make from 1 to %d %s accounts" % (most.get(kind, 12), kind if kind in most else "team"))
        have, made, teams = self.look()["ids"], [], {i: n for n, i in self.look()["team_ids"].items()}
        for i in range(1, n + 1):
            name = "team-%d" % i if kind == "team" else "student-%02d" % i
            if name in have:
                continue
            pw = self.password()
            uid = self.call("POST", "/users", {"name": name, "email": name + "@seat.example", "password": pw, "type": "user", "verified": True})["data"]["id"]
            self.join(uid, name, teams)
            made.append({"name": name, "password": pw})
        if made:
            self.note(who, "made %d %s accounts" % (len(made), kind))
        return {"made": made, "kept": n - len(made)}

    def do_password(self, body, who):
        i, pw = self.account(body.get("name")), self.password()
        self.call("PATCH", "/users/%d" % i, {"password": pw})
        self.note(who, "gave %s a new password" % body["name"])
        return {"made": [{"name": body["name"], "password": pw}], "kept": 0}

    def do_remove(self, body, who):
        i, name = self.account(body.get("name")), body["name"]
        old = self.look()["team_of"][name]
        self.call("DELETE", "/users/%d" % i)
        for k in ("resets", "opened", "spare"):
            self.extra[k].pop(name, None)
        self.note(who, "removed the account %s" % name)
        self.settle(old)
        return {}

    # ---- teams ----
    def join(self, uid, team, teams):
        """Put someone who is in no team into this one, making it if needed. Returns the team's id."""
        tid = next((i for i, n in teams.items() if n == team), None)
        if tid is None:
            tid = self.call("POST", "/teams", {"name": team, "email": team + "@team.example", "password": secrets.token_urlsafe(24)})["data"]["id"]
            teams[tid] = team
        self.call("POST", "/teams/%d/members" % tid, {"user_id": uid})
        return tid

    def move(self, name, team):
        """CTFd forgets a person's solves when they change teams, so carry them over. One that the
        new team already has stays in Vela as a spare, and counts again if they leave."""
        v = self.look()
        uid, old = v["ids"][name], v["team_of"][name]
        if v["team_ids"].get(team) == old:
            return
        mine = {s["challenge_id"] for s in self.pages("/submissions?type=correct&user_id=%d" % uid)} | set(self.extra["spare"].get(name, []))
        self.extra["spare"][name] = sorted(mine)           # on disk first: a power cut here loses nothing
        self.save()
        self.call("DELETE", "/teams/%d/members" % old, {"user_id": uid})
        new = self.join(uid, team, {i: n for n, i in v["team_ids"].items()})
        self.settle(old)
        self.settle(new)

    def settle(self, tid):
        """Turn members' spare solves into points where the team lacks them. An empty team goes away."""
        self.seen = None
        v = self.look()
        members = [n for n, t in v["team_of"].items() if t == tid]
        if not members:
            if tid in v["team_ids"].values():
                self.call("DELETE", "/teams/%d" % tid)
                self.seen = None
            return
        there = {c["id"] for c in v["challenges"]}
        for n in members:
            left = []
            for cid in self.extra["spare"].get(n, []):
                if cid not in there:
                    continue
                if (tid, cid) in v["solves"]:
                    left.append(cid)
                else:
                    self.solve(v["ids"][n], tid, cid)
                    v["solves"].add((tid, cid))
            self.extra["spare"][n] = left
        self.save()
        self.seen = None

    def do_team(self, body, who):
        """One student into a team, or alone again."""
        name, team = body.get("name"), body.get("team")
        self.account(name)
        if not str(name).startswith("student-"):
            raise Problem("only student accounts can change teams")
        if team != "alone" and not re.fullmatch(r"team-([1-9]|1[0-2])", str(team)):
            raise Problem("teams are team-1 to team-12")
        self.move(name, name if team == "alone" else team)
        self.note(who, "%s plays alone" % name if team == "alone" else "put %s in %s" % (name, team))
        return {}

    def do_deal(self, body, who):
        """Every student into teams of this size, in order. 1 = everyone alone."""
        students = sorted(n for n in self.look()["ids"] if n.startswith("student-") and SEAT.fullmatch(n))
        size = body.get("size")
        if not students:
            raise Problem("make student accounts first")
        if not isinstance(size, int) or not 1 <= size <= 40:
            raise Problem("teams have 1 to 40 students")
        if size > 1 and (len(students) + size - 1) // size > 12:
            raise Problem("that makes more than 12 teams. Pick larger teams")
        for k, n in enumerate(students):
            self.move(n, n if size == 1 else "team-%d" % (k // size + 1))
        self.note(who, "everyone plays alone" if size == 1 else "put %d students in teams of %d" % (len(students), size))
        return {}

    # ---- scores ----
    def do_reset(self, body, who):
        """Clear the solves and tries of one team, or of everyone. The solves are saved first."""
        name, v = body.get("name"), self.look()
        if name != "everyone" and name not in v["team_ids"]:
            raise Problem("there is no team called %s" % str(name)[:40])
        names = [n for n, t in v["team_of"].items() if name == "everyone" or t == v["team_ids"][name]]
        subs = self.pages("/submissions" + ("" if name == "everyone" else "?team_id=%d" % v["team_ids"][name]))
        inv = {i: n for n, i in v["ids"].items()}
        keep = [{"name": inv[s["user_id"]], "id": s["challenge_id"]} for s in subs if s["type"] == "correct" and s["user_id"] in inv]
        if keep:                                           # clearing an empty scoreboard never pushes out a real save
            self.extra["undo"] = {"at": time.time(), "who": name, "solves": keep, "resets": {n: self.extra["resets"].get(n) for n in names},
                                  "spare": {n: self.extra["spare"].get(n, []) for n in names}}
        now = time.time()
        for n in names:
            self.extra["resets"][n] = now                  # what ep-10 reported before this moment no longer counts
            self.extra["spare"].pop(n, None)
        self.save()                                        # on disk before anything is cleared
        for s in subs:
            self.call("DELETE", "/submissions/%d" % s["id"])
        self.note(who, "reset the scores of %s (%d solves, saved)" % (name, len(keep)))
        return {"cleared": len(keep)}

    def do_undo(self, _body, who):
        u = self.extra["undo"]
        if not u:
            raise Problem("there is no reset to undo")
        v = self.look()
        for s in u["solves"]:
            if s["name"] in v["ids"]:
                self.extra["spare"].setdefault(s["name"], []).append(s["id"])
        for n, ids in u["spare"].items():
            if n in v["ids"]:
                self.extra["spare"].setdefault(n, []).extend(ids)
        for n, t in u["resets"].items():
            if t is None:
                self.extra["resets"].pop(n, None)
            else:
                self.extra["resets"][n] = t
        for tid in {v["team_of"][n] for n in u["resets"] if n in v["team_of"]}:
            self.settle(tid)
        self.extra["undo"] = None
        self.note(who, "put back the scores of %s (%d solves)" % (u["who"], len(u["solves"])))
        return {"back": len(u["solves"])}

    def do_freeze(self, _body, who):
        self.call("PATCH", "/configs", {"freeze": str(int(time.time()))})
        self.note(who, "froze the scoreboard")
        return {}

    def do_unfreeze(self, _body, who):
        self.call("PATCH", "/configs", {"freeze": None})
        self.note(who, "unfroze the scoreboard")
        return {}

    def solve(self, user, team, cid):
        self.call("POST", "/submissions", {"user_id": user, "team_id": team, "challenge_id": cid, "type": "correct", "provided": "Marked by Vela", "ip": "127.0.0.1"})

    def levels(self, tool, title, levels):
        """A game's levels become challenges by themselves, once each: one deleted here stays deleted."""
        new = [(n, x) for n, x in enumerate(levels) if tool + ":" + x["key"] not in self.extra["levels"]]
        if not new:
            return
        with self.lock:
            taken = {c["title"].lower() for c in self.look()["challenges"]}
            for n, x in new:
                name = x["title"] or x["key"]
                if name.lower() in taken:
                    name = "%s: %s" % (title or TOOLS[tool][0], name)
                cid = self.write({"title": name[:80], "tool": tool, "built_in": x["key"], "group": title or TOOLS[tool][0], "points": x["points"],
                                  "story": "", "hints": [], "standards": []}, [], False)
                self.call("PATCH", "/challenges/%d" % cid, {"state": "visible", "position": n + 1})
                self.extra["levels"].append(tool + ":" + x["key"])
                self.save()
            self.note("Vela", "added %d levels of %s" % (len(new), title or TOOLS[tool][0]))
            self.seen = None

    def credit(self, done, finished=()):
        """done: [(account, tool, built-in challenge, when)] from a paired machine. finished: [(account, when)],
        who has completed the whole game. Returns whether anything changed."""
        changed = False
        with self.lock:
            v = self.look(age=15)
            for name, at in finished:
                if at > max(self.extra["shut"].get("everyone", 0), self.extra["shut"].get(name, 0)) and name not in self.extra["opened"]:
                    self.extra["opened"][name] = at
                    self.note("Vela", "opened CTFd for %s, who finished every lock" % name)
                    changed = True
            want = {}
            for c in v["challenges"]:
                if TOOLS[c["tool"]][1] and not c["hidden"]:
                    want.setdefault((c["tool"], c["built_in"]), []).append(c["id"])
            for name, tool, key, at in done:
                user, team = v["ids"].get(name), v["team_of"].get(name)
                since = self.extra["resets"].get(name, 0)
                if not user and v["team_ids"].get(name):       # team-2's store, and students play as team-2: a member stands for them
                    team = v["team_ids"][name]
                    who = sorted(n for n, t in v["team_of"].items() if t == team)
                    user, since = v["ids"][who[0]] if who else None, max([since] + [self.extra["resets"].get(n, 0) for n in who])
                if not user or at <= since:
                    continue
                for cid in want.get((tool, key), []):
                    if (team, cid) not in v["solves"]:
                        self.solve(user, team, cid)
                        v["solves"].add((team, cid))
                        changed = True
            if changed:
                self.seen = None
        return changed


# ---------------------------------------------------------------- the students' door
HOP = {"connection", "keep-alive", "proxy-authenticate", "proxy-authorization", "te", "trailer", "transfer-encoding", "upgrade"}


class Gate(BaseHTTPRequestHandler):
    """Passes a browser's requests on to CTFd. Browsers send cookies to every port of a
    server, so this keeps Vela's own sign-in away from CTFd, in both directions."""
    protocol_version = "HTTP/1.1"
    server_version, sys_version = "vela-store/0.1", ""
    timeout = 60                    # an idle browser lets go of its thread
    ctfd, cookie, look_dir = None, "vela_session", Path("ui/null")
    MAX_BODY = 20 * 1024 * 1024

    def log_message(self, fmt, *args):
        pass

    def plain(self, code, words):
        body = ('<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>%s</title>'
                '<link rel="stylesheet" href="/null/look.css"><body class="ns-lock"><main class="ns-hero">%s<small>A training game by Parallax Labs, an independent project. '
                'Null Society and Kestrel Bay are made up.</small></main>' % (NAME, words if words.startswith("<") else "<h1>%s</h1>" % words)).encode()
        self.send_response(code)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Connection", "close")
        self.end_headers()
        self.close_connection = True
        if self.command != "HEAD":
            self.wfile.write(body)

    def look_file(self):
        """The pictures and colors of the Null Society look: this folder's own files and nothing else."""
        kinds = {".css": "text/css", ".webp": "image/webp", ".svg": "image/svg+xml"}
        name = self.path.split("?")[0][len("/null/"):]
        f = self.look_dir / name if re.fullmatch(r"[a-z-]+\.[a-z]+", name) else None
        if not f or f.suffix not in kinds or not f.is_file():
            return self.plain(404, "Nothing here.")
        data = f.read_bytes()
        self.send_response(200)
        self.send_header("Content-Type", kinds[f.suffix])
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "max-age=3600")
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(data)

    def refuse(self, name):
        self.plain(403, '<img src="/null/lettering.webp" alt="Null Society"><h1>Locked.</h1><p>%s has not finished %s. '
                   'Open every lock, and this door opens by itself within a minute.</p><p>Stuck? Ask your instructor. They have a key.</p>'
                   '<p><a href="/login">Try again</a></p>' % (html.escape(name[:40]), GAME_TITLE))

    def who(self, cookie):
        """Whose fresh CTFd session is this? However the sign-in was sent, CTFd's own answer decides."""
        c = http.client.HTTPConnection(self.ctfd.host, self.ctfd.port, timeout=15)
        try:
            c.request("GET", "/api/v1/users/me", headers={"Cookie": cookie, "Accept": "application/json"})
            return str(json.loads(c.getresponse().read())["data"]["name"])
        except (OSError, http.client.HTTPException, ValueError, KeyError, TypeError):
            return ""
        finally:
            c.close()

    def locked(self, body):
        """Is this a sign-in by someone who has not finished the game?"""
        if self.command != "POST" or urllib.parse.unquote(self.path.split("?")[0]).strip("/").lower() != "login":
            return ""
        name = urllib.parse.parse_qs((body or b"").decode("utf-8", "replace")).get("name", [""])[0]
        return "" if self.ctfd.door(name) else name.strip()

    def cookies(self):
        parts = [p.strip() for v in self.headers.get_all("Cookie", []) for p in v.split(";")]
        return "; ".join(p for p in parts if p and p.split("=", 1)[0].strip() != self.cookie)

    def forward(self):
        try:
            n = int(self.headers.get("Content-Length") or 0)
        except ValueError:
            n = -1
        if n < 0 or self.headers.get("Transfer-Encoding"):
            return self.plain(400, "That request could not be read.")
        if n > self.MAX_BODY:
            return self.plain(413, "That file is too large.")
        body = self.rfile.read(n) if n else None
        if self.command in ("GET", "HEAD") and self.path.startswith("/null/"):
            return self.look_file()
        name = self.locked(body)
        if name:
            return self.refuse(name)
        drop = HOP | {"cookie", "x-forwarded-for", "x-forwarded-proto", "x-forwarded-host", "x-forwarded-port", "x-forwarded-prefix", "forwarded", "content-length", "expect"}
        head = [(k, v) for k, v in self.headers.items() if k.lower() not in drop]
        head += [("X-Forwarded-For", self.client_address[0]), ("X-Forwarded-Proto", "https")]
        if self.cookies():
            head.append(("Cookie", self.cookies()))
        c = http.client.HTTPConnection(self.ctfd.host, self.ctfd.port, timeout=60)
        try:
            c.putrequest(self.command, self.path, skip_host=True, skip_accept_encoding=True)
            for k, v in head:
                c.putheader(k, v)
            if body is not None or self.command in ("POST", "PUT", "PATCH"):
                c.putheader("Content-Length", str(n))
            c.endheaders(body)
            r = c.getresponse()
            data = r.read()
        except (OSError, http.client.HTTPException, ValueError):
            return self.plain(502, "The scoreboard is starting. Try again in a minute.")
        finally:
            c.close()
        new = [v.split(";", 1)[0] for k, v in r.getheaders() if k.lower() == "set-cookie" and v.split("=", 1)[0].strip() == "session"]
        if self.command == "POST" and r.status in (302, 303) and new:
            name = self.who(new[0])
            if not name or not self.ctfd.door(name):       # CTFd let them in; the door does not, so the browser never gets the key
                return self.refuse(name or "That account")
        self.send_response(r.status)
        for k, v in r.getheaders():
            low = k.lower()
            if low in HOP or low in ("content-length", "server", "date") or (low == "set-cookie" and v.split("=", 1)[0].strip() == self.cookie):
                continue
            self.send_header(k, v + "; Secure" if low == "set-cookie" and "secure" not in v.lower() else v)
        size = r.getheader("Content-Length") if self.command == "HEAD" else None
        if r.status not in (204, 304):
            self.send_header("Content-Length", size or str(len(data)))
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(data)

    do_GET = do_HEAD = do_POST = do_PUT = do_PATCH = do_DELETE = do_OPTIONS = forward
