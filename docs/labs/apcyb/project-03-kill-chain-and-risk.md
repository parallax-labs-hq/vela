# Project 3: Kill chain and risk

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Built from the single-topic labs listed below, now archived as
> review material. Tools marked *(to build)* don't exist yet; see
> [Tools to build](README.md#tools-to-build).

Left Coast Boardshop, the online skate and snowboard company in [Kestrel Bay](../kestrel-bay.md), has asked Seawall Security, the firm you work for, to explain last month's break-in to its leaders. An attack doesn't happen in one click; it happens in phases, and every phase is a chance to stop it. Your team replays a full attack in Vela, maps every step to the phases of a cyberattack, and then asks the question leadership cares about: what do we own, what could happen to it, and what do we do about each risk? The campaign ends with a risk register and a defense-in-depth plan for the range.

| | |
|---|---|
| Unit | 2 |
| Days | 7 (about 350 minutes) |
| Mode | TEST, LIVE |
| Team | Analysts (2 to 3, the timeline), risk owners (2 to 3, the register), scribe |
| Devices | vela-01, sen-N1, analyst seats |
| Missions | A. Anatomy of an attack (3 days); B. Risk register (4 days) |

> **Authorization, isolation, consent.** Every mission below states its
> own rules. They all come down to one: attacks run only from sen-RT1,
> only against the lab targets each mission names, on the closed lab network,
> with a supervising adult in the room. Every person and record is made up.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- If a burglar gets into a house, what had to go right for them before they reached the front door?
- Name one thing you own that you insure, and one you don't. Why the difference?

## Mission questions

Your team must be able to answer these by the end of the campaign. Keep
them in view while you work: each mission adds evidence.

1. What are the phases of a cyberattack, and where in those phases could a defender have stopped this one?
2. How do you rate a risk, and how do you choose to accept, avoid, transfer or reduce it?
3. What does defense in depth look like on this range, layer by layer?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../range-builds.md) before each mission.
A **supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../classroom-use.md)).

### For Mission A: Anatomy of an attack

| Item | Ready when |
|---|---|
| Range | vela-01 ends vela-check in **READY**; Vela in **TEST** mode with Scenario 001 (Left Coast Boardshop: scan, guess, inject, export) loaded |
| Pretext script | Range play **pretext** puts the made-up "help desk call" script and four tactic cards on the team share |

### For Mission B: Risk register

| Item | Ready when |
|---|---|
| Range | Every device ends its check in **READY**; Vela in **LIVE** mode |
| Template | The course's [risk report template](https://ap-cybersecurity.parallax-labs.org/handouts/risk-report-template/) on the team share |

## What you learn

### Mission A: Anatomy of an attack

- **Phases of a cyberattack**: reconnaissance, initial access,
  persistence, lateral movement, taking action, evading detection.
- **Social engineering tactics**: manipulation, pretexting, authority,
  intimidation, consensus, scarcity, familiarity, urgency.
- Analysts tell an attack as a **timeline**: each step with its time,
  evidence and phase.

### Mission B: Risk register

- **Risk** = a threat exploiting a vulnerability in an asset, rated by
  **likelihood** and **severity**, written qualitatively (high, moderate,
  low) or quantitatively (numbers).
- **Strategies**: avoid, transfer, mitigate, accept, with the
  **residual risk** left over and whether the control is worth its cost.
- **Controls** are physical, technical or managerial, and preventive,
  detective or corrective; each protects confidentiality, integrity or
  availability. **Defense in depth** layers them.

## Objectives this campaign meets

Kept in [labs.json](../labs.json): AP Cybersecurity 2.1.A, 2.1.B, 2.1.C, 2.1.D, 2.1.E, 2.1.F, 2.1.G, 3.1.C, 3.5, skill 3.D; Security+ 1.1, 2.2, 2.4, 5.6.

## Mission A: Anatomy of an attack (3 days)

Every real attack is a **story with phases**: someone looks around, gets
in, stays in, moves, takes what they came for and covers their tracks.
The team replays a full attack on Left Coast Boardshop in Vela, slows it down, and
labels every step with its phase, its technique and the **social
engineering tactic** that opened the door. Then the team writes the
story an analyst would tell. Allow three class periods (about 150
minutes).

Leans on College Board topic 2.1 (cyber foundations: tactics, adversaries
and the phases of an attack).

**Roles for this mission:** Pairs for Parts A and B, whole team for Part C.

> **Authorization, isolation, consent.** Replayed, synthetic traffic
> only. The pretext call in Part A is a made-up script read by
> teammates, never a call to a real person or company.

### Part A: The way in (40 minutes)

1. **Act the call.** Two teammates read the made-up help desk call: a
   "new manager" who needs a password reset right now. Everyone else
   watches with the tactic cards.
2. **Name every tactic** you heard, with the exact line, and say which
   human feeling it pushes on (fear, helpfulness, respect for rank,
   hurry).
3. **Rewrite the help desk's side** so the call fails politely: the
   verification step, the callback to a known number, the escalation.

### Part B: The replay (60 minutes)

4. **Open Vela** at http://10.44.0.10:8040 and start Scenario 001. Watch
   one full loop without clicking.
5. **Slow it down.** Watch again and pause at each stage in the story
   bar. For every step fill a row:

   | Time | What happened | Evidence (panel, alert) | ATT&CK technique | Phase |
   |---|---|---|---|---|

6. **Find the missing phases.** The replay shows some phases clearly.
   Which phases don't appear at all? Write what evidence you would expect
   for each missing phase and where Vela would show it.
7. **Join the two halves.** If the help desk call had worked, where would
   it sit in your timeline, and which later steps would it have made
   unnecessary?

### Part C: Tell the story (50 minutes)

8. **Write the incident timeline** for Left Coast's leaders (one page):
   the full attack in phases, the evidence for each, and the one point
   where stopping it would have saved the most.
9. **Profile the attacker** in three lines using the adversary types you
   know.
10. **Present** in three minutes; another pair checks every claim
    against the evidence.

### Evidence from Mission A

- The tactic list and the rewritten help desk script.
- The replay table with phases.
- The incident timeline and attacker profile.

Review material: the archived lab [Anatomy of an attack](archive/lab-07-anatomy-of-an-attack.md) has its own briefing and debrief questions for practice.

## Mission B: Risk register (4 days)

Every security program starts with a **risk register**: what we have,
what could go wrong, how likely, how bad, and what we will do about it.
The team builds one for the thing it knows best: **its own range**.
It finds every asset on the network and in the room, rates each risk,
chooses a strategy for each, and designs layers of controls, then tests
one layer live. Allow four class periods (about 200 minutes).

Leans on College Board topic 2.1 (risk, controls and defense in depth).

**Roles for this mission:** Pairs for the inventory, whole team for the register.

> **Authorization, isolation, consent.** You look, list and rate. Nothing
> is attacked or changed except in Part D, where the change is agreed by
> the whole team and written down first.

### Part A: Inventory (45 minutes)

1. **Network assets.** In Vela at http://10.44.0.10:8040, open
   Discovered hosts. List every address, match it to the
   [range table](README.md#the-ap-cybersecurity-range), and flag
   anything you can't match.
2. **Physical and data assets.** Walk the lab area: devices, cables,
   spare drives, the USB Wi-Fi adapters, printed passwords or agreements.
   Add what each holds or does (for example, vela-01 holds every alert).
3. **Value each asset** for confidentiality, integrity and availability
   (high, moderate, low) in one table.

### Part B: Rate the risks (50 minutes)

4. **For each important asset** write at least one risk: threat,
   vulnerability, what happens.
5. **Rate likelihood and severity** on a 3 by 3 grid and place each risk
   on a printed matrix. Write one sentence of evidence for each rating.
6. **Try it with numbers** for two risks: a yearly chance and a cost (made
   up but reasonable). Compare with the grid. Which way would Left Coast Boardshop's
   leaders understand better?

### Part C: Choose strategies and controls (60 minutes)

7. **Pick a strategy** for each risk (avoid, transfer, mitigate,
   accept) and justify it, including the cost.
8. **Choose controls** for every risk you mitigate and label each:

   | Risk | Control | Physical, technical or managerial | Preventive, detective or corrective | C, I or A |
   |---|---|---|---|---|

9. **Draw the layers.** For your top risk, draw defense in depth from the
   outside in: human, physical, network, device, application, data.
   Where is the thinnest layer?
10. **Write the residual risk** for your top three: what remains after
    the controls.

### Part D: Test one layer (45 minutes)

11. **Choose one detective control** the range already has (for
    example, Vela alerting on a new device or on a port scan). Predict
    exactly what it will show.
12. **Test it.** The range lead plugs a spare, provisioned endpoint into
    a free port for one minute (or the team watches the range's own
    practice alert). Record what Vela showed and how long it took.
13. **Update the register** with what the test proved.

### Evidence from Mission B

- The asset inventory and the rated risk matrix.
- The strategies and controls table, the layers drawing and residual
  risks.
- The detective-control test and the updated register.

Review material: the archived lab [Risk register](archive/lab-08-risk-register.md) has its own briefing and debrief questions for practice.

## Evidence of learning

Scored with the [campaign rubric](README.md#how-campaigns-are-scored).

Everything listed under each mission's evidence, plus the campaign's
deliverable:

- The annotated attack timeline and the range's risk register with a strategy and at least two layered controls for each top risk.

## Debrief

What you learned. Answer each mission question with evidence from this
campaign (name the mission it came from), then the last question.

1. **Mission question 1.** What are the phases of a cyberattack, and where in those phases could a defender have stopped this one? Cite the evidence that proves your answer.
2. **Mission question 2.** How do you rate a risk, and how do you choose to accept, avoid, transfer or reduce it? Cite the evidence that proves your answer.
3. **Mission question 3.** What does defense in depth look like on this range, layer by layer? Cite the evidence that proves your answer.
4. Think ahead: every layer so far was digital. Which risk in your register could someone exploit just by walking into the room?

## Reset

### After Mission A

Stop the scenario in Vela and clear its alerts (Admin view, Classroom
settings).

### After Mission B

Unplug the spare endpoint if you used one. Keep the register: the team
updates it in later labs.

## Notes for parallax (draft only)

- Merged 2026-12-15 from Labs 7, 8 (now in [archive](archive/)) into one campaign (parallax chose 16 campaigns).

### From Mission A

- Uses the existing Scenario 001. The pretext script and tactic cards are
  **built** (range play **pretext**, 2026-12-29, draft); the expected timeline
  goes on the instructor site.

### From Mission B

- The register becomes a living team document reused through the year
  (capstone and unit projects).
