# Lab 3.4: Segment and subnet

> **Archived 2026-12-15: review material.** Now part of [Project 8: Segment the office](../project-08-segment-the-office.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

The office is growing: more staff computers, a server that holds the
store, and network gear that should be managed apart from everyone
else. One flat network can't keep them apart. Your team plans the
growth, turns the back-room switch (sw-01) into a managed access switch, and splits the network into **zones**:
separate VLANs with their own subnets, joined by the router.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 8 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. What does a subnet mask like 255.255.255.0 (or /24) decide?
2. Why might a business not want every computer on one network?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. Why do devices in different VLANs stop hearing each other's broadcasts?
2. Why does a device need a gateway once the network is split?
3. How does one cable (a trunk) carry several VLANs, and how does the switch keep them apart?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: threats in a flat network, least privilege controls |
| 2 | Part 0, continued: subnetting drills |
| 3 | Part 1. Plan |
| 4 | Part 2. Build (day one) |
| 5 | Part 2. Build (day two) |
| 6 | Part 3. Verify |
| 7 | Part 4. Right-size a subnet and close the gaps |
| 8 | Debrief, then the unit's practice questions |

## Devices

| Device | Job in this lab | Zone after the lab | Address after the lab |
|---|---|---|---|
| rsw-01 | **The core router and switch**: the gateway for every zone | all | 10.44.Z.1 |
| sw-01 | **The access switch** for the staff area | 0 (its own address) | 10.44.0.2 |
| ep-01 | Staff computer (on rsw-01) | 1 | 10.44.1.61 |
| ep-02, ep-03 | Staff computers (on sw-01) | 1 | 10.44.1.62, 10.44.1.63 |
| ep-10 | **The server** (on sw-01) | 2 | 10.44.2.70 |
| ops-01 | **Your seat**: WinBox, ssh, Vela (on sw-01) | 0 | 10.44.0.91 |
| vela-01, sen-N1, adm-01 | Monitoring and range control (on rsw-01) | 0 | 10.44.0.10, .21, .51 |

### Ports

| Device and port | Plugs into | Carries |
|---|---|---|
| rsw-01 ether4 | ep-01 | zone 1 (access) |
| rsw-01 ether8 | sw-01 ether1 | zones 0, 1, 2 (trunk) |
| sw-01 ether2 | ops-01 | zone 0 (access) |
| sw-01 ether3, ether4 | ep-02, ep-03 | zone 1 (access) |
| sw-01 ether5 | ep-10 | zone 2 (access) |

The other rsw-01 ports stay as in the reference station (zone 0).

## Range control: before you start

| Item | Ready when |
|---|---|
| Station | The [reference station](../../../setup/reference-station.md) runs in LIVE mode; ep-02, ep-03 and ep-10 provisioned |
| sw-01 | Provisioned at 10.44.0.2 as a plain switch ([Provision sw-01](../../../setup/provision-sw-01.md)); today a MikroTik hEX S |
| Cabling | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench), with ep-03 on sw-01 ether4 |

| Saved settings | rsw-01 and sw-01 each have a saved copy of their provisioned settings |
| Access | A full-access RouterOS user for the team on rsw-01 and sw-01 |

At the end, restore rsw-01 and sw-01, move every endpoint back to zone 0
**(vela-zone 0)**, and run
every check script to READY.

## What students learn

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

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 3.1, 3.2, 3.3, 3.4 |
| CompTIA Network+ (N10-009) | 1.6, 1.7, 2.2 |
| Cisco CCNA (200-301) | 1.6, 1.13, 2.1, 2.2 |

## Steps

### Part 0. Learn it

Open Unit 3 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-3/) (topic 3.4). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - Threats in a LAN: poor separation, weak wireless security, unknown devices, lateral movement
  - Least privilege controls: guest isolation, separate ranges and DHCP pools, VLANs, unused ports off, DHCP reservations, deny by default
  - Borrowing host bits: hosts = 2 to the n, minus 2
  - Choosing the smallest subnet that fits, and keeping subnets from overlapping
- **Practice together:**
  - Subnet drills from the range pack (to build): ten host counts, find the mask and the usable range for each.
  - Split 10.44.20.0/24 into four equal subnets and write each one's range and broadcast address.
- **Briefing.** Answer the briefing questions on your own before Part 1.

### Part 1. Plan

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

### Part 2. Build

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

### Part 3. Verify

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

### Part 4. Right-size a subnet and close the gaps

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

## Evidence of learning

- The subnet sizing worksheet.
- The plan and the as-built diagram, with the port and VLAN table.
- The ping matrix and the broadcast before-and-after.

## Safety

- Safe Mode on, VLAN filtering last on each device: turning it on with
  a wrong port setting can lock you out; Safe Mode undoes it.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. After the split, ep-01 stopped hearing broadcasts from the server.
   Explain why, using the words VLAN and broadcast domain.
2. Why did ep-01 suddenly need a gateway when it never did before?
3. What does a trunk port do that an access port doesn't, and how did
   sw-01 know which VLAN each frame belonged to?
4. In Lab 2.2 you mapped one flat network. What would you now add to that
   documentation pack for a network with zones?
5. Right now every zone can still reach every other zone. Which zone
   pair worries you most, and what would you want the router to do
   about it?
6. In Part 4, a device just outside the /27 couldn't reach its gateway. Explain why, using the mask in binary.
7. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| [Provision sw-01](../../../setup/provision-sw-01.md) | The access switch: name, 10.44.0.2, labeled ports, saved settings | built 2026-12-15 (not yet run on gear) |
| vela-zone | Moves an endpoint to zone Z (10.44.Z.<its number>, gateway 10.44.Z.1) and back | built 2026-12-15 (not yet run on gear) |
| Lab tools | tcpdump on endpoints | built into vela-setup 2026-12-15 |
| [Provision ops-01](../../../setup/provision-ops-01.md) | The team seat | built 2026-12-15 (not yet run on gear) |

## Open questions for parallax

1. **VLAN numbers.** VLAN 10 for zone 1, 20 for zone 2, and zone 0
   untagged keeps every provisioned device working unchanged. OK as the
   standard for every segmented lab?
