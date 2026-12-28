# Lab 7: Anatomy of an attack

> **Archived 2026-12-15: review material.** Now part of [Campaign 3: Kill chain and risk](../project-03-kill-chain-and-risk.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Uses Vela's existing Scenario 001 and a pretext-call script *(to
> build)*.

Every real attack is a **story with phases**: someone looks around, gets
in, stays in, moves, takes what they came for and covers their tracks.
The team replays a full attack on Left Coast Boardshop in Vela, slows it down, and
labels every step with its phase, its technique and the **social
engineering tactic** that opened the door. Then the team writes the
story an analyst would tell. Allow three class periods (about 150
minutes).

Leans on College Board topic 2.1 (cyber foundations: tactics, adversaries
and the phases of an attack).

| | |
|---|---|
| Unit | 2 · Securing Spaces |
| Mode | TEST (replayed practice traffic) |
| Team | Pairs for Parts A and B, whole team for Part C |
| Devices | vela-01 (TEST mode), analyst seats |

> **Authorization, isolation, consent.** Replayed, synthetic traffic
> only. The pretext call in Part A is a made-up script read by
> teammates, never a call to a real person or company.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- In a heist movie, what happens before the break-in?
- Which is easier to fool: a lock or a person? Why?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. What are the phases of a cyberattack, and what evidence does each
   phase leave?
2. Which social engineering tactics open the door, and why do they work?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../range-builds.md). No supervising adult is needed
for TEST mode.

| Item | Ready when |
|---|---|
| Range | vela-01 ends vela-check in **READY**; Vela in **TEST** mode with Scenario 001 (Left Coast Boardshop: scan, guess, inject, export) loaded |
| Pretext script *(to build)* | The made-up "help desk call" script and four tactic cards are on the team share |

## What you learn

- **Phases of a cyberattack**: reconnaissance, initial access,
  persistence, lateral movement, taking action, evading detection.
- **Social engineering tactics**: manipulation, pretexting, authority,
  intimidation, consensus, scarcity, familiarity, urgency.
- Analysts tell an attack as a **timeline**: each step with its time,
  evidence and phase.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 2.1.A, 2.1.B, 2.1.C, 3.5, skill 3.D; Security+ 2.2, 2.4.

## Part A: The way in (40 minutes)

1. **Act the call.** Two teammates read the made-up help desk call: a
   "new manager" who needs a password reset right now. Everyone else
   watches with the tactic cards.
2. **Name every tactic** you heard, with the exact line, and say which
   human feeling it pushes on (fear, helpfulness, respect for rank,
   hurry).
3. **Rewrite the help desk's side** so the call fails politely: the
   verification step, the callback to a known number, the escalation.

## Part B: The replay (60 minutes)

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

## Part C: Tell the story (50 minutes)

8. **Write the incident timeline** for Left Coast Boardshop's leaders (one page):
   the full attack in phases, the evidence for each, and the one point
   where stopping it would have saved the most.
9. **Profile the attacker** in three lines using the adversary types you
   know.
10. **Present** in three minutes; another pair checks every claim
    against the evidence.

## Evidence of learning

- The tactic list and the rewritten help desk script.
- The replay table with phases.
- The incident timeline and attacker profile.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** What are the phases of a cyberattack, and
   what evidence does each phase leave? Cite the evidence that proves
   your answer.
2. **Mission question 2.** Which social engineering tactics open the
   door, and why do they work? Cite the lines from the call.
3. In Lab 2 you triaged phishing messages. Which phase of today's
   timeline was that, and which tactics from today's cards did the
   phish use?

## Reset

Stop the scenario in Vela and clear its alerts (Admin view, Classroom
settings).

## Notes for parallax (draft only)

- Uses the existing Scenario 001. The pretext script and tactic cards are
  made up (to write); the expected timeline goes on the instructor site.
