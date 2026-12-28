"""Unit tests for the RED sandbox (ADR 0006). Offline: no Docker, no root.

Checks that keep the hard rules honest in the repo:
 - the mission catalog is a fixed, safe list (only the allowed tools; no shell);
 - the dashboard panel's mission list matches the catalog;
 - the compose file keeps the sandbox sealed (internal network, no host address,
   no privileges);
 - the fence drops traffic in both directions, including ARP;
 - the attacker image installs only the allowed tools and runs as a normal user.

Run: python3 -m unittest discover -s tests
"""
import json
import os
import re
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

ALLOWED_TOOLS = {"nmap", "hydra", "sqlmap", "ffuf", "curl"}
# The runner wraps missions in "timeout N <argv>"; the first argv token is the tool.
NET = "203.0.113.0/28"


def read(*parts):
    with open(os.path.join(ROOT, *parts)) as f:
        return f.read()


class MissionCatalog(unittest.TestCase):
    def setUp(self):
        self.doc = json.loads(read("sandbox", "missions.json"))
        self.missions = self.doc["missions"]

    def test_every_mission_has_the_fields(self):
        ids = set()
        for m in self.missions:
            for k in ("id", "title", "tool", "learn", "technique", "target", "argv"):
                self.assertIn(k, m, "mission missing %s: %r" % (k, m.get("id")))
            self.assertNotIn(m["id"], ids, "duplicate id %s" % m["id"])
            ids.add(m["id"])

    def test_only_allowed_tools(self):
        for m in self.missions:
            self.assertIn(m["tool"], ALLOWED_TOOLS, "tool not allowed by ADR 0006: %s" % m["tool"])
            self.assertEqual(m["argv"][0], m["tool"], "argv[0] must be the tool itself: %r" % m["id"])

    def test_argv_has_no_shell_or_redirection(self):
        # The runner passes argv straight to docker exec (no shell), so the one
        # '&' in Hydra's POST-form spec is literal and safe. Guard anyway against
        # operators that would start a new command if a shell ever crept in.
        bad = [";", "`", "$(", "\n", "&&", "||", "|"]
        for m in self.missions:
            for tok in m["argv"]:
                self.assertIsInstance(tok, str)
                for b in bad:
                    self.assertNotIn(b, tok, "shell metacharacter %r in %s argv" % (b, m["id"]))

    def test_targets_stay_in_the_sandbox(self):
        # A mission target is the practice name or an address inside the sandbox range.
        import ipaddress
        net = ipaddress.ip_network(NET)
        allowed_names = {"leftcoastboardshop.example", NET}
        for m in self.missions:
            t = m["target"]
            if t in allowed_names:
                continue
            try:
                self.assertIn(ipaddress.ip_address(t), net, "target outside sandbox: %s" % t)
            except ValueError:
                self.fail("mission %s target is neither the practice name nor a sandbox address: %s" % (m["id"], t))

    def test_no_external_hosts_in_argv(self):
        # Every argv is built from the mission's target (or the TARGET token) and
        # literals; no other IP/host may appear. Only the sandbox range and
        # .example may show up literally.
        ipish = re.compile(r"\b\d{1,3}(?:\.\d{1,3}){3}\b")
        for m in self.missions:
            for tok in m["argv"]:
                for found in ipish.findall(tok):
                    self.assertTrue(found.startswith("203.0.113."),
                                    "non-sandbox address %s in %s argv" % (found, m["id"]))
                if "://" in tok or "." in tok:
                    self.assertNotRegex(tok, r"https?://(?!TARGET|leftcoastboardshop\.example)",
                                        "unexpected URL host in %s: %s" % (m["id"], tok))


class PanelMatchesCatalog(unittest.TestCase):
    def test_panel_lists_the_same_missions(self):
        catalog = json.loads(read("sandbox", "missions.json"))
        cat_ids = [m["id"] for m in catalog["missions"]]
        js = read("ui", "panels", "missions-panel.js")
        panel_ids = re.findall(r'id:\s*"([a-z-]+)"', js)
        self.assertEqual(sorted(cat_ids), sorted(panel_ids),
                         "ui/panels/missions-panel.js must list the same missions as sandbox/missions.json")
        # and the tools shown must be the catalog's tools
        for m in catalog["missions"]:
            self.assertRegex(js, re.escape('id: "%s"' % m["id"]) + r'[^\n]*tool:\s*"%s"' % m["tool"],
                             "panel tool for %s does not match the catalog" % m["id"])


class ComposeIsSealed(unittest.TestCase):
    def setUp(self):
        self.c = read("deploy", "sandbox", "compose.yaml")

    def test_network_is_internal_with_no_host_address(self):
        self.assertIn("internal: true", self.c)
        self.assertIn("com.docker.network.bridge.name: vela-sbx0", self.c)
        self.assertIn('com.docker.network.bridge.inhibit_ipv4: "true"', self.c)
        self.assertIn('com.docker.network.bridge.enable_ip_masquerade: "false"', self.c)
        self.assertIn("subnet: 203.0.113.0/28", self.c)

    def test_containers_have_no_privileges(self):
        self.assertIn("cap_drop: [ALL]", self.c)
        self.assertIn("read_only: true", self.c)
        self.assertIn("no-new-privileges:true", self.c)
        # nothing restarts by itself: the watchdog must be the one to bring it back
        self.assertIn('restart: "no"', self.c)
        self.assertNotIn("restart: unless-stopped", self.c)
        self.assertNotIn("restart: always", self.c)

    def test_no_capabilities_are_added_back(self):
        # The real sandbox adds no NET_RAW etc. (the prototype did; ADR 0006 removed it).
        self.assertNotIn("cap_add", self.c)


class FenceDropsBothWays(unittest.TestCase):
    def setUp(self):
        self.f = read("sandbox", "fence", "vela-fence.nft")

    def test_drops_to_from_and_through_the_host(self):
        self.assertIn("table inet vela_fence", self.f)
        # input (to the host), output (from the host), forward (through the host)
        self.assertIn("hook input", self.f)
        self.assertIn("hook output", self.f)
        self.assertIn("hook forward", self.f)
        # sandbox-to-sandbox is allowed; everything else on the bridge is dropped
        self.assertIn('iifname "vela-sbx0" oifname "vela-sbx0" accept', self.f)
        self.assertGreaterEqual(self.f.count('iifname "vela-sbx*" counter drop'), 2)
        self.assertGreaterEqual(self.f.count('oifname "vela-sbx*" counter drop'), 2)

    def test_drops_arp_too(self):
        self.assertIn("table arp vela_fence", self.f)


class AttackerImage(unittest.TestCase):
    def test_installs_only_allowed_tools_and_runs_unprivileged(self):
        d = read("sandbox", "attacker", "Dockerfile")
        installed = set(re.findall(r"\b(nmap|hydra|sqlmap|ffuf|curl|metasploit|msfconsole)\b", d))
        self.assertTrue(installed <= (ALLOWED_TOOLS | {"curl"}), "unexpected tool in attacker image: %s" % installed)
        self.assertNotIn("metasploit", d.lower(), "Metasploit is not allowed for now (ADR 0006)")
        self.assertIn("USER red", d, "the attacker image must run as a normal user, not root")

    def test_target_runs_unprivileged(self):
        d = read("sandbox", "target", "Dockerfile")
        self.assertIn("USER leftcoast", d)


if __name__ == "__main__":
    unittest.main()
