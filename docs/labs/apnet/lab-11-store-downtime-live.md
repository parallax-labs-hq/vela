# Lab 11: Store downtime, live

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

Based on the College Board's **Scenario 4A · Grocery Store Downtime**.
In the course scenario, students read a made-up evidence packet. Here
the incident **happens on the lab network while you watch**. The store's
online shop (Parallax Supply Co., on ep-10) starts acting strangely:
some things are slow, some things look wrong, and the manager fears a
security incident. Your team is the store's IT and security crew.
Collect the evidence as it happens, work out what was hit (confidentiality,
integrity, availability), and report the impact to management.

Teams of 3 or 4, three class periods.

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. What do the C, the I and the A in the CIA triad stand for?
2. Name one way an attack on a store's website could hurt the business besides stealing data.

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. Which evidence best proves an attack happened, and in what order did it unfold?
2. Which parts of the CIA triad were hit, and how do you prove each one?
3. Which events are not part of the attack, and how do you rule them out?

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| ep-10 | **The store server**: Parallax Supply Co., the online shop and inventory | 10.44.0.70 |
| ep-01 | **The back-office PC**: runs the store's nightly jobs | 10.44.0.61 |
| sen-RT1 | **The attacker**, run only by the administrator from a script | 10.44.0.48 |
| sen-N1 | **The sensor**: watches ep-10's port through the mirror | 10.44.0.21 |
| vela-01 | **The SOC**: the dashboard, alerts, timeline | 10.44.0.10 |
| rsw-01 | The store's router and switch | 10.44.0.1 |
| ops-01 | **Your SOC seat**: Vela, ssh | 10.44.0.91 |

## Administrator: before class

| Item | Ready when |
|---|---|
| Station | The [reference station](../../setup/reference-station.md) runs in LIVE mode; ep-10 and sen-RT1 cabled as in their provisioning guides |
| Mirror | The sensor's capture port copies ep-10's port for this lab **(to build: rsw-lab net-11)** |
| Store | Reset just before class (sudo docker restart vela-juice-shop on ep-10) |
| The incident | The instructor packet's incident script, run from sen-RT1, with its timeline **(to build: the incident script)**. It includes one unrelated event planted as a decoy |
| Staff reports | The instructor packet's store-staff report cards, handed out at the times the script gives |
| Authorization | sen-RT1 runs only from adm-01's instructions, only against ep-10, inside the closed lab ([classroom use](../../classroom-use.md)) |

At the end, reset the store, run the profile's reset, and run every check
script to READY.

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

### Period 1. Normal, then not

1. **Learn normal.** Before the incident starts, spend 10 minutes on a
   baseline: open the store at http://10.44.0.70:3000 in Brave, note
   the products, prices and reviews on the first page, and time how
   long the page takes to load. In Vela, note which devices talk to
   ep-10 and how much.
2. **Watch.** The administrator starts the store's normal day. From now
   on, the scribe logs everything with the time: alerts, staff
   reports, anything that looks different.
3. **Triage each event** as it arrives: what it is, how severe, which
   part of CIA it might touch, and whether it could be unrelated.

### Period 2. Investigate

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
   you would do to contain it in a real store, and ask the administrator
   to do it.

### Period 3. Report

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

## Evidence of learning

- The evidence log and the timeline.
- The C, I and A evidence table, with the decoy explained.
- The incident evidence and impact report.

## Safety

- Only the administrator runs sen-RT1. Students investigate; they don't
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
4. In Lab 9 you read packets one at a time. Today the dashboard
   summarized thousands. What did you gain, and what could the summary
   have hidden?
5. Your recommendations included keeping the store server apart from
   everything else. If you had to design a whole network from scratch,
   with many kinds of users who should never mix, where would you start?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| Incident script | Runs the incident from sen-RT1 against ep-10 on a timeline, plus the decoy event from ep-01 | **to build** (instructor packet) |
| rsw-lab net-11 | Lab profile: mirror on ep-10's port, and the reset | **to build** |
| Provision ops-01 | The team seat | **to build** |

## Open questions for parallax

1. **Store theme.** The course scenario is a grocery store; Parallax
   Supply Co. sells merchandise. Fine as is, or should the store be
   re-themed as a grocery for this lab?
