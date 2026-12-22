# Project 8: Segment the office

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.
> Range control's cards, setup steps and resets: [range pack](range-pack/project-08-segment-the-office.md).

Ms. Zara Quill, Glitch & Grind's most technical regular, wants nine
VLANs. The café needs four. Find the four. **Glitch & Grind**, the gaming
café in [Kestrel Bay](../kestrel-bay.md), has outgrown one flat network. Your Tidewire crew plans the
growth, sizes the subnets, splits the network into VLAN zones joined by
the router, and then takes over a firewall the previous administrator
left full of mistakes: fix the rules, build a screened subnet for the
server, prove the firewall is stateful, and see what a MAC flood does to
a switch.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 15 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. Why might an organization not want every device to hear every other device's broadcasts?
2. Firewall rules are read from top to bottom. Why would the order matter?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. How do you size subnets and build VLAN zones so they keep groups apart but still let them work together?
2. How do ordered, stateful firewall rules control traffic between zones, and how do you prove what each rule really does?
3. Which least privilege controls (port limits, unused ports off, reservations) close the gaps that segmentation leaves?

## Phases and day plan

| Phase | What it covers | Days |
|---|---|---|
| 1. [Segment and subnet](#phase-1-segment-and-subnet) | Topic 3.4 | 8 |
| 2. [Filter between zones](#phase-2-filter-between-zones) | Topic 3.5 | 7 |

| Day | What happens |
|---|---|
| 1 | Phase 1: Part 0. Learn it: threats in a flat network, least privilege controls |
| 2 | Phase 1: Part 0, continued: subnetting drills |
| 3 | Phase 1: Part 1. Plan |
| 4 | Phase 1: Part 2. Build (day one) |
| 5 | Phase 1: Part 2. Build (day two) |
| 6 | Phase 1: Part 3. Verify |
| 7 | Phase 1: Part 4. Right-size a subnet and close the gaps |
| 8 | Phase 1: Phase check: the mission questions so far, and practice questions |
| 9 | Phase 2: Part 0. Learn it: kinds of firewalls, rule order, MAC flooding |
| 10 | Phase 2: Part 1. What do the rules really do? |
| 11 | Phase 2: Part 2. Fix and prove |
| 12 | Phase 2: Part 3. A screened subnet, and proof the firewall is stateful |
| 13 | Phase 2: Part 4. MAC flooding and port limits |
| 14 | Phase 2: Part 4, continued: crews swap and test each other's rules |
| 15 | Phase 2: Phase check: the mission questions so far, and practice questions |

## Objectives this campaign meets

| Framework | Objectives |
|---|---|
| AP Networking | 3.1, 3.2, 3.3, 3.4, 3.5, 3.6 |
| CompTIA Network+ (N10-009) | 1.6, 1.7, 2.2, 4.3, 5.1, 5.3 |
| Cisco CCNA (200-301) | 1.6, 1.13, 2.1, 2.2, 5.6 |
| AP Cybersecurity | 3.3 |

## Phase 1: Segment and subnet

Glitch & Grind is growing: more staff computers, a server that holds the
G&G Shop, **Clamshell Pay** card terminals, and network gear that should be managed apart from everyone
else. One flat network can't keep them apart. Your team plans the
growth, turns the back-room switch (sw-01) into a managed access switch, and splits the network into **zones**:
separate VLANs with their own subnets, joined by the router.

### Devices

| Device | Job in this phase | Zone after the lab | Address after the lab |
|---|---|---|---|
| rsw-01 | **The core router and switch**: the gateway for every zone | all | 10.44.Z.1 |
| sw-01 | **The access switch** for the staff area | 0 (its own address) | 10.44.0.2 |
| ep-01 | Staff computer (on rsw-01) | 1 | 10.44.1.61 |
| ep-02, ep-03 | Staff computers (on sw-01) | 1 | 10.44.1.62, 10.44.1.63 |
| ep-10 | **The server** (on sw-01) | 2 | 10.44.2.70 |
| ops-01 | **Your seat**: WinBox, ssh, Vela (on sw-01) | 0 | 10.44.0.91 |
| vela-01, sen-N1, adm-01 | Monitoring and range control (on rsw-01) | 0 | 10.44.0.10, .21, .51 |

#### Ports

| Device and port | Plugs into | Carries |
|---|---|---|
| rsw-01 ether4 | ep-01 | zone 1 (access) |
| rsw-01 ether8 | sw-01 ether1 | zones 0, 1, 2 (trunk) |
| sw-01 ether2 | ops-01 | zone 0 (access) |
| sw-01 ether3, ether4 | ep-02, ep-03 | zone 1 (access) |
| sw-01 ether5 | ep-10 | zone 2 (access) |

The other rsw-01 ports stay as in the reference range (zone 0).

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [reference range](../../setup/reference-range.md) runs in LIVE mode; ep-02, ep-03 and ep-10 provisioned |
| sw-01 | Provisioned at 10.44.0.2 as a plain switch ([Provision sw-01](../../setup/provision-sw-01.md)); today a MikroTik hEX S |
| Cabling | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench), with ep-03 on sw-01 ether4 |

| Saved settings | rsw-01 and sw-01 each have a saved copy of their provisioned settings |
| Access | A full-access RouterOS user for the team on rsw-01 and sw-01 |

At the end, restore rsw-01 and sw-01, move every endpoint back to zone 0
**(vela-zone 0)**, and run
every check script to READY.

### What you learn

- **Planning a network**: count users and devices now and later, group
  them by job and trust, then size each group's subnet.
- **Subnets**: a /24 holds 254 hosts; a /26 holds 62; the mask decides.
- **VLANs** split one switch into separate broadcast domains; a
  **trunk** carries several VLANs on one cable with tags; an **access
  port** carries one VLAN untagged.
- **Inter-VLAN routing**: devices in different VLANs talk only through
  a router, through their **gateway**.
- **Topology**: core and access switches, and why the core is the
  router.

### Steps

#### Part 0. Learn it

Open Unit 3 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-3/) (topic 3.4). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - Threats in a LAN: poor separation, weak wireless security, unknown devices, lateral movement
  - Least privilege controls: guest isolation, separate ranges and DHCP pools, VLANs, unused ports off, DHCP reservations, deny by default
  - Borrowing host bits: hosts = 2 to the n, minus 2
  - Choosing the smallest subnet that fits, and keeping subnets from overlapping
- **Practice together:**
  - Subnet drills from the [range pack](range-pack/project-08-segment-the-office.md): ten host counts, find the mask and the usable range for each.
  - Split 10.44.20.0/24 into four equal subnets and write each one's range and broadcast address.
- **Briefing.** Answer the briefing questions on your own before Part 1.

#### Part 1. Plan

1. **Requirements.** The office has 3 staff computers today and expects
   40 within two years, one server today and 6 later, and 4 pieces of
   network gear. List each group, its count now and later, and who must
   reach whom.
2. **Size the subnets on paper.** For each group, find the smallest
   subnet that fits its two-year count plus room to grow. Write its
   mask, how many hosts it holds, its first and last usable address,
   and its broadcast address.
3. **Compare with the lab plan.** The lab gives every zone a full /24
   (10.44.Z.0/24) and keeps each device's last number. Write one reason
   that's a good choice in a lab and one reason a real office might
   choose smaller subnets.
4. **Draw it.** The topology (core rsw-01, access sw-01), the zones,
   and the port table above with VLAN numbers your team picks (the
   range control signs off; zone 1 as VLAN 10 and zone 2 as VLAN 20
   is the reference).

#### Part 2. Build

Use WinBox from ops-01 with **Safe Mode** on. Log every change.

5. **See the flat network first.** On ep-01, watch address requests
   (ARP broadcasts) arrive from every device:

```
sudo tcpdump -n -i eth0 arp
```

   Ping ep-10 from ep-02 and see the broadcast reach ep-01. Stop with
   Ctrl+C.
6. **On rsw-01**: add a VLAN interface for zones 1 and 2 on the bridge,
   each with its gateway (10.44.1.1/24, 10.44.2.1/24). Set ether4 to
   zone 1 (untagged, access) and ether8 as the trunk (zones 1 and 2
   tagged, zone 0 untagged). Turn on VLAN filtering last.
7. **On sw-01**: ether1 the trunk, ether2 zone 0, ether3 and ether4
   zone 1, ether5 zone 2. VLAN filtering last.
8. **Move the devices.** Move ep-01 by hand so the team sees all three
   settings change:

| Setting | Before | After |
|---|---|---|
| Address | 10.44.0.61/24 | 10.44.1.61/24 |
| Gateway | none | 10.44.1.1 |

   Then move ep-02, ep-03 and ep-10 with the zone tool
   **(vela-zone)**.

#### Part 3. Verify

9. **The ping matrix.** From one device in each zone, ping one device in
   every other zone and the router's address in each zone. Record each
   result. Everything should answer: the router routes between zones,
   and nothing is filtered yet.
10. **Broadcast domains.** Repeat step 5. Which broadcasts reach ep-01
    now? Why?
11. **Follow a packet.** From ep-02, run:

```
tracepath -n 10.44.2.70
```

    How many hops, and which address is the first one?
12. **In Vela**, find traffic between zone 1 and zone 2. Why does Vela
    see it now (hint: where does that traffic cross)? Is there zone 1
    traffic Vela can't see?
13. **Document**: the plan, the as-built diagram, the port and VLAN
    table, the address table, and the ping matrix.

#### Part 4. Right-size a subnet and close the gaps

- **Shrink one zone.** Range control approves one change: zone 2 from
  /24 to the /27 your plan chose. Change the router's address on the
  zone 2 VLAN interface and the zone 2 DHCP pool to match. Log both.
- **Prove the boundary.** ep-10's usual address (.70) is outside the
  /27, so first move it inside (range card) and show it reaches its
  gateway. Then give it a test address just outside the /27 and show it
  can't. Explain both results in binary.
- **Close the gaps** with two least privilege controls and prove each:
  - turn off every unused port on rsw-01 and sw-01, then show a cable in
    one of them gets no link
  - add DHCP reservations for the zone 1 endpoints so each always gets
    its planned address
- **Put zone 2 back to /24** and ep-10 back to .70 when done (range card).

### Evidence of learning

- The subnet sizing worksheet.
- The plan and the as-built diagram, with the port and VLAN table.
- The ping matrix and the broadcast before-and-after.

Review version of this phase: [Segment and subnet](archive/lab-3-4-segment-and-subnet.md).

## Phase 2: Filter between zones

The office is split into zones (Phase 1, Segment and subnet), but the previous network administrator
left a firewall that "mostly works". Staff complain they can't reach the
G&G Shop server, yet an audit says staff can reach things they shouldn't.
Your team documents what the rules really do, diagnoses why, and
rebuilds the policy so every zone reaches only what it needs.

### Devices

The zones from Phase 1, Segment and subnet, rebuilt for this phase by range control:

| Zone | VLAN | Subnet | Devices |
|---|---|---|---|
| 0 Management | untagged | 10.44.0.0/24 | rsw-01 (.1), sw-01 (.2), vela-01 (.10), sen-N1 (.21), adm-01 (.51), ops-01 (.91) |
| 1 Staff | 10 | 10.44.1.0/24 | ep-01 (.61), ep-02 (.62), ep-03 (.63) |
| 2 Servers | 20 | 10.44.2.0/24 | ep-10 (.70): the web store on TCP 3000, an internal admin site on TCP 80, a database on TCP 3306 |

ops-01 is your seat: WinBox, ssh and Vela.

### Range control: before you start

| Item | Ready when |
|---|---|
| Zones | Built by the lab profile (rsw-lab net-3-5): the Phase 1, Segment and subnet reference design on rsw-01 and sw-01, endpoints moved with vela-zone, and the mirror on the trunk |
| The inherited rules | Loaded by the same profile from the instructor packet: a short rule list with planted mistakes |
| Saved settings | rsw-01 and sw-01 each have a saved copy of their provisioned settings |
| Access | A full-access RouterOS user for the team |

At the end, run the profile's reset, restore rsw-01 and sw-01, move every
endpoint back to zone 0 **(vela-zone 0)**, and run every check script to
READY.

### What you learn

- **A policy comes first**: who needs what, written down, then rules.
- **Rules are read top to bottom**; the first match wins. A broad rule
  above a narrow one hides it.
- **Default deny**: allow what's needed, drop the rest, log the drops.
- **Rule counters** show which rules traffic actually hits: evidence,
  not guesses.
- **Diagnose, fix, document** a segmented network as one job.

### Steps

#### Part 0. Learn it

Open Unit 3 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-3/) (topic 3.5). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - Stateless and stateful firewalls: what connection state adds
  - Where a firewall sits: perimeter, internal (including a screened subnet) and on the host
  - Ordered rules: direction, criteria, action, and first match wins
  - Closing unused and vulnerable ports, and verifying both allowed and blocked traffic
  - MAC flooding: what happens to a switch whose MAC table fills, and why limiting MACs per port helps
- **Practice together:**
  - Read the eight-rule list on the [range card](range-pack/project-08-segment-the-office.md) and predict what each of five test connections will do.
- **Briefing.** Answer the briefing questions on your own before Part 1.

#### Part 1. What do the rules really do?

1. **Write the intended policy** from these requirements, as a table
   (from zone, to zone, service, allow or drop, why):
   - staff use the web store (TCP 3000); nothing else on the server
   - only management reaches the internal admin site (TCP 80)
   - nothing outside the server zone reaches the database (TCP 3306)
   - management reaches every zone; no zone starts connections into
     management
   - the servers never start connections into the staff zone
2. **Test the reality.** Fill in a reachability matrix: from ep-01 (zone
   1) and ops-01 (zone 0), try each server service. Use:

```
nc -zv -w 2 10.44.2.70 3000
nc -zv -w 2 10.44.2.70 80
nc -zv -w 2 10.44.2.70 3306
```

   Record **open**, **refused** or **timed out** for each. Mark every
   cell that breaks the policy.
3. **Read the inherited rules** in WinBox (IP, Firewall, Filter Rules).
   Write each one in plain English, in order. Then **reset the
   counters**, rerun step 2, and note which rule each test hit.
4. **Diagnose.** For each broken cell, name the rule responsible and the
   kind of mistake (wrong order, wrong address or mask, wrong port,
   wrong direction, missing rule).

#### Part 2. Fix and prove

5. **Plan the new rule list** on paper, in order, from your policy.
   The network lead signs off before anyone changes the router.
6. **Build it** with Safe Mode on: disable the inherited rules (don't
   delete them; they're evidence), add yours in order, end with drop and
   log between zones.
7. **Prove it.** Rerun the matrix. Every cell must match the policy.
   Check the counters: does every allow rule have hits? Is anything
   landing on the final drop that shouldn't?
8. **Watch it in Vela.** Try a blocked service from ep-01 a few times.
   What does Vela show? What does the router's log show? Why might an
   analyst want both?
9. **Document**: the policy, the inherited rules with each mistake
   explained, your rules in order, the before-and-after matrix, and the
   counter evidence.

#### Part 3. A screened subnet, and proof the firewall is stateful

- **Make zone 2 a screened subnet.** Zone 2 holds the one server that
  staff reach. Tighten its rules so zone 1 reaches only the web ports
  (TCP 80 and 3000), nothing reaches the database (TCP 3306) from
  outside zone 2, and ep-10 can't start a connection into zone 1 at all.
  Verify every allowed and every blocked connection with nc, both ways.
- **Prove it's stateful.** Disable the rule that accepts established and
  related traffic, then try the same web request. What breaks, and why?
  Turn it back on and explain the difference in one paragraph.

#### Part 4. MAC flooding and port limits

This part runs on the practice switch from the practice kit (any spare
switch that shows its MAC table, with two endpoints from the range card),
never on the bench. The instructor must be present.

- **Watch it fill.** Ping between the two endpoints and note the MAC
  table. Range control then runs a MAC flood from sen-RT1, plugged into
  the practice switch only (sudo vela-play scope net-p08, then sudo
  vela-play flood mac: 20 seconds of made-up addresses). Watch the table count climb. What happens
  to traffic between the two endpoints?
- **Limit it.** Set a limit on learned MAC addresses for sen-RT1's port
  (the range card has the setting for the practice switch's model) and
  run the flood again. Show the table stays small.
- **Day 6: swap.** Each crew writes a short rule set for the other's
  zone and hands over five connections to test. The other crew predicts
  each result, tests it, and reports any rule that didn't do what its
  author meant.

### Evidence of learning

- The policy table and the before-and-after reachability matrix.
- The diagnosis of every inherited rule.
- The new rule list and counter evidence.

Review version of this phase: [Filter between zones](archive/lab-3-5-filter-between-zones.md).

## How you'll be scored

Your team's products are scored with these rubrics. Read them before you start; your teacher uses the same ones.

### Segmentation documentation

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Sizing | Wrong masks | Right masks, no ranges | Mask, hosts, first, last, broadcast for every group | Plus growth reasoning and why the lab uses /24 |
| Design | Missing | Diagram without VLANs | Diagram, port and VLAN table, address table | Plus access vs trunk explained on the diagram |
| Verification | None | Some pings | Full ping matrix, broadcast before and after, tracepath | Plus what Vela can and can't see, and why |
| Least privilege | Missing | One control | Unused ports and reservations, each proven | Plus a subnet boundary explained in binary |

### Firewall diagnosis and rebuild

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Policy | Missing | Rules without a policy | Policy table covering every requirement | Plus why each row exists |
| Diagnosis | "Rules are wrong" | Some broken cells explained | Every inherited rule in plain English, each mistake named | Counter evidence for each diagnosis |
| Rebuild | Doesn't match the policy | Works, order unexplained | Rules in order, default deny with log, matrix matches | Plus stateful proof and screened subnet both ways |
| Evidence | None | After matrix only | Before and after matrix and counters | Plus Vela and router log compared |

## Safety

- Safe Mode on, VLAN filtering last on each device: turning it on with
  a wrong port setting can lock you out; Safe Mode undoes it.
- Safe Mode before every change. Never disable the rule that keeps your
  own management access until its replacement is in place.

## Debrief

Answer on your own, with your evidence. Then reread your briefing answers.

1. A device just outside your /27 couldn't reach its gateway. Explain why, using the mask in binary.
2. Which broadcasts reached ep-01 before the zones and after, and why?
3. Which inherited rule did the most damage, and how did the counters prove it?
4. When you turned off the established and related rule, what broke, and what does that tell you about a stateful firewall?
5. What did the MAC flood do to the switch, and what stopped it?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this campaign needs

| Tool | What it does | Status |
|---|---|---|
| [Provision sw-01](../../setup/provision-sw-01.md) | The access switch: name, 10.44.0.2, labeled ports, saved settings | built 2026-12-15 (not yet run on gear) |
| vela-zone | Moves an endpoint to zone Z (10.44.Z.<its number>, gateway 10.44.Z.1) and back | built 2026-12-15 (not yet run on gear) |
| Lab tools | tcpdump on endpoints | built into vela-setup 2026-12-15 |
| [Provision ops-01](../../setup/provision-ops-01.md) | The team seat | built 2026-12-15 (not yet run on gear) |
| rsw-lab net-3-5 | Lab profile: builds the zones and the inherited rules, and resets them | built (not yet run on gear) |
| ep-10 database port | Something answering on TCP 3306 on ep-10 (the target guard already allows it) | **to check** |

## Open questions for parallax

1. **VLAN numbers.** VLAN 10 for zone 1, 20 for zone 2, and zone 0
   untagged keeps every provisioned device working unchanged. OK as the
   standard for every segmented lab?
2. **ep-10's database.** The target guard allows TCP 3306, which
   suggests DVWA's database. Confirm it answers on the lab port, or pick
   another "internal" service for the database row.
