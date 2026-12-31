# Vela roadmap and status

*As of Wednesday 2026-12-16 (Pacific time; status table and next-up list updated that day). Dates are estimates, not
promises: they are re-forecast at the end of every phase.* Drafted by
Claude (Anthropic) for parallax; parallax decides scope and dates.

**This is the one place for status.** SPEC.md section 9 keeps the phase
outline; handoffs keep the detail of each build. Update this file whenever
a phase, lab or decision changes state.

> **Status of this file.** parallax approved publishing these dates on
> parallax-labs.org (2026-12-13): they appear on the home page roadmap and
> in the guides. The file name `docs/roadmap.md` is on
> [names-to-confirm.md](names-to-confirm.md).

## Status now

| Area | State | Where |
|---|---|---|
| Phase 0A, 0B (foundations, hardware, ADR 0001) | Done | [SPEC](../SPEC.md), [ADR 0001](decisions/0001-hardware-topology.md) |
| Phase 1 sensor stack (ADR 0002, **accepted 2026-12-16**) | Built; runs on a mini PC (Capitolium build); real Pi run pending | [phase-1 handoff](../handoffs/phase-1.md) |
| Phases 2 to 6 prototypes | **Merged to `main` 2026-12-14** (off by default or additive) | [phase-2 handoff](../handoffs/phase-2.md) |
| Learning layer (ADR 0003) | **Accepted and merged 2026-12-14**; all 15 panels have learning content | [ADR 0003](decisions/0003-teaching-panel.md) |
| Device provisioning (build each device once per role) | **Published 2026-12-14:** ep-01, sen-N1, rsw-01 and adm-01 guides with setup and READY-check scripts (vela-setup, vela-check, rsw-setup.rsc, rsw-check.rsc); first run on a real Pi (px-ep-01) 2026-12-14; **first run of rsw-setup.rsc and rsw-check.rsc on the real RB5009 2026-12-26, all checks passed** (traffic reaching the sensor through the mirror, and power to ap-01, still to be seen working); the other RouterOS scripts not yet run on gear. **Added 2026-12-15** for the AP Networking bench: ops-01 (team seat), sw-01 and rtr-02 (hEX S) guides and scripts, rsw-01 mirrors ether8 too, lab tools (iperf3, tcpdump; speed test server on ep-10); not yet run on gear | [range-builds.md section 3](range-builds.md#3-provision-each-device-once) |
| Network Map app | **First prototype 2026-12-24:** clickable on sample data, on its own or as the Map view in Vela; on a Vela server it reads passive discovery. Real cables since 0.2.0 the same day: `vela-wiring` reads the switch ports ([guide](setup/network-map-cables.md), draft; tested on virtual switches only). Next: first run on real gear, final icons. Its own repository since 2026-12-24 (vela-network-map); Vela carries a copy | [ui/map/README.md](../ui/map/README.md) |
| Lab readiness check | **Built 2026-12-25:** `vela-ready` on vela-01 checks the whole lab before class (devices, addresses, stray routers, internet leaks, links, sensors); tested on two virtual switches with a real sensor. Next: first run on real gear | [lab-ready-check.md](setup/lab-ready-check.md) |
| Dashboard sign-in and student accounts | **Built 2026-12-24**, off until an admin adds the first sign-in: viewer, analyst and admin levels, checked by the server (`vela-accounts`), and a limited account for a device's own screen (`vela-setup --student`). ADR 0007 accepted 2026-12-25; the admin sign-in ran on a real vela-01 on 2026-12-31, the student account has not yet | [ADR 0007](decisions/0007-dashboard-sign-in.md), [provision-vela-01.md](setup/provision-vela-01.md) |
| Hardware check | **Built 2026-12-25:** the auto-install USB checks memory and drives before it erases anything and watches the drive during the install; every Linux device then checks itself daily (`vela-hardware`), with a warning in Vela. Tested on virtual machines with made-up faults; `vela-hardware` ran on real vela-01, ep-10 and sen-RT1 on 2026-12-31, all healthy | [range-tools.md](range-tools.md#vela-hardware-catch-hardware-trouble-early) |
| Backup and restore | **Extended 2026-12-25** from vela-01 to every Linux device: `vela-backup --usb` saves settings, accounts and Vela data to a USB drive, encrypted; `vela-restore --usb` puts them back after a rebuild. Tested on virtual machines with real rebuilds. Next: Test 1 on the real-gear sheet | [backup-restore-vela-01.md](setup/backup-restore-vela-01.md) |
| Challenge admin panels (ADR 0008) | **Accepted 2026-12-26; all five steps built:** a Juice Shop per team on ep-10 with reset and undo (`vela-instances`), Juice Shop and DVWA panels, and https on vela-01 with reset buttons ([ADR 0009](decisions/0009-https.md)). Tested with real Juice Shop copies in the cloud; not run on ep-10 yet, and DVWA not tried. **2026-12-28:** CTFd on vela-01 (`vela-ctfd`) with its panel and the challenge editor ([ADR 0010](decisions/0010-ctfd.md)); tested with a real CTFd and a browser in the cloud, not on vela-01. **Step 5 built the same day:** The Open Door (`vela-trials`), Null Society's terminal game with 32 locks, which opens CTFd. Played through on 52 seats in the cloud, not on ep-10. **2026-12-29:** both also run at home, at the-open-door.parallax-labs.org (32 locks) and platform-zero.parallax-labs.org (Green Friday), with a sign-in that holds no personal information. Green Friday loads into the lab's CTFd from a file; tested with a real CTFd in the cloud. Next: a first run on real gear | [ADR 0008](decisions/0008-challenge-control.md), [range-tools.md](range-tools.md#vela-instances-a-juice-shop-for-every-team) |
| Class features for the campaigns | **Built 2026-12-29:** search the event stream and save a search as a detection, an anomaly threshold, the red vs blue score, the Animus file watch (`vela-watch`) and an AI triage helper (`vela-helper`). Tested in the cloud with a real browser, real osquery and the real model; not run on real gear. [ADR 0011](decisions/0011-ai-triage-helper.md) (the helper) waits for parallax | [range-tools.md](range-tools.md#vela-helper-the-ai-triage-helper), [panels](panels/README.md) |
| Practice store look | **Built 2026-12-26:** WorstBuy and the G&G Shop have their own pages, logos, products and pictures on top of Juice Shop. All 118 challenges are still there and the built-in tutorials open. Tested with real Juice Shop copies in the cloud; the G&G Shop ran on a real ep-10 on 2026-12-31, WorstBuy not yet. The G&G Shop wears its final colors, Mocha Blue, and sells fourteen things in the other colorways (2026-12-27) | [provision-ep-10.md](setup/provision-ep-10.md#the-targets), [range-tools.md](range-tools.md#vela-instances-a-juice-shop-for-every-team) |
| Left Coast store | **Built and reviewed by parallax 2026-12-28:** a third Juice Shop store for Left Coast Boardshop (boards, shirts, stickers, prints). The boards and stickers with the old stacked name came out the same day. Same 118 challenges and tutorials as the other two. Tested with a real Juice Shop copy in the cloud; not run on ep-10. The main logo is the graffiti lettering, cyan on top (picked 2026-12-28). The labs use the company name since 2026-12-28; no campaign needs this store yet (AP Cybersecurity's store campaigns use WorstBuy's) | [provision-ep-10.md](setup/provision-ep-10.md) |
| WorstBuy refresh | **Built and reviewed by parallax 2026-12-28:** the new As-Is robot and the new logo, Double Drop (picked 2026-12-28), are in the WorstBuy store, its look-only [preview](https://parallax-labs.org/brands/worstbuy-store/) and the [style guide](https://parallax-labs.org/brands/worstbuy/). Tested with a real Juice Shop copy in the cloud; not run on ep-10. The logo has had no trademark search. |
| Student labs | "Lab" means student labs only (2026-12-14). Lab 1, Hello, Vela! is an outline, tagged with course and cert objectives | [student-labs.md](student-labs.md), [labs.json](labs/labs.json) |
| Capitolium range guide | **Done** on a mini PC (2026-12-13); Pi run pending | [capitolium-range.md](setup/capitolium-range.md) |
| Reference range guide | Guide published; real-gear run next | [reference-range.md](setup/reference-range.md) |
| Animus endpoint guide | Guide published 2026-12-14 (suspect Pi ep-01 + adm-01); first real run next | [animus-endpoint.md](setup/animus-endpoint.md) |
| Lab addressing plan | **Live in every guide** (2026-12-14) | [range-builds.md section 2](range-builds.md#2-lab-addresses) |
| Animus (ADR 0005) | **Built** 2026-12-14 (osquery only): host sensor, This machine view, Linux and Windows runners, practice script, Animus endpoint guide; first real run next | [ADR 0005](decisions/0005-animus-host-sensor.md) |
| Classroom Wi-Fi lab (ADR 0004) | Design **accepted 2026-12-16**; guide still a draft (not run on gear); **school guard** (school workstations reach only vela-01 and the practice target) built 2026-12-24 and tested on a virtual router; waiting on school IT's written approvals (Q27) | [classroom-wifi.md](setup/classroom-wifi.md) |
| ADR 0001 Pi benchmarks (tests 1, 2, 6) | **On hold** until the classroom Wi-Fi lab exists (parallax, 2026-12-13) | `scripts/bench/vela-bench-run.sh` |
| Website parallax-labs.org | Live, public, HTTPS; search indexing off on purpose | parallax-labs.org repo |
| Naming | Claude picks, parallax can veto (2026-12-13). **2026-12-16:** "station" retired; per device it is **sensor** (code renamed, old names still accepted), the whole setup is a **range**; srv-01 and ops-NN confirmed | [names-to-confirm.md](names-to-confirm.md) |

## Next up (in order)

1. **Reference range on real gear:** ep-01, rsw-01, sen-N1, vela-01, adm-01; first LIVE
   on the closed lab network.
2. **Classroom Wi-Fi lab:** ADR 0004 accepted (2026-12-16); parallax asks
   school IT for the written approvals listed in the guide (SPEC Q27). First bench
   run with one test laptop, then a class.
3. **ADR 0001 benchmarks** on a Pi 5 under real classroom Wi-Fi traffic;
   answers Q21 (can a 4 GB Pi be a sensor?).
4. **Phase 2 acceptance:** triage, cases and reports used on the Reference range data.
5. **ADR for the real RED sandbox:** drafted 2026-12-22 as
   [ADR 0006](decisions/0006-red-sandbox.md), **accepted 2026-12-22**. **Built
   2026-12-24** (fence, start check, `vela-sandbox` mission runner, eight
   missions, repeatable isolation test; all checks pass in the cloud sandbox).
   **Installed by vela-setup since 2026-12-29** on sensors and Capitolium, off and
   locked until the isolation test passes on that device.
   Next: run the isolation test on a Pi 5 and a mini PC, online and offline,
   before any student use.
6. ~~**"module" → "panel"** in the remaining code and docs~~ (done
   2026-12-22; accepted decision records and old handoffs keep the old word).

## Waiting on parallax

| Item | Needed for |
|---|---|
| School IT's written approvals (Q27; request drafted 2026-12-22, kept private, not sent) | Any student use of the lab Wi-Fi |
| Student acceptable-use agreement final text (Q10; drafted 2026-12-22, kept private, needs review) | Any LIVE classroom use |

## Gear status

| Gear | Status | First needed |
|---|---|---|
| vela-01 (mini PC server), adm-01, Pi 5 kits, MikroTik RB5009 (rsw-01) | Owned | Reference range |
| MikroTik cAP ax (ap-01) | Owned (bought 2026-12-13) | Classroom Wi-Fi lab |
| USB 3 gigabit Ethernet adapter for sen-N1 (TP-Link UE300 or UE306; RTL8153 or AX88179 chip) | **To buy** (about $15 to $25) | Classroom Wi-Fi lab |
| MikroTik hEX S, two | Owned (second bought 2026-12-13) | sw-01 on the AP Networking bench ([Provision sw-01](setup/provision-sw-01.md)) and rtr-02, the branch router ([Provision rtr-02](setup/provision-rtr-02.md)) |
| MikroTik CRS326-24G-2S+RM switch (sw-01) | **School to buy** | Decoupled lab, classroom scale |
| Firewall appliance (OPNsense on a Protectli Vault, or Netgate/pfSense) | **School to buy** | Segmented and multi-site labs |
| USB to RJ45 console cable | Owned (2026-12-16) | Recovering a locked-out MikroTik |
| MikroTik CSS106-5G-1S (RB260GS) switch, sw-02 | **parallax buying** (about $40, 2026-12-16). Runs SwOS, so its guide is web-page setup steps, not an .rsc script | The flood tank in AP Cybersecurity Campaign 5 |
| MikroTik hEX S (RB760iGS), spare | **parallax buying** (2026-12-16) | General purpose, for later use |
| MikroTik S-RJ01 module (SFP to RJ45, 1 Gbit/s) for srv-01 on rsw-01's SFP+ cage | **To buy** (about $20) | Lab DNS on srv-01 ([Provision srv-01](setup/provision-srv-01.md), draft) |
| Red-team workstation sen-RT1 (mini PC, 16 GB) | Owned (built 2026-12-15); [Provision sen-RT1](setup/provision-sen-rt1.md) first run in progress | RED vs BLUE (proposed) |
| Practice target ep-10 (HP G4 mini PC, 16 GB, two SSDs) | Owned; [Provision ep-10](setup/provision-ep-10.md) first run in progress (2026-12-15) | RED vs BLUE (proposed) |
| One more mini PC (16 GB) | Owned (2026-12-15), role not assigned yet; suggested: ops-01, the team seat ([Provision ops-01](setup/provision-ops-01.md)) | AP Networking labs |

## 1. How the estimates were made (from 2026-12-13)

**Pace so far.** The project started the evening of 2026-12-10. In about
two and a half days:

| What | When | Effort |
|---|---|---|
| Phase 0A: repos, rules, SPEC, brand | 2026-12-10 | one evening |
| Phase 0B: hardware and topology (ADR 0001) | 2026-12-11 | one session |
| Phase 1 software: sensor stack, installer, Revelo demo, runbook (ADR 0002) | 2026-12-11 | one overnight build |
| Website live on parallax-labs.org, guides reader | 2026-12-11 to 12 | two sessions |
| First setup guides (then called Lab 0A, 0B, 0C), lab progression, offline USB guide | 2026-12-12 | one day |
| Phases 2 to 6 prototyped on the `phase-2` branch (25 unit tests, sandbox only) | 2026-12-12 overnight | one overnight build |
| Capitolium build run end to end on a mini PC | 2026-12-13 | one evening |

About 85 commits to Vela and 30 to the website in that time.

**What sets the pace now.** Writing code and docs is no longer the slow
part: a whole phase can be drafted overnight. Three things are:

1. **Hardware time.** Every phase has to run on real gear (a Raspberry Pi,
   vela-01, the router-and-switch) before it counts as done. Each run is roughly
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

## 2. Windows (2026-12-13 forecast)

> Updated 2026-12-14: `phase-2` is merged, the benchmarks wait for the
> classroom Wi-Fi lab, and the Decouple and segment expansion's routers (hEX S) are already owned. The
> windows below are otherwise unchanged until the next re-forecast.

### Now to 2026-12-20 (this week)

| Item | Depends on | Window | Confidence |
|---|---|---|---|
| ADR 0001 benchmarks on a Pi 5 (runner on `phase-2` does it hands-free, about 80 minutes) | one bench evening | 12-14 to 12-20 | High |
| Capitolium build on a Raspberry Pi (already done on a mini PC) | one bench evening | 12-14 to 12-20 | High |
| Capitolium range guide steps for a mini PC as well as a Pi (lab-cable steps assume a Pi today) | parallax OK to edit the guide | 12-14 to 12-17 | High |
| Naming review: [names-to-confirm.md](names-to-confirm.md), Q20 (lab names); Q24 answered 2026-12-16 | one review sitting | 12-14 to 12-20 | Medium |
| Answer Q21 (can a 4 GB Pi be a sensor?) from the benchmark numbers | benchmarks | 12-16 to 12-20 | High |

### 2026-12-21 to 2027-01-03 (assumed winter break)

| Item | Depends on | Window | Confidence |
|---|---|---|---|
| Merge `phase-2` into `main`, after a test on a spare Pi | spare Pi run, parallax's merge OK | 12-15 to 12-23 | Medium |
| **Reference range** on real gear (ep-01, rsw-01, sen-N1, vela-01, adm-01), first LIVE on the closed lab network | two bench sessions | 12-19 to 12-30 | Medium |
| **Phase 1 closed:** ADR 0002 accepted, handoff to Phase 2 written | Reference range | by 12-31 | Medium |
| **Phase 2 BLUE core** accepted (triage, cases, explanations, reports are built; acceptance is running them on the Reference range) | merge, Reference range | 12-22 to 01-03 | Medium |

### 2027-01-04 to 2027-01-31

| Item | Depends on | Window | Confidence |
|---|---|---|---|
| **Phase 3 TEST sandbox:** scenario file format settled (Q9), three to five Left Coast Boardshop and WorstBuy scenarios with synthetic captures | format decision | 12-28 to 01-17 | Medium |
| **Phase 4 RED:** ADR 0006 (accepted: prototype network plus firewall fence, five tools), isolation tests on a Pi | building ADR 0006 | 01-04 to 01-24 | Low |
| **Phase 5 PURPLE:** detection coverage report is built; add the rule-tuning workflow | Phases 3 and 4 | 01-11 to 01-31 | Medium |
| **Animus:** "This machine" view, Windows runner, Animus endpoint guide; host sensor osquery only (ADR 0005, Q16 answered), consent wording | ADR 0005, one test machine | 12-14 to 01-31 | Medium |
| **Mirror port expansion** (traffic between endpoints; Q25 second sensor port) | ep-02, rsw-01 | 01-09 to 01-24 | Medium |

### February 2027

| Item | Depends on | Window | Confidence |
|---|---|---|---|
| **Phase 6 Classroom:** many ranges on one vela-01 class wall (started), assignments, grading | Phases 2 to 5 | 02-01 to 02-28 | Low |
| Student acceptable-use agreement final text (Q10), needed before LIVE classroom use | parallax, school admin | by 02-15 | Medium |
| **Wireless expansion** (ap-01) | cAP ax | 01-23 to 02-14 | Medium |
| **Decouple and segment expansion** (rtr-01 hEX S, sw-01 CRS326, VLANs) | buy hEX S and CRS326 | 02-06 to 02-28 | Low |

### Spring 2027 and later

| Item | Depends on | Window | Confidence |
|---|---|---|---|
| External networks: discovery and monitoring with the owner's written permission (Q18 LIVE vs. a fourth mode) | Phase 6, Q18 | March to May 2027 | Low |
| Expansions (proposed: discovery, deception, RED vs. BLUE, two sites, classroom scale, two-team range) | approval, gear | spring 2027 onward | Low |
| **Two-team range** (design only, parallax 2026-12-14): Team A and Team B zones on 10.44.1.x and 10.44.2.x, ep-01 to 05 vs ep-06 to 10, ops workstations per team, one vela-01 with team views and a scoreboard, adm-01 as range control on the management zone | Decouple and segment (CRS326 VLANs), RED sandbox ADR, student roles | spring 2027 onward | Low |
| Automated response, threat intel, Proto integration | later phases | after classroom use begins | Low |
| **School branding** (approved later-phase item, parallax 2026-12-16): a school can apply its own theme to Vela (name, logo, colors); the Parallax look stays the default and the gradient, severity scale and TEST/LIVE cues keep working under any theme | brand.md theme tokens, admin settings | after classroom use begins | Low |

## 3. Milestones in one line each

| Milestone | Estimate |
|---|---|
| Vela on real Pi hardware with benchmarks recorded | week of 2026-12-14 |
| Reference range running LIVE on the closed lab network | late December 2026 |
| BLUE core usable by students on real hardware | early January 2027 |
| Full TEST + RED + PURPLE loop on real hardware | late January 2027 |
| Classroom-ready Vela (Phase 6) | end of February 2027 (optimistic: mid-February) |

## 4. What would speed this up

- **One naming review sitting this week.** Many later items wait on names
  (Q20, the overnight-build names).
- **Build ADR 0006 early.** RED is the only phase whose accepted design is
  not built; the rest are built and waiting for hardware.
- **A spare Pi dedicated to the `phase-2` branch,** so tests never touch the
  Pi used for class.
- **Order the Decouple and segment gear** (hEX S, CRS326) when the Mirror port expansion starts, so it arrives
  before it is needed.
