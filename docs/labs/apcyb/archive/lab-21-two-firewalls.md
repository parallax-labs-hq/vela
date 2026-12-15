# Lab 21: Two firewalls for the clinic

> **Archived 2026-12-15: review material.** Now part of [Project 7: Segment and detect](../project-07-segment-and-detect.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> The three zones are set up by range play zones *(to build)*.

**Harbor Point Clinic** (made up) has a public portal for appointments
and bills and an internal file server for patient records. Its network
already routes, but nothing filters. The clinic bought **two
firewalls**: one at the edge, one in front of the records. Students turn
the clinic's written requirements into **ordered firewall rules** on both,
then hand the network to the red team and prove every rule with
evidence. Allow three class periods (about 150 minutes).

Leans on College Board Scenario 3A, Protecting Patient Medical Data.

| | |
|---|---|
| Unit | 3 · Securing Networks |
| Mode | LIVE on the closed lab network |
| Teams | Groups of three or four: rule writers, testers (sen-RT1), and evidence (Vela) |
| Devices | fw-01 (edge firewall), rsw-01 (internal firewall), vela-01, sen-N1, sen-RT1 (an attacker on the internet), ep-03 (a patient at home), ep-10 (the portal), ep-02 (the records server), ep-01 (a clinic staff computer), analyst seats |

> **Authorization, isolation, consent.** The clinic is made up and so
> are its records. Rules go only on fw-01 and rsw-01, after the
> range lead saves a baseline. Testing runs from sen-RT1 and ep-03
> only, to the addresses in the zones table. Keep the management rule
> first on both firewalls.

## Briefing

What you already know. Answer in two or three lines each before you start; there are no wrong answers.

- A guard checks a list at a door. What goes wrong if the list is in the wrong order?
- Which parts of a clinic's network should the public be able to reach?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them in view while you work.

1. How do you turn written requirements into ordered firewall rules, and why does order matter?
2. Where do firewalls belong, and how do you prove each rule does its job?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../../station-builds.md), before the lab starts. A
**supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../../classroom-use.md)).

| Item | Ready when |
|---|---|
| Station | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| fw-01 | A MikroTik hEX S (any RouterOS router with three or more ports works) between the outside zone and the DMZ, with the lab's management rule first and **no other filter rules**; baseline saved as **baseline-lab21** |
| rsw-01 | Routes between the DMZ and the internal zone with **no filter rules** except the management rule; baseline saved as **baseline-lab21** |
| Zones | Range play **zones lab21** moves each device to its address in the zones table |
| Clinic services | Range play **clinic-server** on ep-02 (records listing on port 8000, SSH on 22); ep-10's portal on port 3000 |
| Paperwork | LIVE sign-off and lab agreements on file |

### The zones

| Zone | Network | Devices (address) |
|---|---|---|
| Outside (the internet) | 10.44.30.0/24 | sen-RT1 (10.44.30.48), ep-03 (10.44.30.63), fw-01 (10.44.30.5) |
| DMZ (screened subnet) | 10.44.20.0/24 | fw-01 (10.44.20.5), ep-10 portal (10.44.20.70), rsw-01 (10.44.20.1) |
| Internal | 10.44.21.0/24 | rsw-01 (10.44.21.1), ep-02 records (10.44.21.62), ep-01 staff (10.44.21.61) |
| Management | 10.44.0.0/24 | vela-01, sen-N1, adm-01 (unchanged) |

### The clinic's requirements

| # | Requirement |
|---|---|
| R1 | Anyone outside may open the portal's web page (TCP 3000). Nothing else outside may reach the DMZ or the internal zone |
| R2 | The portal may reach the records server only on TCP 8000 (it fetches bills) |
| R3 | Staff computers may reach the portal (TCP 3000) and the records server (TCP 8000 and SSH 22) |
| R4 | The records server starts no connection to any other zone |
| R5 | Replies to allowed connections are always allowed |
| R6 | Everything else is dropped and counted |

## What students learn

- Firewall types: **stateless** (looks at each packet's header),
  **stateful** (tracks connections, so replies are allowed),
  **next-generation** (adds inspection and application rules).
- An **ACL** is an ordered list: **first match wins**, each rule has a
  direction, a criterion and an action, and the last rule drops
  everything left.
- **Placement**: a firewall at the edge and one in front of each zone
  with its own security level, a screened subnet (DMZ) for anything the
  public touches.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 3.3.A, 3.4.A, 3.4.B,
3.4.C, 3.4.D, 3.5.A; Network+ 4.3; CCNA 5.6; Security+ 4.5.

## Part A: Write the rules on paper (40 minutes)

Official manuals: [RouterOS firewall filter](https://help.mikrotik.com/docs/display/ROS/Filter)
and [Building your first firewall](https://help.mikrotik.com/docs/spaces/ROS/pages/250708066/Building+Your+First+Firewall).

1. **Place the requirements.** For each of R1 to R6, write which
   firewall enforces it (fw-01, rsw-01 or both) and why.
2. **Write each firewall's forward chain** as an ordered table:

   | Order | Chain | Source | Destination | Protocol and port | Connection state | Action | Requirement |
   |---|---|---|---|---|---|---|---|

   The first row on both is "established, related: accept" (R5). The
   last row is "drop, log" (R6).
3. **Check the order.** Swap two rows on purpose and predict what breaks.
   Then put them back. The range lead signs off the tables before
   anything is typed.

## Part B: Apply (40 minutes)

4. **Type each row in order** in the router's terminal (WinBox or
   WebFig → New Terminal). One example row, for R1 on fw-01:

   ```
   /ip firewall filter add chain=forward action=accept protocol=tcp dst-address=10.44.20.70 dst-port=3000 in-interface=OUTSIDE-PORT comment="R1 portal web"
   ```

   Replace OUTSIDE-PORT with fw-01's outside port name. Every rule gets a
   comment that names its requirement.
5. **List the result** and compare with your paper table:

   ```
   /ip firewall filter print
   ```

## Part C: Test like an attacker (40 minutes)

6. **From the internet.** At sen-RT1:

   ```
   sudo nmap -sS -p 1-10000 10.44.20.70 10.44.21.62 10.44.21.61
   ```

   **You should see:** only 10.44.20.70 port 3000 open; everything else
   filtered.
7. **As a patient.** At ep-03, open http://10.44.20.70:3000. It should
   load. Then try http://10.44.21.62:8000. It should not.
8. **As staff.** At ep-01, open both pages and ssh to 10.44.21.62. All
   three should work.
9. **Read the counters.** On each firewall:

   ```
   /ip firewall filter print stats
   ```

   Write which rule counted each test.
10. **Watch it in Vela** at http://10.44.0.10:8040.

    **You should see:** the port scan alert from 10.44.30.48, and no
    traffic from the outside zone reaching the internal zone.
11. **Fill the proof table:** each requirement, the test, the expected
    result, the actual result and the evidence (scan line, counter,
    alert).

## Part D: The red team's turn (30 minutes)

12. **One group's tester attacks another group's design** (after the
    range lead restores that group's rules), using only the scans and
    page requests above. Report any path that breaks a requirement.
13. **Fix and retest** anything the red team found.

## Evidence of learning

- Both rule tables, signed off, and the printed rules.
- The proof table with evidence for R1 to R6.
- The red team's report and your fixes.

## Debrief

What you learned. Answer each mission question with evidence from this lab, then the last question.

1. **Mission question 1.** How do you turn written requirements into ordered firewall rules, and why does order matter? Cite the evidence that proves your answer.
2. **Mission question 2.** Where do firewalls belong, and how do you prove each rule does its job? Cite the evidence that proves your answer.
3. In Lab 13 you scanned the clinic before it had firewalls. Compare that scan with today's: which findings did your rules remove, and which risk is still there?

## Reset

Restore **baseline-lab21** on fw-01 and rsw-01, then run range plays
**clinic-server --stop** and **zones --flat**.

## Notes for parallax (draft only)

- New role name **fw-01** (a dedicated firewall, address 10.44.0.5 in
  the flat network, the "spare network gear" range). Logged in
  names-to-confirm.md for your veto. A hEX S you already own fits.
- Without fw-01, rsw-01 can play both firewalls with two rule groups,
  but the placement lesson is weaker.
- The internal zone's ep-01 and ep-02 need sw-01 or spare rsw-01 ports.
