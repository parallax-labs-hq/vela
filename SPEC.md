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
independent tool that is free to use for teaching. Parallax Labs keeps ownership
(parallax, 2026-12-29; replaces MIT). Classes adopt it the way they adopt any
outside tool. Lessons that *use* Vela live outside this repo.

**Name:** the Vela satellites (1960s) were built to detect nuclear tests and,
while watching for threats, discovered gamma-ray bursts. Detection that finds
the unexpected.

## 2. Hard rules

These are non-negotiable. Any design, code or document that conflicts with them
is wrong, regardless of convenience.

1. **LIVE mode monitors only networks Vela is authorized to watch:** the lab
   network Parallax Labs controls, or an **external network whose owner has
   given written permission** that names the scope, dates and a contact, with
   that scope loaded in Vela's scope file. On an external network Vela is
   **read-only** (it never changes the owner's gear) and RED tooling never
   runs there unless the network carries the Volenti mark (rule 2). **Never the district or school network** without
   written permission from district IT. *(Amended by parallax 2026-12-12; see
   [docs/external-networks.md](docs/external-networks.md).)*
2. **RED tooling can never reach anything outside the sandbox**, with one
   exception: an external network that carries the **Volenti** mark (Latin "of the willing", from *volenti non fit iniuria*; approved by parallax 2026-12-12). The
   mark means the owner signed a **written penetration-test authorization**
   naming the targets, dates and times, allowed techniques and an emergency
   contact. Even then RED reaches **only the listed targets during the listed
   window**; everything else stays blocked. By default the sandbox network has
   no route to the lab AP, the uplink or the school network. This is enforced
   by architecture (network isolation, firewall default-deny, a per-target
   allowlist for marked networks), not by a UI setting. Never the district or
   school network without district IT's written pen-test authorization.
   *(Amended by parallax 2026-12-12.)*
3. **No LIVE data in any repo:** no pcaps, logs, IP/MAC addresses, hostnames
   from real networks, or student names. Enforced with `.gitignore` and
   described in `CLAUDE.md`.
4. **Authorized use only.** The README states that Vela is for authorized
   educational networks only and users must have permission to monitor.
5. **Classroom authorization.** Classroom use requires admin sign-off for LIVE
   monitoring and a student acceptable-use agreement (RED only inside the
   sandbox or on a Volenti-marked network, under the teacher's supervision). This is documentation, not code: see
   [docs/classroom-use.md](docs/classroom-use.md).

## 3. Modes

Two modes, one data model. The dashboard, alert queue and case workflow are the
same in both; only the event source differs. **Every event is tagged with its
mode.**

| | TEST | LIVE |
|---|---|---|
| Purpose | Practice in a safe sandbox | Watch the real lab network |
| Event sources | Scenario engine, pcap replay, attacker/victim containers on an isolated network | Real sensors on the lab network the range is attached to |
| RED team | Allowed | **Never**, except on an external network with the Volenti mark (hard rule 2) |
| Look | `TEST · SANDBOX` banner + dashed rule under the top bar | `LIVE` + pulsing dot + solid rule |
| Config | `VELA_MODE=TEST` | `VELA_MODE=LIVE` |

### Planned third mode: ANIMUS (personal machine)

Approved by parallax on 2026-12-11 for after Phase 1. **Animus** is Latin for
"mind, spirit, inner self": Vela looking inward at one machine instead of
out at a network. Like TEST and LIVE, the mode name is fixed.

| | ANIMUS (personal machine) |
|---|---|
| Purpose | Diagnose and monitor **one computer**: a teacher's laptop, a home PC, a student's own machine. No lab gear needed |
| Event sources | Host telemetry only: **osquery** on Windows, macOS and Linux (chosen 2026-12-14, ADR 0005). Processes, logins, services, startup items, disk, CPU, temperature |
| Detego | A host sensor next to (or instead of) the network sensor |
| Revelo | A "this machine" view: health, recent changes, alerts for that one computer |
| Instruo | Host actions an admin or owner switches on (scan now, list startup items, export a report). **Built 2026-12-14:** Check now and host report export (ADR 0005) |
| RED team | **Never** |
| Network capture | **None.** It watches the machine itself, not the network the machine sits on (that network may be a school or home network, which Animus never captures) |
| Look | Its own banner, distinct from TEST and LIVE (to design) |
| Config | `VELA_MODE=ANIMUS` (proposed) |

Rule (parallax, 2026-12-11): **monitor only machines you own or are
authorized to monitor; a student's machine needs that student's consent**
(and a parent's where school policy requires it). Host data follows hard rule
3: it never enters a repo. Pi cost: none on the sensors; it runs on the
machine being watched (osquery is roughly 50–150 MB RAM).

## 4. Roles

Roles are **permissions within one app**, not separate apps.

| Role | Can do | Modes |
|---|---|---|
| BLUE | Detect, triage, open and work cases, respond | TEST, LIVE |
| RED | Run attacks against sandbox targets, pursue objectives | TEST; LIVE only on a Volenti-marked network (hard rule 2) |
| PURPLE | Joint exercises, detection-gap analysis, rule tuning | TEST, LIVE |
| Teacher | Manage ranges, scenarios, assignments, grading; switch modes | TEST, LIVE |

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
3. **Respect the Pi.** Raspberry Pi 5 sensors have limited CPU, RAM, storage
   and thermal headroom. Every technical decision states its resource cost.
4. **Isolation by architecture.** The sandbox is a separate network
   namespace/bridge with no route out. Safety never depends on a UI toggle.
5. **Offline-friendly.** Classrooms can lose internet. Fonts, rules and assets
   are local to the range.

### The three layers (named 2026-12-11)

Vela has three layers. These names, and "Vela", are **fixed**:

| Layer | Name | Latin | What it is |
|---|---|---|---|
| Presentation | **Revelo** | "I unveil" | The screens: views made of dockable panels, one view per monitor (`ui/`) |
| Monitoring | **Detego** | "I uncover" (root of *detect*) | Sensors, shipper and event store on each sensor; vela-01 aggregates |
| Toolkit | **Instruo** | "I equip" (root of *instrument*) | Tools an admin switches on or off (targets, RED tools, lookups, scoreboard) |

**Configuration names (approved by parallax 2026-12-12; the all-in-one build was
renamed from Minerva to Capitolium 2026-12-22):** a range is
built one of two ways.

- A **Capitolium build** is the whole Vela stack (sensor, event store and
  dashboard) on one box, a Pi or a mini PC. The name is the temple in Rome that
  held Jupiter, Juno and Minerva under one roof.
- An **Arx build** is a dedicated server that collects from sensors on
  separate boxes.

These name configurations, not devices: devices keep their role names
(the server is vela-01 in every build, Capitolium or Arx; parallax 2026-12-14. Arx is the build name, not a hostname).

**Every other name is a default a lab can rename** in the UI: views, panels
and devices. Defaults still follow the naming
conventions and are proposed for approval.

### Hardware and topology (ADR 0001, accepted)

Decision record: [docs/decisions/0001-hardware-topology.md](docs/decisions/0001-hardware-topology.md).
End-state tools: [docs/tools-inventory.md](docs/tools-inventory.md).
Equipment list for rebuilding the lab: [docs/reference-lab.md](docs/reference-lab.md).

- **Hybrid topology.** Each sensor kit is a complete small SOC; a class server,
  when present, aggregates events and runs the heavy tools.
- **Sensor kits:** Raspberry Pi 5 **8 GB**, Raspberry Pi OS (Trixie) with
  Docker, Active Cooler, NVMe via M.2 HAT+.
- The onboard radio hosts the lab access point (LIVE capture here only). A USB
  radio is the uplink when a sensor kit runs standalone.
- **Sandbox (ADR 0006, accepted 2026-12-22):** a sealed Docker network with no
  route out and no host address on its bridge, an nftables fence on the host as
  a second layer, and a check that refuses to start RED without both.
- **Class server:** a spare desktop. Minimum 4 cores/16 GB/500 GB SSD;
  recommended 8 cores/32 GB/1 TB NVMe + HDD, two NICs.
- **MikroTik** is the class network backbone (lab segment, VLANs, firewall,
  uplink, mirror port), provisioned by RouterOS scripts in the repo.
- **Naming principle (parallax, 2026-12-12).** Latin is for the **brand**
  only: Vela, the layers (Revelo, Detego, Instruo), the modes (TEST, LIVE,
  ANIMUS), the Volenti mark and the kit names. **Devices use plain industry
  role codes**, so analysts read a network map the way a real SOC does. One
  exception: the server keeps the name **vela-01** (parallax's choice).
- **Default device names (approved 2026-12-12; defaults a lab can rename).**
  Role code + a number. No underscores (not valid in hostnames, RFC 1123).

  | Default | Role |
  |---|---|
  | `vela-01` | Vela server (aggregation, heavy tools, wall display) |
  | `rtr-01` | Router (when routing is its own box) |
  | `sw-01` | Switch (when switching is its own box; mirror ports live here) |
  | `rsw-01` | One box doing both router and switch jobs (e.g. a hAP ax³ with Wi-Fi off) |
  | `ap-01` | Wireless access point |
  | `sen-N1` | Network sensor (Pi 5 running Detego + Revelo) |
  | `adm-01` | Admin console: the administrator's own computer. Never a watched endpoint |
  | `ep-01` | Endpoint: a machine being watched |

  Sensor-class devices carry a **type code in capitals**, plus a number
  only when needed; an optional second letter sub-categorizes (two letters
  max). Hostnames are case-insensitive, so sen-N1 and sen-n1 reach the same
  device, and some tools show lowercase.

  | Code | Type | Example |
  |---|---|---|
  | N | Network sensor (lab link or mirror port) | `sen-N1` |
  | S | Scanner / discovery | `sen-S1` |
  | H | Honeypot | `sen-H1` |
  | R | RED-team tool (sandbox, or Volenti networks only) | `sen-RT1` |

  Retired defaults (2026-12-12): castor, pollux, janus, specula, vigil-NN,
  athena, aeolus, argus-NN.
- **Range:** A range is Vela's three layers working together on one network: Detego (the sensors that watch), Revelo (the views vela-01 serves) and Instruo (the tools vela-01 provides). The Vela server, vela-01, sits at its center (in an Arx build, the citadel). (Defined by parallax 2026-12-12 under the name "station"; renamed "range" 2026-12-16, when parallax retired "station" everywhere, Q24.)
- **Sensor:** one Detego device (sen-N1 ...). The code's per-device names
  are `--role sensor`, `VELA_SENSOR`, `VELA_SENSORS`, `vela.sensor` and
  `deploy/sensor/` (renamed from "station" 2026-12-16; the old names are
  still accepted so existing installs keep working).
- Benchmarks in ADR 0001 confirm the sensor budget (*open*).

### Containers (naming)

Containers follow `vela-<component>`. Phase 1 built `vela-sensor`
(Suricata), `vela-shipper` (Vector), `vela-store` (event store + Revelo web
server, on sensors and vela-01) and `vela-replay` (TEST traffic); proposed in
[ADR 0002](docs/decisions/0002-detego-pipeline.md) and listed in
[docs/names-to-confirm.md](docs/names-to-confirm.md).

## 6. Event schema principle

- Based on an existing standard: **Elastic Common Schema (ECS)**. Proposed
  v0.1.0 in [docs/event-schema.md](docs/event-schema.md) (ADR 0002; parallax
  to confirm).
- **Versioned.** Every event carries the schema version it was written with.
- **Every event carries its mode and source.** Proposed Vela-specific fields,
  kept in their own namespace so they never collide with ECS:

| Field | Example | Meaning |
|---|---|---|
| `vela.schema_version` | `0.1.0` | Vela event schema version |
| `vela.mode` | `TEST` / `LIVE` | Which mode produced the event |
| `vela.source` | `suricata`, `zeek`, `scenario`, `pcap-replay` | Which sensor/adapter produced it |
| `vela.sensor` | `sen-N1` | Sensor that produced it (a renamable default; field name open, Q24) |
| `vela.scenario_id` | `001-left-coast-port-scan` | TEST only |

Standard ECS fields (`@timestamp`, `event.*`, `source.*`, `destination.*`,
`network.*`, `rule.*`, `threat.*` for ATT&CK) carry the rest.

## 7. Scenarios

- Data files named `NNN-kebab-name.yaml`, e.g. `001-left-coast-port-scan.yaml`.
- Fictional organizations: **Left Coast Boardshop** (online skate and snowboard company) and **WorstBuy** (store).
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

Status, next steps and estimated dates are kept in one place:
**[docs/roadmap.md](docs/roadmap.md)**. This table is the phase outline.

| Phase | Focus | Status (2026-12-14) |
|---|---|---|
| 0A | Repo foundations and startup files | Done 2026-12-10 |
| 0B | Hardware and topology decision → ADR 0001 | Done 2026-12-11 (benchmarks still to run) |
| 1 | Foundation: one Pi in LIVE mode, Suricata alerts → pipeline → simple dashboard | Built; Capitolium build run on a mini PC; Pi and LIVE runs pending |
| 2 | BLUE core: alert queue, triage, cases, ATT&CK mapping, plain-language explanations | Built and merged; acceptance on real gear pending |
| 3 | TEST sandbox: isolated network, pcap replay, first scenario files | Scenario 001 as a file; format (Q9) open |
| 4 | RED team: attacker containers, objectives | ADR 0006 **built 2026-12-24** (sealed network + nftables fence, start check, `vela-sandbox` mission runner, 5 tools, isolation test); isolation still to prove on real gear |
| 5 | PURPLE: joint exercises, detection-gap reports, rule tuning | Coverage report built; tuning workflow not started |
| 6 | Classroom: multiple ranges, teacher console, assignments, grading | Class coverage started; learning layer (ADR 0003) merged |
| After 1 | Animus, the personal machine mode (section 3): host sensor, "this machine" view, host actions | First slice built: ANIMUS mode and osquery host sensor (ADR 0005; osquery only, approved 2026-12-14) |
| Guides and labs | Setup guides (provision each device once, then build a Capitolium range, Reference range or Animus endpoint; [docs/range-builds.md](docs/range-builds.md)) and student labs starting with Lab 1, Hello, Vela! ([docs/student-labs.md](docs/student-labs.md)). "Lab" means student labs only (parallax 2026-12-14; the setup guides were Lab 0A, 0B, 0C) | Capitolium range done; Reference range next on real gear; Lab 1 outline |
| Classroom Wi-Fi lab | Student workstations reach Vela over a lab-only Wi-Fi network while their wired link stays on the school network (ADR 0004, proposed) | Draft design and guide |
| Later (proposed) | External networks: discover, map and monitor a network Vela did not build, with the owner's written permission ([docs/external-networks.md](docs/external-networks.md)) | Proposed |
| Later | Automated response, threat intel, Proto integration | Not started |

### Phase 0B in detail: hardware and topology

**Goal:** choose the range topology and record it as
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
- Device naming scheme.
- Bill of materials per sensor kit and per class.

**Benchmarks to run (plan only in Phase 0B; record results in the ADR):**

- Suricata alone, Zeek alone, both together, at idle and under replayed traffic.
- Memory headroom with the dashboard running.
- Sustained thermals with the official cooler.

**Outputs:** ADR 0001, updated SPEC sections 5 and 10, handoff for Phase 1.

### Later phases (outline)

- **Phase 1:** one Pi in LIVE mode; Suricata → shipper → event store → minimal
  dashboard; schema v0.1; mode banner. *Status 2026-12-11:* sensor stack
  built and tested end to end in TEST mode (ADR 0002, accepted 2026-12-16); Revelo reads
  live events; install, offline bundle, benchmark scripts and the
  [bring-up runbook](docs/runbooks/phase-1-bring-up.md) are ready. Next: run
  on a real Pi, benchmarks, then LIVE on the lab network. Zeek moves to
  Phase 2 (proposed).
- **Phase 2:** alert queue, triage states, cases, ATT&CK mapping,
  plain-language explanations. *Status 2026-12-14:* built on the `phase-2`
  branch and merged to `main` (see [handoffs/phase-2.md](handoffs/phase-2.md)).
- **Phase 3:** isolated sandbox network, pcap replay, scenario file format,
  first Left Coast Boardshop/WorstBuy scenarios.
- **Phase 4:** attacker/victim containers, RED objectives, isolation tests.
- **Phase 5:** PURPLE exercises, detection-gap reports, rule tuning.
- **Phase 6:** multiple ranges, teacher console, assignments, grading.

### Building for the future (proposed 2026-12-12)

parallax: "this first lab is small but we need to build for the future."
Two later directions, both proposals:

- **Lab kits** ([docs/range-builds.md](docs/range-builds.md)): a few pre-made
  network layouts other teachers can follow, from one solo range up to a
  segmented network, an HQ + branch pair and a wireless campus, plus a
  "mystery network" kit for practising discovery. Same range in every kit.
- **External networks** ([docs/external-networks.md](docs/external-networks.md)):
  Vela analyzes a network it did not build, with many APs and switches.
  Order: authorize and scope, discover and map (SNMP/LLDP/CDP neighbor
  tables, AP controllers, scoped Nmap), see traffic (mirror port or tap
  feeding a sensor), collect logs and flows (syslog, SNMP, NetFlow/IPFIX),
  then monitor. Read-only on the owner's gear. Hard rule 1 was amended to
  allow this on 2026-12-12 (Q17). RED runs there only if the owner signed a
  pen-test authorization and the network carries the Volenti mark (hard
  rule 2, Q22).
- **What Phase 1 keeps in mind:** devices as inventory data rather than a
  fixed layout, and a network map that draws any number of devices. No
  Phase 1 scope change.

## 10. Open questions

| # | Question | Phase |
|---|---|---|
| 1 | ~~Topology~~ **Answered:** hybrid (ADR 0001) | 0B |
| 2 | Can a Pi 5 run Suricata + Zeek together at lab load? Plan in ADR 0001; scripts and runbook ready ([phase-1-bring-up.md](docs/runbooks/phase-1-bring-up.md)); Zeek tests wait for Phase 2 (ADR 0002, accepted) | 0B → 1 |
| 3 | ~~Device naming scheme~~ **Answered:** industry role codes (section 5; replaced the Argo scheme 2026-12-12) | 0B |
| 4 | ~~Role of MikroTik gear~~ **Answered:** class network backbone (ADR 0001) | 0B |
| 5 | ~~Log shipper~~ **Answered:** Vector (ADR 0002, accepted 2026-12-16) | 1 |
| 6 | ~~Event store and dashboard stack~~ **Answered:** vela-store (SQLite) + Revelo plain HTML/JS (ADR 0002, accepted 2026-12-16) | 1 |
| 7 | Confirm ECS as the schema base; finalize `vela.*` fields. **Proposed:** [docs/event-schema.md](docs/event-schema.md) v0.1.0 | 1 |
| 8 | Exact severity hex values (contrast-checked) | 1 |
| 9 | Scenario file format | 3 |
| 10 | Student acceptable-use agreement full text | before LIVE classroom use |
| 11 | Proto kernel integration as AI-assisted detection helpers | Later |
| 12 | ~~Full end-state tools inventory for Vela~~ **Answered in Phase 0B:** [docs/tools-inventory.md](docs/tools-inventory.md) | 0B |
| 13 | RouterOS provisioning/troubleshooting scripts: folder and file names (deferred by parallax) | Later |
| 14 | ~~Class server name~~ **Answered:** `vela-01` (section 5) | 0B |
| 15 | Light sensor event store that forwards to the server (part of Q6). **Proposed:** vela-store forwards to vela-01 (ADR 0002) | 1 |
| 16 | Animus (personal machine mode): host sensor choice (osquery, Wazuh agent, Sysmon) with RAM/CPU cost; consent form wording for student machines. **Sensor answered 2026-12-14: osquery only** (ADR 0005); consent wording still open | After 1 |
| 17 | ~~Amend hard rule 1 for external networks?~~ **Answered 2026-12-12:** yes. Allowed with the owner's written permission and a scope file, read-only, no RED; district network only with district IT's written permission (section 2). RED changed the same day: allowed only with the Volenti mark (Q22) | Later |
| 18 | External networks: run under LIVE (plus an authorization record and scope file), or a fourth fixed mode with its own banner and rules? If a new mode, proposed name **Foris** (Latin "outside, out of doors", the opposite of Animus) | Later |
| 19 | Inventory and site model: devices as data (any number of APs/switches), and a proposed event field `vela.site` for which network an event came from | 2 or later |
| 20 | Lab kits: confirm or rename the proposed kit names (Statio, Turma, Castra, Domus, Insula, Via, Campus, Incognita), which kits come first, and where kit files live (proposed `kits/<name>/`) | Later |
| 21 | Sensor memory: can a Pi 5 4 GB be a kit sensor (lighter tool set) or a sensor-only node? 2 GB role? Decided by the sen-N1 4 GB benchmark | 1 |
| 22 | ~~Latin name for the pen-test mark~~ **Answered 2026-12-12:** **Volenti** (Latin "of the willing", from *volenti non fit iniuria*, "no injury is done to one who consents"; said voh-LEN-tee) | Later |
| 23 | Volenti details: who may run RED on a marked network (teacher only, or students under supervision), the authorization template, and how the per-target allowlist is loaded | Later |
| 24 | ~~Per-device "station" names in code~~ **Answered 2026-12-16:** parallax retired "station" everywhere. Per device it is now **sensor** (`--role sensor`, `VELA_SENSOR`, `VELA_SENSORS`, `vela.sensor`, `deploy/sensor/`; the old names are still accepted). The three layers together are a **range** (Claude's pick, veto-able; section 5) | 1 |
| 25 | Mirror port expansion (between endpoints; was Lab 1): rsw-01 is an RB5009 (hardware port mirroring, Marvell 88E6393X). Open: does sen-N1 take the mirror on a second port (USB Ethernet) so its main port keeps sending to vela-01? ([range-builds.md](docs/range-builds.md)). **Proposed 2026-12-14:** yes, a second port with no address (ADR 0004, classroom Wi-Fi lab) | Later |
| 26 | Sensor-only build: a sensor that forwards to vela-01 without its own local dashboard (one job per box) | 2 |
| 27 | Classroom Wi-Fi lab (ADR 0004): ~~accept the dual-homed design~~ (**accepted by parallax 2026-12-16**); still open: school IT's written approval for the lab access point and for workstations joining the lab SSID | Before classroom LIVE use |
