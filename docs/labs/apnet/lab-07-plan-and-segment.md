# Lab 7: Plan and segment

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

The office is growing: more staff computers, a server that holds the
store, and network gear that should be managed apart from everyone
else. One flat network can't keep them apart. Your team plans the
growth, adds a second switch, and splits the network into **zones**:
separate VLANs with their own subnets, joined by the router.

Teams of 3 or 4, three class periods.

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. What does a subnet mask like 255.255.255.0 (or /24) decide?
2. Why might a business not want every computer on one network?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. Why do devices in different VLANs stop hearing each other's broadcasts?
2. Why does a device need a gateway once the network is split?
3. How does one cable (a trunk) carry several VLANs, and how does the switch keep them apart?

## Devices

| Device | Job in this lab | Zone after the lab | Address after the lab |
|---|---|---|---|
| rsw-01 | **The core router and switch**: the gateway for every zone | all | 10.44.Z.1 |
| sw-01 | **The new access switch** for the staff area | 0 (its own address) | 10.44.0.2 |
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

## Administrator: before class

| Item | Ready when |
|---|---|
| Station | The [reference station](../../setup/reference-station.md) runs in LIVE mode; ep-02, ep-03 and ep-10 provisioned |
| sw-01 | Provisioned at 10.44.0.2 as a plain switch **(to build: Provision sw-01)**; today a MikroTik hEX S |
| Cabling | sw-01 on rsw-01 ether8 (sen-RT1's cable comes out for this lab), and the sw-01 ports above |
| Mirror | The sensor's mirror covers ether8 (the trunk) for this lab **(to build: rsw-lab net-07)** |
| Saved settings | rsw-01 and sw-01 each have a saved copy of their provisioned settings |
| Access | A full-access RouterOS user for the team on rsw-01 and sw-01 |

At the end, restore rsw-01 and sw-01, move every endpoint back to zone 0
**(to build: vela-zone 0)**, put sen-RT1's cable back on ether8, and run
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

### Period 1. Plan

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
   administrator signs off; zone 1 as VLAN 10 and zone 2 as VLAN 20
   is the reference).

### Period 2. Build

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
   **(to build: vela-zone)**.

### Period 3. Verify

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
4. In Lab 3 you mapped one flat network. What would you now add to that
   documentation pack for a network with zones?
5. Right now every zone can still reach every other zone. Which zone
   pair worries you most, and what would you want the router to do
   about it?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| Provision sw-01 | The access switch: name, 10.44.0.2, labeled ports, saved settings | **to build** |
| vela-zone | Moves an endpoint to zone Z (10.44.Z.<its number>, gateway 10.44.Z.1) and back | **to build** |
| rsw-lab net-07 | Lab profile: points the sensor's mirror at the trunk; the reset puts it back | **to build** |
| Lab tools add-on | tcpdump on endpoints | **to build** |
| Provision ops-01 | The team seat | **to build** |

## Open questions for parallax

1. **VLAN numbers.** VLAN 10 for zone 1, 20 for zone 2, and zone 0
   untagged keeps every provisioned device working unchanged. OK as the
   standard for every segmented lab?
