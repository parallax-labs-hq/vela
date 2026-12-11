# Handoff: Phase 0B (hardware and topology)

Paste everything inside the code block below into a new thread to start
Phase 0B.

```text
# Vela: Phase 0B kickoff (hardware and topology)

You're starting Phase 0B of Vela, a SOC (Security Operations Center) teaching
platform by Parallax Labs. The person you're working with is "parallax", the
lab owner (use they/them).

## Read first (source of truth)
1. parallax-labs-hq/.github  lab-rules.md (accounts, naming, data, git, commits)
2. parallax-labs-hq/vela     CLAUDE.md, then SPEC.md
3. parallax-labs-hq/.github  brand/pathway-themes.md and vela/docs/brand.md
Ask before changing any recorded decision. Propose names; never improvise them.
parallax is newer to git: spell out every git command with a one-line
explanation. Clone path on parallax's Windows machines: ~/dev/<repo>.

## How the lab is organized
- Parallax Labs (GitHub org parallax-labs-hq, personal accounts only) is the
  independent home for everything parallax builds: tools (Vela, Cadence,
  Equity Picks, Math 1 Arcade), the website (parallax-labs.org), and the
  curriculum and ideation tracks (ai-edu and the course repos).
- Omega Blue CS is the school-facing delivery side: lessons and class use,
  where tools are adopted like any outside open-source tool. Keep school
  account names, school names and student details out of public repos.
- Work happens in one project, one thread per phase or workstream. Each phase
  ends by answering the next phase's open questions, updating SPEC.md and
  docs, and writing handoffs/phase-<next>.md.
- Commit straight to main for now (PRs later). Author p4r4114x with the
  GitHub noreply address; Claude commits carry a Co-Authored-By trailer.

## Where things stand
- Phase 0A done: README, SPEC, CLAUDE.md, MIT LICENSE, .gitignore (data rule),
  docs/brand.md, docs/classroom-use.md, ADR template, this handoff.
- Lab-wide rules live in .github/lab-rules.md; each repo's CLAUDE.md points
  there. Vela's five hard rules stay written out in full in vela/CLAUDE.md.
- Brand direction: palette cyan #22d3ee -> purple #a78bfa -> magenta #f472d0
  on Night #0f1020, gradient always in that order. Pathway themes: the
  gradient is the pathway (CSP -> Networking -> Cybersecurity) with an "edge"
  dial by grade band; Vela sits at the top of the dial. The parallax-labs.org
  site uses a "SOC wall" style (dashboard panels on Night, mono labels, clean
  Cadence art, no cheesy glows). Vela's own UI should feel like that wall.
- No runnable code yet.

## Goal of this phase
Choose the station hardware and network topology and record it as
docs/decisions/0001-hardware-topology.md (from docs/decisions/0000-template.md).

## Do first: capture Vela's end-state tools inventory
Before comparing hardware, list every tool the finished Vela includes (sensors
such as Suricata, Zeek, nftables, a log shipper; event store; dashboard;
scenario engine and pcap replay; RED attacker/victim containers; teacher
console; grading), with what each needs (CPU, RAM, storage) and which phase
adds it. Propose where it lives in the repo (for example docs/tools-inventory.md;
name to be approved) and resolve SPEC.md open question 12. The topology must
fit the end state, not just Phase 1.

## Options to compare
- A. Self-contained Pi: each Raspberry Pi 5 runs sensors, pipeline, storage
  and dashboard.
- B. Pi sensors + class server: Pis capture; a class server stores events and
  serves the dashboard.
- C. Hybrid: light local dashboard on each Pi, aggregation on a class server
  when present.

## Questions to answer
1. Can a Pi 5 (Raspberry Pi OS Trixie, Docker) run Suricata with a realistic
   ruleset plus Zeek at lab traffic levels? CPU, RAM, thermals, dropped packets.
2. Storage: microSD vs NVMe; log volume per class period; retention.
3. Network layout: onboard radio as lab AP, USB radio as uplink, sandbox
   bridge; where nftables rules live; how hard rule 2 (sandbox has no route
   out) is enforced by architecture.
4. Where the MikroTik gear (bought for AP Networking) fits: mirror port,
   uplink, separate lab segment.
5. Station naming scheme (idea: bright stars such as VEGA, LYRA, ALTAIR).
6. Bill of materials per station and per class.

## Constraints
- Vela's hard rules (vela/CLAUDE.md section 2) apply to every option.
- State the Pi resource cost of every recommendation.
- Research current benchmarks and docs; cite sources.
- Plan benchmarks parallax can run on real hardware; record results in the ADR.

## Deliverables
- Tools inventory doc (name approved by parallax) and SPEC.md question 12 closed
- docs/decisions/0001-hardware-topology.md (Accepted once parallax approves)
- Updated SPEC.md sections 5 and 10
- handoffs/phase-1.md

## Open admin items (ask parallax for status before starting)
- Employment agreement checked for any clause claiming outside work or IP.
- Admin sign-off in writing before any LIVE classroom monitoring, plus a
  student acceptable-use agreement (checklist in docs/classroom-use.md).
```
