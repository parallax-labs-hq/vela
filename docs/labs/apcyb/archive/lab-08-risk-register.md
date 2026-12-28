# Lab 8: Risk register

> **Archived 2026-12-15: review material.** Now part of [Campaign 3: Kill chain and risk](../project-03-kill-chain-and-risk.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.

Every security program starts with a **risk register**: what we have,
what could go wrong, how likely, how bad, and what we will do about it.
The team builds one for the thing it knows best: **its own range**.
It finds every asset on the network and in the room, rates each risk,
chooses a strategy for each, and designs layers of controls, then tests
one layer live. Allow four class periods (about 200 minutes).

Leans on College Board topic 2.1 (risk, controls and defense in depth).

| | |
|---|---|
| Unit | 2 · Securing Spaces |
| Mode | LIVE on the closed lab network (watching only) |
| Team | Pairs for the inventory, whole team for the register |
| Devices | Every device on the range; vela-01 and sen-N1 for the inventory, analyst seats |

> **Authorization, isolation, consent.** You look, list and rate. Nothing
> is attacked or changed except in Part D, where the change is agreed by
> the whole team and written down first.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- What in this room would hurt the most to lose, and why?
- Is wearing a seatbelt avoiding a risk, reducing it, or something else?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. How do you turn "what could go wrong" into a rated, ranked list of
   risks?
2. For each risk, how do you choose between avoiding, transferring,
   mitigating and accepting it, and which controls make the layers?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../range-builds.md). A **supervising adult** signs
off LIVE mode.

| Item | Ready when |
|---|---|
| Range | Every device ends its check in **READY**; Vela in **LIVE** mode |
| Template | The course's [risk report template](https://github.com/parallax-labs-hq/apsec-course-repo/blob/main/handouts/risk-report-template.md) on the team share |

## What you learn

- **Risk** = a threat exploiting a vulnerability in an asset, rated by
  **likelihood** and **severity**, written qualitatively (high, moderate,
  low) or quantitatively (numbers).
- **Strategies**: avoid, transfer, mitigate, accept, with the
  **residual risk** left over and whether the control is worth its cost.
- **Controls** are physical, technical or managerial, and preventive,
  detective or corrective; each protects confidentiality, integrity or
  availability. **Defense in depth** layers them.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 2.1.D, 2.1.E, 2.1.F, 2.1.G, 3.1.C; Security+ 1.1, 2.2, 5.6.

## Part A: Inventory (45 minutes)

1. **Network assets.** In Vela at http://10.44.0.10:8040, open
   Discovered hosts. List every address, match it to the
   [range table](../README.md#the-ap-cybersecurity-range), and flag
   anything you can't match.
2. **Physical and data assets.** Walk the lab area: devices, cables,
   spare drives, the USB Wi-Fi adapters, printed passwords or agreements.
   Add what each holds or does (for example, vela-01 holds every alert).
3. **Value each asset** for confidentiality, integrity and availability
   (high, moderate, low) in one table.

## Part B: Rate the risks (50 minutes)

4. **For each important asset** write at least one risk: threat,
   vulnerability, what happens.
5. **Rate likelihood and severity** on a 3 by 3 grid and place each risk
   on a printed matrix. Write one sentence of evidence for each rating.
6. **Try it with numbers** for two risks: a yearly chance and a cost (made
   up but reasonable). Compare with the grid. Which way would Left Coast Boardshop's
   leaders understand better?

## Part C: Choose strategies and controls (60 minutes)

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

## Part D: Test one layer (45 minutes)

11. **Choose one detective control** the range already has (for
    example, Vela alerting on a new device or on a port scan). Predict
    exactly what it will show.
12. **Test it.** The range lead plugs a spare, provisioned endpoint into
    a free port for one minute (or the team watches the range's own
    practice alert). Record what Vela showed and how long it took.
13. **Update the register** with what the test proved.

## Evidence of learning

- The asset inventory and the rated risk matrix.
- The strategies and controls table, the layers drawing and residual
  risks.
- The detective-control test and the updated register.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** How do you turn "what could go wrong" into a
   rated, ranked list of risks? Cite the evidence that proves your
   answer.
2. **Mission question 2.** For each risk, how do you choose between
   avoiding, transferring, mitigating and accepting it, and which
   controls make the layers? Cite the evidence that proves your answer.
3. Think ahead: your thinnest layer was probably physical. If someone
   could walk up to the rack unseen, which of your network controls would
   still help, and which would they simply go around?

## Reset

Unplug the spare endpoint if you used one. Keep the register: the team
updates it in later labs.

## Notes for parallax (draft only)

- The register becomes a living team document reused through the year
  (capstone and unit projects).
