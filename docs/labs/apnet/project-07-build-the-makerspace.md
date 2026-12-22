# Project 7: Build the makerspace

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.
> Range control's cards, setup steps and resets: [range pack](range-pack/project-07-build-the-makerspace.md).

**The Tinker Yard**, a community makerspace in [Kestrel Bay](../kestrel-bay.md), is moving into the
Old Ferry Terminal, and Tidewire has made your crew its network crew from the first interview to the last cable.
You plan the network with the client, learn the parts on spare gear
(how switches learn, what a loop does, why topologies differ), then
make your own cables and build the first room's network, guest Wi-Fi
included, and prove every piece works.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 18 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. How many people can share one Wi-Fi access point before it gets slow? Guess, and say why.
2. Inside a network cable there are eight small wires. Why would their order matter?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. Which devices and connections does each user group need, and what does an AI service add to the plan?
2. How does a packet decide whether it needs the gateway, and what happens when a network has a loop?
3. What has to be set on each device for a LAN and a guest network to work, and how do you verify each?

## Phases and day plan

| Phase | What it covers | Days |
|---|---|---|
| 1. [Plan the network](#phase-1-plan-the-network) | Topic 3.1 | 5 |
| 2. [Switches, loops and topologies](#phase-2-switches-loops-and-topologies) | Topic 3.2 | 6 |
| 3. [Cable and build a LAN](#phase-3-cable-and-build-a-lan) | Topic 3.3 | 7 |

| Day | What happens |
|---|---|
| 1 | Phase 1: Part 0. Learn it: endpoints, connections, capacity, AI services |
| 2 | Phase 1: Part 1. Interview the client |
| 3 | Phase 1: Part 2. Measure real gear |
| 4 | Phase 1: Part 3. Write the plan |
| 5 | Phase 1: Part 4. Design review, crews swapped |
| 6 | Phase 2: Part 0. Learn it: frames, packets, switching, topologies, segmentation |
| 7 | Phase 2: Part 1. Follow a packet; Part 2. Watch a switch learn |
| 8 | Phase 2: Part 3. Make a loop, then stop it |
| 9 | Phase 2: Part 4. Star, mesh, hybrid |
| 10 | Phase 2: Part 5. Check an AI's configuration |
| 11 | Phase 2: Part 6. Teach it back, crews swapped |
| 12 | Phase 3: Part 0. Learn it: cabling standards, CIDR, LAN settings |
| 13 | Phase 3: Part 1. Make and test the cables |
| 14 | Phase 3: Part 2. Same network or not? |
| 15 | Phase 3: Part 3. Build the wired LAN |
| 16 | Phase 3: Part 4. The Wi-Fi: inside and guest |
| 17 | Phase 3: Part 5. Verify everything, then break and fix, crews swapped |
| 18 | Phase 3: Part 6. Document and tear down |

## Objectives this campaign meets

| Framework | Objectives |
|---|---|
| AP Networking | 3.1, 3.2, 3.3 |
| CompTIA Network+ (N10-009) | 1.6, 2.3, 2.1, 1.5, 3.4, 5.2 |
| Cisco CCNA (200-301) | 1.2, 1.11, 2.1, 2.5, 1.3, 1.6, 4.3 |
| AI Education | NET-6, NET-2 |

## Phase 1: Plan the network

The Tinker Yard, a community makerspace, is moving into the Old Ferry Terminal: staff offices,
a workshop full of machines, a classroom, a lounge for members and
visitors, and a plan to add an AI assistant that helps members with
their campaigns. Before anyone buys a cable, they want a plan: which
devices, how each connects, how many access points and switch ports,
and what the AI assistant will cost the network. You interview the
"client", measure real gear to back up your numbers, and write the plan.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| ap-01 | **One access point to measure** | 10.44.0.3 |
| ep-04 | A Wi-Fi client | 10.44.0.64 |
| ep-01, ep-02 | Wired clients and the test server | 10.44.0.61, .62 |
| rsw-01, sw-01 | Switches to count ports on | 10.44.0.1, .2 |
| ops-01 | **Your seat**: ssh, WinBox (read only), Vela | 10.44.0.91 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench), TEST mode |
| Client cards | The makerspace role cards from the [range pack](range-pack/project-07-build-the-makerspace.md): director, workshop lead, teacher, front desk, a member |
| Speed test | iperf3 on the endpoints (built into vela-setup) |

### What you learn

- **Endpoints for roles**: laptops for multitasking, tablets and phones
  for quick mobile access, high-performance machines for low-latency
  work, wired desktops for management and local servers.
- **Connections**: wireless for guests and mobile users (roughly 30 to
  50 phones, or up to 20 computers, per access point), wired for
  reliability, low latency and big transfers; enough switch ports, with
  room to grow.
- **An AI service** changes the plan: a cloud AI uses Internet bandwidth
  and adds delay; a local model needs server hardware and internal
  bandwidth.

### Steps

#### Part 0. Learn it

Open Unit 3 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-3/) (topic 3.1). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes:
  - endpoints for roles, with one example user for each
  - wired or wireless: reliability, latency, big transfers, mobility
  - access point capacity rules of thumb, and why they're only rules of thumb
  - counting switch ports, uplinks and room to grow
  - cloud AI and local AI: what each one needs from the network
- **Practice together:** for a small bakery (owner, two staff, thirty
  customers), list the endpoints and connections in five minutes.

#### Part 1. Interview the client

1. **Crew B plays the client** using the role cards; crew A interviews.
   Ask each role: who uses the space, what they do, which devices they
   bring, what must never be slow, what's private. Take notes.
2. **Swap**: crew A plays the client for crew B with the same cards
   (each role answers a little differently; that's normal).
3. **Requirements list**: each crew writes every requirement, its user
   group, and a count now and in two years.

#### Part 2. Measure real gear

4. **One Wi-Fi client.** Measure ep-04's throughput to ep-02 near ap-01:

```
iperf3 -c 10.44.0.62 -t 10
```

5. **Share it out.** Assume the access point's capacity is shared evenly.
   With your number, how much would each of 20 laptops get? 40 phones?
   Is that enough for each user group's tasks?
6. **Wired.** Measure ep-01 to ep-02 the same way. How many times faster
   is it, and which users need that?
7. **Count ports** on rsw-01 and sw-01: total, used, free. How many
   bench devices could you add before you'd need another switch?
8. **The AI assistant.** The range card gives two options: a cloud AI
   (about how much upload and download per question, and the round-trip
   delay to the provider) and a local model on a server in the building
   (server size, and the traffic between members and the server). For
   each option, estimate the network traffic for 30 members asking 10
   questions an hour.

#### Part 3. Write the plan

9. **The plan** holds:
   - the device list by user group, with the reason for each endpoint
   - wired or Wi-Fi for each group, with a reason
   - number of access points and where, using your measurements
   - switch ports needed now and in two years, and how many switches
   - the AI assistant: cloud or local, the bandwidth and hardware it
     needs, and your recommendation
10. **Optional, with an approved AI tool**: ask for a plan from the
    requirements (no real names or places) and compare it with yours.

#### Part 4. Design review

11. **Swap plans.** Each crew reviews the other's plan as the client's
    IT advisor: three questions, one thing missing, one thing they'd
    change. The authors answer in writing and revise.

### Evidence of learning

- The interview notes and requirements list.
- The measurement table and the capacity estimates.
- The plan, before and after review.

Review version of this phase: [Plan the network](archive/lab-3-1-plan-the-network.md).

## Phase 2: Switches, loops and topologies

The Tinker Yard's plan is approved. Before the build, the lead engineer
wants the team to really understand the parts: how a switch learns where
devices are, what happens when someone plugs a cable into two ports of
the same switch, how a packet decides whether it needs the router, and
why some networks are wired as a star and others as a mesh. You'll test
each one on spare gear, on purpose, where a mistake can't hurt anyone.
Then you'll check an AI's switch configuration for the new building.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| rtr-02 | **The managed practice switch** (a MikroTik hEX S; we use its bridge as a switch today) | 10.44.10.1 |
| Practice switch | **An unmanaged switch** from the practice kit | none |
| ep-03 | A client on rtr-02 ether3 (moved from sw-01 for this lab) | 10.44.10.63 |
| ep-02 | A second client on rtr-02 ether4 (moved from sw-01 for this lab) | 10.44.10.62 |
| ops-01 | **Your seat**: ssh, Wireshark, WinBox | 10.44.0.91 |

rtr-02 is not connected to the bench in this campaign. You reach it from ep-03
over ssh, or with WinBox on a laptop plugged into rtr-02 ether5.

### Range control: before you start

| Item | Ready when |
|---|---|
| rtr-02 | Built from [Provision rtr-02](../../setup/provision-rtr-02.md); its link ports unplugged |
| ep-02, ep-03 | Moved to rtr-02 ether4 and ether3 with branch addresses 10.44.10.62 and .63 **(vela-zone)** |
| Practice kit | An unmanaged switch and three short patch cables |
| Access | The crew may change rtr-02's bridge settings for this lab only |

At the end, restore rtr-02 from its provisioned export, move ep-02 and
ep-03 back to sw-01, and run vela-check and rsw-check.

### What you learn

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

### Steps

#### Part 0. Learn it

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

#### Part 1. Follow a packet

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

#### Part 2. Watch a switch learn

3. **Clear and watch.** In rtr-02, Bridge, Hosts: note the table. Unplug
   ep-02 and plug it back in. How long until it reappears, and on which
   port?
4. **Flooding.** The first frame to an unknown MAC is sent out every
   port. Explain why, and what the table must contain for that to stop.

#### Part 3. Make a loop, then stop it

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

#### Part 4. Star, mesh, hybrid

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

#### Part 5. Check an AI's configuration

12. **Prompt for it.** Crew A asks an approved AI tool for a switch and
    router configuration for a LAN with three segments (staff, workshop,
    guests) from the requirements on the range card, with no real names.
    Crew B writes the same thing by hand from the Part 4 notes.
13. **Check it.** Mark: missing segments, requirements only partly met,
    poor device or connection choices, anything that would cause a loop
    or block the wrong path. Don't apply it to any gear.
14. **Swap reviews**: each crew checks the other's list of findings.

#### Part 6. Teach it back

15. **Crews swap roles.** Each crew prepares a five-minute demo on
    rtr-02 of one thing from this lab (the loop, MAC learning or the
    mesh failover) and runs it for the other crew, who must explain what
    they see.

### Evidence of learning

- The route lookups and the header capture with fields marked.
- Loop notes for both switches, with the port roles.
- The topology drawings and choices, the segmentation choices.
- The AI configuration review.

Review version of this phase: [Switches, loops and topologies](archive/lab-3-2-switches-loops-topologies.md).

## Phase 3: Cable and build a LAN

The Tinker Yard's first room is ready for its network, and you're the
installers. You make and test the cables yourselves, set up the switch,
the router and the Wi-Fi, address every device, and open a guest
Wi-Fi that reaches the Internet but nothing inside. Then you prove each
piece works, from cable to guest. Everything is built on practice gear,
so it can be torn down and rebuilt by the next crew.

### Devices

All of this lab runs on practice gear that never touches the bench or
the school network.

| Device | Job in this phase | Address |
|---|---|---|
| Practice router | **The room's router and Wi-Fi** (any spare home Wi-Fi router with a guest network) | LAN 10.44.30.1/24; Internet side 10.44.31.1/24 |
| rtr-02 | **The room's managed switch** (a MikroTik hEX S, used as a switch today) | 10.44.30.2/24 |
| ep-02 | A wired desk computer, on rtr-02 ether4 | 10.44.30.62/24, static |
| ep-04 | A laptop on the inside Wi-Fi, then the guest Wi-Fi | from DHCP |
| ep-03 | **"The Internet"**: a small website on the router's Internet port | 10.44.31.63/24 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Practice kit | Bulk Cat 6 (or Cat 5e) cable, RJ45 plugs, a crimper, a cable tester, a wiring chart for T568A and T568B |
| Practice router | Factory reset; its model's guide on the range card |
| rtr-02 | Reset to a blank switch (range card has the one-line reset) and unplugged from everything |
| ep-02, ep-03, ep-04 | Taken off the bench for the lab; their lab settings set by the crew |

At the end, factory reset the practice router, restore rtr-02 from its
provisioned export, put ep-02, ep-03 and ep-04 back on the bench with
their fixed addresses, and run vela-check.

### What you learn

- **Cabling**: T568A and T568B wiring, straight-through cables, crimping
  and testing.
- **Addressing**: configure static and DHCP addresses and a DHCP pool;
  verify the address, mask, gateway and MAC address.
- **Same network or not**: compare the network bits in binary, using
  CIDR notation.
- **A LAN**: the switch's management address and password, the router
  as default gateway, the access point, and the endpoints; verify with
  ping (ICMP).
- **A guest network** with limits, which reaches the Internet but not
  inside devices.

### Steps

#### Part 0. Learn it

Open Unit 3 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-3/) (topic 3.3, and the course's [Lab 3A page](https://ap-networking.parallax-labs.org/unit-3/lab-3a/)). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes:
  - T568A and T568B: the color order, and when each is used
  - CIDR notation: what /24, /25 and /26 mean in binary
  - comparing network bits to decide "same network"
  - what each LAN device needs: address, mask, gateway, management password
  - a guest network: isolation and limits
- **Practice together:** for six pairs of addresses with masks on the
  range card, decide same network or not, in binary.

#### Part 1. Make and test the cables

1. **Each person makes two cables** to T568B on both ends: strip,
   untwist no more than needed, order the wires, trim, push, crimp.
2. **Test each one** with the cable tester. Record pass or fail and the
   pair that failed. Remake every failed cable.
3. **Find the fault.** Range control hands each crew a cable with one
   pair swapped. Use the tester to find which pair, then fix it.

#### Part 2. Same network or not?

4. **On paper first.** For each pair of addresses on the range card,
   write both in binary, draw the line where the mask ends, and decide.
5. **Prove two of them.** Give ep-02 and ep-03 the addresses from two of
   the pairs (one same, one different) on a direct cable, and ping. Did
   the result match your binary answer?

#### Part 3. Build the wired LAN

Use your own cables. Log every setting.

6. **The router.** On the practice router's page: set its inside (LAN)
   address to 10.44.30.1/24 and its DHCP pool to 10.44.30.100 to
   10.44.30.199. Set its Internet (WAN) port to a static address of
   10.44.31.1/24. Change its admin password (range card only).
7. **The switch.** On rtr-02 (WinBox on a laptop by MAC, or the range
   card's console steps): one bridge with every port, a management
   address of 10.44.30.2/24 on the bridge, and a new admin password.
   Cable rtr-02 ether3 to a practice router LAN port.
8. **The wired endpoint.** Plug ep-02 into rtr-02 ether4 and set it by
   hand: 10.44.30.62/24, gateway 10.44.30.1. Verify:

```
ip -br addr
ip -br link
ip route
ping -c 4 10.44.30.1
ping -c 4 10.44.30.2
```

   Write ep-02's MAC address and check it appears in rtr-02's Bridge,
   Hosts and the router's client list.
9. **The Internet.** Cable ep-03 to the practice router's Internet port
   and give it 10.44.31.63/24 with gateway 10.44.31.1. Start a small
   website on it:

```
mkdir -p ~/site && echo "You reached the Internet" > ~/site/index.html
cd ~/site && python3 -m http.server 8000
```

   From ep-02, open http://10.44.31.63:8000 with curl. Does it work?

#### Part 4. The Wi-Fi: inside and guest

10. **Inside Wi-Fi.** Set the practice router's main Wi-Fi: a unique
    name, WPA3 or WPA2 (AES), a long passphrase. Join ep-04 and verify
    its address came from the pool, its gateway, and that it can reach
    ep-02.
11. **Guest Wi-Fi.** Turn on the guest network with a different name
    and passphrase, isolation from the inside network on, and a speed
    or device limit if the router offers one. Move ep-04 to it.
12. **Prove the guest rules.** From ep-04 on the guest network: the
    "Internet" site (curl http://10.44.31.63:8000) works; ep-02 and the
    router's admin page do not. Record each result.

#### Part 5. Verify, then break and fix

13. **The verification table**: every device, its address, mask,
    gateway and MAC, and a ping or curl result to each other device and
    the "Internet". Mark what should and shouldn't work.
14. **Swap and break.** Each crew secretly makes two changes from the
    fault list on the range card in the other crew's build (for example
    a wrong mask, a missing gateway, a bad cable, the guest isolation
    off). The other crew finds and fixes them using the verification
    table.

#### Part 6. Document and tear down

15. **Document**: a physical diagram (cables and ports) and a logical
    diagram (both networks, every address, the gateway), plus the
    settings log with passwords replaced by placeholders.
16. **Tear down** with range control and put the bench back.

### Evidence of learning

- The cable test results and the swapped-pair finding.
- The binary worksheet and the two ping proofs.
- The settings log, the verification table, the break-and-fix notes.
- Both diagrams.

Review version of this phase: [Cable and build a LAN](archive/lab-3-3-cable-and-build-a-lan.md).

## How you'll be scored

Your team's products are scored with these rubrics. Read them before you start; your teacher uses the same ones.

### The network plan

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Requirements | Missing groups | Groups without counts | Every group, counts now and in two years | Plus what's private and what must never be slow |
| Devices and connections | Generic | Choices without reasons | Every group with a reason | Reasons cite their own measurements |
| Capacity | Guessed | Rule of thumb only | APs and ports from rules and measurements | Plus growth and spare capacity explained |
| AI service | Missing | Cloud or local, no numbers | Both options with bandwidth, delay, hardware; a choice | Plus when to switch, and the review changes |

### AI configuration review (NET-2)

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Findings | Accepts the config | One or two issues | Missing segments, partial requirements, poor choices, and risks to the gear | Each with the fix |
| Evidence | Opinion | Some reasons | Each finding tied to a requirement or a bench result | Plus compared against the hand-written version |
| Safety | Applied it to gear | | Didn't apply it; reviewed only | Explains what applying it would have broken |

### LAN build

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Cables | Fail the tester | Pass after many remakes | Pass; every bad cable found and fixed | Plus explains the fault from the tester's pin map |
| Settings | Missing devices | Most set, some unlogged | Every device set and logged (passwords as placeholders) | Plus why each setting matters |
| Verification | None | Some pings | Full table, should and shouldn't, all match | Plus guest rules proven both ways and break-and-fix found every change |
| Diagrams | Missing | One diagram | Physical and logical, accurate | Clear enough for the next crew to rebuild from |

## Safety

- Read-only access on network gear; this lab changes no settings.
- Loops only on rtr-02 and the practice switch, never on the bench.
- Keep a loop in place for no more than thirty seconds.
- Safe Mode on for every change on rtr-02.
- Crimpers and cable ends are sharp: cut away from your body.
- The practice gear never connects to the bench, the school network or
  the real Internet.

## Debrief

Answer on your own, with your evidence. Then reread your briefing answers.

1. How many access points and switch ports did you plan, and which measurement backs that number?
2. Cloud or local AI assistant: what did each cost the network, and which did you choose?
3. What did the loop do to the unmanaged switch, and what did spanning tree do differently?
4. Show in binary why two of your test addresses were or weren't on the same network.
5. List what you set on each device for the room's LAN and guest Wi-Fi, and which test proved each one.
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this campaign needs

| Tool | What it does | Status |
|---|---|---|
| Range pack | Client role cards, AI service figures | drafted 2026-12-18: [range pack](range-pack/project-07-build-the-makerspace.md) |
| lab-read user | Read-only RouterOS sign-in (lab-read.rsc) | built (not yet run on gear) |
| rtr-02 | The managed practice switch | built ([Provision rtr-02](../../setup/provision-rtr-02.md)) |
| vela-zone | Moves endpoints between networks | built 2026-12-15 (not yet run on gear) |
| Practice kit | Unmanaged switch, patch cables | have |

## Open questions for parallax

1. **AI service figures.** The range card needs typical numbers for a
   cloud AI request and a small local model on a lab-sized server. Use
   published figures from the providers, refreshed each year?
2. **Loops on an unmanaged switch.** Some cheap switches now detect
   loops themselves. Fine either way: if it shuts the port, that's a
   finding too.
3. **rtr-02 reset.** Students wipe rtr-02 to a blank switch here and
   range control restores its export afterward. Is that OK under "build
   once", or should this lab use a separate practice switch?
