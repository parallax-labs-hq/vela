# Vela roadmap: status and estimated completion windows

*As of Sunday 2026-12-13. Dates are Pacific time. Estimates, not promises:
they are re-forecast at the end of every phase.* Drafted by Claude
(Anthropic) for parallax; parallax decides scope and dates.

> **Status of this file.** Draft for parallax's review. The file name
> `docs/roadmap.md` is on [names-to-confirm.md](names-to-confirm.md).
> Publishing these dates on parallax-labs.org waits for parallax's OK; the
> site's roadmap shows status only.

## 1. How the estimates were made

**Pace so far.** The project started the evening of 2026-12-10. In about
two and a half days:

| What | When | Effort |
|---|---|---|
| Phase 0A: repos, rules, SPEC, brand | 2026-12-10 | one evening |
| Phase 0B: hardware and topology (ADR 0001) | 2026-12-11 | one session |
| Phase 1 software: station stack, installer, Revelo demo, runbook (ADR 0002) | 2026-12-11 | one overnight build |
| Website live on parallax-labs.org, guides reader | 2026-12-11 to 12 | two sessions |
| Lab 0 guides (0A, 0B, 0C planned), lab progression, offline USB guide | 2026-12-12 | one day |
| Phases 2 to 6 prototyped on the `phase-2` branch (25 unit tests, sandbox only) | 2026-12-12 overnight | one overnight build |
| Lab 0A Minerva build run end to end on a mini PC | 2026-12-13 | one evening |

About 85 commits to Vela and 30 to the website in that time.

**What sets the pace now.** Writing code and docs is no longer the slow
part: a whole phase can be drafted overnight. Three things are:

1. **Hardware time.** Every phase has to run on real gear (a Raspberry Pi,
   arx, the router-and-switch) before it counts as done. Each run is roughly
   one evening, and it only happens when parallax is at the bench.
2. **Decisions.** Names, ADRs and merges wait for parallax. Batching them
   (one review sitting for many items) keeps the pipeline moving.
3. **Gear.** Labs 1 to 3 need hardware parallax borrowed from the home
   network or has not bought yet.

**Assumptions.** About two bench evenings a week plus weekends; decisions
answered within a day or two; nothing goes wrong with hardware. **Winter
break dates are an assumption** (roughly 2026-12-21 to 2027-01-04): more
bench time then. If either assumption is wrong, slide the windows to match.

**Confidence.** High: depends only on work already built. Medium: needs one
or two decisions and a hardware run. Low: needs design decisions or gear
not yet bought.

## 2. Windows

### Now to 2026-12-20 (this week)

| Item | Depends on | Window | Confidence |
|---|---|---|---|
| ADR 0001 benchmarks on a Pi 5 (runner on `phase-2` does it hands-free, about 80 minutes) | one bench evening | 12-14 to 12-20 | High |
| Lab 0A run on a Raspberry Pi (already done on a mini PC) | one bench evening | 12-14 to 12-20 | High |
| Lab 0A steps for a mini PC as well as a Pi (lab-cable steps assume a Pi today) | parallax OK to edit the guide | 12-14 to 12-17 | High |
| Naming review: [names-to-confirm.md](names-to-confirm.md), SPEC Q24 (per-device "station" names in code), Q20 (lab names) | one review sitting | 12-14 to 12-20 | Medium |
| Answer Q21 (can a 4 GB Pi be a station?) from the benchmark numbers | benchmarks | 12-16 to 12-20 | High |

### 2026-12-21 to 2027-01-03 (assumed winter break)

| Item | Depends on | Window | Confidence |
|---|---|---|---|
| Merge `phase-2` into `main`, after a test on a spare Pi | spare Pi run, parallax's merge OK | 12-15 to 12-23 | Medium |
| **Lab 0B** reference station on real gear (ep-01, rsw-01, sen-N1, arx, adm-01), first LIVE on the closed lab network | two bench sessions | 12-19 to 12-30 | Medium |
| **Phase 1 closed:** ADR 0002 accepted, handoff to Phase 2 written | Lab 0B | by 12-31 | Medium |
| **Phase 2 BLUE core** accepted (triage, cases, explanations, reports are built; acceptance is running them on Lab 0B) | merge, Lab 0B | 12-22 to 01-03 | Medium |

### 2027-01-04 to 2027-01-31

| Item | Depends on | Window | Confidence |
|---|---|---|---|
| **Phase 3 TEST sandbox:** scenario file format settled (Q9), three to five Snapgram and WorstBuy scenarios with synthetic captures | format decision | 12-28 to 01-17 | Medium |
| **Phase 4 RED:** ADR 0003 (prototype vs. separate network namespace with firewall; which real tools), isolation tests on a Pi | ADR 0003 decision | 01-04 to 01-24 | Low |
| **Phase 5 PURPLE:** detection coverage report is built; add the rule-tuning workflow | Phases 3 and 4 | 01-11 to 01-31 | Medium |
| **Lab 0C / Animus:** host sensor choice (Q16) and consent wording | decision, one test machine | 01-04 to 01-31 | Low |
| **Lab 1** (traffic between endpoints, mirror port; Q25 second sensor port) | ep-02, rsw-01 | 01-09 to 01-24 | Medium |

### February 2027

| Item | Depends on | Window | Confidence |
|---|---|---|---|
| **Phase 6 Classroom:** many stations on one arx class wall (started), assignments, grading | Phases 2 to 5 | 02-01 to 02-28 | Low |
| Student acceptable-use agreement final text (Q10), needed before LIVE classroom use | parallax, school admin | by 02-15 | Medium |
| **Lab 2** wireless (ap-01) | cAP ax | 01-23 to 02-14 | Medium |
| **Lab 3** decouple and segment (rtr-01 hEX S, sw-01 CRS326, VLANs) | buy hEX S and CRS326 | 02-06 to 02-28 | Low |

### Spring 2027 and later

| Item | Depends on | Window | Confidence |
|---|---|---|---|
| External networks: discovery and monitoring with the owner's written permission (Q18 LIVE vs. a fourth mode) | Phase 6, Q18 | March to May 2027 | Low |
| Labs 4 to 8 (proposed: discovery, deception, RED vs. BLUE, two sites, classroom scale) | labs approved, gear | spring 2027 onward | Low |
| Automated response, threat intel, Proto integration | later phases | after classroom use begins | Low |

## 3. Milestones in one line each

| Milestone | Estimate |
|---|---|
| Vela on real Pi hardware with benchmarks recorded | week of 2026-12-14 |
| Reference station (Lab 0B) running LIVE on the closed lab network | late December 2026 |
| BLUE core usable by students on real hardware | early January 2027 |
| Full TEST + RED + PURPLE loop on real hardware | late January 2027 |
| Classroom-ready Vela (Phase 6) | end of February 2027 (optimistic: mid-February) |

## 4. What would speed this up

- **One naming review sitting this week.** Many later items wait on names
  (Q20, Q24, the overnight-build names).
- **Decide ADR 0003 early.** RED is the only phase with an open design
  question; the rest are built and waiting for hardware.
- **A spare Pi dedicated to the `phase-2` branch,** so tests never touch the
  Pi used for class.
- **Order the Lab 3 gear** (hEX S, CRS326) when Lab 1 starts, so it arrives
  before it is needed.
