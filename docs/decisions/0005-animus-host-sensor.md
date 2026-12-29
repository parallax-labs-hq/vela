# 0005. Animus: osquery host sensor with change alerts

- **Status:** Host sensor **Accepted** by parallax 2026-12-14 (osquery only, SPEC Q16); the collector design below is Proposed until the first real run
- **Date:** 2026-12-14
- **Phase:** After 1 (Animus, SPEC section 3); Lab 0C
- **Decided by:** parallax
- **Drafted with:** Claude (Anthropic), AI assistant

## Context

ANIMUS is Vela's third fixed mode (SPEC section 3, approved 2026-12-11):
Vela looks inward at **one computer** instead of out at a network. It
needs a host sensor (Detego), a "This machine" view (Revelo) and host
actions (Instruo). SPEC Q16 asks which host sensor, at what cost.

Constraints:

- **No network capture, ever.** The watched machine may sit on a home,
  school or district network that Vela must never capture.
- **Consent.** Only machines the operator owns or is authorized to monitor;
  a participant's own machine needs their written consent
  ([classroom-use.md](../classroom-use.md)).
- **Most watched machines run Windows** (student and staff PCs), so the
  sensor must run natively there. Docker Desktop on Windows cannot see the
  host's processes, services or startup items, so the station's container
  stack does not carry over.
- **Hard rule 3.** Host data stays on the machine (or the lab server) and
  never enters a repository.
- **No lab gear.** Lab 0C is one computer.

## Options considered

### Option A: osquery
- Free, open source (Linux Foundation), one agent for Windows, macOS and
  Linux. The machine is exposed as SQL tables (processes, services,
  startup_items, scheduled_tasks, users, listening_ports ...).
- Pros: no server needed; read-only; the SQL questions are the same skill
  analysts use in Fleet, Kolide and many EDR consoles; about 50 to 150 MB
  of memory.
- Cons: answers questions on a schedule; it does not stream every process
  start the way Sysmon does.

### Option B: Wazuh agent
- Pros: rich rules and file-integrity monitoring out of the box.
- Cons: needs a Wazuh manager (indexer and dashboard on top), far too heavy
  for a one-computer lab, and it duplicates Revelo.

### Option C: Sysmon (Windows only)
- Pros: streams process starts, network connections per process, driver
  loads; the industry standard Windows telemetry source.
- Cons: Windows only; needs a configuration file and an event-log reader;
  per-process network connection events come close to network monitoring
  and need their own rule review.

## Decision

**Option A, osquery only,** as Animus's host sensor on every platform
(parallax, 2026-12-14). Sysmon and the Wazuh agent are not planned; the
other card option, "osquery now, Sysmon later", was not chosen.

How it works (built 2026-12-14 in `detego/host/vela_host.py`):

1. A small collector (Python standard library, no containers) asks osquery
   five questions every 60 seconds: startup items, services (systemd unit files
   on Linux, launchd on macOS), scheduled tasks (crontab on Linux and
   macOS), local user accounts, and listening ports with their process.
   Each round starts osqueryi once per question; no osquery service is
   needed for this slice.
2. The first answer to each question is the **baseline**. Afterwards a
   **new row is an alert** with an ATT&CK technique (startup item T1547,
   service T1543, scheduled task T1053, account T1136; listening port has
   no technique) and a **removed row is an event**. Vela host rules use ids
   1200001 and up, with plain-language explanations in
   `detego/store/explain.json`.
3. Records go to vela-store on the same machine, which runs with
   `VELA_MODE=ANIMUS`. In ANIMUS the store accepts only host records
   (`osquery.*`) and Vela's own records (`vela.*`). Machine facts (OS,
   uptime, disk, process count) arrive as `vela.host_facts`, kept in memory
   only and served at `/api/host`.
4. Guards: the collector refuses to start unless `VELA_MODE=ANIMUS` and
   `VELA_ANIMUS_ACK=owner-or-consent`. Every network sensor (vela-sensor,
   vela-zeek through vela_guard.py, vela-replay) refuses to start in ANIMUS.

Running it (added 2026-12-14):

5. **Linux (Lab 0C):** `get-vela.sh --role animus` runs
   `scripts/vela-animus.sh install`: osquery from its official GitHub
   release (.deb for arm64 or amd64), Vela in /opt/vela, systemd services
   vela-animus-store and vela-animus-host, settings in
   /etc/vela/animus.env. Nothing starts until
   `vela-animus start --ack owner-or-consent`. `--bind` sets the dashboard
   address (default 127.0.0.1; Lab 0C uses ep-01's lab address so adm-01
   can investigate over the lab cable).
6. **Windows:** `scripts/vela-animus.ps1` does the same with winget
   packages and no services (dashboard on 127.0.0.1 only).
7. **Practice changes:** `scripts/animus-practice.sh` (command
   vela-practice) plants harmless, labeled changes on the watched machine
   so Lab 0C has something to investigate (parallax asked for a "suspect
   device", 2026-12-14): a locked account with no shell, a cron job that
   runs /bin/true, and a service with a web server on 127.0.0.1:8088.
   `clean` removes them all. It runs only where animus.env says ANIMUS with
   the consent setting. **parallax to confirm** this is not "RED tooling"
   under SPEC section 3 ("RED team: never"): it sends no traffic, exploits
   nothing and changes only the machine it runs on, like vela-replay's
   practice traffic in TEST.

8. **Host report** (Instruo host action, 2026-12-14): `/api/host/report`
   and a "Host report" link in the This machine panel give a Markdown
   report of the machine's facts and every change with severity, ATT&CK
   technique, triage and analyst notes.
9. **Check now** (Instruo host action, 2026-12-14): a button in the This
   machine panel posts to `/api/host/check`; vela-host polls that local
   address every 5 seconds between rounds and runs a round at once. Cost:
   one local HTTP request every 5 seconds, negligible on a Pi 5.
10. **Noise control:** services on Linux are read from unit files, not
   loaded units (sign-ins add and remove user@N.service), and UDP
   listeners on ephemeral ports (32768 and up) are ignored (DNS, mDNS
   and DHCP clients pick a new one each start).
11. **File watch** (2026-12-29, proposed with the rest of the collector
   design): `sudo vela-watch add FILE` puts a file or folder on a list, and
   osquery's file table is asked for its times once a round. It never opens
   the file. A read, a change, a deletion or a new file raises an alert (rules
   1200006 to 1200009). It can't name the person: that stays with auditd.
   Linux notes only the first read in a day (relatime), so `add` and `arm` set
   the last-read time back. At most 50 lines. Cost: one more osquery question
   a minute, well under 1% of a Pi 5 core.

## Consequences

- One sensor and one set of skills on every OS; no server, no containers.
- Animus is a scheduled-snapshot sensor: something added and removed within
  one minute is missed. Good enough for persistence (the point of the
  lesson). Real-time process telemetry is out of scope (osquery only).
- Follow-up work: the "This machine" view and Animus banner (Revelo); a
  Windows runner that installs osquery from the official MSI and starts
  vela-store and vela-host natively; then the Lab 0C guide from a real run.
- Not yet tested against a real osquery install (the build environment
  cannot download it). The table and column names follow the osquery
  schema; the first real run checks them.

## Hard-rule check

- [x] Animus captures no network traffic. The listening-ports question
      reads the machine's own socket table, not packets.
- [x] RED tooling never runs in Animus (no RED component reads ANIMUS).
- [x] No LIVE data in the repo: the baseline lives in the data folder
      (`%ProgramData%\Vela\host` on Windows, `/var/lib/vela/host` elsewhere);
      tests use made-up rows only.
- [x] Pi 5 cost (if a Pi is the watched machine): collector about 15 MB of
      memory, idle between rounds; osquery runs for well under a second per
      question, under 1% of one core averaged over a minute; a baseline file
      of a few hundred KB; no thermal change. osquery itself is about 50 to
      150 MB while answering.
