# Lab 6: Machine speed

> **Archived 2026-12-15: review material.** Now part of [Campaign 1: Open the SOC](../project-01-open-the-soc.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Needs the range play auto-campaign and the AI triage helper *(to
> build)*.

Attackers now use automation and AI to scan, guess and adapt faster than
any person could. Defenders answer with automation and AI of their own,
with a person checking every call. In this lab an **automated attack**
hits the lab network, and students triage it twice: first by hand, then
with an **AI triage helper**, verifying everything it says. Allow two
class periods (about 100 minutes).

Leans on College Board Scenarios 1D, AI-Powered Cyberattacks, and 1E,
AI-Powered Cyber Defense.

| | |
|---|---|
| Unit | 1 · Introduction to Security |
| Mode | LIVE on the closed lab network |
| Teams | Pairs |
| Devices | vela-01, sen-N1, sen-RT1 (range lead as red team), ep-01, ep-02, ep-10, analyst seats |
| AI | The AI triage helper runs on a local model on the lab server; no student data or prompt leaves the lab. No-AI alternative: the printed helper output for the same run |

> **Authorization, isolation, consent.** The campaign targets only ep-01,
> ep-02 and ep-10, from sen-RT1, on the closed lab network. The AI helper
> sees only this lab's alerts, which contain no personal data.

## Briefing

What you already know. Answer in two or three lines each before you start; there are no wrong answers.

- Where have you seen AI used to make something faster or bigger than a person could?
- If a tool tells you an alert is "95% malicious", what would you want to know before you believe it?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them in view while you work.

1. How is an automated attack different from one a person runs by hand, and what in the evidence shows it?
2. How can AI help analysts keep up, and what must a person still check?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../../range-builds.md), before the lab starts. A
**supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../../classroom-use.md)).

| Item | Ready when |
|---|---|
| Range | Every listed device ends vela-check in **READY**; Vela in **LIVE** mode |
| Red team | Range play **auto-campaign** ready on sen-RT1: a ping sweep, a port scan, a web scanner and SQL injection against ep-10, then SSH guessing on whichever endpoint answered, all in about 4 minutes. Run it twice: once for Round 1, once for Round 2 |
| AI triage helper *(to build)* | Switched **off** for Round 1 and **on** for Round 2 in the Action toolkit |
| Timer | A 10-minute timer on the projector for each round |
| Paperwork | LIVE sign-off and lab agreements on file |

## What students learn

- Automated and AI-driven attacks are **fast, broad and adaptive**: they
  try many targets at once and change course when something fails.
- Defenders use AI to **sort, score and summarize** more alerts than a
  person can read, which buys time.
- AI output is a **lead, not a verdict**: an analyst checks its evidence,
  catches its mistakes and makes the call.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 1.4.A, 1.5, 1.5.A,
1.5.B, 2.1.C, 3.5.B, skill 3.D; Security+ 4.4, 4.7.

## Round 1: By hand (30 minutes)

1. **Open Vela** at http://10.44.0.10:8040, LIVE banner showing. Open
   the Alert queue and the ATT&CK techniques panel.
2. **The campaign runs.** Start the 10-minute timer when the
   range lead starts auto-campaign.
3. **Triage by hand.** In 10 minutes, fill as many rows as you can:

   | Time | Alert | Source → destination | Attack stage (recon, access, action) | Priority 1 to 3 |
   |---|---|---|---|---|

4. **Stop at the timer.** Count your rows and the alerts left untouched
   in the queue. Write the time you first knew which endpoint the
   attacker got furthest with (or "not yet").

## Round 2: With the AI helper (35 minutes)

5. **The helper is on.** The range lead switches on the AI triage
   helper and runs auto-campaign again.
6. **Read the helper's summary.** For each group of alerts, it gives a
   stage, a priority, a confidence and the evidence it used.
7. **Verify five calls.** Pick five of its calls, including the one it
   is most sure of and the one it is least sure of. For each, open the
   alerts it cites and decide: **agree**, **disagree** or **can't tell**.
   Write the proof.
8. **Find its mistake.** At least one call in every run is wrong or
   overconfident. Find it and say what the helper missed.
9. **Stop at the timer** and record the same numbers as step 4.

## Part C: Compare and decide (25 minutes)

10. **Fill the comparison:**

    | | Round 1 (by hand) | Round 2 (helper plus you) |
    |---|---|---|
    | Alerts triaged in 10 minutes | | |
    | Time to know the attacker's furthest point | | |
    | Mistakes caught | | |

11. **Signs of automation.** List three things in the evidence that show
    the attacker was a program, not a person typing (for example, the
    time between steps, how many targets at once, how it reacted when a
    login failed).
12. **Where the person stays in the loop.** Write two decisions at
    Left Coast Boardshop the helper should never make alone, and why.

## Evidence of learning

- Both triage tables and the comparison.
- The five verified calls with proof, and the helper's mistake.
- The signs of automation and the two human-only decisions.

## Debrief

What you learned. Answer each mission question with evidence from this lab, then the last question.

1. **Mission question 1.** How is an automated attack different from one a person runs by hand, and what in the evidence shows it? Cite the evidence that proves your answer.
2. **Mission question 2.** How can AI help analysts keep up, and what must a person still check? Cite the evidence that proves your answer.
3. Think ahead: the helper scores alerts with a confidence. If Left Coast Boardshop raised or lowered the confidence it needs before it alerts, what would happen to missed attacks and to false alarms?

## Reset

Clear both runs' alerts from the Alert queue (Admin view, Classroom
settings) and switch the AI triage helper off.

## Notes for parallax (draft only)

- AI triage helper *(to build)*: a local open-weight model on the lab
  server (the course's lab platform already plans one) reading only
  Vela alerts, returning stage, priority, confidence and cited alert ids.
  The "at least one wrong call" promise needs either a seeded mistake or
  a check that the model really errs; a seeded one is predictable.
- The College Board AP Classroom AI lab may cover the same goal: use it
  instead if it does (course rule).
