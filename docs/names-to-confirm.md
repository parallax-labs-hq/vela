# Names to confirm (Phase 1 build night, 2026-12-11)

parallax asked for a no-prompts build and a list of every name Claude picked,
to review in one pass. Everything below is **in use now** and easy to change
until it is confirmed. Mark each row ✅ keep or ✏️ with the new name, and Claude
renames it everywhere in one commit.

Already approved (not on this list): Vela, Revelo, Detego, Instruo, Animus,
Volenti, Capitolium and Arx as configuration names (2026-12-12, Capitolium was
Minerva until 2026-12-22: a Capitolium build = the whole Vela stack on one box, a Pi or a mini PC; an Arx build =
a dedicated server with sensors on separate boxes), and the device defaults (2026-12-12, plain industry role codes;
Latin stays for the brand only): vela-01 (the Vela server in every build; was arx until parallax renamed it 2026-12-14, Arx stays a build name), rtr-01, sw-01, rsw-01
(router + switch in one box), ap-01, sen-N1 (sensors: type code in capitals,
N/S/H/R), adm-01 (admin console), ep-01 (endpoint). Retired: castor,
pollux, janus, specula, vigil-NN.

## Folders and files

| Name | What it is |
|---|---|
| `detego/` | Monitoring layer code (sensor, shipper, store, replay) |
| `detego/sensor/`, `detego/shipper/`, `detego/store/`, `detego/replay/` | One folder per container |
| `deploy/sensor/`, `deploy/server/` | Compose files and settings templates per role |
| `scripts/` | Install, bundle and test-link scripts |
| `scripts/bench/` | Benchmark script |
| `docs/runbooks/` | Step-by-step guides (first: `phase-1-bring-up.md`) |
| `docs/event-schema.md` | Event field reference |
| `detego/sensor/rules/vela-local.rules` | Vela teaching rules |
| `scripts/vela-install.sh` | Installer (one script, `--role sensor` or `--role server`) |
| `scripts/get-vela.sh` | One-line installer from parallax-labs.org (downloads, then runs vela-install.sh) |
| `--data` (installer option) | Folder for Vela's data and logs, e.g. `/srv/vela` |
| `scripts/make-offline-bundle.ps1` / `.sh` | USB bundle makers (Windows / Linux) |
| `scripts/vela-test-link.sh` | Creates the benchmark test link |
| `scripts/bench/vela-bench.sh` | Benchmark recorder |
| `ui/feeds/live-feed.js` | Revelo's connection to a real store |

## Containers and images (`vela-<component>`)

| Name | What it is |
|---|---|
| `vela-sensor` | Suricata with Vela's safety checks |
| `vela-shipper` | Vector: eve.json to Vela events |
| `vela-store` | Event store, live stream and web server for Revelo (sensors and vela-01) |
| `vela-replay` | TEST scenario traffic (synthetic pcaps) |
| Compose projects `vela` (sensor) and `vela-server` (vela-01) | Group names Docker shows |
| `vela-juice-shop`, `vela-dvwa`, `vela-dvwa-db`; volume `vela-dvwa-db` | Practice target containers on ep-10 (2026-12-15) |

## On the devices

| Name | What it is |
|---|---|
| `/etc/vela/vela.env` | Settings file |
| `/opt/vela` | Installed copy of the repo |
| `/var/lib/vela/` (`store`, `pcap-inbox`, `suricata`, `vector`, `bench`) | Data folders |
| `/var/log/vela/suricata` | Suricata logs (rotated daily) |
| `vela.service` | systemd service that starts Vela at boot |
| `vela-compose` | Small launcher for `docker compose` |
| `vela-test0` / `vela-test0-tx` | The two ends of the benchmark test link |
| USB folder `vela-bundle/` (`docker/`, `images/`, `rules/`, `vela/`) | Offline bundle layout |
| Port `8040` | Revelo and the store API |

## Environment variables (`VELA_UPPER_SNAKE`)

`VELA_ROLE`, `VELA_MODE`, `VELA_SENSOR`, `VELA_SENSORS`, `VELA_TEST_SOURCE`
(`files` / `veth`), `VELA_CAPTURE_IFACE`, `VELA_UPLINK_IFACE`,
`VELA_LIVE_ACK` (value `lab-network-only`), `VELA_LAB_GATEWAY`,
`VELA_HOME_NET`, `VELA_FORWARD_URL`, `VELA_STORE_PORT`, `VELA_STORE_URL`,
`VELA_RETENTION_HOURS`, `VELA_RULES_ONLINE`, `VELA_STEP_SECONDS`,
`VELA_REPLAY_MBPS`, `VELA_BENCH_LOAD_MB`, `VELA_BENCH_MBPS`,
`VELA_DEVICES_JSON`, `VELA_BUNDLE_DIR`, `VELA_DATA_ROOT`, `VELA_LOG_ROOT`, `VELA_DATA_DIR`, `VELA_UI_DIR`.

## Event fields and values

| Name | What it is |
|---|---|
| `vela.schema_version`, `vela.mode`, `vela.sensor`, `vela.source`, `vela.scenario_id` | Vela fields on every event |
| `vela.health.*`, `vela.story.*` | Sensor health and scenario step |
| Datasets `vela.health`, `vela.scenario` | Vela's own record types |
| Severity labels LOW, MED, HIGH, CRIT (1–4) | From SPEC; mapping in ADR 0002 |
| SIDs 1100001–1100008 | Vela teaching rules (local SID range starts at 1100001) |
| `vela_level critical` | Rule metadata that makes an alert CRIT |

## Scenario 001 step labels (shown to students)

Quiet, Recon, Password guessing, Web attack, Objective reached.

## In the UI

| Name | Where |
|---|---|
| `<SENSOR> · SENSOR`, `ARX · CLASS WALL`, `DEMO · SIMULATED DATA` | Top bar, by mode |
| "No internet threat feed here" note | Threat map in live mode |


## Picked 2026-12-14: Animus host sensor (ADR 0005)

In use in the first Animus slice. Mark ✅ keep or ✏️ with a new name.

| Name | What it is |
|---|---|
| `detego/host/vela_host.py`, "vela-host" | Animus host sensor: asks osquery questions, turns changes into alerts |
| `VELA_ANIMUS_ACK` (value `owner-or-consent`) | Setting that says the machine is yours or its owner consented; required to run |
| `VELA_OSQUERYI`, `VELA_HOST_INTERVAL` | Path to osqueryi; seconds between rounds (default 60) |
| Questions `startup_items`, `services`, `scheduled_tasks`, `users`, `listening_ports` | The five things Animus watches (dataset `osquery.<question>`) |
| Datasets `vela.host_facts`, `vela.host_baseline`, `vela.host_error` | Machine at a glance; baseline taken; a question failed |
| Rule names "VELA ANIMUS new startup item / new service / new scheduled task / new local account / new listening port" | Alerts, rule ids 1200001 to 1200005 (Vela host rules start at 1200001) |
| Rule category "Host change" | Category on every Animus alert |
| `/api/host` | Store endpoint for the "This machine" facts |
| `%ProgramData%\Vela\host\baseline.json` (Windows), `/var/lib/vela/host/baseline.json` | Where the baseline is kept, on the watched machine only |
| `ep-01` | Default name of the watched machine (it is an endpoint) |
| Panel "This machine" (id `this-machine`, icon ◉) | Animus panel: system facts and what changed |
| Views "This machine" (`#machine`) and "Analyst" in ANIMUS | The only two built-in views in ANIMUS; network panels are hidden |
| Banner `ANIMUS · THIS MACHINE`, ring glyph, dotted purple rule | Animus look (docs/brand.md) |
| Top bar `EP-01 · WATCHED MACHINE` | Where-label in ANIMUS |
| `+ NEW` / `− GONE`, heading "What changed" | Change markers in the This machine panel |
| `scripts/vela-animus.ps1` (actions `install`, `start`, `status`, `stop`, `reset`; options `-Ack`, `-Name`, `-Port`, `-Interval`) | Windows runner for ANIMUS (no Docker) |
| `C:\ProgramData\Vela` (`logs\`, `host\`, `animus.pids`) | Animus data, logs and process list on the watched Windows computer |
| `VELA_STORE_BIND` | Address vela-store listens on (127.0.0.1 by default in ANIMUS, all addresses otherwise) |
| Scheduled task `vela-hello` | Harmless test change (Windows runner) |
| `scripts/vela-animus.sh`, command `vela-animus` (`install`, `start`, `status`, `stop`, `reset`; `--ack`, `--bind`, `--name`) | Linux runner for ANIMUS (Lab 0C) |
| Installer option `--role animus` | get-vela.sh / vela-install.sh hand off to vela-animus.sh |
| `/etc/vela/animus.env`; services `vela-animus-store`, `vela-animus-host` | Animus settings and services on Linux |
| `scripts/animus-practice.sh`, command `vela-practice` (`plant [account|cron|service|all]`, `status`, `clean`) | Plants and removes Lab 0C's harmless suspicious changes |
| `vela-practice` (account, `/etc/cron.d/vela-practice`, `vela-practice.service` on 127.0.0.1:8088) | The practice changes themselves |
| "suspect endpoint" / "suspect machine" | Lab 0C's description of ep-01 |
| "Check now" button, `/api/host/check` | Ask osquery at once instead of waiting for the next minute (Instruo host action) |
| "Host report", `/api/host/report` | Markdown report of the watched machine and its changes (Instruo host action) |

## Proposed 2026-12-12: lab kits and external networks

Not in use anywhere yet; nothing to rename. Mark ✅ keep or ✏️ with a new name.

| Name | What it is | Latin meaning |
|---|---|---|
| `docs/lab-kits.md` | Pre-made lab layouts for other teachers | |
| `docs/external-networks.md` | Plan for monitoring a network Vela did not build | |
| `kits/<name>/` | Future folder per kit (guide, diagram, scripts, inventory) | |
| Statio | Kit: solo range | post, outpost |
| Turma | Kit: team bench, 2–4 ranges | a small cavalry squadron |
| Castra | Kit: classroom (the reference lab) | army camp |
| Domus | Kit: home network | house, home |
| Insula | Kit: segmented network (VLAN zones) | city block |
| Via | Kit: HQ + branch | road |
| Campus | Kit: wireless campus, many APs | field (the English word comes from it) |
| Incognita | Kit: mystery network, discover and map | unknown (as in *terra incognita*) |
| Foris | Possible fourth fixed mode for external networks (only if parallax wants a new mode, SPEC Q18) | outside, out of doors |
| `vela.site` | Event field: which network an event came from (SPEC Q19) | |

## Approved 2026-12-12: the pen-test mark

**Volenti** (approved by parallax). The status on an external network meaning
the owner signed a written pen-test authorization, so RED tools may run there
on the listed targets only (hard rule 2, SPEC Q22). Latin "of the willing",
from *volenti non fit iniuria* ("no injury is done to one who consents").
Said voh-LEN-tee. Licentia, Mandatum, Pactum and Probatio were the other
options.

## Proposed 2026-12-12: kit guides

| Name | What it is |
|---|---|
| `docs/lab-kits/` | One admin guide per lab |
| `docs/lab-kits/statio.md` | Retired: renamed lab-0b.md (Lab 0B) |
| `docs/pi-kit.md` | "Pi kit" definition page (term named by parallax; site slug pi-kit) |
| `vela-01` | Default name for the Pi running a Capitolium build (was Minerva; Lab 0A) |
| `docs/lab-kits/lab-0a.md`, `lab-0b.md`, `lab-0c.md` | Lab 0 guides (site slugs lab-0a, lab-0b, lab-0c; old #statio opens lab-0b) |
| `docs/closed-lab-updates.md` | Guide "Getting software into a closed lab" (site slug closed-lab-updates); term **update network / update path** |
| `vela-lab` | NetworkManager connection name for a sensor's direct-cable lab link (Statio reference) |

## Proposed 2026-12-12: offline Debian install USB

| Name | What it is |
|---|---|
| `docs/offline-debian-usb.md` | Guide "Offline Debian install USB" (site slug offline-debian-usb) |
| `scripts/make-usb-extras.ps1` | Windows script that fills the drive's second partition |
| `EXTRAS` | Label of the drive's second partition (folders docker, firmware; file SHA256SUMS) |
| `/mnt/usb`, `/mnt/extras` | Mount points for the DVD part and EXTRAS on the installed computer |
| `usb-dvd.sources` | apt settings file that points apt at the DVD on the drive |

## Naming rule from 2026-12-13: Claude picks, parallax can veto

parallax (2026-12-13): Claude picks names and goes ahead, logging each one
here; parallax keeps a veto, and a quick pass can rename anything later.
Names in sections below that say "Proposed" stay in use unless vetoed.

## Picked 2026-12-13 (website and roadmap; veto any)

| Name | What it is |
|---|---|
| parallax-labs.org `/ai-edu/` | The AI Education guide, ported from parallax-labs-hq/ai-edu |
| `/courses/`, `/cadence/`, `/equity-picks/` | Website pages for the courses and the two apps |
| `equity-picks.parallax-labs.org`, `cadence.parallax-labs.org` | App addresses (follow the `<product>.parallax-labs.org` rule) |
| `scripts/port-ai-edu.mjs`, `scripts/build-offline-guides.py` | Website repo scripts: port the guide, build the offline guides copy |
| Main menu: Vela, AI Education, Courses, Roadmap, Guides, Get Vela | Same on every page |

## Proposed 2026-12-13: roadmap

| Name | What it is |
|---|---|
| `docs/roadmap.md` | Status and estimated completion windows for phases and labs (draft; dates not on the website until parallax says so) |

## Proposed 2026-12-12 overnight build (merged to main 2026-12-14)

Merged with parallax's approval (2026-12-14). Standing rule from parallax:
Claude picks names, proceeds and logs them here; parallax may veto any of
them. Mark ✏️ with a new name to rename.

### Files and folders

| Name | What it is |
|---|---|
| `scripts/bench/vela-bench-run.sh` | Hands-free benchmark runner (tests 1, 2, 3, 4, 6) |
| `detego/sensor/vela_guard.py` | Capture policy (hard rule 1) shared by every sensor |
| `detego/zeek/vela-zeek.sh`, `detego/zeek/vela.zeek` | Zeek start script and site policy |
| `detego/store/explain.json` | Plain-language alert explanations |
| `instruo/` | Instruo layer code (first tools) |
| `instruo/lookup/vela_lookup.py` | Offline CVE, known-exploited and ATT&CK lookups |
| `instruo/pcap/vela_pcap.py` | Packet viewer back end |
| `scenarios/001-snapgram-port-scan.yaml` | First scenario file (format: id, title, target, steps[label, text, hint, generator, expect]) |
| `tests/` (`test_store.py`, `test_guard.py`, `test_lookup.py`, `test_pcap.py`, `test_replay.py`) | Unit tests: `python3 -m unittest discover -s tests` |
| `handoffs/phase-2.md` | What the overnight build added and how to try it |
| `sandbox/target/snapgram.py` | Practice target (Phase 4 prototype): Snapgram web app with planted SQL injection and an SSH look-alike |
| `sandbox/attacker/attacker.py` | RED attacker (Phase 4 prototype): plays the scenario steps as live traffic; also the background "client" |

### Containers, profiles, folders on the device

| Name | What it is |
|---|---|
| `vela-zeek` | Optional Zeek sensor container |
| Compose profile `zeek` | Turns Zeek on (`COMPOSE_PROFILES=test,zeek`) |
| `/var/log/vela/zeek` | Zeek logs |
| `<data>/store/instruo/lookup.sqlite3` | Lookup database location |
| `<data>/store/pcaps/` | Captures kept for class (packet viewer "Keep") |
| `/etc/vela/vela.env.before-bench-<time>` | Settings copy the benchmark runner makes |
| `<data>/bench/results-<time>.md` | Benchmark runner summary |
| `vela-target`, `vela-attacker`, `vela-client` | Sandbox containers (Phase 4 prototype) |
| Compose profile `sandbox`, network `vela-sandbox`, bridge `vela-sbx0` | Sealed sandbox network (internal, no host address), range 203.0.113.0/28 |
| `VELA_TEST_SOURCE=sandbox` | Sensors watch the sandbox bridge instead of replayed files |
| `<data>/sandbox/progress.json` | Attacker's current step, read by replay for the story |

### Environment variables

`VELA_STORE_EVENTS_PER_SEC`, `VELA_STORE_MAX_EVENTS`, `VELA_LOOKUP_DB`,
`VELA_PCAP_VIEW_INBOX`, `VELA_EXPLAIN_PATH`, `VELA_SCENARIO`,
`VELA_SCENARIO_DIR`, `VELA_ZEEK_IMAGE`, `VELA_BENCH_MINUTES`,
`VELA_BENCH_CLASS_MBPS`, `VELA_BENCH_MIN_FREE_GB`, `VELA_ENV_FILE`,
`VELA_DIR`, `VELA_GUARD_SYS_NET` / `VELA_GUARD_PROC_NET` (tests only),
`VELA_SANDBOX_ROLE`, `VELA_SANDBOX_NET`, `VELA_SANDBOX_TARGET`,
`VELA_SANDBOX_PROGRESS`.

### API paths (vela-store)

`/api/alerts`, `/api/triage`, `/api/cases`, `/api/cases/<id>` (`/notes`,
`/alerts`, `/report`), `/api/explain`, `/api/assets`, `/api/lookup`,
`/api/pcaps` (`/keep`), `/api/coverage` (`/report`, `/sensors`).

### Words analysts see

| Name | Where |
|---|---|
| Triage states: New, Investigating, Resolved | Alert queue (`new`, `investigating`, `resolved`) |
| Dispositions: True positive, False positive, Benign | Resolving an alert (`true_positive`, `false_positive`, `benign`) |
| Case statuses: Open, Investigating, Closed | Cases |
| "What happened / Why it matters / Check next" | Alert explanation headings |
| Gap, detected, waiting for alerts, time to detect | Detection coverage |
| Server, endpoint, dns server, seen | Discovered hosts role guesses |

### Panels and views (defaults, renamable in the UI)

| Name | What it is |
|---|---|
| Cases (`case-board`) | Case board, Analyst view |
| Discovered hosts (`discovered-hosts`) | Passive discovery, Network view |
| Lookups (`lookup-panel`) | CVE / KEV / ATT&CK lookups, Analyst and Tools views |
| Packet viewer (`packet-viewer`) | Captures packet by packet, Tools view |
| Detection coverage (`detection-coverage`) | PURPLE gap check, Wall view; class table on arx |
| Tools view (`#tools`) | New built-in view: packet viewer + lookups |

### Event fields

| Name | What it is |
|---|---|
| `vela.explain.{what, why, next, source}` | Explanation attached to every alert |
| `vela.triage.{state, disposition, analyst, note, updated}` | Triage, returned by `/api/alerts` |
| `vela.story.{run, expect, started}` | Scenario run id, expected techniques, step start |
| Datasets `zeek.conn`, `zeek.dns`, `zeek.http`, `zeek.ssl`, `zeek.ssh`, `zeek.notice` | Zeek records |
| `zeek.uid`, `zeek.conn_state`, `zeek.history`, `zeek.ssh.auth_attempts` | Zeek-only fields |
| `observer.type: nsm` | Zeek's observer type (Suricata is `ids`) |
| Rule names `ZEEK <Module>: <Notice>` | Zeek notices shown as alerts |

## Proposed 2026-12-14: learning layer (ADR 0003)

In use now; veto any row and Claude renames it everywhere in one pass.
Already approved: "panel" (one dashboard box showing one tool; replaces
"module" on screen, and in code and docs since 2026-12-22), the Parallax mark as the icon.

| Name | What it is |
|---|---|
| view / panel / pane | Words: whole screen / one tool / learning content inside a full-screen panel |
| Learning popup | The window a panel's icon opens at normal size |
| LEARN (ON/OFF) | Top bar switch for tooltips and the Standards map |
| Standards map | Rail button: which standards each panel covers |
| Manuals and references, Learning targets, What this tool is, Key terms, Questions to ask, Instructor notes | Pane sections |
| "Check against what Vela recorded", "Full Vela docs page", "Vela docs ↗" | Popup and pane links |
| Alert analysis, `<panel>: practice`, Copy my notes / Copy my answers | Popup titles and buttons |
| Learning icons (switch), Classroom settings (group) | Admin view, Action toolkit: hides every icon |
| AP NET, AP SEC, NET+, CCNA | Framework chips |
| `docs/panels/` (`<panel id>.md` + README.md) | Vela docs: one reference page per panel |
| `ui/learn.js`, `ui/learn/standards.js`, `ui/learn/content.js` | Learning layer code and data |
| `ui/assets/parallax-mark.svg` | The Parallax mark |
| `vela.learn.on`, `vela.learn.frameworks`, `vela.learn.teacher` | Browser storage keys |
| `docs/decisions/0003-teaching-panel.md` | The design record |

## Picked 2026-12-14: lab addressing plan (veto any)

parallax's rule (2026-12-13): each device role keeps the same fixed
address in every lab; the router that is the gateway is .1. Prefixed demo
devices add 100 (parallax's idea). Range (parallax, 2026-12-13): labs
reserve 10.44.0.0/16; flat labs use 10.44.0.0/24, zones (VLANs) use
10.44.Z.0/24 with the same last numbers. Routers move off their factory
range (MikroTik 192.168.88.x) on day one. Full table:
[lab-kits.md section 2](range-builds.md#2-lab-addresses).

| Name or number | What it is |
|---|---|
| "Lab addresses" | Section and table name in lab-kits.md and each lab guide |
| .1 gateway, .2 sw-01, .3/.4 ap-01/ap-02, .5 to .9 spare network gear | Network gear block |
| .10 the Vela server (arx or vela-01), .11 to .19 spare servers | Server block |
| .21 to .39 sen-N1 to sen-N19 (.20 + number) | Network sensors |
| .41/.42 sen-S1/S2, .45/.46 sen-H1/H2, .48/.49 sen-RT1/RT2 | Other sensor types |
| .51 to .59 adm-01 to adm-09 (.50 + number) | Admin consoles |
| .61 to .89 ep-01 to ep-29 (.60 + number) | Endpoints |
| .90 to .99 | Spare |
| .100 to .199 | Prefixed demo devices (100 + role address, px-arx = .110) |
| .200 to .254 | DHCP pool (Lab 0B step 8 sets it when it moves rsw-01 to 10.44.0.1) |
| `/etc/network/interfaces.d/vela-lab` | arx's lab-address file (matches the Pis' `vela-lab` connection name) |

## Picked 2026-12-14: classroom Wi-Fi lab and cleanup (veto any)

| Name | What it is |
|---|---|
| `docs/classroom-wifi-lab.md`, "Classroom Wi-Fi lab" | Draft admin guide: student workstations on school Ethernet plus lab Wi-Fi |
| `docs/decisions/0004-classroom-wifi-lab.md` | Design record (proposed) |
| vela-lab | The lab Wi-Fi SSID (matches the `vela-lab` connection name on the Pis) |
| `vela-mirror` | NetworkManager connection for a sensor's capture port (no address) |
| Student workstation | Role word for a school-managed PC students use; keeps its school name, gets a lab address from DHCP |
| rsw-01 port 6 = ap-01, port 7 = sensor capture port | Port plan added to Lab 0B's ports 2 to 5 |
| Two-network check | The step-12 checklist every dual-homed workstation passes |
| `docs/roadmap.md` sections "Status now", "Next up", "Waiting on parallax" | Roadmap layout |

## Picked 2026-12-14: fold component (veto any)

| Name | What it is |
|---|---|
| Fold | The expandable note component (brand.md "Fold (expandable note)"); CSS class `fold` |
| `fold-group`, `fold-bar`, "Open all" / "Close all" | A run of folds, its toolbar and its button |
| `fold-title`, `fold-gist`, `fold-body` | The parts of one fold (title, one-line gist, full note) |
| "Why 10.44.0.x?" | Lab 0A fold explaining the lab range |

## Picked 2026-12-14: Windows admin console guide (veto any)

| Name | What it is |
|---|---|
| `docs/admin-console-windows.md` | Guide: provision a Windows 11 (Home or Pro) laptop as adm-01; site slug `admin-console-windows`, nav "Provision adm-01 (Windows 11)" |
| `scripts/adm-setup.ps1` | Setup script for adm-01 (name, local account, lab address, Private profile, firewall, power, apps) |
| `scripts/adm-check.ps1` | Read-only readiness check for adm-01 (PASS / WARN / FAIL, ends READY or NOT READY) |
| parallax | The local administrator account on adm-01 (same user name as the Pis) |
| Vela lab - keep lab network Private | Scheduled task that sets the lab adapter's network back to Private |
| Vela lab - ping (ICMPv4-In), Vela lab - WinBox discovery (UDP 5678-In), Vela lab - WinBox MAC connect (UDP 20561-In) | adm-01 firewall rules, lab adapter and Private profile only |

## Picked 2026-12-14: px Hack callout (veto any)

"px Hack" itself was chosen by parallax (2026-12-14); the rest are picks.

| Name | What it is |
|---|---|
| px Hack | Field-recommendation callout (brand.md "px Hack (field recommendation)"); CSS class `px-hack` |
| `px-hack-head`, `px-hack-mark`, `px-hack-label`, `px-hack-title`, `px-hack-body` | The parts of one px Hack (header row, the mark, the label, title, recommendation) |
| `-Browser Brave` / `Firefox` / `None` | adm scripts option; Brave is the default (Parallax Labs standard browser, parallax 2026-12-14) |
| px Hack "Shields down for the lab, not the web." | Brave tip in the adm-01 guide |

## Device provisioning, setup guides and student labs (2026-12-14, overnight)

parallax asked for a provisioning guide and scripts for every device role,
"Lab" for student labs only, and objective tags on labs.
All rows below are Claude's picks.

| Name | What it is |
|---|---|
| `scripts/vela-setup.sh`, command `vela-setup` | Provisions a Linux lab device for its role from its name (ep-NN, sen-NN, vela-01, arx; px- prefix adds 100) |
| `scripts/vela-check.sh`, command `vela-check` | Read-only check of a provisioned device; PASS / WARN / FAIL lines, then READY or NOT READY |
| `/etc/vela/lab-role` | Record of the device's name, role, address, lab port and account |
| NetworkManager profiles `vela-lab`, `vela-mirror`, `vela-update` | Lab address with no gateway or DNS; capture adapter up with no address (sensors); the USB port that carries the update network |
| `/etc/NetworkManager/conf.d/90-vela-lab.conf`, `/etc/sysctl.d/90-vela-lab.conf` | No automatic wired profiles; no forwarding |
| `scripts/routeros/rsw-setup.rsc`, `rsw-check.rsc` | RouterOS setup and READY check for rsw-01; `:global velaName`, `:global velaTimeZone` options |
| `ap-01-provisioned` | Name of the export ap-01 keeps after provisioning |
| `scripts/routeros/ap-setup.rsc`, `ap-check.rsc`; `:global velaWifiKey` | RouterOS setup and READY check for ap-01; the class key is typed at the terminal, never saved |
| `provision-vela-01.md` (was provision-arx.md), `provision-ap-01.md`; `/etc/network/interfaces.d/vela-update` | arx and ap-01 provisioning guides; arx's update-network Wi-Fi file |
| `rsw-01-provisioned` | Name of the export rsw-01 keeps after provisioning |
| `docs/setup/` | Folder for setup guides (admin builds) |
| `provision-ep-01.md`, `provision-sen-n1.md`, `provision-rsw-01.md`, `provision-adm-01.md` | Provisioning guides, site titles "Provision ep-01" etc. |
| `capitolium-range.md` "Build a Capitolium range" | Was Lab 0A, then `minerva-range.md` |
| `reference-range.md` "Build the Reference range" | Was Lab 0B |
| `animus-endpoint.md` "Set up Animus on an endpoint" | Was Lab 0C |
| `classroom-wifi.md` "Add classroom Wi-Fi to a range" | Was classroom-wifi-lab.md |
| `docs/range-builds.md` "Range builds" | Was lab-kits.md; builds and expansions |
| Mirror port, Wireless, Decouple and segment (expansions) | Were Labs 1, 2, 3 |
| `docs/student-labs.md` "Student labs" | Student lab progression and rules |
| `docs/labs/`, `lab-NN-kebab-name.md` | Student lab guides; first: `lab-01-hello-vela.md` "Lab 1: Hello, Vela!" |
| `docs/labs/labs.json` | Machine-readable list of student labs and their objective tags |
| Framework ids `apcsp`, `secplus` | AP CS Principles; CompTIA Security+ SY0-701 (added to ui/learn/standards.js) |
| Site groups "Provision devices", "Build a range", "Student labs", "Admin guides" | Guides menu sections on parallax-labs.org |
| "Objectives this lab meets", "Filter labs by course or certification" | Tag block and filter headings on the guides site |
| ops workstation, `ops-NN` (ops-01 = .91, .91 to .99) | A computer that does admin work inside a lab or a team; distinct from adm-01, the range admin console (range control) ✅ **Confirmed by parallax 2026-12-16.** |
| "range admin console", "range control" | adm-01's role in the two-team range: management zone, never in an exercise |
| Two-team range; Team A, Team B; zones 0 management, 1 Team A, 2 Team B | Proposed expansion (design only) |
| `vela-setup --build arx` (default) / `--build capitolium` (old name minerva still accepted); lab-role `BUILD=` | Which build vela-01 is; `--name arx` still accepted and becomes vela-01 (Arx build) |
| `provision-sen-rt1.md` "Provision sen-RT1"; vela-setup role `redteam` (`--name sen-RT1`/`sen-RT2`, .48/.49) | Red-team workstation provisioning guide and role (2026-12-15) |
| `vela-rt-guard` service, `/etc/vela/rt-guard.nft`, nftables table `vela_rt_guard`; "red-team guard" | Firewall on sen-RT that lets traffic out only to 10.44.0.0/16 on the lab port |
| `vela-setup --metasploit`; lab-role `METASPLOIT=` | Optional Metasploit Framework install on sen-RT |
| `/srv/redteam` | Mount point of sen-RT's optional second drive (captures, word lists, results), mounted by UUID, owned by parallax |
| Options table: header "Option \| Fill in \| What it does" right before a command; "on or off" = switch, "(required)" = always on | Guide convention: the guides site turns it into fields that fill in the command below (2026-12-15) |
| `provision-ep-10.md` "Provision ep-10"; `vela-setup --targets`; lab-role `TARGETS=` | Practice target guide and option: an endpoint (ep-10, .70) that also runs Juice Shop and DVWA (2026-12-15) |
| "Parallax Supply Co." | The store name Juice Shop shows on ep-10 (theme pink-bluegrey, Parallax logo); `deploy/targets/juice-shop-parallax.yml` |
| `vela-target-guard` service, `/etc/vela/target-guard.nft`, nftables table `vela_target_guard`; "target guard"; `/etc/vela/targets/` | Firewall on ep-10 that lets ports 80, 3000, 3306 answer on the lab port only; branding folder |
| Drive label `vela-targets` mounted at `/var/lib/docker` | ep-10's second SSD for the targets' containers and data |

## Picked 2026-12-15: AP Cybersecurity labs (veto any)

| Name | What it is |
|---|---|
| `docs/labs/apcyb/`, ids `cyb-NN`, site slugs `apcyb-NN-name`, labs.json `"course": "apcyb"` | AP Cybersecurity student labs (agreed with the AP Networking labs layout) |
| Lab titles: Rules of engagement, Phish in the queue, Who's guessing?, Twin networks, Threat brief, Machine speed, Anatomy of an attack, Risk register, Tailgate drill, The drop box, Guard the room, Badge trail, Scan before they do, On the path, Wrong answers, Flood tank, Write the policy, Shelter Wi-Fi, Remote door, Three LANs, one hull, Two firewalls for the clinic, Signature or anomaly, Device inventory, Malware zoo, The connected tractor, Patch day, Harden the host, Lock the door, Second factor, Endpoint watch, Read the logs, Lost laptop, Key length race, Need to know, Breach response, Sealed messages, Certificates, Store audit, Clean the inputs, Secure by design sprint, Tripwires, Log hunt, Red vs Blue: Defend Snapgram | AP Cybersecurity Labs 1 to 43 (full project path, renumbered 2026-12-15) |
| "AP Cybersecurity range" | The device set the AP Cybersecurity labs draw from (docs/labs/apcyb/README.md) |
| `fw-01` (.5) | A dedicated firewall appliance (a hEX S in our lab); first used as the clinic's edge firewall |
| `ap-02` as "the twin" | A spare access point used as an evil twin in the Wi-Fi lab |
| "Range plays", `vela-play <name>` on sen-RT1 (guess-ssh, auto-campaign, arp-path, noisy-guest, intrusion-lab31, snapgram-day ...) | Tool to build: named, scope-checked attack and setup sequences |
| `/etc/vela/scope-labN.txt` | Per-lab scope file on sen-RT1 |
| `vela-mail` (practice inbox), "lure page", "AI triage helper", "IoT controller simulator", "Animus file watch", "Scoreboard" | Tools to build for the labs |
| Made-up settings: Harbor Point Clinic, Eastside emergency shelter, the submarine *Deep Lantern*, Prairie Line Equipment; Snapgram Labs, Snapgram's prototype workshop | College Board scenario settings that Snapgram and WorstBuy don't fit (name checks still to run) |
| Made-up staff for Lab 14: Ana Ruiz, Ben Okafor, Cleo Park, Dev Shah, Eli Moss | Hardware lab staff accounts |
| "Briefing", "Mission questions", "Debrief" | The opening and closing sections of every lab (KWL; parallax, 2026-12-15) |
| AP Networking labs: ids net-NN, slugs apnet-NN-name, folder docs/labs/apnet/, labs.json "course" field (vela, apnet, apcyb) | Course lab numbering, agreed with the AP Cybersecurity labs (2026-12-15) |
| ops-01 as the team seat in AP Networking labs (engineering and analyst workstation) | The proposed ops workstation role, used for students' WinBox, ssh, Wireshark and Vela (2026-12-15) ✅ **Confirmed by parallax 2026-12-16.** |
| sw-01 on a hEX S (interim), rtr-02 (branch router, hEX S) | Lab 7, 8, 12 switch and Lab 10 branch router (2026-12-15) |
| Zone VLANs: zone 0 untagged, zone Z on VLAN Z*10 (10, 20, 30, 40) | Keeps provisioned devices working unchanged in segmented labs (2026-12-15) |
| Branch subnet 10.44.10.0/24; link subnets 10.44.254.0/30 and 10.44.254.4/30 | Lab 10 two-site routing (2026-12-15) |
| SSIDs gameday-staff, gameday-guest, vela-guest | Lab 12 venue Wi-Fi and Lab 6 guest Wi-Fi (2026-12-15) |
| Tools: vela-zone, vela-fault, rsw-fault, rsw-lab net-NN profiles, lab-read user, Game Day kit, lab tools add-on | Tools the AP Networking labs need, not built yet (2026-12-15) |
| AP Cybersecurity projects: ids `cyb-pNN`, files `project-NN-slug.md`, slugs `apcyb-pNN-slug`, titles "Project N: Name", phases called "Missions" A to D; archived labs in `docs/labs/apcyb/archive/` with status `archived` and `archived_into`. Project names: Open the SOC, Snapgram's bad week, Kill chain and risk, Secure the building, Attacks on the wire, Harden the network, Segment and detect, Know your devices, Patch and harden, Prove who you are, Watch the endpoints, Data at rest, Trust on the wire, Secure the store, Catch and respond, Red vs Blue: Defend Snapgram | 16 projects replacing the 43 single-topic labs (parallax chose 16, 2026-12-15; layout shared with AP Networking) |
| Project path for AP Cybersecurity: apsec-course-repo course-guide/project-path.md; roles "range lead" (rotating), "supervising adult", red cell, blue cell, scribe | Fully project-based course plan and team roles (2026-12-15) |
| sw-02 (10.44.40.2, small MikroTik switch), ep-04 and ep-05 in the flood tank; tank zone 10.44.40.0/24 | AP Cybersecurity Lab 16 (2026-12-15) |
| Zones 10.44.50.0/24 (cafe) and 10.44.60.0/24 (tunnel) | AP Cybersecurity Lab 19 VPN (2026-12-15) |
| `srv-01` (10.44.0.11), "lab services server": lab DNS; store.lab.example for the HTTPS store | AP Cybersecurity Projects 5 and 13. parallax 2026-12-16: lab DNS gets its own server in big labs (may share vela-01 in small labs); sw-02 approved ✅ **Confirmed by parallax 2026-12-16.** |
| Tools: vela-door, data plays (threat-brief, badge-week, web-week), https-door, package shelf (10.44.0.10:8041), Ticket Desk, Supply Notes, vela-race, malware zoo specimens, web log forwarding | Tools the AP Cybersecurity labs need, not built yet (2026-12-15) |
| Range plays added: asset-sheet, stray, zoo, legacy-app, scan-versions, soft-host, mfa-backup, quiet-three, lost-laptop, store-breach, fake-cert, store-reset, supply-notes, file-server, rogue-dhcp, dhcp-client, flood, scan-variants, zones; renamed accounts-lab3, accounts-lab28, research-lab34, intrusion-lab31 | AP Cybersecurity labs (2026-12-15) |
| Made-up names: Parallax Lab CA, Ticket Desk, Supply Notes, "the state rules card" | AP Cybersecurity Labs 26, 35, 37, 40 (2026-12-15) |
| BUILT 2026-12-22: range plays legacy-app, soft-host, research-lab34, file-server, store-reset, tractor, https-door, lost-laptop, quiet-three, fake-cert; standalone tools vela-race, vela-mail, vela-door; the Telnet unit `tractor-telnet`; door config `/etc/vela/door.env`, mail config `/etc/vela/mail.env` | AP Cybersecurity lab tools, drafts not yet run on gear (from the "not built yet" list above) |
| Event fields: `vela.physical.door`, `vela.physical.motion` (datasets of the same name; `event.action` door.open / door.closed / motion) | vela-door's events, new to Vela's schema (2026-12-22) |

| `sw-setup.rsc`, `sw-check.rsc`, `sw-01-provisioned`; `rtr-setup.rsc`, `rtr-check.rsc`, `rtr-02-provisioned` | RouterOS setup and READY check for sw-01 (hEX S, plain switch, 10.44.0.2) and rtr-02 (hEX S, branch router), and the exports they keep (2026-12-15) |
| `provision-ops-01.md`, `provision-sw-01.md`, `provision-rtr-02.md` | Provisioning guides, site titles "Provision ops-01", "Provision sw-01", "Provision rtr-02" (2026-12-15) |
| vela-setup ops role: `--name ops-01` ... `ops-09` (.91 to .99), `--browser brave|firefox|none`, `BROWSER=` in /etc/vela/lab-role, WinBox in `/opt/winbox` (command `winbox`) | The ops workstation build (2026-12-15) ✅ **Confirmed by parallax 2026-12-16.** |
| `vela-iperf3` (service), "speed test server" | iperf3 server on port 5201 on the practice target (vela-setup --targets), inside the target guard (2026-12-15) |
| rsw-01 ether8 label "sw-01 switch uplink"; "bench mirror" (ether6 and ether8 copied to ether7) | rsw-01 port map for the AP Networking bench (2026-12-15) |
| rtr-02 port labels: ether1 "Link A (main)", ether2 "Link B (backup)", ether3 "Branch: ep-03" | Branch router port map (2026-12-15) |

## Picked 2026-12-15: range tools (veto any)

| Name | What it is |
|---|---|
| `vela-zone` command; `/etc/vela/zone` record (ZONE, ADDRESS, GATEWAY, PROFILE) | Moves a provisioned device into a lab zone (`10.44.Z.<its number>`, gateway `10.44.Z.1`) and back to zone 0; `--gateway`, `--profile`, `--dry-run` options |
| `vela-fault` command; faults `busy-cpu`, `memory-hog`, `full-disk`, `slow-link`, `exposed`, `wrong-mask`, `duplicate-address`, `dhcp-no-answer`; state in `/var/lib/vela/faults`; units `vela-lab-indexer`, `vela-lab-cache`, `vela-lab-share`, `vela-lab-legacy`, `vela-lab-local`; `/opt/vela-lab/share`, `/var/log/vela-lab-cache.log` | Plants and clears harmless troubleshooting faults on an endpoint; `--as`, `--profile`, `--auto-clear`, `reset-firewall --table` |
| `rsw-fault.rsc`; globals `velaFault`, `velaFaultPort`, `velaFaultAction`; faults `port-off`, `dhcp-off`, `wifi-off` | RouterOS fault script for rsw-01, sw-01, ap-01 |
| `vela-play` command; `/etc/vela/scope.txt`, `/etc/vela/range-lab`; `/var/log/vela/plays.log`; packs in `/var/lib/vela/plays`, built-in plays in `/usr/local/share/vela/range`; units `vela-play-<id>` | Range-play runner: scope-checked red-team plays on sen-RT, setup plays on endpoints; `scope`, `install`, `log` subcommands |
| Scope ids `cyb-p01/p02/p05/p06/p07/p08/p09/p10/p11/p13/p14/p15/p16` (one per project, merged from the per-lab scopes 2026-12-15), `net-02/06/11/12` (scopes/<id>.txt) | Per-lab target lists (supersedes the earlier `/etc/vela/scope-labN.txt` form) |
| Setup plays `accounts`, `clinic-server`, `drop-server`, `office-traffic` | Non-attack plays shipped in the public repo; red-team plays stay in the instructor pack pending the public/instructor decision |
| `.play` file format (header `# key: value`, `!`, then bash); keys `summary`, `runs-on`, `labs` | Range-play definition format |
| AP Networking lab numbers by course topic: `Lab 1.0` to `Lab 4.7` (a and b for two labs on one topic), `Project 1` to `Project 4`; files `lab-U-N-slug.md`, `project-N-slug.md`; slugs `apnet-U-N-slug`, `apnet-pN-slug` | The full-year AP Networking set (2026-12-15); ids stay `net-01` to `net-12` for the original labs, new labs `net-13` to `net-29` |
| Lab titles: Team launch, Get the most from the connection, What could go wrong, Help desk shift, Missed connection, Addresses for everyone, The media server, Find the weak spots, Plan the network, Switches, loops and topologies, Cable and build a LAN, Swap and fix, When networks fail, Command line operator, Watch the network, Built to last, Network jobs and AI; "Plan and segment" renamed "Segment and subnet" | New AP Networking labs |
| Crews A and B; "Range control: before you start"; range card; practice kit; practice router; practice switch | Self-run team vocabulary in every AP Networking lab |
| labs.json fields `unit` and `days` (minutes = days × 50) | Course-site grouping and day budget |
| Practice LAN 10.44.30.0/24 and "Internet" 10.44.31.0/24 (Lab 3.3); practice switch endpoints 10.44.99.0/24 (Lab 3.5); lab IPv6 2001:db8:44::/64 (Lab 4.6); zone 5 not used | Lab address plans |
| Scope ids `net-08`, `net-27` | MAC flood (Lab 3.5), the watch-the-network event day (Lab 4.5) |
| AP Networking projects: Team launch, Help desk, Lock it down, Small office rescue, Office upgrade, Guard the office, Build the makerspace, Segment the office, Game Day network, Read the wire, Branch office, Store downtime SOC, Network jobs and AI; files `project-NN-slug.md`, slugs `apnet-pNN-slug`, ids `net-p01` to `net-p13` | The 13-project AP Networking year (parallax chose 13 projects with phases, 2026-12-15); same layout as AP Cybersecurity |
| `docs/labs/apnet/archive/`, "review labs (archived)", labs.json `kind: project`, `replaces`, `status: archived`, `archived_into` | Where the 29 single-topic labs live now, and how labs.json links them to their project |
| Scope ids `net-p03`, `net-p06`, `net-p08`, `net-p09`, `net-p12` (were net-02, 06, 08, 12, 11 and 27) | Range scopes follow the project ids |

## Decided 2026-12-16: "station" retired

parallax: nothing is called "station" any more (the one possible exception
is a student's machine signing in to Vela, which the docs already call a
**student workstation**). Applied everywhere except the accepted ADRs 0001,
0002, 0003 and 0005 and the handoffs, which are dated records and keep the
words of their day.

| Name | What it is |
|---|---|
| **sensor** (per device) ✅ parallax 2026-12-16 | What the code called a "station": `--role sensor`, `VELA_SENSOR`, `VELA_SENSORS`, event field `vela.sensor`, `deploy/sensor/`, `VELA_ROLE=sensor`, API `/api/coverage/sensors`, offline image `vela-sensor-arm64.tar`, top bar `SEN-N1 · SENSOR`. The old names (`--role station`, `VELA_STATION`, `VELA_STATIONS`, `vela.station`, `/api/coverage/stations`, `vela-station-arm64.tar`) are still accepted, and installers rename old settings in place, so existing installs keep working |
| **range** (Claude's pick, veto any) | Vela's three layers working together on one network: Detego sensors, Revelo views, Instruo tools, with vela-01 at the center (was "station", defined 2026-12-12). Industry term for an isolated practice network with monitoring, and already the word for range control, range plays and range tools. Other candidates: deployment, site, SOC cell |
| `docs/range-builds.md` "Range builds" | Was `station-builds.md` "Station builds" |
| `setup/capitolium-range.md` "Build a Capitolium range"; `setup/reference-range.md` "Build the reference range" | Were `minerva-station.md` and `reference-station.md`; guide slugs `#capitolium-range`, `#reference-range` (old links redirect) |
| "Add classroom Wi-Fi to a range"; site group "Build a range" | Were "... to a station" and "Build a station" |
| "range admin console" | adm-01's role (was "station admin console") |
| "Sensor health" panel, id `sensor-health` | Was "Station health" (`station-health`); saved layouts are moved over |
| "sensor kit" | A Raspberry Pi 5 sensor with its parts, in the Phase 0B bill of materials (docs/reference-lab.md; was "station") |
| `tests/test_sensor_rename.py` | Tests that old events, old stores and old settings still work |

## Approved 2026-12-16: the Kestrel Bay lab world ✅ parallax

| Name | What it is |
|---|---|
| Kestrel Bay world: Kestrel Bay, the Foundry, Tidewire Technical Services, Glitch & Grind, The Tinker Yard, Kestrel Fiber, Clamshell Pay, Glowly, Patchwork Software, Nimbus Nest, The Daily Gull, Velvet Raccoon, Static Gulls, Copperhand, Brightloom Research, Snapgram Gold, Snapgram Lens, Glitch & Grind Eastside, the G&G Shop, the Harbor Cup, WorstBuy Perks, HarborCare, Nadia Ferro, Tidepool Tinkerbots, Gullwing Gulls, Foundry Forge, Flag Foundry, Eastside Riptide, Old Ferry Terminal, Tidepool Elementary, Gullwing Middle School, Foundry Tech High, Eastside High, and the people in docs/labs/kestrel-bay.md | The shared lab world, approved by parallax 2026-12-16 (picks on cards; regulars = recurring customers); name checks still to run |

## Picked 2026-12-16: auto-install USB (veto any)

| Name | What it is |
|---|---|
| "Auto-install USB", guide `docs/setup/auto-install-usb.md` (site slug `#auto-install-usb`) | One USB drive that installs Debian 13 and provisions a PC lab device for its role |
| `scripts/make-auto-usb.sh` | Builds the drive image from the official Debian 13 DVD 1 image (runs in WSL Debian) |
| `vela-auto-<Debian image name>.iso` | The image it writes, for example vela-auto-debian-13.2.0-amd64-DVD-1.iso |
| `scripts/auto-usb/` with `preseed-common.cfg`, `roles.txt`, `pick-disk.sh`, `late.sh`, `vela-firstboot.sh`, `vela-firstboot.service` | Installer answers, the role list, the disk picker, the after-install step and the first-start service. On the drive they sit in `/vela/` with one `role-<key>.cfg` per role |
| Boot menu "Vela auto-install (erases the disk)" (shortened 2026-12-19: the longer label was cut off on screen) | The drive's added boot menu |
| `vela-firstboot` (command and systemd service), `/etc/vela/firstboot.conf`, `/var/log/vela-firstboot.log`, `/usr/local/lib/vela/` | Runs vela-setup at the first start and turns itself off when it succeeds |
| "Lab administrator" | The administrator account's full name on auto-installed devices |
| Boot menu entry "srv-NN Lab services server (lab DNS)"; make-auto-usb.sh options `--browser`, `--no-metasploit` | Added 2026-12-16 with the srv-01 role |

## Picked 2026-12-16: srv-01 lab services server (veto any)

| Name | What it is |
|---|---|
| Role `services` (`vela-setup --name srv-01` ... `srv-09`, .11 to .19) | The lab services server; its one job today is lab DNS |
| Guide `docs/setup/provision-srv-01.md` "Provision srv-01 (lab DNS)" (site slug `#provision-srv-01`, DRAFT) | How to build it |
| `/etc/dnsmasq.d/vela-lab.conf`, `/etc/vela/lab-hosts` (generated), `/etc/vela/lab-names` (yours) | The lab DNS settings and name lists on srv-01 |
| Lab domain for lab names (vela-01.home.arpa) | Since 2026-12-23: the domain the device was installed with, else home.arpa (was lab.parallax-labs.org) |
| "Janus" | Example asset name in the srv-01 guide (Roman god of doorways; the server that answers "where is it?") |
| `vela-setup --lab-dns` / `--no-lab-dns`, role record `LAB_DNS` | Lab DNS on vela-01 for a small range without srv-01 |
| rsw-01 **sfp-sfpplus1** = srv-01's port (MikroTik S-RJ01 module), mirrored to ether7 | srv-01's place in the rsw-01 port map |
| "Hand out lab DNS for a lab" (On and Off lines), rsw-check "lab DNS on / off" | Switching rsw-01's DHCP to name srv-01 (or vela-01) as the DNS server for one lab |

## Picked 2026-12-16: Kestrel Bay in the labs (veto any)

| Name | What it is |
|---|---|
| vela-setup **--store gg\|worstbuy** (recorded as STORE) | Which made-up store Juice Shop plays on ep-10: the G&G Shop (AP Networking, default) or WorstBuy's web store (AP Cybersecurity); replaces the Parallax Supply Co. branding |
| deploy/targets/juice-shop-gg.yml, juice-shop-worstbuy.yml, gg-logo.svg, worstbuy-logo.svg | The two store brandings (themes bluegrey-lightgreen and deeporange-indigo, our own logos) |
| store.worstbuy.example, shop.glitchandgrind.example, leftcoastboardshop.example | Extra lab DNS names for the practice store (store.snapgram.example and store.lab.example still work) |
| Attacks A, B, C = Null Society (was Velvet Raccoon until 2026-12-28), Static Gulls, Copperhand (were "Campaigns A, B, C"; renamed 2026-12-17 so "Campaign" only means a Vela range campaign) | AP SEC Project 1's threat brief |
| Prairie Line Equipment added to the Kestrel Bay page | Already used in AP SEC Projects 8 and 11 |

## Approved 2026-12-17: hands-on work names (parallax)

| Name | What it is |
|---|---|
| **Labs** | Short skill drills right after a lesson (course repos) |
| **Projects** | Week-long College Board-style team scenarios (course repos) |
| **Campaigns** | The multi-phase Vela missions on the range, formerly "Vela projects": titles "Campaign N: Name", labs.json `kind: campaign`. Ids (`net-pNN`, `cyb-pNN`), slugs (`apnet-pNN-…`, `apcyb-pNN-…`) and file names (`project-NN-slug.md`) stay as they were so links keep working |
| Attacks A, B, C | The three made-up threat-brief attacks in AP SEC Campaign 1 (were "Campaigns A, B, C") |

## AP Networking range pack (2026-12-18)

| Name | What it is |
|---|---|
| `docs/labs/apnet/range-pack/` | The public range pack: one file per campaign, named like the campaign file |
| **vela_lab** | Campaign 2's lookalike Wi-Fi name on the practice router (underscore for the hyphen) |
| **The Marlow family** | Campaign 5's made-up home-bakery family for the media server brief |
| `/srv/hunt`, case **GG-0412** | Campaign 10's scavenger hunt folder on ep-02 and its made-up case number |
| `gg-loyalty-PRACTICE.csv` | Campaign 12's made-up practice file |
| `lab-poe-cycle`, `lab-quiet-fail`, OSPF instance `lab` | RouterOS names range control adds by hand until rsw-fault and the lab profiles have them |

## Cart rebuild: backup and the honeypot (2026-12-19)

| Name | What it is |
|---|---|
| **vela-backup**, **vela-restore** | Commands on vela-01 (scripts/vela-backup.sh, vela-restore.sh); guide `docs/setup/backup-restore-vela-01.md` "Back up and restore vela-01" |
| `vela-backup-<name>-<UTC time>.tar.gz`, `/var/backups/vela`, `before-restore-<time>.tar.gz` | Backup file name, where nightly backups go, and the undo copy vela-restore makes |
| **vela-backup.timer** | The nightly backup (02:30) |
| **sen-H1** honeypot role, guide `docs/setup/provision-sen-h1.md` "Provision sen-H1" | Fake file server (SSH 22, FTP 21, telnet 23, web sign-in 80) on OpenCanary |
| **vela-opencanary**, **vela-honeypot** (services, account), `/opt/vela-honeypot`, `/etc/vela/honeypot.env`, `detego/honeypot/vela_honeypot.py` | The fake services, the reporter, their files |
| Admin ssh on **port 2222** on sen-H1 | So the fake SSH can take port 22 |
| Alert names **VELA HONEYPOT: ...**, datasets `honeypot.<service>.<action>` | How honeypot touches show in Vela |
| Auto-install menu entry **sen-Hn Honeypot** | roles.txt key `sen-h` |

## Lab prefix (2026-12-20)

| Name | What it is |
|---|---|
| **Lab prefix** (make-auto-usb.sh **--prefix**, the "Lab prefix" question) | A teacher's own 1-8 character prefix in front of every role name (smith-ep-01). Name only; px- stays the one prefix that adds 100 to the address (parallax chose name only, 2026-12-20) |
| `smith` | The example prefix in guides and script messages |

## Second drive and banner (2026-12-20)

| Name | What it is |
|---|---|
| Drive labels **vela-docker** (the Capitolium build's /var/lib/docker), **vela-extra** (/srv/data) | New labels for the auto-install's second-drive answers; vela-data and vela-targets already existed |
| `vela/second-drive`, `scripts/auto-usb/vela.templates`, `/tmp/vela-second-drive` | The installer question and where its answer waits |
| Banner tagline "Parallax Labs Cyber Range" | The ASCII Vela banner on scripts and the console login screen (parallax, 2026-12-31; was "Parallax Labs Lab Range") |

## Real-gear test sheet (2026-12-20)

| Name | What it is |
|---|---|
| `docs/setup/gear-tests.md`, title "Real-gear test sheet" | One-session checklist for backup/restore, sen-H1 and the sw-02 flood tank on the px cart |
| **gear-test-1**, **gear-test**, **gear-test-2** | The marker case and made-up sign-in names the sheet uses |

## Auto-install USB screens (2026-12-21)

| Name | What it is |
|---|---|
| "Read me first: what to plug in, what it asks" | First (highlighted) entry in the USB's Vela auto-install boot menu: a one-page help screen, Esc goes back |
| "Installation complete: take the USB drive out now" | Vela's title for the installer's last screen (scripts/auto-usb/screens.templates) |
| `scripts/auto-usb/screens.sh`, `screens.templates` | Swap in Vela's wording on the disk screen and the last screen |

## Roman names for the cart's servers (2026-12-22, decided by parallax)

All approved, listed here for the record. Asset (sticker) names only:
hostnames stay role names.

| Name | What it is |
|---|---|
| **Juno** | px-adm-01, the admin console |
| **Jupiter** | px-vela-01, the live Vela server (was Pollux) |
| **Minerva** | px-srv-01, lab services. No longer a build name |
| **Neptune** | The standby px-vela-01 (was Castor) |
| **Capitolium** | The all-in-one build (was the Minerva build): `--build capitolium`, `capitolium-range.md`, boot-menu key `vela-capitolium`. `--build minerva`, old role records, old backups and old guide links still work |

## Generic defaults for any school (2026-12-23, parallax asked)

Guides should not use Parallax's own names as values a reader copies.

| Name | What it is |
|---|---|
| **labadmin** | Default administrator account in every guide and script (was parallax). Scripts on existing devices keep the recorded account or the one that ran sudo; adm-setup/adm-check use the signed-in local account |
| **home.arpa** | Default lab domain on the auto-install USB and in the guides (RFC 8375; was lab.parallax-labs.org) |

## Network Map app (2026-12-24)

| Name | What it is |
|---|---|
| **Network Map** | Written with a capital M (parallax, 2026-12-24). The separate Packet Tracer style map app, and its panel in Vela (panel id `map-app`). The older panel stays "Class network" |
| **vela-network-map** | The app's own repository (name chosen by parallax, 2026-12-24) |
| `ui/map/`, `scripts/update-map.sh` | Vela's copy of the app, and the script that updates it |
| **Map** | The new built-in view in Vela that shows it full size |
| **Logical** / **Physical** | The map's two layouts |
| "Run discovery", "Arrange", "Place the rest", "Not placed yet", "Worth checking" | Words on the map's screen |
| `vela.map.v1.sample`, `vela.map.v1.live` | Where the browser saves a layout |
## RED sandbox build (Phase 4, ADR 0006; 2026-12-24)

Picked while building the accepted ADR 0006. Veto or rename any in one pass.

| Name | What it is |
|---|---|
| `vela-sandbox` | The command that loads the fence, checks the seal, starts/stops the sandbox and runs missions (scripts/vela-sandbox). Installed on the Vela box and adm-01 |
| `sandbox/fence/vela-fence.nft` | The nftables fence around the sandbox (ADR 0006 part 1) |
| `vela-fence.service` | systemd unit that loads the fence at boot, before Docker |
| bridge `vela-sbx0` | The sandbox bridge (already named in the prototype; kept) |
| containers `vela-target`, `vela-client`, `vela-red`, `vela-attacker` | Snapgram target; a normal visitor; the mission runner; the scripted scenario (story profile) |
| `sandbox/missions.json` | The fixed mission catalog the runner and the panel share |
| Mission ids: `scan-hosts`, `scan-ports`, `scan-versions`, `read-site`, `find-pages`, `guess-ssh`, `guess-web`, `inject-web` | The eight starting missions (the five ADR tools) |
| panel `missions-panel`, title **RED missions** | The dashboard panel that lists the missions and the run log |
| `sandbox/fence/isolation_test.py` | The repeatable isolation test (ADR 0006) |

## Optional desktop on servers (2026-12-24)

| Name | What it is |
|---|---|
| `--desktop`, `--no-desktop` | vela-setup options: add a light Xfce desktop to a device that installs without one, or go back to the text login |
| `scripts/desktop/vela-desktop-background.jpg` | Its background (the neon server racks from the art library) |

## Dashboard sign-in and student accounts (2026-12-24)

| Name | What it is |
|---|---|
| `vela-accounts`, `detego/store/vela_accounts.py` | The command that adds and removes dashboard sign-ins, and the code vela-store checks them with |
| Levels **viewer**, **analyst**, **admin** | What a sign-in may do: look; also triage, cases and captures; everything |
| `student-01` ... (`vela-accounts seats 30`) | Ready-made seat sign-ins, so no student names are stored |
| `accounts.sqlite3` | Where they are kept, next to Vela's store |
| `vela-setup --student NAME`, group `vela-student` | A limited Linux account for a device's own screen |
| `ui/login.html`, `ui/session.js`, "Sign in", "Sign out", "view only" | The sign-in page and the words on screen |

## School guard (2026-12-24)

| Name | What it is |
|---|---|
| **school guard**, `school-guard.rsc`; globals `velaGuard`, `velaTargets`; rule comments `vela school-guard: ...` | The rules on rsw-01 and ap-01 that limit school workstations to vela-01 and the practice targets |

## Real cables on the Network Map (2026-12-24)

| Name | What it is |
|---|---|
| `vela-wiring` (`on`, `off`, `status`, `show`) | The command and service on vela-01 that read which device is on which switch port |
| `snmp-read.rsc`; globals `velaReadKey`, `velaReadAction` | The switch script that lets Vela read, and its two inputs |
| `vela-read`, "read key" | The read-only SNMP user on each switch, and its password |
| `/etc/vela/wiring.env`, `/etc/vela/wiring.key`, `VELA_WIRING_SWITCHES` | Where the settings and the key are kept |
| `vela.wiring`, `/api/wiring` | The event, and the address the map reads |
| "Unknown switch", "Ports read", "Named by", "How we know" | New words on the map |

## Challenge control (ADR 0008, accepted 2026-12-26)

| Name | What it is |
|---|---|
| **Challenges** | The admin-only view with one panel per challenge tool |
| **Ferry Terminal** | The first name for our own command-line game. **Replaced by The Open Door, parallax 2026-12-28** |
| `vela-instances` (`teams`, `reset`, `undo`, `start`, `stop`, `log`), service `vela-instances` | The command on ep-10 that runs the practice targets, and the service that keeps progress and reports to Vela |
| `store`, `team-1` to `team-12`, `dvwa` | The targets' names in that command; containers `vela-juice-shop-team-1` and so on |
| **Juice Shop** (id `juice-shop`, icon ▣), **DVWA** (id `dvwa`, icon ▢) | The two panels in the Challenges view |
| "WorstBuy, Team 1" | What a team's store calls itself on its own pages |
| `vela-https` (`on`, `off`, `new`, `pair`, `unpair`), port 8443, `/etc/vela/tls` | The command on vela-01 for https and pairing, its port, and where the certificate is kept |
| `vela-instances pair`, `unpair`; `/etc/vela/orders.json` | Lets ep-10 take orders from Vela; where its key is kept |
| Reset, Undo last reset, Start, Stop, Reset every team | The buttons in the Challenges view |
| `vela.instances`, `/api/instances`, `/etc/vela/instances.json` | The event, the address the panels read, and the settings file |
| parallax-labs.org/vela-challenges | The clickable mockup |
| **Platform Zero** | What students see CTFd called, at home and in the lab. **Picked by parallax 2026-12-29,** who may still change it. The working name was Warehouse Zero. One line to change: `NAME` in `detego/store/vela_ctfd.py` |
| `vela-ctfd` (`on`, `off`, `admin`), port 8444, container `vela-ctfd` | The command on vela-01 for CTFd, its port and its container |
| **CTFd** (id `ctfd`, icon ⚑), **Challenge editor** (id `challenge-editor`, icon ✎), **Null Society** (id `null-society`, icon ⊘) | The three new panels in the Challenges view |
| `student-01` to `student-40`, `team-1` to `team-12` | The account names in CTFd and the terminal game, never students' own names |
| "Store warm-up" group: the eight starter challenges | Null Society's dares to the WorstBuy store (`ui/challenges/starter-challenges.json`) |
| Let in, Lock, Let everyone in, Only those who finish, Lock everyone out, Put students in teams, Everyone plays alone, Freeze scoreboard | The CTFd panel's buttons |
| `/api/ctfd`, `/api/report`, `/run/vela-games/`, "Locked.", "They have a key." | The addresses, the folder a terminal game writes its progress in, and the locked page's words |

## Store warm-up (2026-12-25)

| Name | What it is |
|---|---|
| **Store warm-up**, `juice-shop-warm-up.md` | The five-day first week with Juice Shop for AP Cybersecurity |
| Driver, Navigator, Watcher, Explainer; "question board" | The four team jobs and the list of open questions in the warm-up |

## Lab readiness check (2026-12-25)

| Name | What it is |
|---|---|
| `vela-ready` (`save`, `list`, `forget`, `confirm`, `--server-only`) | The command on vela-01 that checks the whole lab before class |
| "READY FOR CLASS", "NOT READY" | Its last line |
| `/etc/vela/ready.json` | The confirmed router and the devices class needs (stays on vela-01) |
| `docs/setup/lab-ready-check.md` | Its guide |

## Hardware check (2026-12-25)

| Name | What it is |
|---|---|
| `vela-hardware` (`fixed`, `--look`), `vela-hardware.timer` | The command and daily timer on every Linux device that check its own parts |
| `scripts/auto-usb/check-hardware.sh` | The shorter check on the auto-install USB, before and during an install |
| **Hardware check**, id `hardware-check`, icon ⛭ | The panel with each device's latest result |
| "HARDWARE: ..." | The warning at the top of every view, for admins |
| `vela.hardware`, `/api/hardware` | The event, and the address the panel reads |

## Backup and restore for every device (2026-12-25)

| Name | What it is |
|---|---|
| `vela-backup --usb`, `vela-restore --usb` (`--from`, `--check`, `--no-accounts`, `--password-file`) | The one-command way to save a device to a USB drive and put it back; now on every Linux device |
| `vela-backups` | The folder on the USB drive |
| `vela-backup-<name>-<UTC time>.tar.gz.gpg` | An encrypted backup file (the nightly ones stay .tar.gz) |
| "backup password" | The password that opens a USB backup |
| `scripts/vela-usb.sh` | The part both commands share: finds and opens the USB drive |
| "Back up and restore a lab device" | New title of `docs/setup/backup-restore-vela-01.md` (the file keeps its name so links work) |

## Picked 2026-12-26: Snapgram style guide (veto any)

| Name | What it is |
|---|---|
| `parallax-labs.org/brands/snapgram/` | The Snapgram style guide page (draft); each lab-world company gets `/brands/<company>/` |
| "the claw", "the catch" | Snapgram's logo, and the round dot it holds |
| Pinch | Snapgram's mascot, a fiddler crab |
| "Caught it." | Snapgram's tagline |
| The crab that stole a phone | Snapgram's origin story: the clip that started the company |
| "Catch" a post | What Snapgram users do instead of liking a post |
| Boiled Coral, Low Tide, Sea Glass, Gull, Deep Water, Red Kelp, Paywall Gold | Snapgram's colors |

**Trademark note:** SNAPGRAM is a live US registration (4406661) for a photo-sharing website, owned by someone else. Keep the name off anything sold unless a trademark lawyer clears it.

## The stores' new look (2026-12-26)

| Name | What it is |
|---|---|
| Glitch & Grind | **Kept by parallax 2026-12-26** after seeing it beside nine other names; the logo is the glitching mug. Colors: **21, Mocha Blue, picked by parallax 2026-12-27**; 51, Parallax Gradient, is for the real T-shirt; all 56 colorways stay as designs for things the shop sells |
| WorstBuy | **Locked by parallax 2026-12-26** |
| `deploy/targets/look` (`common`, `gg`, `worstbuy`, `start.js`), `VELA_STORE` | The stores' page look and pictures, and the setting that says which look a store wears |
| WorstBuy departments: Smart Home, Computers, Audio, Leftovers, Regret Protection | Links on the WorstBuy home page |
| WorstBuy products: Toaster With Wi-Fi, Smart Mug (needs an update), Mystery Cable Bundle, Open-Box Headphones (left side only), Gaming Chair, 3 Wheels, Ultra-Thin Laptop, Glowly Smart Bulb, Keyboard, No Space Bar, Router With 14 Antennas, Printer (it knows), Extended Warranty Umbrella, Staff Hoodie | The store's twelve products |
| "Prices so low, we forgot to finish the products." | WorstBuy's headline |
| As-Is | WorstBuy's helper robot |
| As-Is, the Helper Robot; As-Is Tee; As-Is Sticker; Employee of the Month Poster | WorstBuy products added 2026-12-28 with the new As-Is art |
| Double Drop, The Block, Five Bars, The Panel, Power On, The Standard | Working names for the [six WorstBuy logo options](https://parallax-labs.org/brands/worstbuy-logos/) (draft, 2026-12-28). **Double Drop picked by parallax 2026-12-28**; it replaced the cart and the falling y |
| Final Sale Orange, Clearance Ink, Name Tag Indigo, Packing Peach, Shelf Lilac, Open Box Mint, Receipt | WorstBuy's colors, in the [style guide](https://parallax-labs.org/brands/worstbuy/) |
| Arcade Carpet | **Chosen by parallax 2026-12-26** for all company art on Parallax Labs sites and branding |
| G&G Shop departments: Coffee Bar, Snacks, Game Gear, Wearables, Color Drop | Links on the G&G Shop home page |
| G&G Shop products: Harbor Cup Jersey, Respawn Roast Coffee, Lag Latte (canned), Pixel Mug, Rage-Quit Stress Ball, Desk Mat, Harbor Map, Boss Fight Brownie, Café Hoodie | The shop's eight products |
| "Good coffee. Bad ping." | The G&G Shop's headline |
| The Color Drop: Glitch Tee (Gradient, Cold Brew, Arcade Carpet), Long Sleeve, Ice Level, Dad Cap, Mint Chip, Beanie, Cherry Cola, Tote, Kraft Cup, Tumbler, Blue Roast, Phone Case, Bubblegum, Enamel Pin, High Score, Socks, Lime Crush, Desk Sign, Aurora, Sticker Pack, Four Flavors, Poster, All 56 Flavors | Fourteen things the G&G Shop sells in the other colorways |
| The 56 colorway names | Listed at [Glitch & Grind in 56 colorways](https://parallax-labs.org/brands/glitch-and-grind-colors/) |
| Mocha, Mug Blue, Steam, Late Blue, Save Blue, Caramel, Crema, Grounds | Glitch & Grind's colors, in the [style guide](https://parallax-labs.org/brands/glitch-and-grind/) |
| Refill | Glitch & Grind's mascot and the shop's helper, a mug in a headset |

## Left Coast Boardshop style guide (2026-12-28, draft, veto any)

Used in the [style guide](https://parallax-labs.org/brands/left-coast-boardshop/) and the practice store (vela-setup --store leftcoast). The labs use these names since 2026-12-28 (see the section below).

| Name | What it is |
|---|---|
| Left Coast Boardshop, Switch | **Picked by parallax 2026-12-28**: the skate and snowboard company that replaced Snapgram, and its raccoon |
| Night Storm | The wave, mountain and lightning art. **Only on the board Switch holds (parallax 2026-12-28)** |
| Midnight, Hot Pink, Switch Blue, Open Water, Storm Violet, Powder, Gold Tooth | The company's colors |
| "Bad weather is good news." | The store's headline |
| Early Tide (was First Chair) | The paid membership |
| Crossover | The secret prototype: one board that takes wheels or bindings |
| Long Exposure, Sticker Pile, Palm Coast, Neon Canyon, Neon Street, Paint Alley, Data Tunnel | Skateboard and snowboard designs |
| leftcoastboardshop.example | The store's address |
| leftcoast; Skateboards, Snowboards, Shirts, Stickers, Prints, Good First Board | The store's setting name and its departments |
| Hot Pink Switch, Midnight Switch; Switch Skate Tee, Switch Snow Tee, Badge Tee, Shop Tee, the One-Ink and Two-Ink shirts; the Wide sticker | Gear in the store. All names, prices and jokes are in deploy/targets/juice-shop-leftcoast.yml |
| Wes Okada | Shipping lead, on the sample staff badge |

## Snapgram replaced by Left Coast Boardshop in the labs (2026-12-28, veto any)

parallax picked the company and its name. Rows higher up this page keep the old names as history; these replace them.

| Old name | New name |
|---|---|
| Snapgram, "a photo and video app" | Left Coast Boardshop, "the online skate and snowboard company"; "Left Coast" after the first mention |
| snapgram.example, store.snapgram.example | leftcoastboardshop.example |
| Snapgram Gold | First Chair, the paid membership |
| Snapgram Lens camera glasses | the Crossover, one board that takes wheels or bindings |
| Snapgram Labs (was Brightloom Research, kept) | Left Coast Labs, the board design workshop |
| Campaign 2: Snapgram's bad week | Campaign 2: Left Coast's bad week (`project-02-left-coasts-bad-week.md`, slug `apcyb-p02-left-coasts-bad-week`) |
| Campaign 16 and Lab 43: Defend Snapgram | Defend Left Coast Boardshop |
| "You won a Snapgram Gold badge!" | "You won a free board!" |
| Snapgram-Guest Wi-Fi | LeftCoast-Guest |
| `001-snapgram-port-scan`, `snapgram.py`, sandbox user `snapgram` | `001-left-coast-port-scan`, `leftcoast.py`, `leftcoast` |
| range play snapgram-day, group snapgram-staff | leftcoast-day, leftcoast-staff |
| look-alike domain snagpram.example | leftcoastbaordshop.example |
| Static Gulls angry about paid photo filters | angry that First Chair members get first pick of limited boards |
| Copperhand after source code | after secret board designs |

## Velvet Raccoon replaced by Null Society (2026-12-28)

| Old name | New name |
|---|---|
| Velvet Raccoon | **Null Society, picked by parallax 2026-12-28.** An organized criminal group that talks like a movement, still after money. Never shorten it: NullCrew was a real group (2012), and NullBulge is a real one too. A quick web search found no group or brand called Null Society; it was not a full trademark search |
| "You are nothing to them." | Its first line; approved by parallax 2026-12-31 |
| It says it fights companies that collect too much data, then sells what it steals | Its story; approved by parallax 2026-12-31 |
| Null Society look | Spray-painted slashed zero, the name with the emblem as the O, acid green #95F20F: approved by parallax 2026-12-28; [see the page](https://parallax-labs.org/brands/null-society/) |

## Kestrel Bay name check: four names replaced (2026-12-28, veto any)

Claude picked these under the pick-and-veto rule because the old names were too close to real ones. The reasons are in the [name and logo check](labs/kestrel-bay-name-check.md) (draft, not a legal search). Rows higher up this page keep the old names as history; these replace them.

| Old name | New name |
|---|---|
| First Chair, Left Coast's paid membership | Early Tide |
| HarborCare, Harbor Point Clinic's patient portal | TideChart |
| Eastside High | Drydock High. Its esports team is still the Eastside Riptide, after the neighborhood |
| Mr. Felix Arroyo, Gullwing Middle | Mr. Felix Olmedo |

## The Open Door, Null Society's game (2026-12-28, veto any)

| Name | What it is |
|---|---|
| **The Open Door** | The first chapter of Null Society's challenge, 32 locks. **Picked by parallax 2026-12-28** |
| `vela-trials` (`install`, `students`, `teams`, `repair`, `reset`, `undo`, `keys`, `check`), services `vela-trials` and `vela-trials-web`, image `vela-trials:1`, containers `vela-trials-student-01` and so on | The command on ep-10 that runs the game |
| Ports 2200 (page), 2201 to 2212 (teams), 2221 to 2260 (students) | Where the game answers |
| lock, key, seat | A level, its password, and one student's copy |
| `lock32` down to `lock1`, then `zero` | The accounts students sign in to. It counts down, so the end is Null Society's own slashed zero |
| "nothing" | The first password, from "You are nothing to them." |
| Lock titles: The front desk, Lost and found, Rude names, Tide tables, The boat that never signed in, Five hundred envelopes, Wrong year, Not a photo, Inside the machine, Turned away, Two lists, Too much noise, Talk like a machine, Seven letters late, Boxes in boxes, Your own vault, The one you can read, Follow the signs, The forged ticket, The one that fits, The fuel bill, The turnstile, Still running, The night shift, The harbor line, Wrong number, The private line, Ten seconds, What she deleted, Staff only, Two hundred phrases, Build the tool | The 32 locks |
| Odette Marsh; Ballast; the Kestrel Bay Harbor Office | The night clerk whose notes help the player, her cat, and the office that gave permission for the game (Odette left the story, parallax 2027-01-02) |
| `ferry-terminal`, account `tide` | The old computer's name, and the account its harbor services run under |

## Sandbox install, ep-02 add-ons and game backup (2026-12-29, veto any)

| Name | What it is |
|---|---|
| `vela-setup --clamav`, `vela-setup --media` | The ClamAV and file sharing add-ons for ep-02 |
| `vela-media` (`status`, `reset`) | Checks and resets the Campaign 5 media server practice |
| Sample files in /srv/media: `IMG_0412.png`, `VID_20261114.avi`, `New Recording 7.wav`, `cake order FINAL final.png` and so on | Untidy on purpose, for students to sort |
| `vela-sandbox build`, `vela-sandbox watch`, service `vela-sandbox-watch`, "locked" and "unlocked" | Builds the sandbox's images; the watchdog that stops it if the seal breaks; its state before and after the isolation test |
| `vela-sandbox-arm64.tar`, `vela-sandbox-amd64.tar` | The sandbox's images in the offline bundle |
| `vela-trials rebuild` | Makes every seat again from the saved keys, for a restore |

## AP Cyber range tools built 2026-12-29 (veto any)

| Name | What it is |
|---|---|
| range play `supply-notes` (`--install`, `--reset`, `--stop`, `--status`) | The Flask notes app with five flaws on ep-02:5000 (Campaign 14). App at `/srv/supply-notes` |
| range play `lure-page` (`--start`, `--stop`, `--visits`, `--status`) | The Left Coast Boardshop phishing lure on ep-10:8081 (Campaign 2) |
| range play `asset-sheet` (`--start`, `--stop`, `--status`) | The out-of-date inventory on the team share, served on :8090 (Campaign 8). Ghost row `kiosk-01`; the device left off the sheet is `ap-01` |
| team share folder `/srv/vela-lab/share` on :8090 | Where the asset sheet (and later data plays) live; the "team share" path and port are picks |
| range play `store-breach` (`--start`, `--fields`, `--stop`, `--status`) | Staged store breach from sen-RT1 (Campaign 15). Fake paste site on :8099; made-up export |
| range play `zoo` (`--release N`, `--release-all`, `--target`, `--order`, `--undo`, `--status`) | Six malware stand-ins to ep-01/ep-02 (Campaign 8). Lab folder `~/zoo-lab` in the SSH account's home; default SSH user `lab` |
| `vela-shelf` (`setup`, `fill`, `close`, `open`, `client`, `status`) | The package shelf on vela-01: apt-cacher-ng on :8041 with a `/debian` remap; settings in `/etc/vela/shelf.env` (Campaign 9) |

## Class features (2026-12-29)

| Name | What it is |
|---|---|
| Views "Hunt", "Red vs blue", "AI helper" | New tabs in Vela |
| Panels "Saved detections", "Red vs blue score", "AI triage helper" (ids `saved-detections`, `team-score`, `ai-helper`) | What a class uses in Campaigns 1, 7, 15 and 16 |
| "Save as detection", "Test on stored events", "Anomaly threshold" | Buttons and words for detections |
| "Call it", "Log it", "End the round", results "called in time", "called late", "alert, nobody called", "gap: no alert" | Words on the score panel |
| "Classroom controls": "Clear it", "Bring back" | In the Action toolkit, for admins |
| Stages "Recon: looking around", "Access: trying to get in", "Action: doing something inside", "Not an attack" | What the AI helper can answer |
| `vela-helper on/off/remove`, container `vela-helper`, `VELA_HELPER_URL`, `VELA_HELPER_THREADS` | The AI helper on vela-01 |
| `vela-watch add/arm/remove`, `/etc/vela/watch.txt`, `VELA_WATCH_FILE`, words READ, CHANGED | The Animus file watch |
| `vela.detection`, `vela.batch`, `osquery.watched_files`, rules 1300001 and up, 1200006 to 1200009 | Fields and rule numbers |

## 2026-12-29 range-tool build (continued)

| Name | Where | What it is |
|---|---|---|
| `threat-brief` | range play (cyb-p01) | three adversary replays (A/B/C) + case files on the team share |
| `threat-a-null-society-scan`, `threat-b-static-gulls-deface`, `threat-c-copperhand-export` | scenario ids | the three threat-brief replays |
| `pretext` | range play (cyb-p03) | help-desk call script + four tactic cards on the team share |
| `state-rules` | range play (cyb-p15) | made-up state breach-notification rules card on the team share |
| Pacifica | made-up U.S. state | the fictional state whose breach rules the state-rules card states (modeled on typical U.S. laws; no real advice) |
| Jordan Vale | pretext call | the made-up "new manager" caller in the help-desk script |
| `vela-arpwatch` (detego/sensor/vela_arpwatch.py) | sensor detector (cyb-p05) | raises "VELA ARP: one MAC claims two addresses" (rule id 1100010) in LIVE |
| `weblog-forward` | range play (cyb-p11, cyb-p15) | tails ep-10's store access log and posts each line to Vela as a web.access event |
| `leftcoast-day` | range play (cyb-p16) | capstone setup: plants the per-endpoint starting weaknesses (ep-01/02/10) and resets them |
| `bmartin`, `cfoster`, `dkruse` | made-up ep-01 staff accounts | the weak-password accounts leftcoast-day plants for the capstone |

## Null Society online (2026-12-29)

| Name | What it is |
|---|---|
| the-open-door.parallax-labs.org, platform-zero.parallax-labs.org | The two home sites |
| `null-society-repo` | The private repo for both (asked for by parallax) |
| **Green Friday** | The first set on Platform Zero: the night every screen at WorstBuy turned green |
| Exhibit 0 to Exhibit 12 | Its challenges |
| **Dale Pruitt**, sign-gull-09, RETURNS-PC-2, staff-09, staff-17, Pretzel Planet | An assistant manager at WorstBuy, machines, accounts and a mall neighbor in Green Friday's evidence |
| Callsign and passphrase, such as harbor-lantern-42 | How students sign in at home: made up by the site, no personal information |
| **Home codes** | The group in CTFd where students type codes earned at home, for no points |
| New home locks: The light switch, Pack the crate, The wrong signal, Close up for the night, Who's still home, Forty phrases | Locks that only the home version of The Open Door has. The home order is gentler than the lab's |
| dock0 | The harbor network's name on the home version's computer |

## Proposed 2026-12-29: downloads without GitHub

| Name | What it is |
|---|---|
| `parallax-labs.org/get/` | Where lab devices download Vela and its scripts (no account or key) |
| `parallax-labs.org/terms/` | The terms of use as a web page |
| `publish-vela.py`, `build-get.mjs`, `public/vela/` | In the website repo: copy Vela's public files over, pack them at each deploy, and the copy itself |
| `VELA_GET` | Setting for tests: a different download address for the setup scripts |

## Bring-up order (2026-12-30)

| Name | What it is |
|---|---|
| `docs/setup/bring-up-order.md` | Guide: plug an already-built range back in, one device at a time. Site slug `bring-up-order` |
| `adm-range-off.ps1` | Script on adm-01 that turns off every lab computer in a safe order, vela-01 last (2026-12-31) |
| `lab-off` | Short command on adm-01 that runs `adm-range-off.ps1`; made once with its `-Setup` option (2026-12-31) |
| `lab-check` | Short command on adm-01: runs every device's own check, one line per device. Same script, with `-Check`; made by the same `-Setup` (2026-12-31) |
| `vela-tools` | Folder in the admin's home on adm-01 that holds the script, when there is no copy of the repository |

## Kestrel Bay: Zero Trust (2026-12-31)

| Name | What it is |
|---|---|
| **Kestrel Bay: Zero Trust** | The game, in the story made by Null Society (named by parallax, 2027-01-01; was "Project: Green Light", then "The Green Light Job"). The web address and folders stay green-light |
| **Norm Default** | The player, Temporary Assistant Junior Investigator |
| **Mei**, **Tevin**, **Kim from Returns** | A cook and a cashier at Bao Down, and a WorstBuy worker |
| Rover, pager, street creds | The night patrol robots at WorstBuy, the thing that puts them to sleep, and the points |
| Level names | First day, Look first, A message from the boss, The shop that wasn't there, The exchange, Two in the morning, Smile As-Is, The rooftops, The loading dock, Locker 12, The room that runs the screens, Seven o'clock, Platform Zero |
| Course level names | First ticket, First watch, The robot that did as it was told, Launch day, The long way across |
| Words on signs in the game (2027-01-01) | Lock Shop, on the street by the cafe; WorstBuy banners: Good-ish, As-Is Days, Why Not, Fine Prices |
| Character creator (2027-01-01) | Eyes: Cool, Angry, Sleepy, Bold, Surprised, Smug, Driven, Steady. Mouths: Smile, Grin, Smirk, Frown, Lips, Braces. Noses: Button, Wide, Dot, Shiny, Ridge. Glasses: Square, Specs, Cat-eye, Retro, Round, Shades, Aviator, Sport |
| Kestrel Bay High ID | School colors ultramarine and aqua (parallax picked, 2027-01-02), a kestrel on the badge, "Orientation desk" as the speaker, "Smile. This one lasts four years." |
| Theo Yoon (Tae-oh at home), Brandon Yoon | Kestrel Bay: Zero Trust story people: the player's second friend (parallax liked Theo / Tae-oh, 2027-01-02) and his senior brother (not confirmed) |
| Skate pack, with Pack, Deck, Wheels | Kestrel Bay: Zero Trust character creator: backpack with an LCBS skateboard (2027-01-02). Its deck designs: LCBS Logo, Palm Coast, Neon Canyon, Neon Street, Paint Alley, Data Tunnel, Long Exposure, Sticker Pile (names of parallax's boards) |
| Porthole | The web browser on the computers in the game (2027-01-02) |
| RNG (Ride N Go): Tow truck, Ice cream truck, Hearse, Limousine, Parade float, Regular car; Common to Legendary | The game's rides home (RNG is parallax's pick; the vehicles and how rare they are, Claude's, 2027-01-02) |
| Hot Fix, Blue Screen, 404 | Drinks at Glitch & Grind in the game (2027-01-02) |
| Halfway In, Human Keyboard, The Door Is Open | The game's first three achievements (2027-01-02) |
| `act1.js`, `jobs.js`, `review.js`, `act-one-art.md` | Files of the game's later days, its Platform Zero jobs and the list of placeholder art |
| Homework, Grades, Recycling | Icons on the school computer's home screen |
| Room 127 | The computer lab at Kestrel Bay High, on the class schedule |
| `story.js`, `parts.js`, `computer.js`, `pc.html`, `parallax.js`, `admin.html`, `town.html` | Files of the game's opening, its admin page and the older town demo |
| **Seawall Security** | The security firm AP Cybersecurity students work for (parallax picked, 2027-01-02). Domain seawallsecurity.example. A quick web search found no security company with the exact name; not a legal check |
| Marisol Tran | Head of Seawall Security's SOC (Claude's pick, 2027-01-02, veto any) |
| **Kestrel Bay High** | New name of Foundry Tech High (parallax picked, 2027-01-02). The team names Foundry Forge and Flag Foundry still come from the Foundry district |
| coins; Cut 40, Color 20, bright Color 35; 500 to start | Kestrel Bay: Zero Trust money and the Root Access salon's prices (stand-ins, 2027-01-02). All in `creator/money.js` |
| Your closet, Above your bed; Wear this, Hang it up, Never mind | Titles and buttons of the closet and poster screens (2027-01-02) |
| Left Coast, Glitch & Grind, Root Access, Lighthouse, Bare wall | Posters for the player's bedroom (2027-01-02); the middle three are stand-in pictures |
| Hacker handles, first word (2027-01-02, switched off) | Arctic, Atomic, Chrome, Cobalt, Crimson, Cyber, Echo, Electric, Frozen, Galactic, Ghost, Hollow, Hyper, Indigo, Infinite, Iron, Jade, Lucky, Lunar, Midnight, Mirror, Neon, Northern, Obsidian, Onyx, Paper, Phantom, Quantum, Radio, Rogue, Shadow, Silent, Silver, Solar, Sonic, Static, Stray, Thunder, Turbo, Velvet |
| Hacker handles, second word | Anthem, Arrow, Breaker, Byte, Cascade, Cipher, Circuit, Comet, Compass, Cursor, Drifter, Ember, Firewall, Flux, Glitch, Horizon, Kernel, Meteor, Nomad, Nova, Orbit, Packet, Pilot, Pixel, Prism, Protocol, Pulse, Riddle, Rocket, Runner, Scout, Signal, Sonar, Spark, Storm, Token, Vector, Vertex, Voltage, Wanderer |
| Website handles | A random friendly adjective, an animal and a number, like Brave Otter 42. Lists in `server/sp/lib/handles.ts` of the Platform Zero repo |
