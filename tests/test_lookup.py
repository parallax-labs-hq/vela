"""Instruo lookup tests with tiny fixtures (no network)."""
import json
import os
import sys
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "instruo", "lookup"))
import vela_lookup as vl  # noqa: E402

KEV = {"catalogVersion": "2026.12.11", "vulnerabilities": [
    {"cveID": "CVE-2099-0001", "vendorProject": "Left Coast Boardshop", "product": "Web App", "vulnerabilityName": "Left Coast Boardshop Web App SQL Injection",
     "dateAdded": "2099-01-02", "shortDescription": "SQL injection.", "requiredAction": "Apply updates.", "dueDate": "2099-01-23",
     "knownRansomwareCampaignUse": "Known"}]}
ATTACK = {"objects": [
    {"type": "attack-pattern", "name": "Network Service Discovery", "description": "Adversaries may scan. (Citation: X)",
     "kill_chain_phases": [{"kill_chain_name": "mitre-attack", "phase_name": "discovery"}],
     "external_references": [{"source_name": "mitre-attack", "external_id": "T1046", "url": "https://attack.mitre.org/techniques/T1046"}]},
    {"type": "attack-pattern", "name": "Old", "revoked": True, "external_references": [{"source_name": "mitre-attack", "external_id": "T9999"}]}]}
CVE = {"cveMetadata": {"cveId": "CVE-2099-0001", "state": "PUBLISHED", "datePublished": "2099-01-01T00:00:00"},
       "containers": {"cna": {"title": "SQL injection in Left Coast Boardshop login", "descriptions": [{"lang": "en", "value": "A crafted login lets attackers read the database."}],
                              "metrics": [{"cvssV3_1": {"baseScore": 9.8, "baseSeverity": "CRITICAL"}}],
                              "affected": [{"vendor": "Left Coast Boardshop", "product": "Web App"}],
                              "problemTypes": [{"descriptions": [{"cweId": "CWE-89"}]}],
                              "references": [{"url": "https://leftcoastboardshop.example/advisory"}]}}}


class Lookup(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.dir = tempfile.mkdtemp()
        for name, data in (("kev.json", KEV), ("attack.json", ATTACK)):
            json.dump(data, open(os.path.join(cls.dir, name), "w"))
        os.makedirs(os.path.join(cls.dir, "cves", "2099", "0xxx"))
        json.dump(CVE, open(os.path.join(cls.dir, "cves", "2099", "0xxx", "CVE-2099-0001.json"), "w"))
        cls.db = os.path.join(cls.dir, "lookup.sqlite3")
        cls.counts = vl.build(cls.db, os.path.join(cls.dir, "kev.json"), os.path.join(cls.dir, "attack.json"), os.path.join(cls.dir, "cves"))
        cls.lk = vl.Lookup(cls.db)

    def test_build_counts_skip_revoked(self):
        self.assertEqual(self.counts, {"kev": 1, "techniques": 1, "cves": 1})

    def test_cve_merges_record_and_kev_with_plain_summary(self):
        hit = self.lk.cve("cve-2099-0001")
        self.assertTrue(hit["exploited"])
        self.assertEqual(hit["record"]["cvss"], 9.8)
        self.assertEqual(hit["record"]["cwe"], "CWE-89")
        self.assertIn("9.8 out of 10", hit["plain"])
        self.assertIn("ransomware", hit["plain"])

    def test_technique_and_text_search(self):
        t = self.lk.search("T1046")[0]
        self.assertEqual(t["record"]["tactics"], ["discovery"])
        self.assertNotIn("Citation", t["record"]["description"])
        ids = [r["id"] for r in self.lk.search("left coast")]
        self.assertEqual(ids, ["CVE-2099-0001"], "found once (KEV), not duplicated from CVE table")
        self.assertEqual(self.lk.search("CVE-2000-0000"), [])
        self.assertEqual(self.lk.meta()["kev_version"], "2026.12.11")


if __name__ == "__main__":
    unittest.main()
