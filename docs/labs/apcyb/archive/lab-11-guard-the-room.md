# Lab 11: Guard the room

> **Archived 2026-12-15: review material.** Now part of [Project 4: Secure the building](../project-04-secure-the-building.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> The door and motion sensor is vela-door *(to build)*.

Cameras, badge readers and door sensors only help if they are in the
right place and someone sees their alerts. The team **builds a physical
detective control** (a door and motion sensor on a Raspberry Pi that
sends its events to Vela), decides where it and other controls go on the
lab's floor plan, tests what each placement catches and misses, and
writes a short awareness training for the rest of the class. Allow three
class periods (about 150 minutes).

Leans on College Board topics 2.3 (protecting physical spaces) and 2.4
(detecting physical attacks).

| | |
|---|---|
| Unit | 2 · Securing Spaces |
| Mode | LIVE on the closed lab network |
| Team | Builders (2 to 3), planners (2 to 3), trainers (1 to 2) |
| Devices | ep-03 (the sensor Pi), vela-01, analyst seats |

> **Authorization, isolation, consent.** The sensor watches only the
> marked lab door or corner and records movement and open or closed, never
> faces, names or sound. Put up a sign saying the area is monitored for
> the lab. Data stays on vela-01 and is cleared at the end.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- Where are the cameras in a store you know, and what do they point at?
- Would you rather a camera record everything, or alert only when
  something unusual happens? Why?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. How do detective controls catch a physical attack, and where must they
   be placed to see it?
2. Which managerial controls (training, policies) stop what sensors
   can't?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../station-builds.md). A **supervising adult** signs
off LIVE mode and approves where the sensor points.

| Item | Ready when |
|---|---|
| Station | vela-01 and ep-03 end vela-check in **READY**; Vela in **LIVE** mode |
| Sensor kit *(to build)* | A magnetic door contact and a PIR motion sensor wired to ep-03's GPIO pins, and **vela-door** installed on ep-03 (sends "door open", "door closed" and "motion" events to vela-01) |
| Floor plan | A drawing of the lab room with doors, windows and the rack, one per planner |
| Sign | "This area is monitored for a class lab" printed |

## What you learn

- **Detective physical controls**: cameras (some with automated
  recognition that alerts on unknown people), badge and door logs,
  motion and door sensors, guards.
- **Placement** decides coverage: entrances, the path to valuable
  assets, blind spots.
- **Managerial controls**: awareness training (spot social engineering,
  don't badge others in, protect devices) and workplace policies.
- Monitoring raises **privacy** questions: collect only what the purpose
  needs.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 2.3.A, 2.3.B, 2.4.A, 2.4.B, 2.1.F; Security+ 1.1, 5.6; CCNA 5.2.

## Part A: Build the sensor (builders, 50 minutes)

1. **Check the wiring** against the kit's diagram with the Pi switched
   off: door contact on one input, motion sensor on another, ground
   shared.
2. **Start the sensor service** on ep-03 and watch its log:

   ```
   sudo systemctl start vela-door
   sudo journalctl -u vela-door -f
   ```

3. **Test it.** Open and close the marked door; wave at the motion
   sensor.

   **You should see:** a log line for each, and the same events in Vela's
   Event stream at http://10.44.0.10:8040 within a few seconds.

## Part B: Plan the placement (planners, 50 minutes)

4. **Mark the assets and paths** on the floor plan: every way in, and the
   path from each door to the rack.
5. **Place the controls**: the door sensor, the motion sensor, one
   imaginary camera and one badge reader. For each, draw what it covers
   and write what it misses.
6. **Test the plan with the builders.** Mount the sensors where the plan
   says. One teammate walks three routes to the rack (the obvious one, a
   slow one, one along the wall). Record which control fired for each
   route.

## Part C: Train the class (trainers, during Parts A and B)

7. **Write a five-minute awareness training** for the rest of the class:
   three physical attacks, how to spot them, and what to do (challenge
   politely, report, never badge someone in). Include one short role-play.

## Part D: Bring it together (50 minutes)

8. **Rate each control**: what it detects, how fast, false alarms you saw
   (a teammate walking by for a normal reason), and its privacy cost.
9. **Write the recommendation** for Snapgram Labs: where each detective
   control goes and why, the policies that back them up, and what stays
   uncovered.
10. **Deliver the training** to the class (or another team).

## Evidence of learning

- The sensor test log and Vela events.
- The floor plan with coverage, and the route test results.
- The control ratings, recommendation and training.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** How do detective controls catch a physical
   attack, and where must they be placed to see it? Cite the route test.
2. **Mission question 2.** Which managerial controls (training,
   policies) stop what sensors can't? Cite the evidence that proves your
   answer.
3. Think ahead: your sensor produced a stream of events. If someone hands
   you a week of these events plus badge logs, how would you find the one
   visit that shouldn't have happened?

## Reset

Stop the sensor, take down the sign and clear its events:

```
sudo systemctl stop vela-door
```

Clear the vela-door events in Vela (Admin view, Classroom settings).

## Notes for parallax (draft only)

- vela-door *(to build)*: a small Python service using the Pi's GPIO
  (gpiozero) that posts door and motion events to vela-01's ingest API.
  Parts: a magnetic reed switch and an HC-SR501 PIR sensor, about $10.
  Pi 5 cost: negligible CPU and memory.
- New event types for Vela's schema (vela.physical.door,
  vela.physical.motion) would need a names-to-confirm entry.
