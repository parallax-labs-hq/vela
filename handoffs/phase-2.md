# Handoff: Phase 2 overnight build (branch `phase-2`)

Built 2026-12-12 overnight by Claude (Anthropic) at parallax's request ("build
future phases and test them") on the `phase-2` branch. **Merged to `main`
on 2026-12-14** with parallax's approval. Everything new is off by default
or additive, so Lab 0A, Lab 0B and the one-line installer work as before.

Every feature below was built and tested in a sandbox: unit tests (25 tests,
`python3 -m unittest discover -s tests`), Vector's own config tests, the full
station stack under Docker Compose with replayed synthetic pcaps, a separate
arx store receiving forwarded events, and the UI driven in headless Chrome at
2560 x 1080. Not tested: a real Raspberry Pi (ARM64) and real lab hardware.

## What was built

| Area | Phase | What it does | Where |
|---|---|---|---|
| Benchmark runner | 1 (ADR 0001) | Runs tests 1, 2, 3, 4, 6 hands-free, puts settings back (even after Ctrl+C), stops early if the disk gets full, cleans up the synthetic logs | `scripts/bench/vela-bench-run.sh` |
| Disk protection | 1 | Store keeps every alert but caps other events per second and in total | `detego/store/vela_store.py` |
| Triage | 2 | New / Investigating / Resolved, with a disposition (true positive, false positive, benign), analyst name and note | store API + Alert queue |
| Plain-language explanations | 2 | Every alert gets "What happened / Why it matters / Check next", by rule, then ATT&CK technique, then category | `detego/store/explain.json` |
| Cases | 2 | Group alerts into an incident: timeline, ATT&CK techniques, notes, status, Markdown incident report | store API + Cases module |
| Zeek | 2 (ADR 0002) | Optional second sensor behind the `zeek` compose profile; same capture rules as Suricata; logs mapped to ECS | `detego/zeek/`, shipper |
| Shared capture guard | 1/2 | Hard rule 1 checks in one place for every sensor (no `ip` command needed); tested against the real kernel | `detego/sensor/vela_guard.py` |
| Passive discovery | Later (external networks) | Every address seen in traffic, what it serves, a role guess; nothing is scanned | store + Discovered hosts module |
| Lookups (Instruo) | Instruo | Offline CVE, CISA known-exploited and MITRE ATT&CK search | `instruo/lookup/`, Lookups module |
| Packet viewer (Instruo) | Instruo | Read a capture packet by packet: layers and bytes (checked against tshark) | `instruo/pcap/`, Packet viewer module |
| Scenario files | 3 | Scenario 001 as a YAML file with the techniques each step should raise | `scenarios/` |
| Detection coverage | 5 (PURPLE) | Per step: detected or gap, time to detect, alerts, triaged; Markdown gap report | store + Detection coverage module |
| Class coverage on arx | 6 | Every station's current run and last full run on the class wall | `/api/coverage/stations` |
| RED sandbox (PROTOTYPE) | 4 | A sealed practice network: Snapgram target, RED attacker playing scenario 001 as live traffic, a normal "client"; Suricata and Zeek watch its bridge. Off by default (`sandbox` profile) | `sandbox/`, compose, `VELA_TEST_SOURCE=sandbox` |

Revelo changes: Analyst view now has Cases and Lookups; Network view has
Discovered hosts; Wall view has Detection coverage; a new **Tools** view has
the packet viewer and lookups. Everything still opens offline by
double-clicking `ui/index.html` (demo data kept in the browser).

## Found while testing (worth knowing before the benchmarks)

1. **Benchmark log volume.** The synthetic benchmark load is thousands of tiny
   connections per second. At 50 Mbps it wrote about 1.3 GB of Suricata logs
   and about 1 GB of stored events **per minute** on a fast PC. A 50-minute
   test 6 at that rate could fill a Pi's disk. The runner runs test 6 at a
   class-like 10 Mbps, watches free space, and empties the synthetic logs and
   events afterwards. The manual steps in the Phase 1 runbook do not.
2. **Inbox pcaps were never deleted** (main too): Suricata runs as an
   unprivileged user and cannot delete the files replay writes as root, so
   `pcap-inbox` grows (about 5 MB an hour). The branch's replay removes its own
   files after 10 minutes.

## Try it

Benchmarks on a sensor installed from main (Lab 0A or 0B), one line:

```bash
curl -fsSL https://raw.githubusercontent.com/parallax-labs-hq/vela/main/scripts/bench/vela-bench-run.sh | sudo bash -s -- all
```

That runs tests 1, 2 and 6 (about 80 minutes). Each test alone: replace `all`
with `1`, `2` or `6`. A quick 5-minute check of each: put
`VELA_BENCH_MINUTES=5` before `bash`. Tests 3 and 4 (Zeek) need the branch
installed.

Fresh install (main now includes everything):

```bash
curl -fsSL https://raw.githubusercontent.com/parallax-labs-hq/vela/main/scripts/get-vela.sh | sudo bash -s -- --role station --name sen-N2
```

Lookups database (build at home, online, then copy):

```bash
python3 instruo/lookup/vela_lookup.py build lookup.sqlite3 --kev --attack --fetch-kev-cves
sudo mkdir -p /var/lib/vela/store/instruo && sudo cp lookup.sqlite3 /var/lib/vela/store/instruo/
```

Turn Zeek on: in `/etc/vela/vela.env` set `COMPOSE_PROFILES=test,zeek`, then
`sudo systemctl restart vela`.

RED sandbox prototype (branch installed, TEST mode): in `/etc/vela/vela.env`
set `VELA_TEST_SOURCE=sandbox` and `COMPOSE_PROFILES=test,sandbox` (add
`,zeek` for Zeek too), then `sudo systemctl restart vela`. The attacker plays
scenario 001 live; Detection coverage should show 4 of 4. In the overnight
test every step was detected within 1 to 6 seconds. Put both lines back to
turn it off.

## Decisions for parallax

1. **Names**: decided 2026-12-14: Claude names, parallax may veto. Every new name is listed in
   [docs/names-to-confirm.md](../docs/names-to-confirm.md) under "overnight
   build". Nothing new was given a Latin name.
2. **Merge plan**: decided 2026-12-14, merged all to main.
3. **SPEC and ADR updates** (not made; recorded decisions need your OK):
   ADR 0002 add Zeek as built behind a profile; SPEC roadmap status for
   Phases 2, 3, 5 and 6; triage states and dispositions; scenario file format.
4. **Phase 4 sandbox design (ADR 0003, not written).** A working prototype
   is on the branch so you can judge it, but hard rule 2 depends on this
   design, so it needs your decision before it merges. How the prototype
   keeps RED in:
   - a Docker **internal** network (no route out), bridge `vela-sbx0` with
     **no address on the host** (no way in); tested: the internet, the host,
     the lab range and the Docker bridge were all "Network is unreachable"
     from inside, and the host had no route in;
   - Docker's own drop rules for traffic entering or leaving the bridge;
   - the attacker checks it is sealed (no default route, address inside
     203.0.113.0/28, outside addresses unreachable) and refuses to start
     otherwise; every container drops all Linux capabilities except the one
     it needs;
   - sensors capture the bridge only if it is a `vela-sbx*` bridge with no
     address (same guard as the test link).
   Open choices: this design vs a separate network namespace with an
   nftables ruleset; real attack tools (Nmap, Hydra, sqlmap) vs the current
   standard-library attacker; when a station may run it (TEST only today).
5. **Animus** (host monitoring) was not started.

## Next steps (proposed)

- Run it on a Pi 5 (ARM64 images, real timings) once the wireless student lab exists (benchmarks on hold until then, parallax 2026-12-14).
- Benchmarks 3 and 4 with Zeek, then decide whether Zeek is on by default.
- Phase 4: ADR 0003 for the sandbox design, then real attack tools and more targets.
- Forward triage and cases to arx so the class wall can grade them.
- Lookups database inside the offline USB bundle.
