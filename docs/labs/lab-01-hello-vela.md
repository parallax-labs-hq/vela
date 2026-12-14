# Lab 1: Hello, Vela!

> **Status: OUTLINE for review (2026-12-14).** Not ready for students.
> Open questions are at the end.

Students open a working Vela station, watch a practice attack play out
and read the first alerts like an analyst. Nothing to install, nothing
to configure. Allow one class period (about 45 minutes).

## Administrator: before class

Students never do these steps. The station is ready when:

| Item | Ready when |
|---|---|
| The station | A [Minerva station](../setup/minerva-station.md) or the [reference station](../setup/reference-station.md) is running in **TEST** mode |
| Every device | Its check script ends in **READY** ([provisioning guides](../station-builds.md#3-provision-each-device-once)) |
| Student seats | Each seat opens http://10.44.0.10:8040 in Brave (lab seats, or student workstations on [classroom Wi-Fi](../setup/classroom-wifi.md)) |
| Authorization | Not needed for TEST mode, which watches no network; the class still follows [classroom use](../classroom-use.md) |

## What students learn

- A **SOC dashboard** turns many small events into a story an analyst can
  read.
- **Severity** (LOW, MED, HIGH, CRIT) says what to look at first.
- An attack has **stages**: quiet, reconnaissance, password guessing, a
  web attack, the objective.
- Alerts come from **rules** that match what a sensor saw.

## Objectives this lab meets

Draft tags, kept in [labs.json](labs.json) (the guides site shows them
as chips):

| Framework | Objectives |
|---|---|
| AP Computer Science Principles | 5.6 Safe computing |
| AP Networking | 4.5 |
| AP Cybersecurity | 2.1.F, 3.1.A, 3.5 |
| CompTIA Network+ (N10-009) | 3.2, 4.2 |
| Cisco CCNA (200-301) | 5.1 |
| CompTIA Security+ (SY0-701) | 2.4, 4.4 |

## Outline

1. **Open Vela.** In Brave, go to http://10.44.0.10:8040. Find the TEST
   banner and the dashed line: this is practice traffic, not a real
   network.
2. **Tour the screen.** Name four panels: story bar, alert queue, event
   rate, ATT&CK techniques. Click the Parallax mark for each panel's
   learning card (it opens only when clicked).
3. **Watch one loop.** Wait for **Quiet**, then watch one full loop (about
   4 minutes) without clicking.
4. **Find the first real signal.** Write down which stage produces the
   first alert that is not LOW, and what it says.
5. **Read one alert.** Open it and read **What happened**, **Why it
   matters** and **Check next**. Write one sentence in your own words.
6. **Match the story.** Compare the alerts with the hint under each stage
   in the story bar. Which stage had the most alerts, and why?
7. **Exit ticket.** Three questions: what severity means, why the quiet
   stage still has LOW alerts, and what an analyst would check first.

## Evidence of learning

- The worksheet answers from steps 4 to 7.
- The exit ticket.

## Open questions for parallax

1. **Which station?** The Minerva station is enough for TEST mode. The
   reference station works too and lets the same seats continue into
   later labs.
2. **Student access.** Lab seats on the lab network, or student
   workstations on classroom Wi-Fi (ADR 0004, still proposed)?
3. **Logging in.** Vela has no student accounts yet, so "logging in"
   today means opening the dashboard. Do you want per-student sign-in
   before Lab 1 runs?
4. **Standards.** Which CTE pathway standards to cite (the learning layer
   already lists standards per panel).
