# Lab 20: Three LANs, one hull

> **Archived 2026-12-15: review material.** Now part of [Project 7: Segment and detect](../project-07-segment-and-detect.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Moving endpoints into zones uses range play zones *(to build)*.

The submarine ***Deep Lantern*** (made up) carries three networks in one
hull: **weapons systems**, **secure operations** and **crew recreation**.
A crew member's infected laptop must never reach the other two. Students
turn the lab's one flat network into **three VLANs** on the lab switch,
then put the red team on the crew network and prove what it can and
cannot reach. Allow three class periods (about 150 minutes).

Leans on College Board Scenario 3C, Protecting a Network on a Naval
Submarine.

| | |
|---|---|
| Unit | 3 · Securing Networks |
| Mode | LIVE on the closed lab network |
| Teams | Groups of three or four; one group at a time configures the switch while the others design and review |
| Devices | rsw-01, sw-01, vela-01, sen-N1, sen-RT1 (the infected crew laptop), ep-01 (weapons console), ep-02 (operations server), ep-03 (crew media box), ops-01 (operations workstation), analyst seats |

> **Authorization, isolation, consent.** Changes go only on sw-01 and
> rsw-01, and only after the range lead saves a baseline you can
> restore. sen-RT1 scans only the lab addresses this lab lists. Keep the
> management rule first: never lock adm-01 out of the switch.

## Briefing

What you already know. Answer in two or three lines each before you start; there are no wrong answers.

- Why might a business keep its guest Wi-Fi separate from its office network?
- If one computer on a network is infected, what else can it reach?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them in view while you work.

1. How do VLANs contain an infected device, and how do you prove it?
2. Why do different segments get different policies?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../../station-builds.md), before the lab starts. A
**supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../../classroom-use.md)).

| Item | Ready when |
|---|---|
| Station | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Baseline | sw-01 and rsw-01 each have a saved configuration named **baseline-lab20** (System → Backup) |
| Zone addresses | Range play **zones lab20** moves each endpoint into its zone address, keeping its last number (table below). It undoes itself with **zones --flat** |
| Switch access | Each group signs in to sw-01's web page (WebFig) from ops-01 with the made-up group account; the management port stays on VLAN 1 |
| Paperwork | LIVE sign-off and lab agreements on file |

### The zones

| Zone | VLAN | Network | Devices (address) |
|---|---|---|---|
| Management | 1 (untagged) | 10.44.0.0/24 | rsw-01 (.1), sw-01 (.2), vela-01 (.10), sen-N1 (.21), adm-01 (.51) |
| Weapons | 11 | 10.44.11.0/24 | ep-01 (10.44.11.61) |
| Operations | 12 | 10.44.12.0/24 | ep-02 (10.44.12.62), ops-01 (10.44.12.91) |
| Crew recreation | 13 | 10.44.13.0/24 | ep-03 (10.44.13.63), sen-RT1 (10.44.13.48) |

## What students learn

- **Segmentation** contains an attack: a device can only attack what it
  can reach.
- A **VLAN** splits one switch into separate networks; each port belongs
  to one (access port) or carries several, labeled (tagged trunk).
- Segments get **different policies**: the weapons LAN talks to nothing,
  operations reaches only what it needs, crew gets the least trust.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 3.3, 3.3.A, 3.3.B,
3.1.B, 3.2.A; Network+ 4.3; CCNA 5.1; Security+ 3.2.

## Part A: Design on paper (35 minutes)

1. **Draw the hull's network**: three zones plus management, every device
   with its address, and every switch port with its VLAN. Use the zones
   table.
2. **Write the policy for each zone**: what it may reach, what may reach
   it, and why. Weapons: nothing in or out except the sensor seeing it.
   Operations: may reach Vela for alerts. Crew: nothing but itself.
3. **Predict.** From sen-RT1 on the crew LAN, list which addresses a scan
   should find once your design is in place.

## Part B: Build the VLANs (55 minutes)

Official manual: [MikroTik Bridge VLAN Table](https://help.mikrotik.com/docs/spaces/ROS/pages/28606465/Bridge+VLAN+Table) and [Bridging and Switching](https://help.mikrotik.com/docs/spaces/ROS/pages/328068/Bridging+and+Switching).

4. **Before any change:** the range lead confirms the baseline is
   saved. Write the restore steps on your sheet.
5. **Assign access ports.** In WebFig, Bridge → Ports, set each
   endpoint's port **PVID** to its zone's VLAN, and **Frame Types** to
   **admit only untagged and priority tagged**. Example for ep-01's
   port: PVID **11**.
6. **Add the VLAN table.** In Bridge → VLANs, add one entry per zone
   (VLAN IDs 11, 12, 13) with its access ports as **Untagged** and the
   uplink to rsw-01 as **Tagged**.
7. **Turn on filtering last.** Bridge → Bridge → bridge1 → VLAN
   Filtering **on**. If you lose the page, stop and call the
   range lead.
8. **The range lead runs zones lab20**, which moves every endpoint to
   its zone address.

   **You should see:** each endpoint answering only on its zone address.

## Part C: Prove it (40 minutes)

9. **The infected crew laptop scans.** The red operator on sen-RT1:

   ```
   sudo nmap -sn 10.44.11.0/24 10.44.12.0/24 10.44.13.0/24 10.44.0.0/24
   ```

10. **Compare with your prediction.** Fill the reachability table:

    | From sen-RT1 (crew) to | Predicted | Result | Evidence |
    |---|---|---|---|
    | ep-03 (crew) | | | |
    | ep-02 (operations) | | | |
    | ep-01 (weapons) | | | |
    | vela-01 (management) | | | |

11. **Watch it in Vela.** Open the Alert queue and Discovered hosts at
    http://10.44.0.10:8040.

    **You should see:** a ping sweep alert from 10.44.13.48 and only the
    crew zone's hosts answering it.
12. **Find the leak, if there is one.** If any other zone answered, find
    the port or VLAN entry that let it through, fix it, and scan again.

## Part D: Recommend (20 minutes)

13. For each zone, list the security features you would add beyond
    VLANs (for example: firewall rules between zones, port security,
    disabling unused ports, no wireless on the weapons LAN, monitoring
    on the operations uplink), and redraw the diagram with them.

## Evidence of learning

- The design diagram and the zone policies.
- The exact settings you changed (port, PVID, VLAN table rows).
- The reachability table with scan output and Vela evidence.
- The recommended features and final diagram.

## Debrief

What you learned. Answer each mission question with evidence from this lab, then the last question.

1. **Mission question 1.** How do VLANs contain an infected device, and how do you prove it? Cite the evidence that proves your answer.
2. **Mission question 2.** Why do different segments get different policies? Cite the evidence that proves your answer.
3. VLANs separate traffic, but a router can still join them. Think ahead: what kind of rules would let operations reach only what it needs while keeping everything else apart?

## Reset

Run range play **zones --flat**, then restore **baseline-lab20** on sw-01
and rsw-01. Every endpoint returns to its 10.44.0.x address.

## Notes for parallax (draft only)

- Without sw-01, the same lab runs on rsw-01's bridge (it supports VLAN
  filtering); fewer ports means ep-03 and sen-RT1 share the crew zone
  through the access point or a small switch.
- Range play zones *(to build)*: changes each endpoint's lab address to
  10.44.Z.N and back. It could also be a vela-setup option
  (--zone Z), which keeps "build once" intact.
- One switch shared by a class means groups take turns; RouterOS Cloud
  Hosted Router VMs are the fallback for parallel work.
