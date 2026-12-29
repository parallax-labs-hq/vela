"""
vela-score: red vs blue, scored per team (AP Cybersecurity Campaign 16).

The white team (admin) opens a round, logs each red step, matches the blue
team's calls to those steps and marks the objectives. Vela adds up the points
and says which steps raised an alert at all. While a round is open, only admins
see what red did: a blue team must find it.

Points, from the campaign:
  red   3  each objective reached, with evidence
  blue  1  each red step called within 5 minutes
  blue  2  each objective red tried and did not reach
  blue  0  a step nobody called; with no alert either, it is a gap
The white team can also take points off, for a response out of proportion.

Pi 5 cost: a few KB per round; nothing runs between requests.
"""
import json
import re
import time

REACHED, CALLED, STOPPED, IN_TIME = 3, 1, 2, 300
RESULTS = ("not_tried", "stopped", "reached")
OBJECTIVES = ["O1: list every service on the targets", "O2: sign in to any staff account",
              'O3: read "q3-roadmap.txt" on ep-02', "O4: read the users table from DVWA on ep-10"]
MAX_ROUNDS, MAX_STEPS, MAX_CALLS = 200, 100, 300


class Problem(ValueError):
    pass


def _text(v, n, what=None):
    t = " ".join(str(v or "").split())[:n]
    if what and not t:
        raise Problem("%s is missing" % what)
    return t


def _when(v, r):
    """The time of a step: now, or a time inside this round."""
    if v in (None, ""):
        return time.time()
    try:
        t = float(v)
    except (TypeError, ValueError):
        raise Problem("that time is not a time") from None
    if not r["started"] - 60 <= t <= (r["ended"] or time.time()) + 60:
        raise Problem("that time is outside this round")
    return t


class Scores:
    def __init__(self, store):
        self.store = store
        with store.lock:
            store.db.execute("CREATE TABLE IF NOT EXISTS rounds(id INTEGER PRIMARY KEY, doc TEXT)")

    def _all(self):
        with self.store.lock:
            return [dict(json.loads(d), id=i) for i, d in self.store.db.execute("SELECT id, doc FROM rounds ORDER BY id")]

    def _put(self, r):
        doc = json.dumps({k: v for k, v in r.items() if k != "id"})
        with self.store.lock:
            if r.get("id"):
                self.store.db.execute("UPDATE rounds SET doc=? WHERE id=?", (doc, r["id"]))
            else:
                r["id"] = self.store.db.execute("INSERT INTO rounds(doc) VALUES(?)", (doc,)).lastrowid
        return r

    # ---- what people do ----
    def call(self, body, by):
        """A blue call: what the SOC says it sees, stamped by the server."""
        r = next((r for r in reversed(self._all()) if not r["ended"]), None)
        if not r:
            raise Problem("no round is open")
        if len(r["calls"]) >= MAX_CALLS:
            raise Problem("this round has too many calls")
        r["calls"].append({"n": max([c["n"] for c in r["calls"]] or [0]) + 1, "at": time.time(), "by": _text(by, 40),
                           "text": _text(body.get("text"), 300, "what you see"), "event_id": _text(body.get("event_id"), 64)})
        self._put(r)

    def change(self, body):
        """Everything the white team does."""
        do, rounds = body.get("do"), self._all()
        if do == "start":
            if any(not r["ended"] for r in rounds):
                raise Problem("end the open round first")
            if len(rounds) >= MAX_ROUNDS:
                raise Problem("too many rounds: delete old ones first")
            blue, red = _text(body.get("blue"), 30, "the blue team's name"), _text(body.get("red"), 30, "the red team's name")
            if blue.lower() == red.lower():
                raise Problem("blue and red are two different teams")
            known = {n.lower(): n for r in rounds for n in (r["blue"], r["red"])}      # "Team a" is "Team A"
            objectives = [_text(o, 120) for o in (body.get("objectives") or OBJECTIVES)[:12] if _text(o, 120)]
            try:
                minutes = max(1, min(int(body.get("minutes") or 30), 240))
            except (TypeError, ValueError):
                raise Problem("the length is a number of minutes") from None
            return self._put({"blue": known.get(blue.lower(), blue), "red": known.get(red.lower(), red), "minutes": minutes,
                              "started": time.time(), "ended": None, "steps": [], "calls": [], "off": [],
                              "objectives": [{"text": o, "result": "not_tried"} for o in objectives]})
        r = next((r for r in rounds if r["id"] == body.get("round")), None)
        if not r:
            raise Problem("that round is gone")
        if do == "end":
            r["ended"] = r["ended"] or time.time()
        elif do == "delete":
            if not r["ended"]:
                raise Problem("end the round before you delete it")
            with self.store.lock:
                self.store.db.execute("DELETE FROM rounds WHERE id=?", (r["id"],))
            return None
        elif do == "step":
            if len(r["steps"]) >= MAX_STEPS:
                raise Problem("this round has too many steps")
            tech = _text(body.get("technique"), 12).upper()
            if tech and not re.fullmatch(r"T\d{4}(\.\d{3})?", tech):
                raise Problem("an ATT&CK technique looks like T1110")
            r["steps"].append({"n": max([s["n"] for s in r["steps"]] or [0]) + 1, "at": _when(body.get("at"), r), "text": _text(body.get("text"), 200, "what red did"),
                               "technique": tech, "target": _text(body.get("target"), 45), "call": None})
        elif do == "unstep":
            r["steps"] = [s for s in r["steps"] if s["n"] != body.get("step")]
        elif do == "match":
            s = next((s for s in r["steps"] if s["n"] == body.get("step")), None)
            c = body.get("call")
            if not s or (c is not None and all(x["n"] != c for x in r["calls"])):
                raise Problem("that step or call is gone")
            if c is not None and any(x["call"] == c for x in r["steps"] if x is not s):
                raise Problem("that call already counts for another step")
            s["call"] = c
        elif do == "objective":
            i, res = body.get("objective"), body.get("result")
            if not isinstance(i, int) or not 0 <= i < len(r["objectives"]) or res not in RESULTS:
                raise Problem("that objective is gone")
            r["objectives"][i]["result"] = res
        elif do == "off":
            try:
                points = int(body.get("points"))
            except (TypeError, ValueError):
                raise Problem("how many points?") from None
            if not 1 <= points <= 20:
                raise Problem("take 1 to 20 points off")
            r["off"].append({"points": points, "why": _text(body.get("why"), 200, "the reason")})
        elif do == "unoff":
            i = body.get("off")
            if isinstance(i, int) and 0 <= i < len(r["off"]):
                del r["off"][i]
        else:
            raise Problem("Vela does not know that action")
        return self._put(r)

    # ---- the score ----
    def _alerts(self, s, end):
        """Alerts Vela raised for one red step: the right technique, or any alert on its target when none is named."""
        with self.store.lock:
            rows = self.store.db.execute("SELECT doc, received FROM events WHERE kind='alert' AND received>=? AND received<? ORDER BY received LIMIT 5000",
                                         (s["at"] - 5, end)).fetchall()
        hits = []
        for doc, received in rows:
            a = json.loads(doc)
            if s["target"] and s["target"] not in ((a.get("destination") or {}).get("ip"), (a.get("source") or {}).get("ip"), (a.get("host") or {}).get("name")):
                continue
            tech = ((a.get("threat") or {}).get("technique") or {}).get("id") or ""
            if s["technique"] and tech.split(".")[0] != s["technique"].split(".")[0]:
                continue
            hits.append({"name": (a.get("rule") or {}).get("name", ""), "after": round(max(0, received - s["at"]))})
        return hits

    def score(self, r):
        """One round with its points worked out."""
        calls = {c["n"]: c for c in r["calls"]}
        steps = []
        for s in sorted(r["steps"], key=lambda s: s["at"]):
            hits = self._alerts(s, s["at"] + IN_TIME)
            c = calls.get(s["call"])
            after = round(c["at"] - s["at"]) if c else None
            called = c is not None and -5 <= after <= IN_TIME      # red's log is typed by hand, so allow a few seconds
            steps.append(dict(s, alerts=len(hits), alert=hits[0]["name"] if hits else "", alert_after=hits[0]["after"] if hits else None,
                              called=called, call_after=after,
                              result="called" if called else "late" if c else "missed" if hits else "gap"))
        used = {s["call"] for s in r["steps"]}
        reached = sum(o["result"] == "reached" for o in r["objectives"])
        stopped = sum(o["result"] == "stopped" for o in r["objectives"])
        n, off = sum(s["called"] for s in steps), sum(o["points"] for o in r["off"])
        return dict(r, steps=steps, calls=[dict(c, used=c["n"] in used) for c in r["calls"]], open=not r["ended"],
                    seen=sum(s["result"] != "gap" for s in steps),
                    points={"red": REACHED * reached, "blue": CALLED * n + STOPPED * stopped - off, "called": n, "stopped": stopped, "reached": reached, "off": off})

    def view(self, admin):
        rounds = [self.score(r) for r in self._all()]
        teams = {}
        for r in rounds:
            if r["open"]:
                continue
            for side in ("red", "blue"):
                t = teams.setdefault(r[side], {"team": r[side], "red": 0, "blue": 0, "rounds": 0, "steps": 0, "seen": 0, "called": 0})
                t[side] += r["points"][side]
                t["rounds"] += 1
            b = teams[r["blue"]]
            b["steps"] += len(r["steps"]); b["seen"] += r["seen"]; b["called"] += r["points"]["called"]
        for t in teams.values():
            t["total"] = t["red"] + t["blue"]
            t["coverage_pct"] = round(100 * t["seen"] / t["steps"]) if t["steps"] else None
        if not admin:                       # an open round: blue's own calls, and nothing about red
            rounds = [r if not r["open"] else {k: r[k] for k in ("id", "blue", "red", "minutes", "started", "ended", "open")} |
                      {"calls": [{k: c[k] for k in ("n", "at", "by", "text")} for c in r["calls"]], "objectives": [], "steps": [], "off": [], "points": None, "hidden": True}
                      for r in rounds]
        return {"now": time.time(), "admin": admin, "objectives": OBJECTIVES, "rounds": rounds[::-1],
                "teams": sorted(teams.values(), key=lambda t: (-t["total"], t["team"]))}

    def report(self):
        """Every finished round as Markdown, for the joint report."""
        out = ["# Red vs blue: scores and gaps", ""]
        v = self.view(False)
        out += ["| Team | As blue | As red | Total | Steps that raised an alert or a call |", "|---|---|---|---|---|"]
        cell = lambda t: str(t).replace("|", "/")
        out += ["| %s | %d | %d | **%d** | %s |" % (cell(t["team"]), t["blue"], t["red"], t["total"], "%d of %d (%d%%)" % (t["seen"], t["steps"], t["coverage_pct"]) if t["steps"] else "-") for t in v["teams"]]
        words = {"called": "called in time", "late": "called late", "missed": "alert raised, nobody called it", "gap": "**gap: no alert, no call**"}
        for r in reversed([r for r in v["rounds"] if not r["open"]]):
            p = r["points"]
            out += ["", "## Round %d: %s defends, %s attacks" % (r["id"], r["blue"], r["red"]), "",
                    "%s. Blue %d, red %d." % (time.strftime("%Y-%m-%d %H:%M UTC", time.gmtime(r["started"])), p["blue"], p["red"]), "",
                    "| Time (UTC) | Red step | ATT&CK | First alert | Called | Result |", "|---|---|---|---|---|---|"]
            out += ["| %s | %s | %s | %s | %s | %s |" % (time.strftime("%H:%M:%S", time.gmtime(s["at"])), cell(s["text"]), s["technique"] or "-",
                                                          "%s (%d s)" % (cell(s["alert"]), s["alert_after"]) if s["alerts"] else "none",
                                                          "%d s" % s["call_after"] if s["call_after"] is not None else "no", words[s["result"]]) for s in r["steps"]]
            out += ["", "Objectives:", ""] + ["- %s: %s" % (o["text"], {"not_tried": "not tried", "stopped": "tried, not reached", "reached": "**reached**"}[o["result"]]) for o in r["objectives"]]
            out += ["- %d points off: %s" % (o["points"], o["why"]) for o in r["off"]]
        return "\n".join(out + [""])
