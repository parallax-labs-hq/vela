# Project 4: Secure the building

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Built from the single-topic labs listed below, now archived as
> review material. Tools marked *(to build)* don't exist yet; see
> [Tools to build](README.md#tools-to-build).

Left Coast Boardshop, the online skate and snowboard company in [Kestrel Bay](../kestrel-bay.md), has bought **Brightloom Research** and renamed it **Left Coast Labs**, home of the secret **Crossover**, one board that takes wheels in summer and bindings in winter. It hired Seawall Security, the firm you work for, to make sure nobody walks out with it. The best firewall doesn't help if someone can walk in and plug in a device. Your team owns the physical security of the lab room for two weeks: run a consented tailgating drill, find the rogue device someone planted, build and place detective controls (a door sensor and motion sensor that report to Vela), train the class to spot physical attacks, and finally investigate a week of badge, door and camera logs to find who got in who shouldn't have.

| | |
|---|---|
| Unit | 2 |
| Days | 11 (about 550 minutes) |
| Mode | TEST, LIVE |
| Team | Drill team (red, 2), guards and controls crew (blue, 3 to 4), investigators (2), scribe; swap halfway |
| Devices | made-up, rsw-01, sw-01, vela-01, sen-N1, ep-01, ep-02, ep-03, analyst seats |
| Missions | A. Tailgate drill (3 days); B. The drop box (2 days); C. Guard the room (3 days); D. Badge trail (3 days) |

> **Authorization, isolation, consent.** Every mission below states its
> own rules. They all come down to one: attacks run only from sen-RT1,
> only against the lab targets each mission names, on the closed lab network,
> with a supervising adult in the room. Every person and record is made up.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- How do people get into a building they're not supposed to be in without breaking anything?
- What's the difference between a lock and a camera?

## Mission questions

Your team must be able to answer these by the end of the campaign. Keep
them in view while you work: each mission adds evidence.

1. How do attackers get physical access, and which controls stop, slow or detect each method?
2. How do you prove a physical control works, with evidence from a drill and from logs?
3. What should the lab room's physical security plan say, and who keeps it working?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../range-builds.md) before each mission.
A **supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../classroom-use.md)).

### For Mission A: Tailgate drill

| Item | Ready when |
|---|---|
| Server room | A corner of the lab marked with tape, one "door" gap, a box labeled "SECURE" holding a made-up flag card |
| Badges | Paper badges for blue only; red gets none |
| Staged screen | A spare endpoint signed in as a made-up user, a sticky note with a made-up password nearby |
| Recycling | A bin with made-up documents, one of which lists a made-up door code |
| Attack cards | Six cards: tailgating, piggybacking (asking to be let in), shoulder surfing, dumpster diving, pretexting a visitor, a "cloned badge" (a photocopy of a blue badge) |

### For Mission B: The drop box

| Item | Ready when |
|---|---|
| Range | rsw-01, sw-01, vela-01, sen-N1, ep-01 and ep-02 end their checks in **READY**; Vela in **LIVE** mode |
| The drop box | ep-03, renamed for this mission to **printer-2f** (sudo hostnamectl set-hostname printer-2f) and set to take a DHCP address (sudo vela-fault plant dhcp-no-answer, which switches its lab profile to automatic), is hidden near the rack, unplugged |
| Free port | One unused, **enabled** port on sw-01 (the weakness students will find), mirrored to sen-N1 |
| Floor plan | The made-up Left Coast Labs floor plan with the lab area marked, one per team, and the made-up badge log and camera notes for today |
| The plant | Halfway through Part A, while teams are at the far end of the room, plug the drop box into the free port. Note the exact time |
| Paperwork | LIVE sign-off and lab agreements on file |

### For Mission C: Guard the room

| Item | Ready when |
|---|---|
| Range | vela-01 and ep-03 end vela-check in **READY**; Vela in **LIVE** mode |
| Sensor kit | A magnetic door contact and a PIR motion sensor wired to ep-03's GPIO pins, and **vela-door** installed on ep-03 (sends "door open", "door closed" and "motion" events to vela-01) |
| Floor plan | A drawing of the lab room with doors, windows and the rack, one per planner |
| Sign | "This area is monitored for a class lab" printed |

### For Mission D: Badge trail

| Item | Ready when |
|---|---|
| Range | vela-01 ends vela-check in **READY**; Vela in **TEST** mode |
| The week | Range play **badge-week** creates a random week (badge.csv, door.csv, camera-notes.csv) on the team share and loads the same events into Vela. Each run hides a different set of incidents |
| Staff list | The made-up Left Coast Labs staff list with badge numbers, teams and normal hours |

## What you learn

### Mission A: Tailgate drill

- **Physical attacks**: social engineering in person, piggybacking,
  tailgating, shoulder surfing, dumpster diving, card cloning.
- Threats (people and also fire, flood and power loss) exploit physical
  vulnerabilities to **get in, disrupt, steal or change** things.
- Physical risk is **high** when sensitive systems are exposed,
  **moderate** when an area could be a foothold, **low** when little of
  value is reachable.

### Mission B: The drop box

- Physical access beats many technical controls: an open port, an
  unlocked rack or a tailgater gives an attacker a **foothold**.
- Physical attacks leave **network evidence** (a new device, a port that
  came up) and **physical evidence** (badges, cameras, visitor logs);
  analysts tie them together by **time**.
- Defense in depth layers **physical, technical and managerial**
  controls, and places detection where it covers the most risk.

### Mission C: Guard the room

- **Detective physical controls**: cameras (some with automated
  recognition that alerts on unknown people), badge and door logs,
  motion and door sensors, guards.
- **Placement** decides coverage: entrances, the path to valuable
  assets, blind spots.
- **Managerial controls**: awareness training (spot social engineering,
  don't badge others in, protect devices) and workplace policies.
- Monitoring raises **privacy** questions: collect only what the purpose
  needs.

### Mission D: Badge trail

- **Tailgating** shows as a door opening more times, or for longer, than
  badges were read.
- A **cloned badge** shows as one badge in two places too close together
  in time.
- An **after-hours visit** stands out against a person's normal pattern.
- Analysts **correlate** sources by time, state confidence, and separate
  proof from suspicion.

## Objectives this campaign meets

Kept in [labs.json](../labs.json): AP Cybersecurity 2.1.A, 2.1.F, 2.1.G, 2.2.A, 2.2.B, 2.2.C, 2.3.A, 2.3.B, 2.4.A, 2.4.B, 2.4.C, 3.1.B, skill 3.D; Security+ 1.1, 2.2, 2.4, 4.9, 5.6; CCNA 5.2.

## Mission A: Tailgate drill (3 days)

Physical attacks rarely need tools: a held door, a glance at a screen, a
document in the recycling. The team turns a corner of the lab room into
Left Coast Boardshop's **"server room"** and runs a **consented drill**: the red cell
tries a set of physical attacks from cards, the blue cell guards with
controls it chose, and everyone scores which control caught which
attempt. Then the sides swap. Allow three class periods (about 150
minutes).

Leans on College Board topic 2.2 (physical vulnerabilities and attacks)
and the Unit 2 scenario.

**Roles for this mission:** Red cell and blue cell (4v4, or 2v3 for smaller teams), swapping each round.

> **Authorization, isolation, consent.** Only teammates who agreed to the
> drill take part, only inside the marked area of the lab room, only
> during the lab. Never try any of this on anyone outside the team, in
> any other room, or on real badges, doors, screens or documents. No
> touching people or their belongings; no running. Anyone can say the
> stop word.

### Part A: Plan (30 minutes)

1. **Blue picks controls** (at most four, written down): for example a
   badge check at the door, a "no tailgating" rule, a locked screen,
   a shredder rule, a visitor log, a guard who challenges strangers.
2. **Red draws three attack cards** and plans each attempt within the
   rules (no touching, no leaving the room, stop word).
3. **Both sides predict**: which attempts will work?

### Part B: Round 1 (35 minutes)

4. **Red runs its three attempts**, one at a time, while one teammate
   from each side keeps the score sheet:

   | Attempt | Card | Worked? | Which control caught it, if any | Time |
   |---|---|---|---|---|

5. **After each attempt**, pause for one minute: red explains what it
   relied on (helpfulness, distraction, a written password), blue
   explains what it saw.

### Part C: Swap and round 2 (35 minutes)

6. **Swap sides.** The new blue team improves the controls using what it
   learned; the new red team draws three cards.
7. **Run and score** as in Part B.

### Part D: Rate and recommend (50 minutes)

8. **Rate the physical risk** of each successful attempt (high, moderate,
   low) with the reason, using the server room's contents.
9. **Recommend layered controls** for Left Coast's real server room:
   physical (locks, mantraps, cameras), technical (badge readers that
   flag a badge used twice, screen locks) and managerial (training,
   visitor policy, clean desk). Say which attack each stops.
10. **Write a half-page awareness note** for Left Coast staff on the three
    habits that let the most attempts through.

### Evidence from Mission A

- Both teams' control plans and predictions.
- The score sheets.
- The risk ratings, the layered controls and the awareness note.

Review material: the archived lab [Tailgate drill](archive/lab-09-tailgate-drill.md) has its own briefing and debrief questions for practice.

## Mission B: The drop box (2 days)

Left Coast Boardshop is buying Brightloom Research, a small company that designs boards, and moving its team into
**Left Coast Labs**. Students are the physical security team Seawall sends. First they
walk a real space, the lab itself, the way an assessor walks a building.
Then they find out that while they were looking, **someone plugged a
small computer into the network**: a drop box. Students catch it with
network evidence, tie it to the physical evidence and recommend the
controls that would have stopped it. Allow two class periods (about 100
minutes).

Leans on College Board Scenario 2A, Securing Xtensr Labs (set at
Left Coast Labs in this course).

**Roles for this mission:** Groups of three or four.

> **Authorization, isolation, consent.** The walk-through covers only the
> lab area the range lead marks on the floor plan. Look, photograph
> nothing that shows a person, and touch no equipment. The drop box is a
> lab device the range lead plants. Badge logs and camera notes are
> made up.

### Part A: Walk the space (30 minutes)

1. **Mark the assets.** On your floor plan, circle what Left Coast Labs
   must protect in the lab area: the network rack, vela-01, the admin
   console, the endpoints, any spare cables or devices.
2. **Walk and record.** Walk the marked area and fill one row per
   weakness:

   | Where | Weakness | What an attacker could do | Risk (high, moderate, low) and why |
   |---|---|---|---|

   Look for: open network ports, unlocked racks or cabinets, a signed-in
   screen with nobody at it, passwords on sticky notes, doors that close
   slowly enough to tailgate, USB ports anyone can reach.
3. **Rate the top three.** High when sensitive systems are exposed,
   moderate when an area could be a foothold, low when the asset has
   little value or the attack is unlikely.

### Part B: Something new on the network (35 minutes)

The range lead announces: "Security operations noticed something odd
this period. Find out what."

4. **Open Vela** at http://10.44.0.10:8040 and the Discovered hosts
   panel.

   **You should see:** an address in the guest range (10.44.0.200 and
   up) that is not on the
   [lab address table](README.md#the-ap-cybersecurity-range), with the
   time it was first seen.
5. **Name it.** Open the host's events. Write its first-seen time, its
   hardware (MAC) address, the name it announced (printer-2f) and what
   it tried to contact.
6. **Find the port.** The range lead projects sw-01's log and the
   router's DHCP leases (read only). Find the port that came up and the
   lease that matches the MAC address. Write both, with times.
7. **Tie it to the building.** In the made-up badge log and camera
   notes, find who was in the lab area within five minutes of the port
   coming up. Write what the evidence shows and what it does **not**
   prove.
8. **Contain it.** Tell the range lead which port to disable. The
   range lead disables it on sw-01 and you confirm in Vela that the
   host's events stop.

   **You should see:** no new events from that address after the port is
   disabled.

### Part C: Recommend (35 minutes)

9. **Controls, in layers.** For your top three weaknesses and the drop
   box, recommend controls and label each:

   | Weakness | Physical control | Technical control | Managerial control | Prevents, detects or corrects? |
   |---|---|---|---|---|

   Ideas to weigh: a locked rack, disabled unused switch ports, port
   security that allows one known address per port, alerts on new
   devices, badge readers with anti-tailgating, visitor escorts, a
   clean-desk policy.
10. **Place the monitoring.** On the floor plan, draw where cameras,
    badge readers and network sensors go. Explain each placement in one
    line (what it covers, what it misses).
11. **Write the risk summary** in the course's risk report format
    (sections 2 to 4): assets, threats, vulnerabilities, likelihood and
    impact, and the residual risk after your controls.

### Evidence from Mission B

- The walk-through table with ratings.
- The drop-box timeline: first seen, port, lease, badge and camera
  evidence, containment time.
- The layered controls table, the monitoring placement and the risk
  summary.

Review material: the archived lab [The drop box](archive/lab-10-the-drop-box.md) has its own briefing and debrief questions for practice.

## Mission C: Guard the room (3 days)

Cameras, badge readers and door sensors only help if they are in the
right place and someone sees their alerts. The team **builds a physical
detective control** (a door and motion sensor on a Raspberry Pi that
sends its events to Vela), decides where it and other controls go on the
lab's floor plan, tests what each placement catches and misses, and
writes a short awareness training for the rest of the class. Allow three
class periods (about 150 minutes).

Leans on College Board topics 2.3 (protecting physical spaces) and 2.4
(detecting physical attacks).

**Roles for this mission:** Builders (2 to 3), planners (2 to 3), trainers (1 to 2).

> **Authorization, isolation, consent.** The sensor watches only the
> marked lab door or corner and records movement and open or closed, never
> faces, names or sound. Put up a sign saying the area is monitored for
> the lab. Data stays on vela-01 and is cleared at the end.

### Part A: Build the sensor (builders, 50 minutes)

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

### Part B: Plan the placement (planners, 50 minutes)

4. **Mark the assets and paths** on the floor plan: every way in, and the
   path from each door to the rack.
5. **Place the controls**: the door sensor, the motion sensor, one
   imaginary camera and one badge reader. For each, draw what it covers
   and write what it misses.
6. **Test the plan with the builders.** Mount the sensors where the plan
   says. One teammate walks three routes to the rack (the obvious one, a
   slow one, one along the wall). Record which control fired for each
   route.

### Part C: Train the class (trainers, during Parts A and B)

7. **Write a five-minute awareness training** for the rest of the class:
   three physical attacks, how to spot them, and what to do (challenge
   politely, report, never badge someone in). Include one short role-play.

### Part D: Bring it together (50 minutes)

8. **Rate each control**: what it detects, how fast, false alarms you saw
   (a teammate walking by for a normal reason), and its privacy cost.
9. **Write the recommendation** for Left Coast Labs: where each detective
   control goes and why, the policies that back them up, and what stays
   uncovered.
10. **Deliver the training** to the class (or another team).

### Evidence from Mission C

- The sensor test log and Vela events.
- The floor plan with coverage, and the route test results.
- The control ratings, recommendation and training.

Review material: the archived lab [Guard the room](archive/lab-11-guard-the-room.md) has its own briefing and debrief questions for practice.

## Mission D: Badge trail (3 days)

Left Coast Labs discovered that a prototype of the Crossover went missing last week, and the trail leads toward **Copperhand**. The
team gets a week of **made-up badge reader, door sensor and camera
logs** and has to find what happened: a tailgater, a cloned badge used in
two places at once, and an after-hours visit, hidden among hundreds of
normal entries. The team investigates like analysts, builds a timeline
and reports what the evidence proves. Allow three class periods (about
150 minutes).

Leans on College Board topic 2.4 (detecting physical attacks) and the
Unit 2 scenario.

**Roles for this mission:** Pairs, one log source each, then the whole team.

> **Authorization, isolation, consent.** Every person, badge and event is
> made up. Treat the people in the logs fairly: a suspicion is not a
> conclusion.

### Part A: One source each (50 minutes)

1. **Open your file** in a spreadsheet: badge.csv (time, badge, door,
   granted or denied), door.csv (time, door, open or closed, seconds
   open) or camera-notes.csv (time, camera, note).
2. **Learn normal.** Sort and filter: when do most people arrive and
   leave? Which doors do they use?
3. **Find the odd rows.** Mark every row that breaks normal and write
   why. Useful tricks: sort by badge then time; count reads per door per
   minute; filter times outside staff hours.

### Part B: Put it together (50 minutes)

4. **Line up the sources.** In Vela at http://10.44.0.10:8040, filter the
   Event stream to the times of your odd rows, or merge the three files in
   one sheet sorted by time.
5. **Test three suspicions:**

   | Suspicion | Pattern to look for | Rows that prove it | Confidence |
   |---|---|---|---|
   | Tailgating | Door opened with no badge read, or open long enough for two | | |
   | Cloned badge | Same badge at two doors too far apart for the time between | | |
   | After hours | A badge at a time far from that person's normal | | |

6. **Open a case** in Vela's Cases panel with the events for each
   incident and a one-line summary.

### Part C: Report (50 minutes)

7. **Build the timeline** of the night the prototype went missing.
8. **Write the report**: what happened, the evidence, what the logs
   prove, what they do **not** prove (for example, who was behind a
   cloned badge), and three controls that would have caught it sooner
   (anti-passback on badge readers, door-held-open alerts, camera at the
   lab door).

### Evidence from Mission D

- Each pair's marked odd rows with reasons.
- The suspicion table and the Vela cases.
- The timeline and the report.

Review material: the archived lab [Badge trail](archive/lab-12-badge-trail.md) has its own briefing and debrief questions for practice.

## Evidence of learning

Scored with the [campaign rubric](README.md#how-campaigns-are-scored).

Everything listed under each mission's evidence, plus the campaign's
deliverable:

- The lab room's physical security plan: drill results, the drop-box finding, the detective controls installed, the training you ran and the log investigation report.

## Debrief

What you learned. Answer each mission question with evidence from this
campaign (name the mission it came from), then the last question.

1. **Mission question 1.** How do attackers get physical access, and which controls stop, slow or detect each method? Cite the evidence that proves your answer.
2. **Mission question 2.** How do you prove a physical control works, with evidence from a drill and from logs? Cite the evidence that proves your answer.
3. **Mission question 3.** What should the lab room's physical security plan say, and who keeps it working? Cite the evidence that proves your answer.
4. Think ahead: a drop box plugged into a network port is a physical attack that becomes a network attack. Once it's connected, what could it do to the devices around it?

## Reset

### After Mission A

Remove the tape and props, shred the made-up documents, and sign the
spare endpoint out.

### After Mission B

Unplug the drop box, give ep-03 its own name back
(sudo hostnamectl set-hostname ep-03) and its fixed address
(sudo vela-fault clear dhcp-no-answer, then sudo vela-check), leave the free sw-01 port **disabled**, and delete the
lab's DHCP lease on rsw-01.

### After Mission C

Stop the sensor, take down the sign and clear its events:

```
sudo systemctl stop vela-door
```

Clear the vela-door events in Vela (Admin view, Classroom settings).

### After Mission D

Run range play **badge-week --remove** to delete the files and the
events in Vela.

## Notes for parallax (draft only)

- Merged 2026-12-15 from Labs 9, 10, 11, 12 (now in [archive](archive/)) into one campaign (parallax chose 16 campaigns).

### From Mission A

- The drill stays inside the team and the room on purpose; the
  supervising adult approves the area. Card texts and a scoring key go on
  the instructor site.

### From Mission B

- Works on a range without sw-01 if rsw-01 has one free port: plug the
  drop box into the mirrored port instead.
- The made-up floor plan, badge log and camera notes can reuse the
  Scenario 2A student pack (Left Coast Labs).
- Optional: add sen-H1 ([Provision sen-H1](../../setup/provision-sen-h1.md), draft) so the drop box's first scan trips a
  honeypot alert too.

### From Mission C

- vela-door **built** (2026-12-22, draft): a small Python service using the Pi's GPIO
  (gpiozero) that posts door and motion events to vela-01's ingest API.
  Parts: a magnetic reed switch and an HC-SR501 PIR sensor, about $10.
  Pi 5 cost: negligible CPU and memory.
- New event types for Vela's schema (vela.physical.door,
  vela.physical.motion) would need a names-to-confirm entry.

### From Mission D

- Range play badge-week is **built** (2026-12-29, draft): generates a random, realistic week
  with planted incidents, writes CSV files and loads events into Vela, and
  saves the answer file only where the team's analysts can't read it
  (or on the instructor site).
