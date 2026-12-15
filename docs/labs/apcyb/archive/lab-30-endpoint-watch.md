# Lab 30: Endpoint watch

> **Archived 2026-12-15: review material.** Now part of [Project 11: Watch the endpoints](../project-11-watch-the-endpoints.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Uses Vela's ANIMUS mode (osquery on the endpoint) and the sensor on the
> mirror port. The red-team activity uses range plays *(to build)*.

Not every device can watch itself. A workstation can run a monitoring
agent; a web server has logs; the tractor controller can't run anything
extra at all. The team picks a detection method for each of three
devices, the red cell runs the same three quiet actions on each, and the
team measures how fast each method noticed, how many false alarms it
raised and what it never saw. Allow three class periods (about 150
minutes).

Leans on College Board topic 4.4 (detecting attacks on devices and
choosing detection controls).

| | |
|---|---|
| Unit | 4 · Securing Devices |
| Mode | ANIMUS on ep-01, LIVE network sensor for the others |
| Team | One watcher pair per device (3 pairs, or one person each for small teams), red cell (1 to 2), timekeeper |
| Devices | ep-01 (workstation, Animus running), ep-10 (web server), ep-03 (the tractor controller), sen-RT1, sen-N1, vela-01, analyst seats |

> **Authorization, isolation, consent.** The red cell acts only on ep-01,
> ep-03 and ep-10 through range plays from sen-RT1, and every action has
> an undo.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- A smoke detector, a security camera and a guard all "watch" a
  building. What does each one notice that the others miss?
- Why might a company not install monitoring software on every device it
  owns?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. Which detection method fits each kind of device, and why?
2. How do you measure a detection method: speed, false alarms and blind
   spots?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../station-builds.md). A **supervising adult** signs
off LIVE mode and is in the room while sen-RT1 runs.

| Item | Ready when |
|---|---|
| Station | Every listed device ends its check in **READY**; Vela in **LIVE** mode for the network, ANIMUS running on ep-01 ([Animus endpoint guide](../../../setup/animus-endpoint.md)) |
| ep-10 | Web server logs forwarded to vela-01 *(to build)* |
| ep-03 | Range play **tractor --reset** starts the controller simulator |
| Red | Range play **quiet-three** *(to build)* on sen-RT1, which runs three actions on a chosen device: a new account (or new sign-in on ep-03's panel), a new listening service (or changed setting on ep-03), and a connection out to sen-RT1 |
| Normal | Range play **office-traffic** running on ep-01 |

## What you learn

- **Detection controls** for devices: endpoint agents (watch processes,
  accounts, files from inside), **logs** (what the device writes down),
  **network detection** (what crosses the wire). Agents see the most but
  cost CPU and can't run everywhere.
- **Indicators of compromise**: new accounts, new services, new
  scheduled jobs, unusual outbound connections.
- **Measuring**: time to detect, false positives (alert fatigue), false
  negatives (the blind spot nobody knows about).

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 4.4.A, 4.4.B, 4.4.C, skill 3.D; Security+ 4.4, 4.9.

## Part A: Choose and set up (40 minutes)

1. **For each device, choose** the main detection method: agent, logs or
   network. Write one reason and one worry for each.
2. **Set up your views** in Vela at http://10.44.0.10:8040:
   - ep-01: the **This machine** panel (accounts, listening ports,
     scheduled jobs).
   - ep-10: **Event stream** filtered to ep-10's web logs.
   - ep-03: **Alert queue** and **Top talkers** filtered to 10.44.0.63.
3. **Baseline**: for 10 minutes of normal traffic, count every alert per
   device. These are your false alarms.

## Part B: Three quiet actions, three devices (60 minutes)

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

## Part C: Mind the gaps (50 minutes)

6. **Blind spots.** For every action nobody saw, write why: no agent?
   nothing logged? traffic encrypted or never crossed the mirror port?
7. **Cost.** On ep-01, check what the Animus agent costs (top or htop:
   CPU and memory). Would you run it on every Pi in a school?
8. **Recommend** a detection plan for a store with 20 checkout
   computers, one web server and 40 smart shelf sensors. Use your table.

## Evidence of learning

- The method choices with reasons and worries.
- The timed detection table with false alarms.
- The blind-spot list and the store recommendation.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** Which detection method fits each kind of
   device, and why? Cite the table.
2. **Mission question 2.** How do you measure a detection method: speed,
   false alarms and blind spots? Cite your slowest catch and your worst
   blind spot.
3. Look back: in Lab 25 you hardened the tractor controller. It still
   can't run an agent. What does that mean for how much you rely on the
   network around it?

## Reset

Run range play **quiet-three --undo** (removes accounts, services and
connections it made) and **tractor --reset**. Stop **office-traffic**.

## Notes for parallax (draft only)

- Range play quiet-three *(to build)*: per-device variants; on ep-03 it
  uses the simulator's own panel (no shell).
- Web log forwarding from ep-10 to vela-01 *(to build)*: rsyslog or the
  Docker log driver; small cost on ep-10.
- Animus on a Pi 4 GB: osquery uses little CPU at idle and a small,
  steady amount of memory; students measure the real number in step 7.
