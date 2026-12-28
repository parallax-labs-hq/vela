# Lab 31: Read the logs

> **Archived 2026-12-15: review material.** Now part of [Campaign 11: Watch the endpoints](../project-11-watch-the-endpoints.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> The intrusion is staged by range play intrusion-lab31 *(to build)*
> together with the existing practice script.

A workstation in Left Coast Boardshop's **prototype workshop** has been acting
strangely since last night. Students are the forensic analysts: they
investigate the machine **from the inside** with Vela's ANIMUS mode and
its sign-in logs, rebuild what happened in order, and report the
**indicators of compromise** (IoCs) with recommendations. Allow two class
periods (about 100 minutes).

Leans on College Board Scenario 4C, Analyzing Log Files for Indicators
of Compromise.

| | |
|---|---|
| Unit | 4 · Securing Devices |
| Mode | ANIMUS (one machine watched from the inside) |
| Teams | Pairs |
| Devices | ep-01 (the workshop workstation, Animus running), analyst seats |

> **Authorization, isolation, consent.** The intrusion was staged by the
> range lead on ep-01 with made-up accounts before class. ANIMUS mode
> watches only ep-01, which belongs to the lab. Read-only today: look,
> don't change anything on ep-01.

## Briefing

What you already know. Answer in two or three lines each before you start; there are no wrong answers.

- If you came back to your computer and something felt off, what would you check first?
- What could an intruder leave behind so they can come back later?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them in view while you work.

1. Which indicators of compromise does an intrusion leave on a machine and in its logs?
2. How do you tell password spraying from guessing one account, and rebuild what happened in order?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../../range-builds.md), before the lab starts. A
**supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../../classroom-use.md)).

| Item | Ready when |
|---|---|
| ep-01 | Animus running as in [Set up Animus on an endpoint](../../../setup/animus-endpoint.md): the This machine view answers at http://10.44.0.61:8040/#machine, and its baseline was taken **before** the intrusion |
| The intrusion | The day before, from sen-RT1, run range play **intrusion-lab31**: a slow password spray across ep-01's made-up workshop accounts until one weak account signs in, then, on ep-01, the practice script plants its changes (sudo vela-practice plant all: a new account, a scheduled job, a listening service) |
| Log export | intrusion-lab31 saves ep-01's sign-in log for the last 24 hours to the class share as **ep-01-auth.txt** |
| Analyst seats | Read-only access to the This machine view and the log export |

## What students learn

- Attacks on a device leave **host-based** indicators (new accounts,
  scheduled jobs, new services and listening ports) and
  **authentication** indicators (failures, odd times, odd sources, one
  success after many failures).
- **Password spraying** looks different from guessing one account: a few
  tries on many accounts.
- A good report puts evidence **in time order**, separates what is proved
  from what is suspected, and recommends the next steps.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 4.4, 4.4.A, 4.4.C,
4.4.D, 4.1.B, 2.1.C, skill 3.D; Security+ 2.4, 4.8, 4.9.

## Part A: What changed on the machine? (30 minutes)

1. **Open the This machine view** at http://10.44.0.61:8040/#machine.
   Find the ANIMUS banner and the dotted purple rule: you are looking
   inside one computer, not at the network.
2. **List every alert.** For each, write the time, what was added, and
   the ATT&CK technique it names.

   **You should see:** a new user account, a new scheduled job and a new
   listening service, each with its own alert.
3. **Open the host report** (Host report button) and record, for each
   change: its exact name, what runs, under which account, and when it
   was first seen.

## Part B: How did they get in? (35 minutes)

4. **Open ep-01-auth.txt** from the class share. Search it for "Failed"
   and "Accepted".
5. **Find the pattern.** Fill the table:

   | Question | Answer | Log lines that prove it |
   |---|---|---|
   | Which address made the failed attempts? | | |
   | How many accounts were tried? | | |
   | How many tries per account? | | |
   | Which account signed in successfully, and when? | | |
   | What happened in the minutes after that sign-in? | | |

6. **Name the attack.** Is it brute force on one account, password
   spraying or credential stuffing? Explain with the numbers from step
   5.

## Part C: The timeline and the report (35 minutes)

7. **Build the timeline**: one line per event from both sources (the log
   and the This machine view), in time order, each tagged with an attack
   phase: reconnaissance, initial access, persistence, taking action.
8. **List the IoCs** an organization could search for on its other
   workstations: account names, job names, ports, the source address,
   the time window.
9. **Write the forensic report** (one page): summary, timeline,
   indicators, what is proved and what is only suspected, and
   recommendations (for example: reset the account, remove the three
   changes, add lockout, check every workshop machine for the IoCs,
   collect sign-in logs centrally).

## Evidence of learning

- The alert list and host report notes.
- The pattern table with log lines.
- The timeline, IoC list and forensic report.

## Debrief

What you learned. Answer each mission question with evidence from this lab, then the last question.

1. **Mission question 1.** Which indicators of compromise does an intrusion leave on a machine and in its logs? Cite the evidence that proves your answer.
2. **Mission question 2.** How do you tell password spraying from guessing one account, and rebuild what happened in order? Cite the evidence that proves your answer.
3. In Lab 28 you configured lockout. Would that setting have stopped this spray? Use the attempts per account from your table to explain.

## Reset

On ep-01, remove the planted changes and stop Animus, leaving it ready
for the next class:

```
sudo vela-practice clean
sudo vela-animus stop
```

Run range play **intrusion-lab31 --clean** to remove the made-up
accounts and delete ep-01-auth.txt from the share.

## Notes for parallax (draft only)

- Builds on the existing Animus practice script (locked account, cron
  job, local HTTP service). Range play intrusion-lab31 *(to build)* adds
  the spray from sen-RT1 and the log export.
- The spray needs the network to be LIVE the day before; the lab itself
  runs in ANIMUS mode.
- The expected timeline goes on the instructor site.
