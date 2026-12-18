# AP Networking campaigns: the year

> **Status: DRAFT for review (2026-12-15).** Every campaign below is
> a draft. Items marked **(to build)** don't exist yet.

This is the whole AP Networking course as thirteen campaigns. A team of 5 to 8
students could build the lab network from these guides, then work
through every campaign in order and cover every topic in the
course, with or without an instructor in the room. Working as a team is
part of what the course teaches, so every lab is written for crews.

Our labs follow the College Board's AP Networking topics, in our own
words. For the official course framework, exam and scenarios, go to the
College Board: [AP Networking course page](https://apcentral.collegeboard.org/courses/ap-networking/about)
and [course framework (PDF)](https://apcentral.collegeboard.org/media/pdf/ap-networking-course-framework.pdf).
We don't copy or host College Board material.

## The day budget

The course pacing plans a 175-day year of 50-minute periods. Each unit
below has campaigns that cover every topic, sized to fill the unit, plus
two days kept free: one buffer day (equipment trouble, absences, a
reteach) and one unit check.

| Unit | Pacing | Campaign days | Buffer and check | Total |
|---|---|---|---|---|
| 1. My connections | ~30 days | 28 | 2 | 30 |
| 2. My shared connections | ~45 days | 43 | 2 | 45 |
| 3. Many connections | ~50 days | 48 | 2 | 50 |
| 4. Our global connections | ~40 days | 38 | 2 | 40 |
| Exam review | ~10 days | The review labs, or re-run any phase with crews swapped | | 10 |
| **Year** | **175** | **157** | **8** | **175** |

## The campaigns

Thirteen campaigns cover the course in order. Each campaign is a longer storyline built on one lab setup, and covers several course topics in phases. A unit's last campaign is inspired by that unit's College Board scenario.

Every campaign happens in [Kestrel Bay](../kestrel-bay.md), a made-up harbor city. Students are the junior crew at **Tidewire Technical Services**, an IT shop, and their client all year is **Glitch & Grind**, a gaming café with an online merch store (the G&G Shop) that grows to a second café and runs the network for the Harbor Cup esports final. The practice store on ep-10 runs as the G&G Shop (vela-setup --store gg).

| # | Campaign | Unit | Days | Phases (course topics) |
|---|---|---|---|---|
| 1 | [Team launch](project-01-team-launch.md) | 1 | 2 | Team launch (launch) |
| 2 | [Help desk](project-02-help-desk.md) · Scenario 1A | 1 | 16 | The sluggish endpoint (topic 1.1); Get the most from the connection (topic 1.2); Help desk shift (unit project) |
| 3 | [Lock it down](project-03-lock-it-down.md) | 1 | 10 | What could go wrong (topic 1.3); Lock down the endpoint (topic 1.4) |
| 4 | [Small office rescue](project-04-small-office-rescue.md) · Scenario 2A | 2 | 21 | Missed connection (topic 2.1); Map the shared network (topic 2.2); Computer lab disconnected (unit project) |
| 5 | [Office upgrade](project-05-office-upgrade.md) | 2 | 13 | Upgrade the Wi-Fi (topic 2.3); Addresses for everyone (topic 2.3); The media server (topic 2.4) |
| 6 | [Guard the office](project-06-guard-the-office.md) | 2 | 9 | Find the weak spots (topic 2.5); Guard the network (topic 2.6) |
| 7 | [Build the makerspace](project-07-build-the-makerspace.md) | 3 | 18 | Plan the network (topic 3.1); Switches, loops and topologies (topic 3.2); Cable and build a LAN (topic 3.3) |
| 8 | [Segment the office](project-08-segment-the-office.md) | 3 | 15 | Segment and subnet (topic 3.4); Filter between zones (topic 3.5) |
| 9 | [Game Day network (capstone)](project-09-game-day-network.md) · Scenario 3A | 3 | 15 | Swap and fix (topic 3.6); Game Day network (unit project) |
| 10 | [Read the wire](project-10-read-the-wire.md) | 4 | 10 | Read the wire (topic 4.2); Command line operator (topic 4.3) |
| 11 | [Branch office](project-11-branch-office.md) | 4 | 10 | Paths and failures (topic 4.4); Built to last (topic 4.6) |
| 12 | [Store downtime SOC](project-12-store-downtime-soc.md) · Scenario 4A | 4 | 16 | When networks fail (topic 4.1); Watch the network (topic 4.5); Store downtime, live (unit project) |
| 13 | [Network jobs and AI](project-13-network-jobs-and-ai.md) | 4 | 2 | Network jobs and AI (pathway extension) |

The single-topic versions of every phase are kept for review in the [review labs (archived)](archive/README.md): one lab per learning target, useful before a unit check or the AP Exam.

The objectives each campaign meets (AP Networking, Network+, CCNA and others) are listed in the campaign and tagged in [labs.json](../labs.json).

## Crews and range control

**The team** is 5 to 8 students. In most labs the team splits into two
**crews** (A and B) of 2 to 4. Crews rotate roles every lab: one person
keeps the team log, one keeps the evidence, one runs the keyboard, one
checks every claim. In the red and blue rounds of the later campaigns the
crews face each other, up to four on four.

**Range control** sets up each lab, plants the faults, runs the injects
and puts the bench back afterward. It works from adm-01, which is never
part of a lab. Range control is the instructor, or a crew the instructor
names for that phase. When a crew is range control it uses the phase's
**range card** (the [range pack](range-pack/README.md), drafted 2026-12-18: one card per
phase with the setup, the cards to print, the faults to plant and the reset). Answer notes stay on the
sign-in-only instructor site.

Two jobs always need the instructor present, because of the
[classroom use](../../classroom-use.md) rules:

- anything run from **sen-RT1**, the red-team box, and
- switching Vela to **LIVE** mode (school administrator sign-off and every
  student's acceptable-use agreement must be on file).

## How a campaign runs

Every campaign has the same shape, so a crew can run it alone:

1. **Briefing**: answer one or two questions on your own from what you
   already know.
2. **Mission questions**: the two or three things your team must be able
   to answer by the end. Keep them in front of you.
3. **Phases and day plan**: the campaign's phases and what happens each day.
4. **Learn it** (the first day of each phase): split the phase's ideas between crew
   members, read them on the
   [AP Networking course site](https://ap-networking.parallax-labs.org),
   and teach each one back to the team in three minutes with an example
   from the bench. Then do the practice set together.
5. **Parts**: the hands-on work in each phase, step by step. Each phase ends
   with a short check.
6. **Debrief**: answer the mission questions with your evidence, reread
   your briefing, and finish with the unit's practice questions.

## Before the year: build the bench

A self-run team builds the lab network first, from the setup guides, in
this order. Each device is built once and works in every campaign.

| Step | Guide | Device |
|---|---|---|
| 1 | [Provision adm-01](../../setup/provision-adm-01.md) | Range control's console |
| 2 | [Provision rsw-01](../../setup/provision-rsw-01.md) | The router and main switch |
| 3 | [Provision vela-01](../../setup/provision-vela-01.md) | The Vela server |
| 4 | [Provision sen-N1](../../setup/provision-sen-n1.md) | The network sensor |
| 5 | [Provision ep-01](../../setup/provision-ep-01.md) | Endpoints ep-01 to ep-04 (same guide) |
| 6 | [Provision ap-01](../../setup/provision-ap-01.md), then [classroom Wi-Fi](../../setup/classroom-wifi.md) | The access point |
| 7 | [Reference range](../../setup/reference-range.md) | Ties it together and checks it |
| 8 | [Provision ep-10](../../setup/provision-ep-10.md) | The practice target: the store (Juice Shop) with --store gg, the G&G Shop |
| 9 | [Provision sen-RT1](../../setup/provision-sen-rt1.md) | The red-team box (instructor only) |
| 10 | [Provision sw-01](../../setup/provision-sw-01.md), [ops-01](../../setup/provision-ops-01.md) and [rtr-02](../../setup/provision-rtr-02.md) | The second switch, the team seat, the branch router |

Then cable the [AP Networking bench](../../student-labs.md#the-ap-networking-bench).

Some campaigns also use a **practice kit** that never connects to the bench or
the school network: a spare home Wi-Fi router, a spare switch, patch
cable, RJ45 plugs, a crimper and a cable tester.

## What isn't built yet

The tools and devices the campaigns still need are listed in
[student labs](../../student-labs.md#what-the-ap-networking-campaigns-need-that-isnt-built-yet).
