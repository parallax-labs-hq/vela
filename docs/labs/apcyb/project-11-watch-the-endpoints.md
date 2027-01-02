# Project 11: Watch the endpoints

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Built from the single-topic labs listed below, now archived as
> review material. Tools marked *(to build)* don't exist yet; see
> [Tools to build](README.md#tools-to-build).

Not every device in [Kestrel Bay](../kestrel-bay.md) can watch itself: a Left Coast Boardshop workstation can, WorstBuy's web server can only keep logs, and a Prairie Line Equipment tractor controller can do neither. All three companies pay Seawall Security, the firm you work for, to watch for them. Your team picks a detection method for a workstation, a web server and a tractor controller, times how fast each one notices the red cell's quiet actions, and counts the blind spots. Then a workshop computer is compromised for real (in the lab), and the team investigates it from the inside with Animus and reports every indicator.

| | |
|---|---|
| Unit | 4 |
| Days | 5 (about 250 minutes) |
| Mode | LIVE, ANIMUS |
| Team | Watcher pairs (one per device), red cell (1 to 2), investigators (the whole team in Mission B), timekeeper |
| Devices | ep-01, ep-10, ep-03, sen-RT1, sen-N1, vela-01, analyst seats |
| Missions | A. Endpoint watch (3 days); B. Read the logs (2 days) |

> **Authorization, isolation, consent.** Every mission below states its
> own rules. They all come down to one: attacks run only from sen-RT1,
> only against the lab targets in the loaded scope
> (sudo vela-play scope cyb-p11), on the closed lab network,
> with a supervising adult in the room. Every person and record is made up.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- A smoke detector, a camera and a guard all "watch" a building. What does each one miss?
- If someone used your computer while you were away, what clues could they leave?

## Mission questions

Your team must be able to answer these by the end of the campaign. Keep
them in view while you work: each mission adds evidence.

1. Which detection method fits each kind of device, and how do you measure speed, false alarms and blind spots?
2. What indicators of compromise does an attacker leave on a machine, and how do you find them?
3. How do you report a compromise so someone else can act on it?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../range-builds.md) before each mission.
A **supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../classroom-use.md)).

### For Mission A: Endpoint watch

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode for the network, ANIMUS running on ep-01 ([Animus endpoint guide](../../setup/animus-endpoint.md)) |
| ep-10 | Web server logs forwarded to vela-01 (range play **weblog-forward**) |
| ep-03 | Range play **tractor --reset** starts the controller simulator |
| Red | Range play **quiet-three** on sen-RT1, which runs three actions on a chosen device: a new account (or new sign-in on ep-03's panel), a new listening service (or changed setting on ep-03), and a connection out to sen-RT1 |
| Normal | Range play **office-traffic** running on ep-01 |

### For Mission B: Read the logs

| Item | Ready when |
|---|---|
| ep-01 | Animus running as in [Set up Animus on an endpoint](../../setup/animus-endpoint.md): the This machine view answers at http://10.44.0.61:8040/#machine, and its baseline was taken **before** the intrusion |
| The intrusion | The day before, with the network in LIVE mode and the instructor present. On ep-01: **sudo vela-play scope cyb-p11**, then **sudo vela-play accounts --start** (eight made-up workshop accounts from the instructor play pack; one has a weak password and sudo). On sen-RT1: **sudo vela-play scope cyb-p11**, then **sudo vela-play guess-ssh --start --target 10.44.0.61 --users data/users-cyb-p11.txt --list data/pw-cyb-p11.txt --rate 1**: a slow spray that stops at the first account that signs in (**sudo vela-play guess-ssh --status** names it). Then, from sen-RT1, sign in to ep-01 as that account and run **sudo vela-practice plant all** (a new account, a scheduled job, a listening service) |
| Log export | Right after, on ep-01: **sudo journalctl --since -24h SYSLOG_FACILITY=4 SYSLOG_FACILITY=10 > ep-01-auth.txt** (the sign-in and sudo lines of the last 24 hours), then put **ep-01-auth.txt** on the class share |
| Analyst seats | Read-only access to the This machine view and the log export |

## What you learn

### Mission A: Endpoint watch

- **Detection controls** for devices: endpoint agents (watch processes,
  accounts, files from inside), **logs** (what the device writes down),
  **network detection** (what crosses the wire). Agents see the most but
  cost CPU and can't run everywhere.
- **Indicators of compromise**: new accounts, new services, new
  scheduled jobs, unusual outbound connections.
- **Measuring**: time to detect, false positives (alert fatigue), false
  negatives (the blind spot nobody knows about).

### Mission B: Read the logs

- Attacks on a device leave **host-based** indicators (new accounts,
  scheduled jobs, new services and listening ports) and
  **authentication** indicators (failures, odd times, odd sources, one
  success after many failures).
- **Password spraying** looks different from guessing one account: a few
  tries on many accounts.
- A good report puts evidence **in time order**, separates what is proved
  from what is suspected, and recommends the next steps.

## Objectives this campaign meets

Kept in [labs.json](../labs.json): AP Cybersecurity 2.1.C, 4.1.B, 4.4, 4.4.A, 4.4.B, 4.4.C, 4.4.D, skill 3.D; Security+ 2.4, 4.4, 4.8, 4.9.

## Mission A: Endpoint watch (3 days)

Not every device can watch itself. A workstation can run a monitoring
agent; a web server has logs; the tractor controller can't run anything
extra at all. The team picks a detection method for each of three
devices, the red cell runs the same three quiet actions on each, and the
team measures how fast each method noticed, how many false alarms it
raised and what it never saw. Allow three class periods (about 150
minutes).

Leans on College Board topic 4.4 (detecting attacks on devices and
choosing detection controls).

**Roles for this mission:** One watcher pair per device (3 pairs, or one person each for small teams), red cell (1 to 2), timekeeper.

> **Authorization, isolation, consent.** The red cell acts only on ep-01,
> ep-03 and ep-10 through range plays from sen-RT1, and every action has
> an undo.

### Part A: Choose and set up (40 minutes)

1. **For each device, choose** the main detection method: agent, logs or
   network. Write one reason and one worry for each.
2. **Set up your views** in Vela at http://10.44.0.10:8040:
   - ep-01: the **This machine** panel (accounts, listening ports,
     scheduled jobs).
   - ep-10: **Event stream** filtered to ep-10's web logs.
   - ep-03: **Alert queue** and **Top talkers** filtered to 10.44.0.63.
3. **Baseline**: for 10 minutes of normal traffic, count every alert per
   device. These are your false alarms.

### Part B: Three quiet actions, three devices (60 minutes)

4. **The red cell runs quiet-three** on one device at a time, without
   saying which device or when (the timekeeper knows).
5. **Watchers call it out** the moment they see something, with the
   panel and the evidence. The timekeeper logs:

   | Device | Action | Seen? | Time to detect | Which panel | False alarms in the same window |
   |---|---|---|---|---|---|
   | ep-01 | new account | | | | |
   | ep-01 | new service | | | | |
   | ep-01 | outbound connection | | | | |
   | ep-10 | ... | | | | |
   | ep-03 | ... | | | | |

### Part C: Mind the gaps (50 minutes)

6. **Blind spots.** For every action nobody saw, write why: no agent?
   nothing logged? traffic encrypted or never crossed the mirror port?
7. **Cost.** On ep-01, check what the Animus agent costs (top or htop:
   CPU and memory). Would you run it on every Pi in a school?
8. **Recommend** a detection plan for a store with 20 checkout
   computers, one web server and 40 smart shelf sensors. Use your table.

### Evidence from Mission A

- The method choices with reasons and worries.
- The timed detection table with false alarms.
- The blind-spot list and the store recommendation.

Review material: the archived lab [Endpoint watch](archive/lab-30-endpoint-watch.md) has its own briefing and debrief questions for practice.

## Mission B: Read the logs (2 days)

A workstation in Left Coast Boardshop's **prototype workshop** at Left Coast Labs has been acting
strangely since last night. Students are Seawall's forensic analysts: they
investigate the machine **from the inside** with Vela's ANIMUS mode and
its sign-in logs, rebuild what happened in order, and report the
**indicators of compromise** (IoCs) with recommendations. Allow two class
periods (about 100 minutes).

Leans on College Board Scenario 4C, Analyzing Log Files for Indicators
of Compromise.

**Roles for this mission:** Pairs.

> **Authorization, isolation, consent.** The intrusion was staged by the
> range lead on ep-01 with made-up accounts before class. ANIMUS mode
> watches only ep-01, which belongs to the lab. Read-only today: look,
> don't change anything on ep-01.

### Part A: What changed on the machine? (30 minutes)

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

### Part B: How did they get in? (35 minutes)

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

### Part C: The timeline and the report (35 minutes)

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

### Evidence from Mission B

- The alert list and host report notes.
- The pattern table with log lines.
- The timeline, IoC list and forensic report.

Review material: the archived lab [Read the logs](archive/lab-31-read-the-logs.md) has its own briefing and debrief questions for practice.

## Evidence of learning

Scored with the [campaign rubric](README.md#how-campaigns-are-scored).

Everything listed under each mission's evidence, plus the campaign's
deliverable:

- The timed detection table with blind spots, and the investigation report for the compromised workstation.

## Debrief

What you learned. Answer each mission question with evidence from this
campaign (name the mission it came from), then the last question.

1. **Mission question 1.** Which detection method fits each kind of device, and how do you measure speed, false alarms and blind spots? Cite the evidence that proves your answer.
2. **Mission question 2.** What indicators of compromise does an attacker leave on a machine, and how do you find them? Cite the evidence that proves your answer.
3. **Mission question 3.** How do you report a compromise so someone else can act on it? Cite the evidence that proves your answer.
4. Think ahead: the attackers in this campaign wanted the machines. Usually the machines are only the way to what attackers really want: the data. Where does the data on this range live?

## Reset

### After Mission A

Run range play **quiet-three --undo** (removes accounts, services and
connections it made) and **tractor --reset**. Stop **office-traffic**.

### After Mission B

On ep-01, remove the planted changes and stop Animus, leaving it ready
for the next class:

```
sudo vela-practice clean
sudo vela-animus stop
```

On ep-01, run **sudo vela-play accounts --remove** to remove the made-up
workshop accounts, and delete ep-01-auth.txt from the share.

## Notes for parallax (draft only)

- Merged 2026-12-15 from Labs 30, 31 (now in [archive](archive/)) into one campaign (parallax chose 16 campaigns).

### From Mission A

- Range play quiet-three **built** (2026-12-22, draft): over SSH on a shell host; on ep-03
  it uses the simulator's own panel (no shell).
- Web log forwarding from ep-10 to vela-01 is **built** (range play
  **weblog-forward**, 2026-12-29, draft): tails the store's access log and posts
  each line to Vela as a web.access event; small cost on ep-10.
- Animus on a Pi 4 GB: osquery uses little CPU at idle and a small,
  steady amount of memory; students measure the real number in step 7.

### From Mission B

- Builds on the existing Animus practice script (locked account, cron
  job, local HTTP service). The spray is built from the accounts and
  guess-ssh plays (2026-12-20; the account and word lists are in the
  instructor play pack) and the log export is one journalctl line, so no
  separate intrusion play is needed.
- The spray needs the network to be LIVE the day before; the lab itself
  runs in ANIMUS mode.
- The expected timeline goes on the instructor site.
