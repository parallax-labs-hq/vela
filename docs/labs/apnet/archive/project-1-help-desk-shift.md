# Project 1: Help desk shift

> **Archived 2026-12-15: review material.** Now part of [Project 2: Help desk](../project-02-help-desk.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

Inspired by the College Board's AP Networking Scenario 1A ([course page](https://apcentral.collegeboard.org/courses/ap-networking/about)). The scenario itself stays with the College Board; this is our own hands-on version.

Your team runs the help desk for a week. Tickets arrive from users: a
computer that crawls, a laptop that won't stay on the Wi-Fi, a device
that someone thinks was broken into. One crew works the tickets while
the other crew plays the users and plants the problems, then you swap.
At the end, each crew writes a **device recovery walkthrough**: the
guide that lets the next technician fix the same problem without you.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 7
(see the day plan). **Range control:** the instructor, or a crew the
instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. What makes instructions easy to follow for someone who has never done the task?
2. From this unit, which kind of problem do you feel least ready to fix: slow, disconnected, or insecure?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. How does the troubleshooting process change when the problem is speed, connection or security?
2. How do you prove a fix worked, from the user's side?
3. What makes a walkthrough good enough that someone else can follow it alone?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: the unit, retaught; walkthroughs |
| 2 | Part 1. Shift one: crew A on the desk, crew B the users |
| 3 | Part 1, continued: fix, verify, close the tickets |
| 4 | Part 2. Shift two: crews swap |
| 5 | Part 3. Write the walkthrough |
| 6 | Part 4. Test it on the other crew |
| 7 | Part 5. Present; debrief |

## Devices

| Device | Job in this project | Address |
|---|---|---|
| ep-01 | **A user's desktop** (wired, rsw-01 ether4) | 10.44.0.61 |
| ep-04 | **A user's laptop** (Wi-Fi) | 10.44.0.64 |
| ep-02 | **Another user's desktop** (sw-01 ether3) | 10.44.0.62 |
| ops-01 | **The help desk seat**: ssh, WinBox (read only), Vela | 10.44.0.91 |
| vela-01 | The monitoring the help desk can check | 10.44.0.10 |
| adm-01 | Range control plants the faults from here | 10.44.0.51 |

## Range control: before you start

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench), TEST mode |
| Fault deck | The project's fault cards (range pack, to build), each with how to plant it, the user card, and the reset |
| Fault tool | **(vela-fault)** plants and removes faults on endpoints |
| Practice router | Ready for any Wi-Fi security tickets (never connected to the bench) |

The fault deck mixes the unit's problems: high CPU, a full disk, memory
pressure, a slow link, a wrong Wi-Fi password saved, a weak signal spot,
an unwanted service listening, a weak account password, a turned-off
host firewall. At the end, run each fault's reset and check with
vela-check.

## What students learn

- The **troubleshooting process** from start to finish, under time and
  with real users asking questions.
- Telling **performance**, **connection** and **security** problems apart
  by their evidence.
- **Verifying** from the user's side, and **documenting** so someone
  else can repeat the fix.
- Working a shift as a team: handoffs, a ticket log, clear updates to
  the user.

## Objectives this project meets

| Framework | Objectives |
|---|---|
| AP Networking | 1.1, 1.2, 1.3, 1.4 |
| CompTIA Network+ (N10-009) | 5.1, 5.4 |
| Cisco CCNA (200-301) | 1.10 |
| AI Education | NET-1 |

## Team roles

| Role | Owns |
|---|---|
| Desk lead | The ticket queue: which ticket next, who takes it |
| Technician (one or two) | The hands-on work and the evidence |
| Communicator | Updates to the user, in plain words |
| Writer | The ticket log, and later the walkthrough |

The user crew: one person per ticket, reading from the user card and
answering questions the way a user would (not the way a technician
would).

## Steps

### Part 0. Learn it

Open Unit 1 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-1/). Then:

- **Reteach the unit.** Each crew member takes one lab from this unit
  (1.1 to 1.4) and reteaches it to the team in five minutes, with one
  bench example.
- **What a walkthrough holds:** the symptom as the user tells it, the
  evidence to collect (with commands), the likely causes in order, the
  fix, how to verify, and how to stop it coming back. Look at the
  course's Unit 1 project page for the format the course uses.

### Part 1. Shift one

1. **Open the desk.** Crew A sets up the ticket log: ticket number, time
   opened, user, symptom, evidence, cause, fix, verified, time closed.
2. **Tickets arrive.** Crew B (the users) and range control plant three
   faults from the deck, one at a time, about every twenty minutes. The
   user hands over the user card and answers questions.
3. **Work each ticket** with the full process: gather, quick fixes,
   theory with tools, test, fix, verify with the user, document. Update
   the user at least once while you work.
4. **Close it** only when the user agrees it's fixed. Range control
   checks the fault is really gone.
5. **Optional, with an approved AI tool:** on one ticket, ask an AI for
   likely causes from the symptom only (no addresses or names) and log
   what it suggested and what you found.

### Part 2. Shift two

6. **Swap.** Crew B runs the desk; crew A plays the users and plants
   three different faults from the deck with range control.

### Part 3. Write the walkthrough

7. **Pick the hardest ticket** your crew fixed. Write the device
   recovery walkthrough for it: symptom, evidence to collect, causes in
   order, the fix, verification, prevention. Use role names and
   placeholders, never real passwords.
8. **Add a decision point**: where the evidence could point two ways,
   say what to check next and why.

### Part 4. Test it on the other crew

9. Range control plants the same fault again. A technician from the
   **other** crew fixes it using **only your walkthrough**. Your crew
   watches silently and notes every place they hesitated or went wrong.
10. **Revise** the walkthrough using what you saw.

### Part 5. Present

11. Each crew presents its walkthrough in five minutes: the problem, the
    one step that's easiest to get wrong, and what the test run changed.

## Evidence of learning

- The ticket logs from both shifts.
- The walkthrough, before and after the test run.
- The AI log, if used.

## Safety

- Faults are planted only by range control, only from the fault deck.
- Users answer from the user card; they never touch the device during a
  ticket.
- Nothing real goes into an AI tool.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Pick one speed ticket and one security ticket. Which steps of the process looked different, and which were the same?
2. How did you prove a fix to the user, and was that the same proof you used yourself?
3. Where did the other crew get stuck on your walkthrough, and what did you change?
4. Every ticket this week was on one device. What would change if three users on the same network reported the same problem at once?
5. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this project needs

| Tool | What it does | Status |
|---|---|---|
| vela-fault | Plants and removes endpoint faults | built 2026-12-15 (not yet run on gear) |
| Fault deck | Fault cards with plant, user card and reset | **to build** (range pack) |

## Open questions for parallax

1. **Grading the walkthrough.** Use the course's Unit 1 project rubric, or
   a lab rubric of our own?
