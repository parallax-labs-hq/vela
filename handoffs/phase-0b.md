# Handoff: Phase 0B (hardware and topology)

Paste everything below the line into a new chat to start Phase 0B.

---

# Vela: Phase 0B kickoff (hardware and topology)

You're joining Phase 0B of **Vela**, a SOC teaching platform by Parallax Labs.
The repo is `parallax-labs-vela/vela`. Read `CLAUDE.md` and `SPEC.md` first;
they are the source of truth. Ask before changing any recorded decision, and
propose names rather than improvising them.

## Where things stand

- Phase 0A is done: README, SPEC, CLAUDE.md, LICENSE (MIT), `.gitignore`,
  brand guide, classroom-use doc, ADR template.
- No runnable code yet.

## Goal of this phase

Choose the station hardware and network topology, and record it as
`docs/decisions/0001-hardware-topology.md` using the ADR template.

## Options to compare

- **A. Self-contained Pi:** each Raspberry Pi 5 runs sensors, pipeline,
  storage and dashboard.
- **B. Pi sensors + class server:** Pis capture; a class server stores events
  and serves the dashboard.
- **C. Hybrid:** light local dashboard on each Pi, aggregation on a class
  server when present.

## Questions to answer

1. Can a Pi 5 (Raspberry Pi OS Trixie, Docker) run Suricata with a realistic
   ruleset and Zeek together at lab traffic levels? CPU, RAM, thermals,
   dropped packets.
2. Storage: microSD vs NVMe; log volume per class period; retention.
3. Network layout: onboard radio as lab AP, USB radio as uplink, sandbox
   bridge; where nftables rules live; how hard rule 2 (sandbox has no route
   out) is enforced by architecture.
4. Where the MikroTik gear fits (mirror port, uplink, separate lab segment).
5. Station naming scheme (idea: bright stars such as VEGA, LYRA, ALTAIR).
6. Bill of materials per station and per class.

## Constraints

- Hard rules in CLAUDE.md section 2 apply to every option.
- State the Pi resource cost of every recommendation.
- Research current benchmarks and documentation; cite sources.
- Plan benchmarks milo can run on real hardware; record results in the ADR.

## Deliverables

- `docs/decisions/0001-hardware-topology.md` (Accepted once milo approves)
- Updated SPEC.md sections 5 and 10
- `handoffs/phase-1.md`

## Before starting

Confirm with milo that the admin items are handled or in progress:
employment-agreement check for outside-work clauses, and admin sign-off before
any LIVE classroom use.
