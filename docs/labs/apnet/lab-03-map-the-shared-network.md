# Lab 3: Map the shared network

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

You've just joined the IT team of a small office (the lab), and the
network documentation is missing. Before anyone can fix or upgrade
anything, you need to know **what is on the network, where it plugs in,
and what address it has**. You'll build that documentation from the
router's own tables and check it against what Vela sees. One device on
the network was not on anyone's list: find it.

Teams of 3 or 4, two class periods.

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. What two addresses does every device on a wired or Wi-Fi network have, and what is each one for?
2. If you had to find which wall port a computer is plugged into, how would you do it today?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. Which tables on the router tie an address to a device, and a device to a port?
2. What do a physical map and a logical map each show?
3. Is every device on the network supposed to be there, and how can you tell?

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| rsw-01 | **The office router**: its tables are your main evidence | 10.44.0.1 |
| sw-01 | **The back-room switch** on rsw-01 ether8 | 10.44.0.2 |
| ap-01 | **The office Wi-Fi** (SSID vela-lab) | 10.44.0.3 |
| ep-01 | An office computer (wired) | 10.44.0.61 |
| ep-04 | An office laptop (Wi-Fi) | 10.44.0.64 |
| sen-N1, vela-01 | The monitoring system | 10.44.0.21, 10.44.0.10 |
| ops-01 | **Your seat**: WinBox, read only, and Vela | 10.44.0.91 |
| adm-01 | The office administrator's console | 10.44.0.51 |
| ? | **The undocumented device**: the administrator plugs it in before class | ? |

## Administrator: before class

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench) runs in LIVE mode |
| ep-04 | Provisioned like ep-01 at 10.44.0.64 and joined to vela-lab |
| Read-only access | A read-only RouterOS user on rsw-01, sw-01 and ap-01 for the students **(to build: a "lab-read" user in the provisioning scripts)** |
| The undocumented device | Any provisioned device from the instructor packet, cabled to sw-01 ether4 without a label, powered on before students arrive |
| Labels | Port labels on rsw-01 covered with tape (the students rebuild them) |

At the end, unplug the undocumented device and peel off the tape.

## What students learn

- A network has **two maps**: the **physical** one (what plugs into
  which port) and the **logical** one (addresses and subnets).
- Where the evidence lives: the **ARP table** (address to MAC), the
  **MAC address table** (MAC to port), the **DHCP leases**, and
  **neighbor discovery** between network devices.
- A MAC address starts with the **maker's code** (OUI), so you can often
  tell what kind of device it is.
- Good documentation: device, role, address, MAC, port, how it connects.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 2.2 |
| CompTIA Network+ (N10-009) | 1.6, 1.7, 3.1 |
| Cisco CCNA (200-301) | 1.13, 2.3 |

## Steps

### Period 1. Collect the evidence

1. **Start with what Vela knows.** Open http://10.44.0.10:8040 in Brave
   on ops-01. List every lab address you see in the network map, top
   talkers and event stream.
2. **Open rsw-01 in WinBox** (10.44.0.1, the read-only user). Copy each
   table into your evidence sheet:

| WinBox menu | What it tells you |
|---|---|
| IP, ARP | Which IP address belongs to which MAC address |
| Bridge, Hosts | Which MAC address was last seen on which port |
| IP, DHCP Server, Leases | Which devices asked for an address, and what they got |
| IP, Neighbors | Network devices that announce themselves (ap-01 should be here) |
| Interfaces | Which ports have a link, and at what speed |

3. **Do the same on ap-01** (10.44.0.3): Wireless, Registration (or
   WiFi, Registration Table) lists the devices joined to vela-lab and
   their signal strength.
4. **Behind the second switch.** Several MAC addresses sit on rsw-01's ether8. That port leads to sw-01, so those devices are somewhere behind it. Open sw-01 (10.44.0.2) in WinBox and read its Bridge, Hosts table to find their real ports.
5. **Join the tables.** For each MAC address, follow it from ARP (its
   IP) to Bridge Hosts (its port). Build one row per device: name,
   role, IP, MAC, port or SSID, wired or Wi-Fi.

### Period 2. Find the stranger and document

6. **The undocumented device.** One row has no name. Find out everything
   you can without touching it:
   - its port (Bridge, Hosts)
   - its maker, from the first half of its MAC address (Wireshark on
     ops-01 has the maker list: View, Name Resolution, or search the
     MAC on the IEEE's public OUI list later)
   - what it talks to, from Vela
   Write your best guess of what it is and whether it belongs. Then ask
   the administrator: were you right?
7. **Draw two diagrams.** A **physical** diagram (devices and the ports
   they plug into, cables and Wi-Fi) and a **logical** diagram (the
   subnet, each address, the gateway). Use role names.
8. **Write the documentation pack**: the device table, both diagrams,
   the port map (rebuild the labels the tape is hiding), and three
   things you would add to keep it current.
9. **Check it.** Swap packs with another team. Can they find ep-04's
   port and address from your pack alone in under a minute?

## Evidence of learning

- The evidence sheet with the router and access point tables.
- The documentation pack: device table, physical and logical diagrams,
  port map.
- The undocumented-device write-up.

## Safety

- Read only. Nobody changes a setting on rsw-01 or ap-01 in this lab.
- If AI is used to format the documentation, replace real addresses and
  MACs with placeholders first.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. You found each device's port by joining two tables. Which two, and
   which field did they share?
2. What does the physical map tell a technician that the logical map
   can't, and the other way around?
3. How sure were you about the undocumented device before you asked?
   Which piece of evidence would you trust least, and why?
4. Everything today was on one network, so every device could hear
   every other device's broadcasts. When would that become a problem as
   the office grows?
5. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| lab-read user | A read-only RouterOS user on rsw-01, sw-01 and ap-01, added by their provisioning scripts | **to build** |
| Provision ops-01 | The team seat | **to build** |

## Open questions for parallax

1. **Fifth endpoint.** ep-04 needs a Pi 4GB kit we don't have yet. Until
   then, use a student workstation on classroom Wi-Fi?
