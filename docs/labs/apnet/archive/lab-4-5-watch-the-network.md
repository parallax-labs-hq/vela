# Lab 4.5: Watch the network

> **Archived 2026-12-15: review material.** Now part of [Project 12: Store downtime SOC](../project-12-store-downtime-soc.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

The organization has grown, and so has the risk: one stolen badge or one
infected laptop could spread across everything. Your team becomes its
security operations crew. You read the intrusion detection logs during
a day that mixes real attacks with ordinary glitches, tell them apart,
walk the building for physical gaps, and write the procedure the next
technician will follow to build segments that stop an attacker moving.
Then you see how machine learning helps watch a network too big to read
by hand.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 7
(see the day plan). **Range control:** the instructor, or a crew the
instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. If someone walked into your school behind a teacher without a badge, what could they reach?
2. How would you spot one strange event in a log with ten thousand lines?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. Which indicators in IDS logs suggest an attack, and which suggest a performance or configuration problem?
2. How do layered controls (policy, physical, access) work together against physical access and lateral movement?
3. How do you write a VLAN procedure that someone else can follow and verify?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: threats, layered controls, IDS and IPS |
| 2 | Part 1. A normal day, then not |
| 3 | Part 2. Attack or glitch? |
| 4 | Part 3. Walk the building; map the lateral movement |
| 5 | Part 4. Write the VLAN procedure |
| 6 | Part 5. The other crew follows it; Part 6. Machine learning watches |
| 7 | Debrief, then the unit's practice questions |

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| sen-N1 | **The intrusion detection sensor** (watches ether6 and ether8) | 10.44.0.21 |
| vela-01 | **The dashboard** where the alerts land | 10.44.0.10 |
| ep-02, ep-03, ep-10 | The organization's computers and server (sw-01) | 10.44.0.62, .63, .70 |
| sen-RT1 | **The attacker**: instructor only, from a script | 10.44.0.48 |
| rtr-02 | **A blank practice switch** for the procedure test (Part 5) | none |
| ops-01 | **Your seat**: Vela, WinBox (read only), ssh | 10.44.0.91 |

## Range control: before you start

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench) |
| Mode | LIVE, with every agreement on file, the instructor present |
| The day's events | The event script from the range pack **(to build: a timed script for sen-RT1 and the endpoints)**: a port scan, a burst of failed SSH logins, an unusual transfer, plus three glitches that look alarming but aren't (a backup copy, a misconfigured device asking for the wrong gateway, a slow link) |
| rtr-02 | Reset to a blank switch for Part 5 (restored from its export afterward) |
| Building walk | The instructor agrees where the crew may walk and what it may look at |

At the end, stop the event script, restore rtr-02, and run the check
scripts.

## What students learn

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

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 4.5 |
| AP Cybersecurity | 3.5 |
| CompTIA Network+ (N10-009) | 2.2, 3.2, 4.2, 4.3 |
| Cisco CCNA (200-301) | 2.1, 5.2 |
| AI Education | NET-3, NET-5 |

## Steps

### Part 0. Learn it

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

### Part 1. A normal day, then not

1. **Baseline.** For twenty minutes, record what normal looks like in
   Vela: which devices talk, how much, which alerts (if any) appear.
2. **The day begins.** The instructor starts the event script. Crew A
   watches the alerts, crew B watches traffic and the router's log.
   Write every event with its time, the device, and the evidence.

### Part 2. Attack or glitch?

3. **Classify** each event: an attack (which indicator?), a performance
   problem or a configuration problem. Give the evidence for each.
4. **Check the alarming ones.** For the transfer and the device asking
   for the wrong gateway, find the evidence that proves what they really
   were.
5. **Brief** range control in five minutes, as the SOC shift lead:
   what happened, what was real, what you would block, and what you'd
   switch from detect-only (IDS) to block (IPS), with the risk of each.

### Part 3. Walk the building; map the lateral movement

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

### Part 4. Write the VLAN procedure

9. **Write it** from your segmenting experience earlier in the year: a
   procedure another technician could follow to add two VLANs on a
   switch. Include the plan (IDs, names, subnets), the access ports, the
   trunk port, the order of the steps (VLAN filtering last), and the
   checks that prove it works.

### Part 5. The other crew follows it

10. **Swap procedures.** Each crew follows the other's procedure, word
    for word, on the blank rtr-02, with Safe Mode on. Note every step
    that was unclear or wrong. Return the notes; the authors revise.

### Part 6. Machine learning watches

11. **How a model learns "normal".** Work through the course's
    [Lab 4 page](https://ap-networking.parallax-labs.org/unit-4/lab-4/)
    and its tools page. Then compare with today: which of the day's
    events would a model that learned your Part 1 baseline have flagged?
    Which might it have missed, or flagged wrongly?

## Evidence of learning

- The event log with classifications and evidence, and the briefing.
- The walk notes, the lateral movement map, the layered plan.
- The VLAN procedure, before and after the other crew's test.
- The machine learning comparison.

## Safety

- sen-RT1 runs only the event script, only with the instructor present.
- The building walk stays on the agreed route; look, don't touch, and no
  photos of real doors or badges.
- No real addresses or names in anything shared outside the team.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Which event looked most like an attack but wasn't, and which evidence settled it?
2. Pick one path on your lateral movement map and name the control from each layer that would cut it.
3. Where did the other crew get stuck in your VLAN procedure, and what did you change?
4. In Lab 4.1 you sorted events into C, I and A. Which part of the triad did each of today's real attacks threaten?
5. Every alert today was on one site. What would change if the organization had sites in three cities, all reporting to one dashboard?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| Event script | Timed attacks from sen-RT1 and glitches on the endpoints | **to build** |
| rtr-02 | Blank practice switch for the procedure test | built ([Provision rtr-02](../../../setup/provision-rtr-02.md)) |
| Range pack | Sample alerts, event list | **to build** |

## Open questions for parallax

1. **IPS.** Vela's sensor detects only. Should a later build let rsw-01
   block what the sensor flags, so students can test "detect" against
   "block"?
