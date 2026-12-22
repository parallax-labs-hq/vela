# Project 12: Store downtime SOC

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.
> Range control's cards, setup steps and resets: [range pack](range-pack/project-12-store-downtime-soc.md).

Inspired by the College Board's AP Networking Scenario 4A ([course page](https://apcentral.collegeboard.org/courses/ap-networking/about)). The scenario itself stays with the College Board; this is our own hands-on version.

The **G&G Shop**, Glitch & Grind's online merch store, goes down in the
middle of the limited Harbor Cup jersey drop. Your Tidewire crew becomes
the security operations center for **Glitch & Grind**, the growing gaming
café in [Kestrel Bay](../kestrel-bay.md), and its online store. You start by classifying failures as
they happen, then read the intrusion detection logs through a day of
real attacks and ordinary glitches, walk the building for physical gaps,
and finally investigate a live attack on the store, report its impact to
management, and play red and blue, four on four.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 16 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. Is a leak of data the same kind of problem as an outage? Why or why not?
2. How would you spot one strange event in a log with ten thousand lines?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What evidence shows that confidentiality, integrity or availability was harmed, and why does the impact differ by organization?
2. Which indicators in IDS logs suggest an attack, and which a performance or configuration problem?
3. How do layered controls stop or slow an attacker, and how do you report an incident's impact to management?

## Phases and day plan

| Phase | What it covers | Days |
|---|---|---|
| 1. [When networks fail](#phase-1-when-networks-fail) | Topic 4.1 | 4 |
| 2. [Watch the network](#phase-2-watch-the-network) | Topic 4.5 | 7 |
| 3. [Store downtime, live](#phase-3-store-downtime-live) | Unit project | 5 |

| Day | What happens |
|---|---|
| 1 | Phase 1: Part 0. Learn it: the CIA triad and the cost of failure |
| 2 | Phase 1: Part 1. Three events, live |
| 3 | Phase 1: Part 2. Same failure, three organizations |
| 4 | Phase 1: Part 3. Crews swap: stage an event, classify it |
| 5 | Phase 2: Part 0. Learn it: threats, layered controls, IDS and IPS |
| 6 | Phase 2: Part 1. A normal day, then not |
| 7 | Phase 2: Part 2. Attack or glitch? |
| 8 | Phase 2: Part 3. Walk the building; map the lateral movement |
| 9 | Phase 2: Part 4. Write the VLAN procedure |
| 10 | Phase 2: Part 5. The other crew follows it; Part 6. Machine learning watches |
| 11 | Phase 2: Phase check: the mission questions so far, and practice questions |
| 12 | Phase 3: Part 0. Learn it: CIA evidence and incident roles |
| 13 | Phase 3: Part 1. Normal, then not; Part 2. Investigate |
| 14 | Phase 3: Part 2, continued; Part 3. Report |
| 15 | Phase 3: Part 4. Red and blue, four on four |
| 16 | Phase 3: Part 4, swapped |

## Objectives this campaign meets

| Framework | Objectives |
|---|---|
| AP Networking | 4.1, 4.5 |
| AP Cybersecurity | 1.5, 3.5, 3.1.A, skill-3.D |
| CompTIA Network+ (N10-009) | 3.2, 4.1, 2.2, 4.2, 4.3 |
| Cisco CCNA (200-301) | 5.1, 2.1, 5.2 |
| AI Education | NET-3, NET-5 |
| CompTIA Security+ (SY0-701) | 2.4, 4.9 |

## Phase 1: When networks fail

Three things happen on Glitch & Grind's network in one morning. A file ends
up somewhere it shouldn't. A setting on the router changes and nobody
admits to it. The G&G Shop stops answering. Your team investigates
each one as it happens, decides what was harmed (the data's secrecy, its
correctness, or the ability to use it at all), and then works out what
the same failure would cost three very different organizations.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| rsw-01 | **The office router**: its log and its settings | 10.44.0.1 |
| ep-02 | **A staff computer with a file** that matters (sw-01 ether3) | 10.44.0.62 |
| ep-03 | **Another computer** (sw-01 ether4) | 10.44.0.63 |
| ep-10 | **The online store** (the G&G Shop) | 10.44.0.70 |
| sen-N1, vela-01 | The monitoring: your main evidence | 10.44.0.21, 10.44.0.10 |
| ops-01 | **Your seat**: Vela, WinBox (read only), ssh | 10.44.0.91 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench) |
| Mode | LIVE, with every agreement on file, the instructor present |
| Saved settings | A saved export of rsw-01, so the team can compare before and after |
| Event cards | The three event cards from the [range pack](range-pack/project-12-store-downtime-soc.md), each with what to do and the reset |

The three events: a practice file copied from ep-02 to ep-03 over the
network; a harmless setting changed on rsw-01 (for example a DHCP lease
time) without a note in the change log; the store's service on ep-10
stopped for ten minutes. At the end, reset each one and run the check
scripts.

### What you learn

- **Confidentiality**: only the right people see the data. Evidence:
  access nobody approved, data leaving where it shouldn't.
- **Integrity**: the data and settings are correct. Evidence: changes
  nobody approved, logs that don't match.
- **Availability**: people can use the system when they need it.
  Evidence: outages and slowdowns.
- The **impact** of failure depends on its timing, the kind of system,
  and the sector (food supply, healthcare and the military are critical),
  and it lasts: money lost, trust lost.

### Steps

#### Part 0. Learn it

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

#### Part 1. Three events, live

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

#### Part 2. Same failure, three organizations

5. **Pick the outage.** The store was down for ten minutes. Now imagine
   the same ten minutes at three organizations from the range card: a
   hospital clinic, a food distributor's warehouse, and a school during
   exam week.
6. **For each one**, write the impact: who is affected, what it costs
   right away, what it costs in a month (money, trust, safety), and
   whether the time of day changes the answer.
7. **Rank them** and defend the ranking to the other crew.

#### Part 3. Crews swap: stage an event, classify it

8. **Each crew stages one event** for the other from the range pack's
   list (range control approves and runs it). The other crew classifies
   it with evidence. Score: right category, right evidence, time to
   notice.

### Evidence of learning

- The event log with C, I or A and the evidence for each.
- The settings comparison.
- The impact table for the three organizations, and the ranking.

Review version of this phase: [When networks fail](archive/lab-4-1-when-networks-fail.md).

## Phase 2: Watch the network

The organization has grown, and so has the risk: one stolen badge or one
infected laptop could spread across everything. Your team becomes its
security operations crew. You read the intrusion detection logs during
a day that mixes real attacks with ordinary glitches, tell them apart,
walk the building for physical gaps, and write the procedure the next
technician will follow to build segments that stop an attacker moving.
Then you see how machine learning helps watch a network too big to read
by hand.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| sen-N1 | **The intrusion detection sensor** (watches ether6 and ether8) | 10.44.0.21 |
| vela-01 | **The dashboard** where the alerts land | 10.44.0.10 |
| ep-02, ep-03, ep-10 | The organization's computers and server (sw-01) | 10.44.0.62, .63, .70 |
| sen-RT1 | **The attacker**: instructor only, from a script | 10.44.0.48 |
| rtr-02 | **A blank practice switch** for the procedure test (Part 5) | none |
| ops-01 | **Your seat**: Vela, WinBox (read only), ssh | 10.44.0.91 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench) |
| Mode | LIVE, with every agreement on file, the instructor present |
| The day's events | The event script (net-event.play, a timed play run from sen-RT1; see the [range card](range-pack/project-12-store-downtime-soc.md)): a port scan, a burst of failed SSH logins, an unusual transfer, plus three glitches that look alarming but aren't (a backup copy, a misconfigured device asking for the wrong gateway, a slow link) |
| rtr-02 | Reset to a blank switch for Part 5 (restored from its export afterward) |
| Building walk | The instructor agrees where the crew may walk and what it may look at |

At the end, stop the event script, restore rtr-02, and run the check
scripts.

### What you learn

- **Threats** in a managed network: physical access (tailgating,
  piggybacking) and lateral movement that leads to widespread
  compromise, outages or loss of control.
- **Layered controls**: policies and procedures; physical security
  (fences, cameras, card readers, access control vestibules, locked
  cabinets, cable locks); access controls (password policy, lockouts,
  least privilege).
- **IDS and IPS logs**: indicators of threats (failed logins, unusual
  access or transfers, scans) and of performance or configuration
  problems.
- A **VLAN procedure**: the plan, IDs and names, access and trunk ports,
  and verification.
- How **machine learning** spots anomalies, as an extension of an IDS.

### Steps

#### Part 0. Learn it

Open Unit 4 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-4/) (topic 4.5). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes:
  - tailgating, piggybacking, and the physical controls that stop them
  - lateral movement, and why segments and least privilege slow it
  - IDS and IPS: what each does, and what an alert contains
  - indicators: failed logins, unusual access or transfers, scans
  - the VLAN steps: plan, IDs and names, access and trunk ports, verify
- **Practice together:** read the six sample alerts on the range card
  and say for each: threat, performance or configuration?

#### Part 1. A normal day, then not

1. **Baseline.** For twenty minutes, record what normal looks like in
   Vela: which devices talk, how much, which alerts (if any) appear.
2. **The day begins.** The instructor starts the event script. Crew A
   watches the alerts, crew B watches traffic and the router's log.
   Write every event with its time, the device, and the evidence.

#### Part 2. Attack or glitch?

3. **Classify** each event: an attack (which indicator?), a performance
   problem or a configuration problem. Give the evidence for each.
4. **Check the alarming ones.** For the transfer and the device asking
   for the wrong gateway, find the evidence that proves what they really
   were.
5. **Brief** range control in five minutes, as the SOC shift lead:
   what happened, what was real, what you would block, and what you'd
   switch from detect-only (IDS) to block (IPS), with the risk of each.

#### Part 3. Walk the building; map the lateral movement

6. **The physical walk.** On the route the instructor agreed, list every
   physical control you see (and the ones missing): doors, card
   readers, cameras, locked cabinets, cable locks, visible network
   ports. Note how someone could tailgate in.
7. **The lateral movement map.** Imagine ep-03 is taken over. On the
   bench diagram, mark everything it can reach today, and the path to
   the most valuable device. Then mark which control (a segment, a
   rule, an account change) would cut each path.
8. **Layered plan**: one page with one control from each layer (policy,
   physical, access) that would have stopped or slowed today's events.

#### Part 4. Write the VLAN procedure

9. **Write it** from your segmenting experience earlier in the year: a
   procedure another technician could follow to add two VLANs on a
   switch. Include the plan (IDs, names, subnets), the access ports, the
   trunk port, the order of the steps (VLAN filtering last), and the
   checks that prove it works.

#### Part 5. The other crew follows it

10. **Swap procedures.** Each crew follows the other's procedure, word
    for word, on the blank rtr-02, with Safe Mode on. Note every step
    that was unclear or wrong. Return the notes; the authors revise.

#### Part 6. Machine learning watches

11. **How a model learns "normal".** Work through the course's
    [Lab 4 page](https://ap-networking.parallax-labs.org/unit-4/lab-4/)
    and its tools page. Then compare with today: which of the day's
    events would a model that learned your Part 1 baseline have flagged?
    Which might it have missed, or flagged wrongly?

### Evidence of learning

- The event log with classifications and evidence, and the briefing.
- The walk notes, the lateral movement map, the layered plan.
- The VLAN procedure, before and after the other crew's test.
- The machine learning comparison.

Review version of this phase: [Watch the network](archive/lab-4-5-watch-the-network.md).

## Phase 3: Store downtime, live

In the course scenario, students read a made-up evidence packet. Here
the incident **happens on the lab network while you watch**. Glitch & Grind's
online shop (the G&G Shop, on ep-10) starts acting strangely in the
middle of the jersey drop: some things are slow, some things look wrong,
and Rosa Vance fears a
security incident. Your Tidewire crew is the store's IT and security crew.
Collect the evidence as it happens, work out what was hit (confidentiality,
integrity, availability), and report the impact to management.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| ep-10 | **The store server**: the G&G Shop, the online shop and inventory | 10.44.0.70 |
| ep-01 | **The back-office PC**: runs the store's nightly jobs | 10.44.0.61 |
| sen-RT1 | **The attacker**, run only by range control from a script | 10.44.0.48 |
| sen-N1 | **The sensor**: watches ep-10's port through the mirror | 10.44.0.21 |
| vela-01 | **The SOC**: the dashboard, alerts, timeline | 10.44.0.10 |
| rsw-01 | The store's router and switch | 10.44.0.1 |
| ops-01 | **Your SOC seat**: Vela, ssh | 10.44.0.91 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench) runs in LIVE mode, except: ap-01 is unplugged and ep-10 takes its port, rsw-01 ether6, which the sensor already watches. sen-RT1 on sw-01 ether4 |
| Store | Reset just before class (sudo docker restart vela-juice-shop on ep-10) |
| The incident | The instructor packet's incident script (net-incident.play), run from sen-RT1, with its timeline. It includes one unrelated event planted as a decoy |
| Staff reports | The instructor packet's store-staff report cards, handed out at the times the script gives |
| Authorization | sen-RT1 runs only from adm-01's instructions, only against ep-10, inside the closed lab ([classroom use](../../classroom-use.md)) |

At the end, reset the store, put ep-10 and ap-01 back on their usual
ports, and run every check script to READY.

### What you learn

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

### Team roles

| Role | Owns |
|---|---|
| Incident lead | The timeline and the final call on what happened |
| Network analyst | Vela: alerts, top talkers, event stream |
| Store analyst | The store itself: what changed, what's slow, what's exposed |
| Scribe | Evidence log: time, source, what it shows, who found it |

### Steps

#### Part 0. Learn it

Open Unit 4 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-4/) (topic 4.1 and 4.5). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - Confidentiality, integrity and availability, and the evidence that each one was hit
  - What downtime costs a store: timing, the systems hit, trust
  - Indicators in the logs: failed logins, unusual access or transfers, scans
  - Incident roles: lead, evidence, analysis, communication
- **Practice together:**
  - Sort the twelve evidence cards on the [range pack](range-pack/project-12-store-downtime-soc.md) into C, I or A, and say which log would show each.
- **Briefing.** Answer the briefing questions on your own before Part 1.

#### Part 1. Normal, then not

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

#### Part 2. Investigate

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

#### Part 3. Report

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

#### Part 4. Red and blue, four on four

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

### Evidence of learning

- The evidence log and the timeline.
- The C, I and A evidence table, with the decoy explained.
- The incident evidence and impact report.

Review version of this phase: [Store downtime, live](archive/project-4-store-downtime-live.md).

## How you'll be scored

Your team's products are scored with these rubrics. Read them before you start; your teacher uses the same ones.

### Phase 1 event log and impact table

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Classification | Wrong or missing | Right for 1 to 2 events | All three right | Plus a second property argued where it fits |
| Evidence | None | Says what happened | A source and time for each (Vela, log, export) | Two sources that line up in time |
| Impact | Missing | One organization | All three, short and long term | Timing changes the ranking, argued |

### Phase 2 SOC products

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Event log | Under 4 events | 4 to 5 events, some classified | Every event with time, device, evidence, kind | Plus proof for the events that only looked alarming |
| Brief | Missing | What happened | Real vs not, block list, IDS vs IPS with a risk each | Fits in five minutes, ranked by urgency |
| Layered plan and map | Missing | One layer | One control per layer tied to today's events; map with three cuts | Cuts each path to the store at a different layer |
| VLAN procedure | Steps missing | Out of order | Plan, IDs and names, access and trunk ports, VLAN filtering last, checks; works when followed | Survived the other crew's test with no lockout |

### Incident evidence and impact report

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Summary | Vague | What happened, no times | What, when, which systems | Plus the attack stages in order |
| CIA analysis | Fewer than 2 parts | 2 parts with evidence, or 3 without | All 3 with source and time | Each backed by two lined-up sources |
| Decoy | Missed or called the attack | Named, no reason | Named, with source, timing and behavior | Plus why it was worth checking and why it was ruled out |
| Impact | Missing | Short term only | Short and long term, customers, staff, sales, trust | Estimates (lost sales in the window) and who must be told |
| Recommendations | None or generic | 1 to 2, not tied to evidence | Prevent, detect and limit, each tied to an event | Ranked, with which layer each sits in |

## Safety

- LIVE mode only with the instructor present and every agreement on
  file.
- Events come only from the range pack; the file used is a practice
  file with no real data.
- sen-RT1 runs only the event script, only with the instructor present.
- The building walk stays on the agreed route; look, don't touch, and no
  photos of real doors or badges.
- No real addresses or names in anything shared outside the team.
- Only range control runs sen-RT1. Students investigate; they don't
  attack back.
- The store holds made-up data only. No real names or card numbers
  anywhere, even made-up ones, in anything you give an AI tool.

## Debrief

Answer on your own, with your evidence. Then reread your briefing answers.

1. For one event, name the part of the triad it harmed and the one piece of evidence that proved it.
2. Which event looked most like an attack but wasn't, and which evidence settled it?
3. Pick one path on your lateral movement map and name the control from each layer that would cut it.
4. What did blue miss in the red and blue round, and which evidence would have shown it?
5. How would a model that learned your normal day have helped, and where might it have been wrong?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this campaign needs

| Tool | What it does | Status |
|---|---|---|
| Range pack | Event cards, practice file, the three organizations | drafted 2026-12-18: [range pack](range-pack/project-12-store-downtime-soc.md) |
| lab-read user | Read-only RouterOS sign-in (lab-read.rsc) | built (not yet run on gear) |
| Event script | Timed attacks from sen-RT1 and glitches on the endpoints (net-event.play) | built (instructor pack) |
| rtr-02 | Blank practice switch for the procedure test | built ([Provision rtr-02](../../setup/provision-rtr-02.md)) |
| Incident script | Runs the incident from sen-RT1 against ep-10 on a timeline, plus the decoy event from ep-01 (net-incident.play) | built (instructor pack) |
| [Provision ops-01](../../setup/provision-ops-01.md) | The team seat | built 2026-12-15 (not yet run on gear) |

## Open questions for parallax

1. **Change logging.** Should rsw-01's provisioning turn on logging of
   configuration changes to vela-01, so this lab's router event shows up
   in Vela? (Today it would only be in the router's own log.)
2. **IPS.** Vela's sensor detects only. Should a later build let rsw-01
   block what the sensor flags, so students can test "detect" against
   "block"?
3. **Store theme.** The course scenario is a grocery store; Parallax
   Supply Co. sells merchandise. Fine as is, or should the store be
   re-themed as a grocery for this lab?
