# Lab 4.1: When networks fail

> **Archived 2026-12-15: review material.** Now part of [Project 12: Store downtime SOC](../project-12-store-downtime-soc.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

Three things happen on the office network in one morning. A file ends
up somewhere it shouldn't. A setting on the router changes and nobody
admits to it. The online store stops answering. Your team investigates
each one as it happens, decides what was harmed (the data's secrecy, its
correctness, or the ability to use it at all), and then works out what
the same failure would cost three very different organizations.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 4
(see the day plan). **Range control:** the instructor, or a crew the
instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. Think of a time an app or website you needed was down. What did it cost you, and what did it cost the company?
2. Is a leak of data the same kind of problem as an outage? Why or why not?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What are confidentiality, integrity and availability, and what evidence shows that each one was harmed?
2. Why does the same outage hurt some organizations far more than others?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: the CIA triad and the cost of failure |
| 2 | Part 1. Three events, live |
| 3 | Part 2. Same failure, three organizations |
| 4 | Part 3. Crews swap: stage an event, classify it; debrief |

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| rsw-01 | **The office router**: its log and its settings | 10.44.0.1 |
| ep-02 | **A staff computer with a file** that matters (sw-01 ether3) | 10.44.0.62 |
| ep-03 | **Another computer** (sw-01 ether4) | 10.44.0.63 |
| ep-10 | **The online store** (Parallax Supply Co.) | 10.44.0.70 |
| sen-N1, vela-01 | The monitoring: your main evidence | 10.44.0.21, 10.44.0.10 |
| ops-01 | **Your seat**: Vela, WinBox (read only), ssh | 10.44.0.91 |

## Range control: before you start

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench) |
| Mode | LIVE, with every agreement on file, the instructor present |
| Saved settings | A saved export of rsw-01, so the team can compare before and after |
| Event cards | The three event cards from the range pack (to build), each with what to do and the reset |

The three events: a practice file copied from ep-02 to ep-03 over the
network; a harmless setting changed on rsw-01 (for example a DHCP lease
time) without a note in the change log; the store's service on ep-10
stopped for ten minutes. At the end, reset each one and run the check
scripts.

## What students learn

- **Confidentiality**: only the right people see the data. Evidence:
  access nobody approved, data leaving where it shouldn't.
- **Integrity**: the data and settings are correct. Evidence: changes
  nobody approved, logs that don't match.
- **Availability**: people can use the system when they need it.
  Evidence: outages and slowdowns.
- The **impact** of failure depends on its timing, the kind of system,
  and the sector (food supply, healthcare and the military are critical),
  and it lasts: money lost, trust lost.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 4.1 |
| AP Cybersecurity | 1.5 |
| CompTIA Network+ (N10-009) | 3.2, 4.1 |
| Cisco CCNA (200-301) | 5.1 |

## Steps

### Part 0. Learn it

Open Unit 4 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-4/) (topic 4.1). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes, with one news story (no private people
  named):
  - confidentiality and its evidence
  - integrity and its evidence
  - availability and its evidence
  - why timing and sector change the cost of an outage
- **Practice together:** sort the twelve event cards in the range pack
  into C, I or A. Some fit two; argue it out.

### Part 1. Three events, live

1. **Get your baseline.** Before anything happens, note in Vela the
   normal traffic between ep-02, ep-03 and ep-10, and confirm the store
   loads in Brave at http://10.44.0.70:3000.
2. **Range control runs the three events** during the period, in an
   order and at times you don't know.
3. **For each event**, write:
   - when you noticed and what you noticed first
   - the evidence: in Vela (a transfer between two endpoints, a service
     going quiet), in rsw-01's log (System, Logs), and by comparing
     rsw-01's settings with the saved export
   - which of C, I or A was harmed, and why that one
4. **Find the change.** For the router event, export rsw-01's settings
   now and compare them with the saved copy line by line. Which line
   changed? Does the log say who changed it?

### Part 2. Same failure, three organizations

5. **Pick the outage.** The store was down for ten minutes. Now imagine
   the same ten minutes at three organizations from the range card: a
   hospital clinic, a food distributor's warehouse, and a school during
   exam week.
6. **For each one**, write the impact: who is affected, what it costs
   right away, what it costs in a month (money, trust, safety), and
   whether the time of day changes the answer.
7. **Rank them** and defend the ranking to the other crew.

### Part 3. Crews swap: stage an event, classify it

8. **Each crew stages one event** for the other from the range pack's
   list (range control approves and runs it). The other crew classifies
   it with evidence. Score: right category, right evidence, time to
   notice.

## Evidence of learning

- The event log with C, I or A and the evidence for each.
- The settings comparison.
- The impact table for the three organizations, and the ranking.

## Safety

- LIVE mode only with the instructor present and every agreement on
  file.
- Events come only from the range pack; the file used is a practice
  file with no real data.

## Debrief

Answer on your own. Questions 1 and 2 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. For each of the three events, name the part of the triad it harmed and the one piece of evidence that proved it.
2. Which organization did your team rank as hurt most by ten minutes down, and what made the difference?
3. The router event left almost no trace in the log. What would you set up so the next change can't hide?
4. In Lab 3.6 you fixed outages. Looking back, which of those were availability problems, and did any touch integrity?
5. You found the file copy by its traffic. What do you think the packets of that copy looked like up close?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| Range pack | Event cards, practice file, the three organizations | **to build** |
| lab-read user | Read-only RouterOS sign-in | **to build** |

## Open questions for parallax

1. **Change logging.** Should rsw-01's provisioning turn on logging of
   configuration changes to vela-01, so this lab's router event shows up
   in Vela? (Today it would only be in the router's own log.)
