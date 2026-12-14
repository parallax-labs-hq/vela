# Handoff: Phase 1 (foundation)

Start Phase 1 in a new thread of the Parallax Labs project. Claude reads this
file from the repo; you don't need to paste it. (If you ever do start outside
the project, paste everything inside the code block below.)

> **Progress (2026-12-11, build night):** the station stack is built and
> tested in TEST mode (ADR 0002, proposed): `detego/`, `deploy/`, `scripts/`,
> Revelo's live feed, the installer and offline USB bundle, benchmark scripts
> and [docs/runbooks/phase-1-bring-up.md](../docs/runbooks/phase-1-bring-up.md).
> Names picked that night await review in
> [docs/names-to-confirm.md](../docs/names-to-confirm.md). Still to do: run on
> a real Pi, benchmarks, then LIVE on the lab network.

> **Names (note added 2026-12-14):** this handoff uses the retired device
> names (castor, pollux, specula, vigil-NN). Today's defaults are role codes
> (rsw-01, ap-01, sen-N1 ...; SPEC section 5), and names follow the
> pick-and-veto rule in CLAUDE.md. Status and dates: [docs/roadmap.md](../docs/roadmap.md).

```text
# Vela: Phase 1 kickoff (foundation)

You're starting Phase 1 of Vela, a SOC (Security Operations Center) teaching
platform by Parallax Labs. The person you're working with is "parallax", the
lab owner (use they/them).

## Read first (source of truth)
1. parallax-labs-hq/.github  lab-rules.md (accounts, naming, data, git, commits)
2. parallax-labs-hq/vela     CLAUDE.md, then SPEC.md
3. vela/docs/decisions/0001-hardware-topology.md (accepted)
4. vela/docs/tools-inventory.md and vela/docs/reference-lab.md
5. parallax-labs-hq/.github  brand/pathway-themes.md and vela/docs/brand.md
Ask before changing any recorded decision. Propose names; never improvise them.
parallax is newer to git: spell out every git command with a one-line
explanation. Clone path on parallax's Windows machines: ~/dev/<repo>.
When parallax asks a question, answer it; don't start work unless asked.

## Where things stand (end of Phase 0B, 2026-12-11)
- Topology: hybrid (ADR 0001). Each Raspberry Pi 5 8 GB station is a complete
  small SOC; a class server (`arx`, a spare x86 PC) aggregates events and
  runs heavy tools; MikroTik is the class network backbone.
- Device names (Argo scheme): router + switch `castor` + `pollux`, server
  `arx`, Wi-Fi AP `specula`, stations `vigil-01`, `vigil-02`, ...
- Station: onboard radio = lab AP (LIVE capture only here); USB radio =
  uplink when standalone; sandbox in its own namespace with no route out
  (nftables as a second layer).
- docs/reference-lab.md is the equipment guide other teachers follow
  (starter, classroom reference, classroom budget tiers).
- MikroTik RouterOS scripts are deferred by parallax (SPEC Q13).
- parallax reported the admin items done (employment agreement check, LIVE
  admin sign-off, student acceptable-use agreement).
- No runnable code yet.

## Goal of this phase
One station (`vigil-01`) in LIVE mode on the lab network parallax controls:
Suricata -> log shipper -> light event store -> minimal dashboard, with
event schema v0.1 and the LIVE mode banner.

## Do first: benchmarks (SPEC Q2)
Walk parallax through the 7 benchmarks in ADR 0001 on a real Pi 5 8 GB using
synthetic traffic only. Give exact commands. Record results in the ADR's
table (adding results to an Accepted ADR is allowed; changing its decision
is not). If a pass bar fails, stop and discuss before building.

## Questions to answer
1. Log shipper: Vector or Fluent Bit (SPEC Q5). State Pi cost.
2. Light station event store that can forward to `arx` (SPEC Q6, Q15).
3. Dashboard stack (SPEC Q6), matching the SOC wall look.
4. Confirm ECS as schema base; first `vela.*` fields (SPEC Q7).
5. Severity hex values, contrast-checked (SPEC Q8).
6. Zeek in Phase 1 or Phase 2 (tools inventory marks it open).
7. Container component names (`vela-<component>`), proposed for approval.
8. Repo layout for code (folders), proposed for approval.

## Constraints
- Vela's hard rules (vela/CLAUDE.md section 2) apply to everything.
- State the Pi 5 resource cost of every choice.
- No LIVE data in the repo; examples use documentation addresses.
- Research current docs and versions; cite sources.

## Deliverables
- Benchmark results in ADR 0001
- ADR(s) for the shipper and event store/dashboard choices
- Running Phase 1 stack on `vigil-01`, with setup steps a teacher can follow
- Updated SPEC.md (sections 5, 6, 10)
- handoffs/phase-2.md
```
