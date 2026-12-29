# Vela tools inventory (end state)

Every tool the finished Vela includes, what it costs to run, where it runs,
and which phase adds it. This answers SPEC.md open question 12. The Phase 0B
topology decision (ADR 0001) must fit this list, not just Phase 1.

> **Status: draft, Phase 0B.** Resource numbers are planning estimates from
> vendor docs and published reports (sources at the end). Phase 0B benchmarks
> on a real Raspberry Pi 5 replace them; results go in ADR 0001.
> Container names (`vela-<component>`) are not assigned here. They are
> proposed and approved in Phase 1.

## 1. Scope (parallax, Phase 0B)

The finished Vela includes everything in SPEC.md section 5 and the roadmap,
plus:

- **CVE lookups**: look up vulnerabilities from inside an alert or case.
- **Broad integration**: any open-source tool, library or repo that adds
  teaching value can plug in, including **new tools Parallax Labs builds**.

Because the list is open-ended, section 3 defines how a tool gets in, and
section 4 lists the tools known today.

## 2. Where a tool can run

| Tier | What it is | Examples |
|---|---|---|
| **Sensor** | The Raspberry Pi 5 sensor in each lab | sensors, shipper, sandbox |
| **Class server** | One stronger machine per classroom (topology *open*, ADR 0001) | heavy search, CVE mirror, scoreboard |
| **Client** | The student's or teacher's own device, nothing installed on Vela | Wireshark, browser tools |

A tool marked **server** is too heavy for a Pi alongside the sensors, or only
makes sense once per class.

## 3. Integration rules (how any tool gets in)

Every integration is an **adapter** with one job, so the dashboard never
changes when a tool is added (SPEC section 5, principle 2).

| Adapter type | Does what | Example |
|---|---|---|
| Sensor | Turns tool output into schema events | Suricata, Zeek, honeypots |
| Enrichment | Adds context to an event or case | CVE lookup, ATT&CK, KEV |
| Exercise | Adds something students attack, defend or score | targets, RED tools, CTF |
| Export | Sends Vela data out in a standard format | Sigma rules, CSV for grading |

**Admission checklist** for any new tool, ours or third-party:

1. Open-source license that does not require Vela itself to be open source
   (Vela is not under MIT since 2026-12-29; see `LICENSE`). Running a tool as a
   separate container or program is fine for copyleft tools such as AGPL; we
   do not copy their code into Vela.
2. Runs on **ARM64** if it lives on the sensor; otherwise marked server.
3. **Works offline** once installed (SPEC principle 5), or degrades cleanly.
4. Obeys the hard rules. RED tools live **only** in the sandbox.
5. States its Pi 5 cost: CPU, RAM, storage, thermals.
6. Has a teaching purpose a lesson can name.

## 4. Inventory

Cost columns are estimates for a Pi 5 at lab traffic levels (a handful of
devices on the sensor's own AP). "—" means negligible.

### 4.1 Capture and detection (sensors)

| Tool | Purpose | CPU | RAM | Storage | Runs on | Phase |
|---|---|---|---|---|---|---|
| Suricata 8 + ET Open rules | Signature IDS alerts | 1–2 cores | 1–1.5 GB | rules ~50 MB; alerts small | sensor | 1 |
| Zeek | Connection and protocol logs | ~1 core | 0.5–1 GB | largest log source; needs rotation | sensor | 2 (*open*: 1 or 2) |
| nftables | Lab firewall and sandbox isolation | — | — | — | sensor | 1 (LIVE), 3 (sandbox) |
| tcpdump / tshark | Short captures for teaching | — | — | pcaps, sandbox only kept | sensor | 1 |
| OpenCanary | Light honeypot (fake services) | — | ~100 MB | small | sensor | 4 |
| Cowrie | SSH/Telnet honeypot, records attacker sessions | — | ~150 MB | small | sandbox | 4 |
| Wazuh agent / osquery | Host monitoring on sandbox victims | — | ~100 MB each | small | sandbox | Later |
| Arkime | Full packet capture with search | 1–2 cores | needs OpenSearch | very large | server | Later (*optional*) |

### 4.2 Pipeline and storage

| Tool | Purpose | CPU | RAM | Storage | Runs on | Phase |
|---|---|---|---|---|---|---|
| Vector **or** Fluent Bit | Log shipping (SPEC Q5) | low | 20–150 MB | buffer only | sensor | 1 |
| Event store (SPEC Q6) | Stores and searches events | 0.5–2 cores | 0.2 GB (SQLite/DuckDB) to 2–4 GB (OpenSearch) | per class period: measure in 0B | sensor or server | 1 |
| Wazuh indexer + manager | Full SIEM search (OpenSearch-based) | 2+ cores | 4 GB min, 16 GB recommended | ~1.5–3.7 GB per host per 90 days | server | Later |

The event store choice decides most of the topology: a light store fits the
Pi; an OpenSearch-class store does not fit next to the sensors.

### 4.3 Teaching layer (built by Parallax Labs)

| Component | Purpose | CPU | RAM | Runs on | Phase |
|---|---|---|---|---|---|
| Dashboard (SOC wall UI) | Alerts, events, mode banner | low | ~200 MB | sensor or server | 1 |
| Alert explanations | Plain-language "what happened" | — | small | with dashboard | 2 |
| Alert queue, triage, cases | SOC workflow | low | small | with dashboard | 2 |
| ATT&CK mapping | Technique for each alert (offline STIX data ~50 MB) | — | ~100 MB | with dashboard | 2 |
| Scenario engine | Runs `scenarios/NNN-*.yaml` | low | small | sensor | 3 |
| Detection-gap reports, rule tuning | PURPLE work | low | small | with dashboard | 5 |
| Teacher console | Ranges, assignments, class view | low | ~200 MB | server (or lead sensor) | 6 |
| Grading | Scores cases and objectives | low | small | server (or lead sensor) | 6 |
| Proto detection helpers | AI-assisted detection (SPEC Q11) | *open* | *open* | *open* | Later |

### 4.4 Sandbox: RED tools and targets (sandbox network only, hard rule 2)

| Tool | Purpose | CPU | RAM | Runs on | Phase |
|---|---|---|---|---|---|
| tcpreplay | Replays synthetic pcaps into the sandbox | 1 core while replaying | — | sensor | 3 |
| Scapy | Builds synthetic traffic for scenarios | low | ~100 MB | sensor | 3 |
| Attacker container (Debian 13 base, ADR 0006): nmap, hydra, sqlmap, ffuf, curl | RED objectives | bursty | 0.3–0.5 GB | sensor | 4 |
| Metasploit Framework (not allowed for now, ADR 0006) | Exploitation exercises | 1 core | ~1 GB | sensor (heavy) or server | 4 |
| OWASP Juice Shop | Vulnerable web target (ARM64 image) | low | ~300 MB | sensor | 4 |
| The Open Door (`vela-trials`) | Our command-line game, a sealed copy per student on ep-10 | low | ~27 MB per idle seat, 384 MB at most | ep-10 | 6 |
| DVWA | Vulnerable web target | low | ~200 MB | sensor | 4 |
| Atomic Red Team | Small, ATT&CK-tagged attack tests | low | small | sensor | 5 |
| MITRE Caldera | Automated adversary emulation | 1 core | ~0.5–1 GB | server | 5 |

Not usable on the Pi: Metasploitable 2/3 (x86 VMs). Use ARM64 container
targets instead.

### 4.5 Threat intel and vulnerability lookup

| Tool | Purpose | CPU | RAM | Storage | Runs on | Phase |
|---|---|---|---|---|---|---|
| MITRE ATT&CK data | Technique lookups (offline) | — | — | ~50 MB | sensor | 2 |
| CISA KEV catalog | "Is this CVE exploited in the wild?" | — | — | ~1 MB | sensor | 2 |
| FIRST EPSS scores | Exploit likelihood per CVE | — | — | ~10 MB | sensor | 2 |
| CVE records (CVE List V5 or NVD feeds, synced locally) | CVE lookups offline | low | small | several GB | server (sensor if trimmed) | 2 |
| Vulnerability-Lookup (CIRCL, AGPL) | Full CVE search and correlation UI | 1 core | 1–2 GB (Kvrocks) | tens of GB | server | Later (*optional*) |
| abuse.ch feeds (URLhaus, Feodo) | Known-bad IPs and URLs as rules | — | — | small | sensor | 2 |
| MISP | Threat-intel sharing platform | 2 cores | 4 GB+ | large | server | Later (*optional*) |

### 4.6 Investigation tools students use

| Tool | Purpose | Runs on | Phase |
|---|---|---|---|
| Wireshark | Packet analysis of **synthetic** sandbox pcaps | client | 3 |
| Zui (Brim) | Zeek logs and pcaps with search | client | 3 |
| CyberChef | Decoding and data wrangling, served locally | sensor (static files, —) | 2 |
| Sigma + pySigma | Write portable detection rules | sensor or client | 5 |
| YARA | File pattern rules | sensor | Later |

LIVE pcaps never leave the sensor and never enter a repo (hard rule 3).

### 4.7 Classroom

| Tool | Purpose | CPU | RAM | Runs on | Phase |
|---|---|---|---|---|---|
| Qwen3.5 2B on llama.cpp | AI triage helper ([ADR 0011](decisions/0011-ai-triage-helper.md), proposed) | high while it reads | about 2.7 GB (4 GB limit) | server | 6, built |
| CTFd | Scoreboard and challenges | low | about 115 MB when idle (1 GB limit) | server | 6, built |
| Class aggregation | Collects events from every sensor | 1 core | 1–4 GB | server | 6 |

## 5. What this means for the topology

Rough sensor budget if **everything sensor-side** runs on one Pi
(Option A, Phase 4 end state, before benchmarks):

| Item | RAM |
|---|---|
| OS + Docker | ~0.5 GB |
| Suricata + Zeek | 1.5–2.5 GB |
| Shipper + light event store + dashboard | 0.5–1 GB |
| Sandbox: attacker + Metasploit + two targets | 1.5–2 GB |
| **Total** | **~4–6 GB** (8 GB Pi: tight; 16 GB Pi: comfortable) |

CPU, not RAM, is the likely limit: Suricata, Zeek and a replay running
together can fill all four cores, and the Pi 5 throttles at 80–85 °C without
active cooling.

Tools marked **server** (Wazuh, Arkime, Caldera, full CVE mirror, MISP, CTFd,
class aggregation) do not fit on a sensor. So the end state needs a class
server for those tools, whichever option ADR 0001 picks for the core.

## Sources

- Suricata on Pi 5 (16 GB), developer replies on ARM64 and Suricata 8:
  [forum.suricata.io](https://forum.suricata.io/t/choosing-the-best-suricata-version-for-ai-driven-ids-on-rpi-5-16gb-ram/6242)
- Pi 5 CPU, RAM and thermal limits running Zeek-based analysis:
  [Stratosphere Slips docs](https://stratospherelinuxips.readthedocs.io/en/develop/immune/research_rpi_limitations_and_define_acceptable_performance_benchmarks.html)
- Wazuh indexer requirements (4 GB min, 16 GB recommended, ARM64 supported):
  [documentation.wazuh.com](https://documentation.wazuh.com/4.12/installation-guide/wazuh-indexer/index.html)
- Vulnerability-Lookup (Kvrocks, AGPL-3.0, self-hostable):
  [github.com/vulnerability-lookup](https://github.com/vulnerability-lookup/vulnerability-lookup)
