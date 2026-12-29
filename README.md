# Vela

**A SOC teaching platform where students monitor and defend real and sandboxed networks.**

*Parallax Labs · an independent project*

> ⚠️ **Authorized educational networks only.** Vela is for monitoring networks
> you own or are explicitly authorized to monitor. Every user must have
> permission from the network owner before running Vela in LIVE mode. RED team
> tooling runs only inside the isolated TEST sandbox, or against the listed
> targets of a network whose owner signed a written penetration-test
> authorization (the Volenti mark). See
> [docs/classroom-use.md](docs/classroom-use.md).

---

## What Vela is

Vela gives students a working Security Operations Center (SOC): a dashboard, an
alert queue, cases, and plain-language explanations of what each alert means
and how it maps to MITRE ATT&CK. Students take on team roles:

| Team | Icon | What they do | Modes |
|---|---|---|---|
| **BLUE** | 🛡 shield | Detect, triage and respond | TEST and LIVE |
| **PURPLE** | 🔁 loop arrows | Joint exercises, detection-gap analysis, rule tuning | TEST and LIVE |
| **RED** | 🎯 target | Attack sandboxed targets | **TEST** (LIVE only on a Volenti-marked network) |

A **Teacher** role manages ranges, scenarios and grading.

### Two modes, one data model

- **TEST · SANDBOX**: a scenario engine, pcap replay, and attacker/victim
  containers on an isolated network with no route to anything real.
- **LIVE**: real sensors watching the lab network the range is attached to.

The dashboard, alert queue and case workflow are identical in both modes. Only
the event source differs, and every event is tagged with its mode.

### How it is built

Vela **assembles proven open-source sensors** (Suricata, Zeek, nftables, and a
log shipper) and **builds the teaching experience** on top: the dashboard,
alert explanations, cases, ATT&CK mapping, scenarios and grading. It is
designed to run on Raspberry Pi 5 sensors.

### Why "Vela"

The Vela satellites of the 1960s were built to detect nuclear tests. While
watching for threats, they discovered gamma-ray bursts: detection that finds
the unexpected. "Parallax", seeing from two vantage points, names the lab.

## Status

🚧 **Phase 1 to 2: foundation and BLUE core.** Runs today in **TEST mode**
on synthetic traffic, and on a mini PC as a single-box Capitolium range.
Phases 2 to 6 are prototyped on `main` and wait for real-hardware runs.
Current status and dates: [docs/roadmap.md](docs/roadmap.md).

- **Demo, no install:** double-click [`ui/index.html`](ui/index.html)
  (simulated data).
- **Lab guides:** [docs/range-builds.md](docs/range-builds.md) (provision each device once, then build a Capitolium, Reference or Animus range); student labs in [docs/student-labs.md](docs/student-labs.md),
  also at <https://parallax-labs.org/guides/>.
- **Runbook:** [docs/runbooks/phase-1-bring-up.md](docs/runbooks/phase-1-bring-up.md)
  (works offline from a USB bundle).

LIVE mode is for **authorized educational networks only**, monitored with
permission (see [docs/classroom-use.md](docs/classroom-use.md)). See
[SPEC.md](SPEC.md) for the vision, hard rules and roadmap.

## Documents

- [SPEC.md](SPEC.md): vision, modes, roles, hard rules, architecture, roadmap
- [CLAUDE.md](CLAUDE.md): how this project is built and the rules for contributors (human or AI)
- [docs/brand.md](docs/brand.md): palette, team colors, severity scale, mode treatments
- [docs/classroom-use.md](docs/classroom-use.md): authorization and acceptable use
- [docs/decisions/](docs/decisions): architecture decision records
- [docs/event-schema.md](docs/event-schema.md): event fields (ECS + `vela.*`)
- [docs/runbooks/](docs/runbooks): step-by-step setup guides
- [docs/roadmap.md](docs/roadmap.md): status, what's next, and estimated dates
- [docs/range-builds.md](docs/range-builds.md): the numbered lab progression and lab addresses
- [docs/names-to-confirm.md](docs/names-to-confirm.md): every name Claude picked (parallax can veto any)

## License

Copyright (c) 2026 Parallax Labs. All rights reserved. Free to use in class and at
home; no copying, changing, selling or republishing beyond what the
[terms of use](LICENSE) allow.

Vela is an independent project of Parallax Labs. It is not affiliated with
Parallax Inc., Sanctum Security, or any other company using a similar name.

## Credits

Drafted with **Claude** (Anthropic) as an AI assistant. All decisions on
pedagogy, policy and naming are made by Parallax Labs.
