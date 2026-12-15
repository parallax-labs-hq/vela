# Project 4: Store downtime, live

> **Archived 2026-12-15: review material.** Now part of [Project 12: Store downtime SOC](../project-12-store-downtime-soc.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

Inspired by the College Board's AP Networking Scenario 4A ([course page](https://apcentral.collegeboard.org/courses/ap-networking/about)). The scenario itself stays with the College Board; this is our own hands-on version.
In the course scenario, students read a made-up evidence packet. Here
the incident **happens on the lab network while you watch**. The store's
online shop (Parallax Supply Co., on ep-10) starts acting strangely:
some things are slow, some things look wrong, and the manager fears a
security incident. Your team is the store's IT and security crew.
Collect the evidence as it happens, work out what was hit (confidentiality,
integrity, availability), and report the impact to management.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 5 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. What do the C, the I and the A in the CIA triad stand for?
2. Name one way an attack on a store's website could hurt the business besides stealing data.

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. Which evidence best proves an attack happened, and in what order did it unfold?
2. Which parts of the CIA triad were hit, and how do you prove each one?
3. Which events are not part of the attack, and how do you rule them out?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: CIA evidence and incident roles |
| 2 | Part 1. Normal, then not; Part 2. Investigate |
| 3 | Part 2, continued; Part 3. Report |
| 4 | Part 4. Red and blue, four on four |
| 5 | Part 4, swapped; debrief |

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| ep-10 | **The store server**: Parallax Supply Co., the online shop and inventory | 10.44.0.70 |
| ep-01 | **The back-office PC**: runs the store's nightly jobs | 10.44.0.61 |
| sen-RT1 | **The attacker**, run only by range control from a script | 10.44.0.48 |
| sen-N1 | **The sensor**: watches ep-10's port through the mirror | 10.44.0.21 |
| vela-01 | **The SOC**: the dashboard, alerts, timeline | 10.44.0.10 |
| rsw-01 | The store's router and switch | 10.44.0.1 |
| ops-01 | **Your SOC seat**: Vela, ssh | 10.44.0.91 |

## Range control: before you start

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench) runs in LIVE mode, except: ap-01 is unplugged and ep-10 takes its port, rsw-01 ether6, which the sensor already watches. sen-RT1 on sw-01 ether4 |
| Store | Reset just before class (sudo docker restart vela-juice-shop on ep-10) |
| The incident | The instructor packet's incident script, run from sen-RT1, with its timeline **(to build: the incident script)**. It includes one unrelated event planted as a decoy |
| Staff reports | The instructor packet's store-staff report cards, handed out at the times the script gives |
| Authorization | sen-RT1 runs only from adm-01's instructions, only against ep-10, inside the closed lab ([classroom use](../../../classroom-use.md)) |

At the end, reset the store, put ep-10 and ap-01 back on their usual
ports, and run every check script to READY.

## What students learn

- **The CIA triad as evidence**: confidentiality (who saw what they
  shouldn't), integrity (what was changed), availability (what stopped
  or slowed).
- **An incident has a timeline**: reconnaissance, access, action. The
  order of events tells the story.
- **Correlation**: a staff report, an alert, and a change on the server
  that line up in time are stronger together than apart.
- **Not every alert is the attack**: separate the incident from
  unrelated noise, with a reason.
- **Impact** is about people and the business: customers, staff, sales,
  trust, short term and long term.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 4.1, 4.5 |
| AP Cybersecurity | 3.1.A, 3.5, skill-3.D |
| CompTIA Network+ (N10-009) | 3.2, 4.2 |
| CompTIA Security+ (SY0-701) | 2.4, 4.9 |

## Team roles

| Role | Owns |
|---|---|
| Incident lead | The timeline and the final call on what happened |
| Network analyst | Vela: alerts, top talkers, event stream |
| Store analyst | The store itself: what changed, what's slow, what's exposed |
| Scribe | Evidence log: time, source, what it shows, who found it |

## Steps

### Part 0. Learn it

Open Unit 4 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-4/) (topic 4.1 and 4.5). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - Confidentiality, integrity and availability, and the evidence that each one was hit
  - What downtime costs a store: timing, the systems hit, trust
  - Indicators in the logs: failed logins, unusual access or transfers, scans
  - Incident roles: lead, evidence, analysis, communication
- **Practice together:**
  - Sort the twelve evidence cards on the range pack (to build) into C, I or A, and say which log would show each.
- **Briefing.** Answer the briefing questions on your own before Part 1.

### Part 1. Normal, then not

1. **Learn normal.** Before the incident starts, spend 10 minutes on a
   baseline: open the store at http://10.44.0.70:3000 in Brave, note
   the products, prices and reviews on the first page, and time how
   long the page takes to load. In Vela, note which devices talk to
   ep-10 and how much.
2. **Watch.** Range control starts the store's normal day. From now
   on, the scribe logs everything with the time: alerts, staff
   reports, anything that looks different.
3. **Triage each event** as it arrives: what it is, how severe, which
   part of CIA it might touch, and whether it could be unrelated.

### Part 2. Investigate

4. **Build the timeline.** In Vela, line up every alert by time. Group
   them into stages: who looked around first, what they tried, what
   they got.
5. **Check the store.** Compare it with your baseline: prices, reviews,
   products, anything new or missing. Is the page slower? Is anything
   now visible that shouldn't be?
6. **Sort the evidence into C, I and A**, with each piece's source and
   time. Mark the decoy: which event isn't part of the attack, and what
   proves it?
7. **Find the source.** Which address did the attack come from? Which
   rsw-01 port is that device on (WinBox, Bridge, Hosts)? Write what
   you would do to contain it in a real store, and ask range control
   to do it.

### Part 3. Report

8. Write the **incident evidence and impact report** for the store
   manager:
   - **summary**: what happened, when, which systems
   - **CIA analysis**: for each of confidentiality, integrity and
     availability, what was affected and the evidence for it
   - **the decoy**, and why it isn't part of the incident
   - **impact**: short term (customers, staff, sales today) and long term
     (reputation, trust, cost)
   - **recommendations**: controls that would have prevented, detected
     or limited this (segmenting the store server, filtering, monitoring
     alerts, backups, policies)
9. **Optional, with an approved AI tool:** summarize the evidence with no
   addresses, names or account details, then check every AI sentence
   against your evidence log. Include the redacted prompt.

### Part 4. Red and blue, four on four

The instructor must be present for this part: it uses sen-RT1.

- **Red crew** (crew A, up to four): with the instructor, run the
  store's incident script from sen-RT1, choosing the order and timing of
  its steps from the range card. Only the script's steps, only against
  ep-10.
- **Blue crew** (crew B, up to four): defend and investigate exactly as
  in Parts 1 and 2, and brief management at the end: what was hit (C, I
  or A), when, and how you know.
- **Score it together.** Red reads out its real timeline; blue compares
  it with theirs. Every step blue missed goes in the after-action notes
  with the evidence that would have shown it.
- **Swap** on day 5.

## Evidence of learning

- The evidence log and the timeline.
- The C, I and A evidence table, with the decoy explained.
- The incident evidence and impact report.

## Safety

- Only range control runs sen-RT1. Students investigate; they don't
  attack back.
- The store holds made-up data only. No real names or card numbers
  anywhere, even made-up ones, in anything you give an AI tool.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Which single piece of evidence did the most to prove the attack, and
   why was it stronger than the others?
2. Which part of CIA was hardest to prove, and what extra evidence would
   have made it certain?
3. How did you rule out the decoy? What would have happened to your
   report if you had blamed it on the attacker?
4. In Lab 4.2 you read packets one at a time. Today the dashboard
   summarized thousands. What did you gain, and what could the summary
   have hidden?
5. Your recommendations included keeping the store server apart from
   everything else. If you had to design a whole network from scratch,
   with many kinds of users who should never mix, where would you start?
6. What did blue miss in Part 4, and which evidence would have shown it?
7. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| Incident script | Runs the incident from sen-RT1 against ep-10 on a timeline, plus the decoy event from ep-01 | **to build** (instructor packet) |
| [Provision ops-01](../../../setup/provision-ops-01.md) | The team seat | built 2026-12-15 (not yet run on gear) |

## Open questions for parallax

1. **Store theme.** The course scenario is a grocery store; Parallax
   Supply Co. sells merchandise. Fine as is, or should the store be
   re-themed as a grocery for this lab?
