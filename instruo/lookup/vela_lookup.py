#!/usr/bin/env python3
"""
vela-lookup (Instruo): offline CVE, known-exploited and ATT&CK lookups.

Build the database once while online (at home, or into the offline bundle),
then copy it to the station or vela-01. Lookups never touch the network.

  python3 vela_lookup.py build OUT.sqlite3 [--kev FILE|URL] [--attack FILE|URL]
                                           [--cves DIR_OR_ZIP] [--fetch-kev-cves]
  python3 vela_lookup.py query OUT.sqlite3 CVE-2021-44228
  python3 vela_lookup.py query OUT.sqlite3 T1046
  python3 vela_lookup.py query OUT.sqlite3 "log4j"

Sources (official publishers, all on GitHub):
  CISA Known Exploited Vulnerabilities  github.com/cisagov/kev-data
  MITRE ATT&CK (Enterprise, STIX)       github.com/mitre/cti
  CVE records (CVE JSON 5)              github.com/CVEProject/cvelistV5

Python standard library only. Pi 5 cost: a few MB of RAM per query; the
database is about 60 MB with ATT&CK + KEV + the KEV CVE records.
"""
import argparse
import io
import json
import os
import re
import sqlite3
import sys
import time
import urllib.request
import zipfile

KEV_URL = "https://raw.githubusercontent.com/cisagov/kev-data/main/known_exploited_vulnerabilities.json"
ATTACK_URL = "https://raw.githubusercontent.com/mitre/cti/master/enterprise-attack/enterprise-attack.json"
CVE_URL = "https://raw.githubusercontent.com/CVEProject/cvelistV5/main/cves/{year}/{bucket}xxx/{cve}.json"
CVE_RE = re.compile(r"^CVE-\d{4}-\d{4,}$", re.I)
TECH_RE = re.compile(r"^T\d{4}(\.\d{3})?$", re.I)

SCHEMA = """
CREATE TABLE IF NOT EXISTS meta(key TEXT PRIMARY KEY, value TEXT);
CREATE TABLE IF NOT EXISTS cves(id TEXT PRIMARY KEY, published TEXT, title TEXT, description TEXT,
    cvss REAL, severity TEXT, vendor TEXT, product TEXT, cwe TEXT, refs TEXT);
CREATE TABLE IF NOT EXISTS kev(id TEXT PRIMARY KEY, vendor TEXT, product TEXT, name TEXT, added TEXT,
    description TEXT, action TEXT, due TEXT, ransomware TEXT);
CREATE TABLE IF NOT EXISTS techniques(id TEXT PRIMARY KEY, name TEXT, tactics TEXT, description TEXT,
    detection TEXT, url TEXT, platforms TEXT);
"""


def _open(src):
    if re.match(r"^https?://", src):
        req = urllib.request.Request(src, headers={"User-Agent": "vela-lookup"})
        with urllib.request.urlopen(req, timeout=120) as r:
            return r.read()
    with open(src, "rb") as f:
        return f.read()


def _first_sentence(text, limit=600):
    text = re.sub(r"\(Citation:[^)]*\)", "", text or "").strip()
    return text if len(text) <= limit else text[:limit].rsplit(" ", 1)[0] + "…"


# ------------------------------------------------------------------ importers
def import_kev(db, raw):
    d = json.loads(raw)
    rows = [(v["cveID"].upper(), v.get("vendorProject", ""), v.get("product", ""), v.get("vulnerabilityName", ""),
             v.get("dateAdded", ""), v.get("shortDescription", ""), v.get("requiredAction", ""), v.get("dueDate", ""),
             v.get("knownRansomwareCampaignUse", "")) for v in d.get("vulnerabilities", [])]
    db.executemany("INSERT OR REPLACE INTO kev VALUES(?,?,?,?,?,?,?,?,?)", rows)
    db.execute("INSERT OR REPLACE INTO meta VALUES('kev_version', ?)", (d.get("catalogVersion", ""),))
    return len(rows)


def import_attack(db, raw):
    d = json.loads(raw)
    n = 0
    for o in d.get("objects", []):
        if o.get("type") != "attack-pattern" or o.get("revoked") or o.get("x_mitre_deprecated"):
            continue
        ext = next((r for r in o.get("external_references", []) if r.get("source_name") == "mitre-attack"), None)
        if not ext or not ext.get("external_id", "").startswith("T"):
            continue
        tactics = ",".join(p["phase_name"] for p in o.get("kill_chain_phases", []) if p.get("kill_chain_name") == "mitre-attack")
        db.execute("INSERT OR REPLACE INTO techniques VALUES(?,?,?,?,?,?,?)", (
            ext["external_id"], o.get("name", ""), tactics, _first_sentence(o.get("description", "")),
            _first_sentence(o.get("x_mitre_detection", "")), ext.get("url", ""), ",".join(o.get("x_mitre_platforms", []))))
        n += 1
    ver = next((o.get("x_mitre_version") for o in d.get("objects", []) if o.get("type") == "x-mitre-collection"), "")
    db.execute("INSERT OR REPLACE INTO meta VALUES('attack_version', ?)", (ver or "",))
    return n


def parse_cve(rec):
    """One CVE JSON 5 record -> row tuple, or None."""
    meta = rec.get("cveMetadata", {})
    cid = meta.get("cveId", "").upper()
    if not CVE_RE.match(cid) or meta.get("state") == "REJECTED":
        return None
    cna = rec.get("containers", {}).get("cna", {})
    desc = next((x.get("value", "") for x in cna.get("descriptions", []) if x.get("lang", "").startswith("en")), "")
    cvss, sev = None, ""
    for m in cna.get("metrics", []) + [m for a in rec.get("containers", {}).get("adp", []) for m in a.get("metrics", [])]:
        for k in ("cvssV4_0", "cvssV3_1", "cvssV3_0"):
            if k in m and cvss is None:
                cvss, sev = m[k].get("baseScore"), m[k].get("baseSeverity", "")
    aff = (cna.get("affected") or [{}])[0]
    cwe = ""
    for pt in cna.get("problemTypes", []):
        for dsc in pt.get("descriptions", []):
            cwe = cwe or dsc.get("cweId", "")
    refs = [r.get("url") for r in cna.get("references", [])][:8]
    return (cid, meta.get("datePublished", "")[:10], cna.get("title", ""), desc[:4000], cvss, sev,
            aff.get("vendor", ""), aff.get("product", ""), cwe, json.dumps(refs))


def import_cves(db, src):
    """A cvelistV5 folder, or its release zip."""
    n = 0
    def add(raw):
        nonlocal n
        try:
            row = parse_cve(json.loads(raw))
        except ValueError:
            return
        if row:
            db.execute("INSERT OR REPLACE INTO cves VALUES(?,?,?,?,?,?,?,?,?,?)", row)
            n += 1
    if zipfile.is_zipfile(src):
        with zipfile.ZipFile(src) as z:
            for name in z.namelist():
                if name.endswith(".json") and os.path.basename(name).upper().startswith("CVE-"):
                    data = z.read(name)
                    if zipfile.is_zipfile(io.BytesIO(data)):
                        continue
                    add(data)
    else:
        for root, _, files in os.walk(src):
            for f in files:
                if f.upper().startswith("CVE-") and f.endswith(".json"):
                    with open(os.path.join(root, f), "rb") as fh:
                        add(fh.read())
    return n


def fetch_kev_cves(db, delay=0.05):
    ids = [r[0] for r in db.execute("SELECT id FROM kev WHERE id NOT IN (SELECT id FROM cves)")]
    n = 0
    for cid in ids:
        year, num = cid.split("-")[1], cid.split("-")[2]
        url = CVE_URL.format(year=year, bucket=num[:-3] or "0", cve=cid.upper())
        try:
            row = parse_cve(json.loads(_open(url)))
        except Exception:
            continue
        if row:
            db.execute("INSERT OR REPLACE INTO cves VALUES(?,?,?,?,?,?,?,?,?,?)", row)
            n += 1
        time.sleep(delay)
    return n


def build(out, kev=None, attack=None, cves=None, fetch=False):
    db = sqlite3.connect(out)
    db.executescript(SCHEMA)
    counts = {}
    if kev:
        counts["kev"] = import_kev(db, _open(kev))
    if attack:
        counts["techniques"] = import_attack(db, _open(attack))
    if cves:
        counts["cves"] = import_cves(db, cves)
    if fetch:
        counts["kev_cves_fetched"] = fetch_kev_cves(db)
    db.execute("INSERT OR REPLACE INTO meta VALUES('built', ?)", (time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),))
    db.commit()
    db.close()
    return counts


# ------------------------------------------------------------------ queries
class Lookup:
    def __init__(self, path):
        self.path = path
        self.db = sqlite3.connect("file:%s?mode=ro" % path, uri=True, check_same_thread=False)

    def meta(self):
        m = dict(self.db.execute("SELECT key, value FROM meta"))
        for t in ("cves", "kev", "techniques"):
            m[t] = self.db.execute("SELECT COUNT(*) FROM %s" % t).fetchone()[0]
        return m

    def _row(self, table, key):
        cur = self.db.execute("SELECT * FROM %s WHERE id=?" % table, (key,))
        r = cur.fetchone()
        return dict(zip([c[0] for c in cur.description], r)) if r else None

    def cve(self, cid):
        cid = cid.upper()
        c, k = self._row("cves", cid), self._row("kev", cid)
        if not c and not k:
            return None
        out = {"type": "cve", "id": cid, "record": c, "kev": k, "exploited": bool(k)}
        if c and c.get("refs"):
            c["refs"] = json.loads(c["refs"])
        out["plain"] = plain_cve(out)
        return out

    def technique(self, tid):
        t = self._row("techniques", tid.upper())
        if not t:
            return None
        t["tactics"] = [x for x in t["tactics"].split(",") if x]
        return {"type": "technique", "id": t["id"], "record": t}

    def search(self, q, limit=20):
        q = q.strip()
        if CVE_RE.match(q):
            hit = self.cve(q)
            return [hit] if hit else []
        if TECH_RE.match(q):
            hit = self.technique(q)
            return [hit] if hit else []
        like = "%" + q.replace("%", "") + "%"
        out = [{"type": "technique", "id": r[0], "title": r[1]} for r in self.db.execute(
            "SELECT id, name FROM techniques WHERE name LIKE ? OR id LIKE ? ORDER BY id LIMIT ?", (like, like, limit))]
        out += [{"type": "cve", "id": r[0], "title": "%s %s: %s" % (r[1], r[2], r[3]), "exploited": True} for r in self.db.execute(
            "SELECT id, vendor, product, name FROM kev WHERE vendor LIKE ? OR product LIKE ? OR name LIKE ? ORDER BY added DESC LIMIT ?",
            (like, like, like, limit))]
        seen = {o["id"] for o in out}
        out += [{"type": "cve", "id": r[0], "title": r[1] or (r[2] or "")[:120], "exploited": False} for r in self.db.execute(
            "SELECT id, title, description FROM cves WHERE title LIKE ? OR product LIKE ? OR vendor LIKE ? ORDER BY published DESC LIMIT ?",
            (like, like, like, limit)) if r[0] not in seen]
        return out[:limit]


def plain_cve(hit):
    """One-paragraph plain-language summary for students."""
    c, k = hit.get("record") or {}, hit.get("kev") or {}
    parts = []
    what = k.get("name") or c.get("title") or ""
    if what:
        parts.append("%s." % what.rstrip("."))
    if c.get("cvss") is not None:
        parts.append("Severity score %.1f out of 10 (%s)." % (c["cvss"], (c.get("severity") or "").lower() or "unrated"))
    if k:
        parts.append("Attackers are known to use it: CISA added it to the Known Exploited Vulnerabilities list on %s." % k.get("added", "?"))
        if k.get("ransomware") == "Known":
            parts.append("It has been used in ransomware campaigns.")
        if k.get("action"):
            parts.append("Recommended action: %s" % k["action"])
    else:
        parts.append("Not on the CISA known-exploited list (as of this database).")
    return " ".join(parts)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    b = sub.add_parser("build")
    b.add_argument("out")
    b.add_argument("--kev", nargs="?", const=KEV_URL)
    b.add_argument("--attack", nargs="?", const=ATTACK_URL)
    b.add_argument("--cves")
    b.add_argument("--fetch-kev-cves", action="store_true")
    q = sub.add_parser("query")
    q.add_argument("db")
    q.add_argument("text")
    a = ap.parse_args(argv)
    if a.cmd == "build":
        print(json.dumps(build(a.out, a.kev, a.attack, a.cves, a.fetch_kev_cves)))
    else:
        print(json.dumps(Lookup(a.db).search(a.text), indent=2))


if __name__ == "__main__":
    main()
