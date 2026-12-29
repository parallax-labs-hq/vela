"""
vela-detect: search the stored events, and keep a search as a detection.

A search is words and fields, all of which must match (no regular expressions:
a slow one could stop the whole server):

  union select              both words, anywhere in the event, upper or lower case
  union|select|%27          any of these
  "' or"                    exactly this text, spaces included
  -health                   not this
  path:../                  this field contains it (short names below)
  from:10.44.0.48  to:10.44.0.*      an address; * stands for the rest
  status:200  status>=400  port:22   numbers
  length(path)>500          how long a field is
  is:connection             one record per connection (Suricata flow, Zeek conn)

A saved search is a detection: it raises an alert when a new event matches, or,
with a limit, when one address matches more than N times in a minute. The Event
rate panel's anomaly threshold is the built-in detection "is:connection".

Pi 5 cost: each new event is compared with at most 50 short searches, under 1%
of a core at lab traffic; counters stay under a few MB. A search reads the disk
in small steps, so it never holds up new events, and stops after 8 seconds.
"""
import json
import re
import threading
import time
from collections import Counter

MAX_DETECTIONS = 50
MAX_QUERY = 400
SEARCH_SECONDS = 8
CHUNK = 4000                    # stored events looked at per step, so the database is never held for long
RATE_ID = 1                     # the anomaly threshold's own row
RATE_NAME = "VELA Event rate: one address opening many connections"
MAX_COUNTERS = 20000

SHORT = {"from": "source.ip", "to": "destination.ip", "port": "destination.port", "path": "url.path",
         "status": "http.response.status_code", "method": "http.request.method", "agent": "user_agent.original",
         "host": "url.domain", "name": "dns.question.name", "protocol": "network.protocol",
         "transport": "network.transport", "dataset": "event.dataset", "sensor": "vela.sensor"}
FIELD = re.compile(r"(length\()?([a-z_][a-z0-9_]*(?:\.[a-z0-9_]+)*)(\))?(>=|<=|[:=<>])", re.I)
SKIP = {"event.id", "suricata.flow_id", "zeek.uid", "vela.schema_version", "vela.explain", "vela.triage", "@timestamp"}
CONNECTIONS = ("suricata.flow", "zeek.conn")


class BadSearch(ValueError):
    pass


def _get(e, dotted):
    for part in dotted.split("."):
        if not isinstance(e, dict):
            return None
        e = e.get(part)
    return e


def _words(e, prefix=""):
    """Every value in an event worth searching, as text."""
    for k, v in e.items():
        key = prefix + k
        if key in SKIP or v is None:
            continue
        if isinstance(v, dict):
            yield from _words(v, key + ".")
        elif isinstance(v, list):
            yield from (str(x) for x in v if not isinstance(x, (dict, list)))
        else:
            yield str(v)


def _split(text):
    """[(token, quoted parts kept whole)]: a list of tokens, each a list of (text, was quoted)."""
    tokens, cur, quoted, buf = [], [], False, ""
    for ch in text:
        if ch == '"':
            if buf or quoted:
                cur.append((buf, quoted))
            buf, quoted = "", not quoted
        elif ch.isspace() and not quoted:
            if buf:
                cur.append((buf, False))
            if cur:
                tokens.append(cur)
            cur, buf = [], ""
        else:
            buf += ch
    if quoted:
        raise BadSearch('a " is missing its partner')
    if buf:
        cur.append((buf, False))
    if cur:
        tokens.append(cur)
    return tokens


def _choices(parts):
    """Split a token on | outside quotes."""
    out = [""]
    for text, quoted in parts:
        if quoted:
            out[-1] += text
        else:
            first, *rest = text.split("|")
            out[-1] += first
            out += rest
    out = [c.lower() for c in out if c]
    if not out:
        raise BadSearch("there is nothing to look for after a - or a :")
    return out


class Search:
    """A parsed search. Search(text).match(event) -> bool."""

    def __init__(self, text):
        self.text = " ".join(str(text or "").split())
        if not self.text:
            raise BadSearch("type something to search for")
        if len(self.text) > MAX_QUERY:
            raise BadSearch("that search is too long (%d characters at most)" % MAX_QUERY)
        self.tests, self.sql, self.args = [], [], []
        for parts in _split(str(text)):
            self._token(parts)

    def _token(self, parts):
        head, quoted = parts[0]
        neg = not quoted and head.startswith("-") and (len(head) > 1 or len(parts) > 1)
        if neg:
            head = head[1:]
            parts = ([(head, False)] if head else []) + parts[1:]
        m = FIELD.match(head) if not quoted and head else None
        if m:
            name = m.group(2).lower()
            if name == "is" and m.group(4) == ":":
                if head[m.end():].lower() != "connection":
                    raise BadSearch("is: knows one word: is:connection")
                return self._add(neg, lambda e, hay: (e.get("event") or {}).get("dataset") in CONNECTIONS)
            field = SHORT.get(name, name if "." in name else None)
            if m.group(1) and not (m.group(3) and field):
                raise BadSearch("write it like this: length(path)>500")
            if field and bool(m.group(1)) == bool(m.group(3)):
                return self._field(neg, field, m.group(4), [(head[m.end():], False)] + parts[1:], bool(m.group(1)))
        words = _choices(parts)
        # The database can skip most events by itself when the text looks the same inside JSON.
        if not neg and all(w.isascii() and w.isprintable() and '"' not in w and "\\" not in w for w in words):
            self.sql.append("(" + " OR ".join(["instr(lower(doc), ?) > 0"] * len(words)) + ")")
            self.args += words
        self._add(neg, lambda e, hay: any(w in hay for w in words))

    def _field(self, neg, field, op, rest, length):
        values = _choices(rest)
        if op in (">", "<", ">=", "<=") or length:
            try:
                n = float(values[0])
            except ValueError:
                raise BadSearch("%s needs a number after %s" % (field, op)) from None

            def number(e, hay):
                v = _get(e, field)
                if v is None:
                    return False
                try:
                    v = len(str(v)) if length else float(v)
                except (TypeError, ValueError):
                    return False
                return {">": v > n, "<": v < n, ">=": v >= n, "<=": v <= n}.get(op, v == n)
            return self._add(neg, number)
        exact = op == "=" or field.endswith((".ip", ".port", "status_code"))

        def text(e, hay):
            v = _get(e, field)
            if v is None or isinstance(v, dict):
                return False
            v = str(v).lower()
            return any(v.startswith(w[:-1]) if w.endswith("*") else (v == w if exact else w in v) for w in values)
        self._add(neg, text)

    def _add(self, neg, test):
        self.tests.append((lambda e, hay: not test(e, hay)) if neg else test)

    def match(self, e, hay=None):
        if hay is None:
            hay = haystack(e)
        return all(t(e, hay) for t in self.tests)


def haystack(e):
    return "\n".join(_words(e)).lower()


def search(store, text, rows=100, seconds=SEARCH_SECONDS):
    """Look through the stored events, newest first. Says how far it got if it ran out of time."""
    q, end = Search(text), time.monotonic() + seconds
    with store.lock:
        lo, hi = store.db.execute("SELECT MIN(id), MAX(id) FROM events").fetchone()
        held = store.db.execute("SELECT COUNT(*) FROM events WHERE kind='event'").fetchone()[0]
    total, first, last, who, out, top, looked = 0, None, None, Counter(), [], hi, 0
    where = "".join(" AND " + s for s in q.sql)
    while lo is not None and top >= lo and time.monotonic() < end:
        span = (top - CHUNK + 1, top)
        with store.lock:
            docs = store.db.execute("SELECT doc FROM events WHERE id BETWEEN ? AND ? AND kind='event'" + where + " ORDER BY id DESC", (*span, *q.args)).fetchall()
            looked += store.db.execute("SELECT COUNT(*) FROM events WHERE id BETWEEN ? AND ? AND kind='event'", span).fetchone()[0]
        for (doc,) in docs:
            e = json.loads(doc)
            if not q.match(e):
                continue
            total += 1
            ts = e.get("@timestamp", "")
            first, last = min(first or ts, ts), max(last or ts, ts)
            who[(e.get("source") or {}).get("ip") or "no address"] += 1
            if len(out) < rows:
                out.append(e)
        top = span[0] - 1
    return {"query": q.text, "total": total, "looked": looked, "stored": held, "complete": lo is None or top < lo,
            "first": first, "last": last, "addresses": [{"ip": ip, "count": n} for ip, n in who.most_common(20)],
            "address_count": len(who), "events": out}


class Detections:
    """The saved searches, and the counters that turn new events into alerts."""

    def __init__(self, store):
        self.store, self.lock = store, threading.Lock()
        self.counts, self.live, self.flow_sensors = {}, [], set()
        with store.lock:
            store.db.execute("""CREATE TABLE IF NOT EXISTS detections(
                id INTEGER PRIMARY KEY, name TEXT, query TEXT, per_minute INTEGER, severity INTEGER,
                technique TEXT, technique_name TEXT, enabled INTEGER, analyst TEXT, created REAL,
                alerts INTEGER DEFAULT 0, last REAL)""")
            store.db.execute("""INSERT OR IGNORE INTO detections(id,name,query,per_minute,severity,enabled,created)
                VALUES(?,?,'is:connection',100,2,0,?)""", (RATE_ID, RATE_NAME, time.time()))
        self.load()

    COLUMNS = ("id", "name", "query", "per_minute", "severity", "technique", "technique_name", "enabled", "analyst", "created", "alerts", "last")

    def all(self):
        with self.store.lock:
            rows = self.store.db.execute("SELECT %s FROM detections ORDER BY id" % ",".join(self.COLUMNS)).fetchall()
        return [dict(zip(self.COLUMNS, r), enabled=bool(r[7]), builtin=r[0] == RATE_ID) for r in rows]

    def load(self):
        live = []
        for d in self.all():
            if d["enabled"]:
                try:
                    live.append((d, Search(d["query"])))
                except BadSearch:           # saved by a newer Vela: leave it alone
                    continue
        with self.lock:
            self.live = live
            keep = {d["id"] for d, _ in live}
            self.counts = {k: v for k, v in self.counts.items() if k[0] in keep}

    def save(self, body, analyst=""):
        """Make or change one. Returns its id; raises BadSearch with a reason a person can act on."""
        did = body.get("id")
        old = next((d for d in self.all() if d["id"] == did), None) if did is not None else None
        if did is not None and old is None:
            raise BadSearch("that detection is gone")
        d = dict(old or {"name": "", "query": "", "per_minute": 0, "severity": 2, "technique": "", "technique_name": "", "enabled": True})
        for k in ("name", "query", "per_minute", "severity", "technique", "technique_name", "enabled"):
            if k in body and not (old and old["builtin"] and k in ("name", "query")):
                d[k] = body[k]
        d["name"] = " ".join(str(d["name"] or "").split())[:80]
        if not d["name"]:
            raise BadSearch("give the detection a name")
        d["query"] = Search(d["query"]).text
        try:
            d["per_minute"], d["severity"] = int(d["per_minute"] or 0), int(d["severity"])
        except (TypeError, ValueError):
            raise BadSearch("the limit and the severity are whole numbers") from None
        if not 0 <= d["per_minute"] <= 100000 or d["severity"] not in (1, 2, 3, 4):
            raise BadSearch("the limit is 0 to 100000 a minute, the severity 1 to 4")
        if old and old["builtin"] and not d["per_minute"]:
            raise BadSearch("the anomaly threshold needs a number above 0")
        d["technique"] = str(d["technique"] or "").strip().upper()
        if d["technique"] and not re.fullmatch(r"T\d{4}(\.\d{3})?", d["technique"]):
            raise BadSearch("an ATT&CK technique looks like T1190")
        values = (d["name"], d["query"], d["per_minute"], d["severity"], d["technique"], str(d["technique_name"] or "")[:80], int(bool(d["enabled"])))
        with self.store.lock:
            if old:
                self.store.db.execute("UPDATE detections SET name=?,query=?,per_minute=?,severity=?,technique=?,technique_name=?,enabled=? WHERE id=?", (*values, did))
            else:
                if self.store.db.execute("SELECT COUNT(*) FROM detections").fetchone()[0] >= MAX_DETECTIONS:
                    raise BadSearch("%d detections at most: delete one first" % MAX_DETECTIONS)
                did = self.store.db.execute("INSERT INTO detections(name,query,per_minute,severity,technique,technique_name,enabled,analyst,created) VALUES(?,?,?,?,?,?,?,?,?)",
                                            (*values, analyst, time.time())).lastrowid
        self.load()
        return did

    def delete(self, did):
        if did == RATE_ID:
            raise BadSearch("the anomaly threshold can be turned off, not deleted")
        if not isinstance(did, int):
            raise BadSearch("that detection is gone")
        with self.store.lock:
            gone = self.store.db.execute("DELETE FROM detections WHERE id=?", (did,)).rowcount
        self.load()
        return bool(gone)

    # ---- new events ----
    def see(self, e, epoch):
        """Alerts this new event sets off. epoch = when it happened, in seconds."""
        if not self.live or e["event"].get("kind") != "event":
            return []
        ds, sensor = e["event"].get("dataset", ""), e["vela"].get("sensor", "")
        if ds == "suricata.flow":
            self.flow_sensors.add(sensor)
        elif ds == "zeek.conn" and sensor in self.flow_sensors:
            return []                       # the same connection, already counted from Suricata
        with self.lock:
            live = list(self.live)
        out, hay, minute, src = [], haystack(e), int(epoch // 60), str((e.get("source") or {}).get("ip") or "")[:64]
        for d, q in live:
            if not q.match(e, hay):
                continue
            key = (d["id"], src, minute)
            with self.lock:
                if key not in self.counts and len(self.counts) >= MAX_COUNTERS:
                    for k in sorted(self.counts, key=lambda k: k[2])[:MAX_COUNTERS // 2]:
                        del self.counts[k]
                n = self.counts[key] = self.counts.get(key, 0) + 1
            if n == d["per_minute"] + 1:    # once per address per minute, however many more follow
                out.append(self.alert(d, e))
        if out:
            with self.store.lock:
                for a in out:
                    self.store.db.execute("UPDATE detections SET alerts=alerts+1, last=? WHERE id=?", (time.time(), a["vela"]["detection"]["id"]))
        return out

    @staticmethod
    def alert(d, e):
        n, rate = d["per_minute"], d["per_minute"] > 0
        src = (e.get("source") or {}).get("ip") or "one source"
        conn = d["query"] == "is:connection"
        what = ("%s opened more than %d connections in one minute." % (src, n) if conn else
                "%s matched the search %s more than %d times in one minute." % (src, d["query"], n) if rate else
                "An event from %s matched the saved search: %s" % (src, d["query"]))
        a = {"@timestamp": e.get("@timestamp"), "message": what,
             "event": {"kind": "alert", "dataset": "vela.detection", "module": "vela", "severity": d["severity"]},
             "rule": {"id": str(1300000 + d["id"]), "name": d["name"], "category": "Anomaly threshold" if rate else "Saved detection"},
             "vela": {"mode": e["vela"].get("mode"), "sensor": e["vela"].get("sensor"), "source": "vela-store",
                      "detection": {"id": d["id"], "query": d["query"], "per_minute": n},
                      "explain": {"what": what, "source": "detection",
                                  "why": "Your team set this limit. It flags what is unusual, not what is bad: a busy but honest device can cross it too." if rate else
                                         "Your team wrote this detection. It is only as good as the search behind it, so check the event before you believe it.",
                                  "next": ["Is this address supposed to be this busy?", "What did it connect to, and on which ports?", "Did a signature alert fire at the same time?"] if rate else
                                          ["Open the raw event: which part matched?", "Could a normal visitor cause this?", "What else did this address do?"]}}}
        for k in ("source", "destination", "network", "url", "http", "user_agent", "dns"):
            if isinstance(e.get(k), dict) and not (rate and k in ("url", "http", "user_agent", "dns")):
                a[k] = e[k]
        if e["vela"].get("batch"):          # practice records: the alert goes away with them
            a["vela"]["batch"] = e["vela"]["batch"]
        if d["technique"]:
            a["threat"] = {"framework": "MITRE ATT&CK", "technique": {"id": d["technique"], "name": d["technique_name"] or d["technique"]}}
        return a
