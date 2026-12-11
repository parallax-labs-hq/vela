# Vela specification

- **Spec version:** 0.1 (Phase 0A draft)
- **Owner:** Parallax Labs
- **Status:** Draft. Decisions marked *open* are not yet made.

---

## 1. Vision

Vela is a Security Operations Center (SOC) teaching platform. Students monitor
and defend real and sandboxed networks, using the same workflow a real SOC
uses: alerts come in, analysts triage them, open cases, map activity to MITRE
ATT&CK, and respond.

Vela is built for AP Networking and AP Cybersecurity classrooms, but it is an
independent open-source tool. Classes adopt it the way they adopt any outside
open-source tool. Lessons that *use* Vela live outside this repo.

**Name:** the Vela satellites (1960s) were built to detect nuclear tests and,
while watching for threats, discovered gamma-ray bursts. Detection that finds
the unexpected.

## 2. Hard rules

These are non-negotiable. Any design, code or document that conflicts with them
is wrong, regardless of convenience.

1. **LIVE mode monitors only the lab network Parallax Labs controls**, never
   the district or school network.
2. **RED tooling can never reach anything outside the sandbox.** The sandbox
   network has no route to the lab AP, the uplink or the school network. This
   is enforced by architecture (network isolation, firewall default-deny), not
   by a UI setting.
3. **No LIVE data in any repo:** no pcaps, logs, IP/MAC addresses, hostnames
   from real networks, or student names. Enforced with `.gitignore` and
   described in `CLAUDE.md`.
4. **Authorized use only.** The README states that Vela is for authorized
   educational networks only and users must have permission to monitor.
5. **Classroom authorization.** Classroom use requires admin sign-off for LIVE
   monitoring and a student acceptable-use agreement (RED only inside the
   sandbox). This is documentation, not code: see
   [docs/classroom-use.md](docs/classroom-use.md).

## 3. Modes

Two modes, one data model. The dashboard, alert queue and case workflow are the
same in both; only the event source differs. **Every event is tagged with its
mode.**

| | TEST | LIVE |
|---|---|---|
| Purpose | Practice in a safe sandbox | Watch the real lab network |
| Event sources | Scenario engine, pcap replay, attacker/victim containers on an isolated network | Real sensors on the lab network the station is attached to |
| RED team | Allowed | **Never** |
| Look | `TEST · SANDBOX` banner + dashed rule under the top bar | `LIVE` + pulsing dot + solid rule |
| Config | `VELA_MODE=TEST` | `VELA_MODE=LIVE` |

## 4. Roles

Roles are **permissions within one app**, not separate apps.

| Role | Can do | Modes |
|---|---|---|
| BLUE | Detect, triage, open and work cases, respond | TEST, LIVE |
| RED | Run attacks against sandbox targets, pursue objectives | **TEST only** |
| PURPLE | Joint exercises, detection-gap analysis, rule tuning | TEST, LIVE |
| Teacher | Manage stations, scenarios, assignments, grading; switch modes | TEST, LIVE |

## 5. Architecture principles

1. **Assemble the sensors, build the experience.** Use proven open-source tools
   for capture and detection:
   - **Suricata**: signature-based IDS alerts
   - **Zeek**: protocol and connection logs
   - **nftables**: firewalling and sandbox isolation
   - **Vector** or **Fluent Bit**: log shipping (choice *open*)

   The custom build is the teaching layer: dashboard, alert explanations,
   cases, ATT&CK mapping, scenarios and grading.
2. **Built to expand from day one.**
   - Versioned event schema (section 6).
   - **Pluggable sensors:** each sensor is an adapter that emits schema events.
     Adding a sensor never changes the dashboard.
   - **Roles as permissions** (section 4).
   - **Scenarios as data files** (`scenarios/NNN-kebab-name.yaml`), not code.
3. **Respect the Pi.** Raspberry Pi 5 stations have limited CPU, RAM, storage
   and thermal headroom. Every technical decision states its resource cost.
4. **Isolation by architecture.** The sandbox is a separate network
   namespace/bridge with no route out. Safety never depends on a UI toggle.
5. **Offline-friendly.** Classrooms can lose internet. Fonts, rules and assets
   are local to the station.

### The three layers (named 2026-12-11)

Vela has three layers. These names, and "Vela", are **fixed**:

| Layer | Name | Latin | What it is |
|---|---|---|---|
| Presentation | **Revelo** | "I unveil" | The screens: views made of dockable modules, one view per monitor (`ui/`) |
| Monitoring | **Detego** | "I uncover" (root of *detect*) | Sensors, shipper and event store on each station; athena aggregates |
| Toolkit | **Instruo** | "I equip" (root of *instrument*) | Tools an admin switches on or off (targets, RED tools, lookups, scoreboard) |

**Every other name is a default a lab can rename** in the UI: views, modules
and devices (including the Argo names). Defaults still follow the naming
conventions and are proposed for approval.

### Hardware and topology (ADR 0001, accepted)

Decision record: [docs/decisions/0001-hardware-topology.md](docs/decisions/0001-hardware-topology.md).
End-state tools: [docs/tools-inventory.md](docs/tools-inventory.md).
Equipment list for rebuilding the lab: [docs/reference-lab.md](docs/reference-lab.md).

- **Hybrid topology.** Each station is a complete small SOC; a class server,
  when present, aggregates events and runs the heavy tools.
- **Stations:** Raspberry Pi 5 **8 GB**, Raspberry Pi OS (Trixie) with
  Docker, Active Cooler, NVMe via M.2 HAT+.
- The onboard radio hosts the lab access point (LIVE capture here only). A USB
  radio is the uplink when a station runs standalone.
- **Sandbox:** separate network namespace, no route and no bridge off the
  station; nftables on the station as a second layer.
- **Class server:** a spare desktop. Minimum 4 cores/16 GB/500 GB SSD;
  recommended 8 cores/32 GB/1 TB NVMe + HDD, two NICs.
- **MikroTik** is the class network backbone (lab segment, VLANs, firewall,
  uplink, mirror port), provisioned by RouterOS scripts in the repo.
- **Device names (the Argo scheme, approved 2026-12-11).** Vela is the sail
  of the ship Argo, so the lab is its crew. Hostnames lowercase, display
  names uppercase:
  - Router + switch (twins): `castor` + `pollux`
  - Class server: `athena`
  - Wi-Fi AP: `aeolus`
  - Stations: `argus-01`, `argus-02`, ... (the hundred-eyed watchman; each
    station is one of his eyes)
- Benchmarks in ADR 0001 confirm the station budget (*open*).

### Containers (naming)

Containers follow `vela-<component>`, e.g. `vela-sensor`, `vela-ui`. The full
component list is decided in Phase 0B/1.

## 6. Event schema principle

- Based on an existing standard: **Elastic Common Schema (ECS)** is the
  candidate (*open*, confirm in Phase 1).
- **Versioned.** Every event carries the schema version it was written with.
- **Every event carries its mode and source.** Proposed Vela-specific fields,
  kept in their own namespace so they never collide with ECS:

| Field | Example | Meaning |
|---|---|---|
| `vela.schema_version` | `0.1.0` | Vela event schema version |
| `vela.mode` | `TEST` / `LIVE` | Which mode produced the event |
| `vela.source` | `suricata`, `zeek`, `scenario`, `pcap-replay` | Which sensor/adapter produced it |
| `vela.station` | `VEGA` | Station that produced it (name *open*) |
| `vela.scenario_id` | `001-snapgram-port-scan` | TEST only |

Standard ECS fields (`@timestamp`, `event.*`, `source.*`, `destination.*`,
`network.*`, `rule.*`, `threat.*` for ATT&CK) carry the rest.

## 7. Scenarios

- Data files named `NNN-kebab-name.yaml`, e.g. `001-snapgram-port-scan.yaml`.
- Fictional organizations: **Snapgram** (tech company) and **WorstBuy** (store).
- Scenario format is designed in Phase 3.

## 8. Brand summary

Full guide: [docs/brand.md](docs/brand.md).

- Palette: Cyan `#22d3ee` → Purple `#a78bfa` → Magenta `#f472d0` on Night
  `#0f1020`. Gradient always runs cyan → purple → magenta.
- Teams: BLUE = cyan + shield, PURPLE = purple + loop arrows, RED = magenta +
  target. **Never color alone.**
- Severity: separate warm scale (slate → amber → orange → coral red).
- TEST = `TEST · SANDBOX` banner + dashed rule under the top bar. LIVE = pulsing dot + solid rule. (No frame around the workspace: it wastes screen space.)
- Fonts: Space Grotesk, Atkinson Hyperlegible, JetBrains Mono.

## 9. Roadmap

| Phase | Focus |
|---|---|
| 0A | Repo foundations and startup files *(this phase)* |
| **0B** | **Hardware and topology decision → ADR 0001** |
| 1 | Foundation: one Pi in LIVE mode, Suricata alerts → pipeline → simple dashboard |
| 2 | BLUE core: alert queue, triage, cases, ATT&CK mapping, plain-language explanations |
| 3 | TEST sandbox: isolated network, pcap replay, first scenario files |
| 4 | RED team: attacker containers, objectives |
| 5 | PURPLE: joint exercises, detection-gap reports, rule tuning |
| 6 | Classroom: multiple stations, teacher console, assignments, grading |
| Later | Automated response, threat intel, host monitoring, Proto integration |

### Phase 0B in detail: hardware and topology

**Goal:** choose the station topology and record it as
`docs/decisions/0001-hardware-topology.md`.

**Options to compare:**

- **A. Self-contained Pi.** Each Pi runs sensors, pipeline, storage and
  dashboard.
- **B. Pi sensors + class server.** Pis capture and run sensors; a class
  server stores events and serves the dashboard.
- **C. Hybrid.** Pis run a light local dashboard; a class server aggregates
  when present.

**Questions to answer:**

- Can a Pi 5 run Suricata (with a realistic ruleset) and Zeek together at lab
  traffic levels? CPU, RAM, temperature, dropped packets.
- Storage: microSD vs NVMe; log volume per class period; retention.
- Network layout: lab AP, uplink, sandbox bridge; where nftables rules live;
  how hard rule 2 is enforced.
- Where does the MikroTik gear fit (mirror/SPAN port, uplink, separate lab)?
- Station naming scheme.
- Bill of materials per station and per class.

**Benchmarks to run (plan only in Phase 0B; record results in the ADR):**

- Suricata alone, Zeek alone, both together, at idle and under replayed traffic.
- Memory headroom with the dashboard running.
- Sustained thermals with the official cooler.

**Outputs:** ADR 0001, updated SPEC sections 5 and 10, handoff for Phase 1.

### Later phases (outline)

- **Phase 1:** one Pi in LIVE mode; Suricata → shipper → event store → minimal
  dashboard; schema v0.1; mode banner.
- **Phase 2:** alert queue, triage states, cases, ATT&CK mapping,
  plain-language explanations.
- **Phase 3:** isolated sandbox network, pcap replay, scenario file format,
  first Snapgram/WorstBuy scenarios.
- **Phase 4:** attacker/victim containers, RED objectives, isolation tests.
- **Phase 5:** PURPLE exercises, detection-gap reports, rule tuning.
- **Phase 6:** multiple stations, teacher console, assignments, grading.

## 10. Open questions

| # | Question | Phase |
|---|---|---|
| 1 | ~~Topology~~ **Answered:** hybrid (ADR 0001) | 0B |
| 2 | Can a Pi 5 run Suricata + Zeek together at lab load? Plan in ADR 0001; run benchmarks on real hardware | 0B → 1 |
| 3 | ~~Station naming scheme~~ **Answered:** the Argo scheme (section 5) | 0B |
| 4 | ~~Role of MikroTik gear~~ **Answered:** class network backbone (ADR 0001) | 0B |
| 5 | Log shipper: Vector or Fluent Bit? | 1 |
| 6 | Event store and dashboard stack | 1 |
| 7 | Confirm ECS as the schema base; finalize `vela.*` fields | 1 |
| 8 | Exact severity hex values (contrast-checked) | 1 |
| 9 | Scenario file format | 3 |
| 10 | Student acceptable-use agreement full text | before LIVE classroom use |
| 11 | Proto kernel integration as AI-assisted detection helpers | Later |
| 12 | ~~Full end-state tools inventory for Vela~~ **Answered in Phase 0B:** [docs/tools-inventory.md](docs/tools-inventory.md) | 0B |
| 13 | RouterOS provisioning/troubleshooting scripts: folder and file names (deferred by parallax) | Later |
| 14 | ~~Class server name~~ **Answered:** `athena` (section 5) | 0B |
| 15 | Light station event store that forwards to the server (part of Q6) | 1 |
