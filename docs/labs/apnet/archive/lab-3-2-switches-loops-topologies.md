# Lab 3.2: Switches, loops and topologies

> **Archived 2026-12-15: review material.** Now part of [Campaign 7: Build the makerspace](../project-07-build-the-makerspace.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

The makerspace's plan is approved. Before the build, the lead engineer
wants the team to really understand the parts: how a switch learns where
devices are, what happens when someone plugs a cable into two ports of
the same switch, how a packet decides whether it needs the router, and
why some networks are wired as a star and others as a mesh. You'll test
each one on spare gear, on purpose, where a mistake can't hurt anyone.
Then you'll check an AI's switch configuration for the new building.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 6
(see the day plan). **Range control:** the instructor, or a crew the
instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. How do you think a switch knows which port to send a frame out of?
2. Why would anyone connect network devices with more than one path between them?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. How does a packet's destination decide whether it goes straight to a device or to the default gateway?
2. What happens when a network has a loop, and what stops it?
3. Why choose a star, a mesh or a hybrid topology, and which segmentation method fits which need?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: frames, packets, switching, topologies, segmentation |
| 2 | Part 1. Follow a packet; Part 2. Watch a switch learn |
| 3 | Part 3. Make a loop, then stop it |
| 4 | Part 4. Star, mesh, hybrid |
| 5 | Part 5. Check an AI's configuration |
| 6 | Part 6. Teach it back, crews swapped; debrief |

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| rtr-02 | **The managed practice switch** (a MikroTik hEX S; we use its bridge as a switch today) | 10.44.10.1 |
| Practice switch | **An unmanaged switch** from the practice kit | none |
| ep-03 | A client on rtr-02 ether3 (moved from sw-01 for this lab) | 10.44.10.63 |
| ep-02 | A second client on rtr-02 ether4 (moved from sw-01 for this lab) | 10.44.10.62 |
| ops-01 | **Your seat**: ssh, Wireshark, WinBox | 10.44.0.91 |

rtr-02 is not connected to the bench in this lab. You reach it from ep-03
over ssh, or with WinBox on a laptop plugged into rtr-02 ether5.

## Range control: before you start

| Item | Ready when |
|---|---|
| rtr-02 | Built from [Provision rtr-02](../../../setup/provision-rtr-02.md); its link ports unplugged |
| ep-02, ep-03 | Moved to rtr-02 ether4 and ether3 with branch addresses 10.44.10.62 and .63 **(vela-zone)** |
| Practice kit | An unmanaged switch and three short patch cables |
| Access | The crew may change rtr-02's bridge settings for this lab only |

At the end, restore rtr-02 from its provisioned export, move ep-02 and
ep-03 back to sw-01, and run vela-check and rsw-check.

## What students learn

- A packet carries **source and destination IP addresses**. A device
  compares the destination with its own network: the same network goes
  straight there, anything else goes to the **default gateway**, which
  uses its **routing table**.
- A switch **learns** source MAC addresses per port. A **loop** makes
  broadcasts circle forever (a broadcast storm); the **spanning tree
  protocol** (STP, RSTP) blocks one path to stop it.
- **Topologies**: star (cheap, simple, one central failure point), mesh
  (reliable, costly), hybrid (a mix).
- **Segmentation methods**: physical, VLANs, subnetting, and multiple
  Wi-Fi networks (SSIDs).
- **Checking an AI configuration** for missing segments, requirements
  only partly met, and poor device or connection choices.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 3.2 |
| CompTIA Network+ (N10-009) | 1.6, 2.1, 2.3 |
| Cisco CCNA (200-301) | 1.2, 2.1, 2.5 |
| AI Education | NET-2 |

## Steps

### Part 0. Learn it

Open Unit 3 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-3/) (topic 3.2). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes:
  - packet headers: source and destination IP; "is it on my network?"
  - the default gateway and the routing table
  - MAC learning and flooding in a switch
  - loops, broadcast storms and spanning tree
  - star, mesh and hybrid topologies
  - four ways to segment: physical, VLANs, subnets, SSIDs
- **Practice together:** for five destination addresses on the range
  card, say whether ep-03 sends straight to the device or to the gateway.

### Part 1. Follow a packet

1. **Ask the device.** On ep-03, ask how it would send to three
   addresses:

```
ip route get 10.44.10.62
ip route get 10.44.10.1
ip route get 10.44.0.61
```

   Which ones go straight to the device, and which need a gateway? What
   does ep-03 say when it has no gateway?
2. **Read the headers.** Capture a ping from ep-03 to ep-02 on ep-02 and
   find the source and destination IP and MAC addresses:

```
sudo tcpdump -n -e -i eth0 icmp
```

### Part 2. Watch a switch learn

3. **Clear and watch.** In rtr-02, Bridge, Hosts: note the table. Unplug
   ep-02 and plug it back in. How long until it reappears, and on which
   port?
4. **Flooding.** The first frame to an unknown MAC is sent out every
   port. Explain why, and what the table must contain for that to stop.

### Part 3. Make a loop, then stop it

5. **The unmanaged switch.** Plug ep-02 and ep-03 into the practice
   switch, start a ping between them, then plug one patch cable into two
   ports of the same practice switch. Watch the lights and the ping for
   thirty seconds, then pull the loop cable. What happened, and why?
6. **The managed switch.** Back on rtr-02, check the bridge's protocol
   mode (Bridge, the bridge's STP tab: RSTP is the default). Move ep-02
   onto the practice switch, then connect the practice switch to rtr-02
   ether4 with one cable and to ether5 with a second. Now there are two
   paths between ep-02 and ep-03. Start a ping, and watch Bridge, Ports
   (from ep-03 over ssh: interface bridge port print): which port's role
   became alternate or discarding? Does the ping survive?
7. **Turn it off.** Set the bridge's protocol mode to none (Safe Mode
   on), watch for ten seconds, then pull one of the two cables and set
   RSTP back.

### Part 4. Star, mesh, hybrid

8. **Draw three** small networks with the gear you have: a star around
   rtr-02, a mesh between rtr-02 and the practice switch (two cables),
   and a hybrid. For each, what fails if one cable or one switch fails?
9. **Test the mesh.** With both cables in and RSTP on, start a ping and
   pull the active cable. How long was the outage?
10. **Choose.** For the makerspace (or the range card's three sites),
    pick a topology for each and justify it on reliability, cost and
    ease of setup.
11. **Segmentation methods.** For four needs on the range card (keep
    guests off staff computers, separate the workshop's machines, keep
    a second building apart, give visitors their own Wi-Fi), choose
    physical, VLAN, subnet or SSID, with a reason.

### Part 5. Check an AI's configuration

12. **Prompt for it.** Crew A asks an approved AI tool for a switch and
    router configuration for a LAN with three segments (staff, workshop,
    guests) from the requirements on the range card, with no real names.
    Crew B writes the same thing by hand from the Part 4 notes.
13. **Check it.** Mark: missing segments, requirements only partly met,
    poor device or connection choices, anything that would cause a loop
    or block the wrong path. Don't apply it to any gear.
14. **Swap reviews**: each crew checks the other's list of findings.

### Part 6. Teach it back

15. **Crews swap roles.** Each crew prepares a five-minute demo on
    rtr-02 of one thing from this lab (the loop, MAC learning or the
    mesh failover) and runs it for the other crew, who must explain what
    they see.

## Evidence of learning

- The route lookups and the header capture with fields marked.
- Loop notes for both switches, with the port roles.
- The topology drawings and choices, the segmentation choices.
- The AI configuration review.

## Safety

- Loops only on rtr-02 and the practice switch, never on the bench.
- Keep a loop in place for no more than thirty seconds.
- Safe Mode on for every change on rtr-02.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Using one of your route lookups, explain how ep-03 decided where to send the packet.
2. What did the loop do to the unmanaged switch, and what did RSTP do differently?
3. Which topology did you choose for which site, and what failure was it built to survive?
4. In Lab 2.2 you joined the ARP and MAC tables to find a device's port. Which of those did the switch build for itself today?
5. Part 4 asked which segmentation method fits each need. What do you think a switch has to do so two groups share one cable but stay apart?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| rtr-02 | The managed practice switch | built ([Provision rtr-02](../../../setup/provision-rtr-02.md)) |
| vela-zone | Moves endpoints between networks | built 2026-12-15 (not yet run on gear) |
| Practice kit | Unmanaged switch, patch cables | have |
| Range pack | Destinations, sites, segmentation needs, requirements | **to build** |

## Open questions for parallax

1. **Loops on an unmanaged switch.** Some cheap switches now detect
   loops themselves. Fine either way: if it shuts the port, that's a
   finding too.
