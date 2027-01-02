# Lab 10: The drop box

> **Archived 2026-12-15: review material.** Now part of [Campaign 4: Secure the building](../project-04-secure-the-building.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.

Left Coast Boardshop is buying a small board design company and moving its team into
**Left Coast Labs**. Students are the physical security team Seawall Security sends. First they
walk a real space, the lab itself, the way an assessor walks a building.
Then they find out that while they were looking, **someone plugged a
small computer into the network**: a drop box. Students catch it with
network evidence, tie it to the physical evidence and recommend the
controls that would have stopped it. Allow two class periods (about 100
minutes).

Leans on College Board Scenario 2A, Securing Xtensr Labs (set at
Left Coast Labs in this course).

| | |
|---|---|
| Unit | 2 · Securing Spaces |
| Mode | LIVE on the closed lab network |
| Teams | Groups of three or four |
| Devices | rsw-01, sw-01, vela-01, sen-N1, ep-01, ep-02, ep-03 (the drop box), analyst seats |

> **Authorization, isolation, consent.** The walk-through covers only the
> lab area the range lead marks on the floor plan. Look, photograph
> nothing that shows a person, and touch no equipment. The drop box is a
> lab device the range lead plants. Badge logs and camera notes are
> made up.

## Briefing

What you already know. Answer in two or three lines each before you start; there are no wrong answers.

- What stops a stranger from walking into the back rooms of a store or school?
- If someone plugged a small computer into a wall port here, who would notice?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them in view while you work.

1. How can a physical weakness become a way into the network?
2. How do analysts tie network evidence to physical evidence, and what can each prove?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../../range-builds.md), before the lab starts. A
**supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../../classroom-use.md)).

| Item | Ready when |
|---|---|
| Range | rsw-01, sw-01, vela-01, sen-N1, ep-01 and ep-02 end their checks in **READY**; Vela in **LIVE** mode |
| The drop box | ep-03, renamed for this lab to **printer-2f** (sudo hostnamectl set-hostname printer-2f) and set to take a DHCP address, is hidden near the rack, unplugged |
| Free port | One unused, **enabled** port on sw-01 (the weakness students will find), mirrored to sen-N1 |
| Floor plan | The made-up Left Coast Labs floor plan with the lab area marked, one per team, and the made-up badge log and camera notes for today |
| The plant | Halfway through Part A, while teams are at the far end of the room, plug the drop box into the free port. Note the exact time |
| Paperwork | LIVE sign-off and lab agreements on file |

## What students learn

- Physical access beats many technical controls: an open port, an
  unlocked rack or a tailgater gives an attacker a **foothold**.
- Physical attacks leave **network evidence** (a new device, a port that
  came up) and **physical evidence** (badges, cameras, visitor logs);
  analysts tie them together by **time**.
- Defense in depth layers **physical, technical and managerial**
  controls, and places detection where it covers the most risk.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 2.1.F, 2.1.G, 2.2.A,
2.2.B, 2.2.C, 2.3.B, 2.4.A, 2.4.B, 2.4.C, 3.1.B; Security+ 2.2, 2.4.

## Part A: Walk the space (30 minutes)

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

## Part B: Something new on the network (35 minutes)

The range lead announces: "Security operations noticed something odd
this period. Find out what."

4. **Open Vela** at http://10.44.0.10:8040 and the Discovered hosts
   panel.

   **You should see:** an address in the guest range (10.44.0.200 and
   up) that is not on the
   [lab address table](../README.md#the-ap-cybersecurity-range), with the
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

## Part C: Recommend (35 minutes)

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

## Evidence of learning

- The walk-through table with ratings.
- The drop-box timeline: first seen, port, lease, badge and camera
  evidence, containment time.
- The layered controls table, the monitoring placement and the risk
  summary.

## Debrief

What you learned. Answer each mission question with evidence from this lab, then the last question.

1. **Mission question 1.** How can a physical weakness become a way into the network? Cite the evidence that proves your answer.
2. **Mission question 2.** How do analysts tie network evidence to physical evidence, and what can each prove? Cite the evidence that proves your answer.
3. In Lab 3 the network saw a password attack even when it failed. What do the two labs together say about where detection should sit in defense in depth?

## Reset

Unplug the drop box, give ep-03 its own name back
(sudo hostnamectl set-hostname ep-03) and its fixed address
(sudo vela-setup), leave the free sw-01 port **disabled**, and delete the
lab's DHCP lease on rsw-01.

## Notes for parallax (draft only)

- Works on a range without sw-01 if rsw-01 has one free port: plug the
  drop box into the mirrored port instead.
- The made-up floor plan, badge log and camera notes can reuse the
  Scenario 2A student pack (Left Coast Labs).
- Optional: add sen-H1 *(to build)* so the drop box's first scan trips a
  honeypot alert too.
