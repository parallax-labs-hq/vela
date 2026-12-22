# Project 9: Game Day network (capstone)

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.
> Range control's cards, setup steps and resets: [range pack](range-pack/project-09-game-day-network.md).

Inspired by the College Board's AP Networking Scenario 3A ([course page](https://apcentral.collegeboard.org/courses/ap-networking/about)). The scenario itself stays with the College Board; this is our own hands-on version.

**Glitch & Grind**, the gaming café in [Kestrel Bay](../kestrel-bay.md), is running the network for
the **Harbor Cup** esports final at Pier 9 Arena, and its Tidewire crew
is you. First the café's segmented network starts to misbehave in ways a
flat network never did, and the crews take turns breaking and fixing it.
Then comes the capstone: plan, build and run the event network for a
live tournament that uses every box in the lab, run it as the event's
network operations center on two game days, and hand over the design
document.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 15 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. Why is a problem harder to find on a network with several zones than on one flat network?
2. What does a network need so that one failure doesn't stop a live event?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. Which evidence points to each common fault in a segmented network, and which fix matches it?
2. How do you design and build a network from requirements that uses every device for the right job?
3. How does a NOC notice, contain and recover from incidents during a live event?

## Phases and day plan

| Phase | What it covers | Days |
|---|---|---|
| 1. [Swap and fix](#phase-1-swap-and-fix) | Topic 3.6 | 5 |
| 2. [Game Day network](#phase-2-game-day-network) | Unit project | 10 |

| Day | What happens |
|---|---|
| 1 | Phase 1: Part 0. Learn it; Part 1. Document the network as built |
| 2 | Phase 1: Part 2. Round one: crew B plants, crew A fixes |
| 3 | Phase 1: Part 2, continued: finish round one and review |
| 4 | Phase 1: Part 3. Round two: crews swap |
| 5 | Phase 1: Part 4. Update the documents |
| 6 | Phase 2: Part 0. Learn it: the unit, retaught |
| 7 | Phase 2: Part 1. Requirements and design |
| 8 | Phase 2: Part 2. Build the zones on the wire |
| 9 | Phase 2: Part 3. Move the devices and light the Wi-Fi |
| 10 | Phase 2: Part 4. Rules, limits and the sensor |
| 11 | Phase 2: Part 5. Game day |
| 12 | Phase 2: Part 6. Game day 2: crews swap the NOC and the injects |
| 13 | Phase 2: Part 7. The event network document and design review |
| 14 | Phase 2: Part 8. After-action and reset |
| 15 | Phase 2: Phase check: the mission questions so far, and practice questions |

## Objectives this campaign meets

| Framework | Objectives |
|---|---|
| AP Networking | 3.6, 3.1, 3.2, 3.3, 3.4, 3.5, 4.5 |
| CompTIA Network+ (N10-009) | 5.1, 5.3, 5.4, 1.6, 1.7, 2.2, 2.3, 4.3 |
| Cisco CCNA (200-301) | 1.13, 4.3, 1.6, 2.1, 2.2, 5.6 |
| AI Education | NET-1 |
| AP Cybersecurity | 3.3 |

## Phase 1: Swap and fix

Glitch & Grind's network now has zones and firewall rules, and it has started
to misbehave in ways a flat network never did. Your team documents the
network as it really is, then the two crews take turns breaking it for
each other with the problems a segmented network really has: an empty
address pool, a wrong gateway, a rule in the wrong order, a crowded Wi-Fi
channel, power that comes and goes. Find each one from the evidence, fix
it with the right change, and prove it.

### Devices

The network from the Filter between zones phase of Campaign 8: zones 0, 1 and 2 on rsw-01 and sw-01, with the
firewall rules between them.

| Device | Job in this phase | Zone | Address |
|---|---|---|---|
| rsw-01 | **Router and firewall** | all | 10.44.0.1, 10.44.1.1, 10.44.2.1 |
| sw-01 | Second switch | 0 | 10.44.0.2 |
| ap-01 | Wi-Fi (powered by rsw-01 ether6) | 0 | 10.44.0.3 |
| ep-01, ep-02 | Staff computers | 1 | 10.44.1.61, .62 |
| ep-03 | **A DHCP computer** in zone 1 | 1 | from the zone 1 pool |
| ep-04 | Laptop on Wi-Fi | 0 | 10.44.0.64 |
| ep-10 | Server | 2 | 10.44.2.70 |
| ops-01 | **Your seat**: WinBox, ssh, Vela | 0 | 10.44.0.91 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Zones | The Filter between zones phase of Campaign 8 build, from the lab profile (rsw-lab net-3-5), with a zone 1 DHCP pool |
| ep-03 | On DHCP in zone 1 (vela-fault dhcp-no-answer, with the zone 1 DHCP server on) |
| Fault deck | The lab's fault cards ([range pack](range-pack/project-09-game-day-network.md)), each with how to plant it, the symptom card and the reset |
| Practice router | For the crowded-channel fault: set to the same channel as ap-01, near it, connected to nothing |
| Access | The fixing crew has full WinBox access with Safe Mode, and logs every change |

The deck: a zone pool shrunk to addresses that are all leased, a wrong
gateway or mask on a static device, a deny rule moved above an allow
rule, ap-01 forced onto the practice router's channel, ap-01's power
switched off and on every few minutes (rsw-01 PoE). At the end, reset
the lab profile, restore ap-01's channel and power, and run rsw-check.

### What you learn

- **Documenting** a segmented network: a diagram that shows physical
  and logical segments, consistent names and roles, the IP scheme with
  static devices marked, and each segment's firewall rules.
- **Root causes** in a multi-segment LAN: DHCP unavailable or its pool
  used up (APIPA addresses), a missing or wrong gateway or mask,
  firewall rules blocking traffic, a weak signal or interference, power
  that isn't steady.
- **Fixes**: restart or grow the DHCP pool, correct the gateway or mask,
  reorder the rules, move the access point or change its channel, add a
  UPS or move to another power circuit. Then verify.

### Steps

#### Part 0. Learn it

Open Unit 3 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-3/) (topic 3.6). Then:

- **Split the ideas.** Each crew member takes one cause and teaches it
  to the team in three minutes: its symptoms, the evidence that proves
  it, and the fix:
  - DHCP down or its pool used up
  - wrong gateway or mask
  - firewall rule order
  - weak signal and channel interference
  - unsteady power, and what a UPS does
- **Practice together:** for each cause, which screen or command would
  you open first?

#### Part 1. Document the network as built

1. **Collect it** from the gear, not from memory: rsw-01's VLANs,
   addresses, DHCP pools and firewall rules; sw-01's ports and VLANs;
   each endpoint's address, mask and gateway.
2. **Draw it**: one physical diagram (ports and cables) and one logical
   diagram (zones, subnets, the gateway in each, static devices
   marked). Use role names everywhere.
3. **The rules table**: each firewall rule in order, in plain words.
4. **Normal numbers.** From one device per zone, ping every other zone's
   gateway and record the times. These are your baseline.

#### Part 2. Round one

5. **Crew B picks three faults** from the deck (at least one Wi-Fi or
   power fault) and range control plants them. Crew B hands over the
   symptom cards and plays the users.
6. **Crew A works each problem**: symptom, the documents first (which
   zone, which rule, which device), then evidence (addresses, leases,
   rule counters, Wi-Fi registration table, rsw-01's log), then the
   cause, the fix, and the proof. Log every change.
7. **The tricky ones:**
   - an APIPA address with the DHCP server running: look at the pool
     and the leases, not just the server
   - Wi-Fi that's slow but connected: look at ap-01's channel and its
     neighbors
   - a device that drops off and comes back: look at rsw-01's log for
     link and power changes on its port
8. **Review together**: crew B reads out what it planted; crew A marks
   what it found and what it missed.

#### Part 3. Round two

9. **Swap.** Crew A picks three different faults; crew B fixes.
10. **Optional, with an approved AI tool**: one fixer gives an AI the
    symptoms with placeholders for every address and compares its
    suggestions with the evidence.

#### Part 4. Update the documents

11. **Fix the documents.** Anything the rounds proved wrong or missing in
    your Part 1 documents gets corrected. Add a "known issues" list with
    a prevention for each cause you saw (for example a bigger pool,
    rule order comments, a channel plan, a UPS).

### Evidence of learning

- The diagrams and rules table, before and after.
- The round logs: symptom, evidence, cause, fix, proof.
- The review notes and the known-issues list.

Review version of this phase: [Swap and fix](archive/lab-3-6-swap-and-fix.md).

## Phase 2: Game Day network

In the course scenario, teams write a design document. In this lab they
**build the event network for real**, on the lab gear, then run it as the
event's network operations center (NOC) while a live tournament plays on
it. Every box in the lab has a job on game day.

### Every box and its job on game day

| Device | Job at the event | Zone | Address | Plugs into |
|---|---|---|---|---|
| rsw-01 | **Core router and switch**: routes between zones, firewall, guest limits | all | 10.44.Z.1 in each zone | |
| sw-01 | **Stage switch**: the player table and the event server | 0 (its own address) | 10.44.0.2 | rsw-01 ether8 |
| ap-01 | **Venue Wi-Fi**: a staff network and a guest network | 0 (its own address) | 10.44.0.3 | rsw-01 ether6 (powered) |
| vela-01 | **NOC server**: stores and analyzes everything the sensor sees | 0 | 10.44.0.10 | rsw-01 ether5 |
| sen-N1 | **Sensor**: watches the venue Wi-Fi and the stage | 0 | 10.44.0.21 | rsw-01 ether3, and ether7 (capture) |
| ops-01 | **NOC and engineering seat**: the team configures the gear and watches Vela from here | 0 | 10.44.0.91 | sw-01 ether2 |
| ep-01 | **Judges' desk**: official scoreboard and livestream encoder | 2 | 10.44.2.61 | rsw-01 ether4 |
| ep-02 | **Player station A** | 1 | 10.44.1.62 | sw-01 ether3 |
| ep-03 | **Player station B** | 1 | 10.44.1.63 | sw-01 ether4 |
| ep-04 | **Staff tablet** on Wi-Fi; also used to test the guest network | 3 (4 when testing guest) | 10.44.3.64 | ap-01, Wi-Fi |
| ep-10 | **Event server**: match server, scoreboard, stream ingest and the merch store (the G&G Shop) | 2 | 10.44.2.70 | sw-01 ether5 |
| sen-RT1 | **Red cell**: run by range control only, on game day | 1, when it appears | (range control's choice) | (a player port) |
| adm-01 | **Range control's console**; never part of the exercise | 0 | 10.44.0.51 | rsw-01 ether2 |

Spectators' devices are simulated: ep-04 joins the guest network and
the Game Day kit makes crowd traffic from it.

#### Zones

Each zone is a VLAN with its own subnet. Every device keeps the last
number of its lab address in every zone (the lab's addressing rule), so
ep-02 is .62 whether it sits in zone 0 or zone 1.

| Zone | Name | VLAN | Subnet | Gateway | Who |
|---|---|---|---|---|---|
| 0 | Management | untagged | 10.44.0.0/24 | (none needed) | rsw-01, sw-01, ap-01, vela-01, sen-N1, ops-01, adm-01 |
| 1 | Players | 10 | 10.44.1.0/24 | 10.44.1.1 | ep-02, ep-03 |
| 2 | Event services | 20 | 10.44.2.0/24 | 10.44.2.1 | ep-01, ep-10 |
| 3 | Staff Wi-Fi | 30 | 10.44.3.0/24 | 10.44.3.1 | ep-04 (SSID gameday-staff) |
| 4 | Guest Wi-Fi | 40 | 10.44.4.0/24 | 10.44.4.1 | spectators (SSID gameday-guest), addresses from DHCP .200 to .254 |

The zone numbers, VLANs and subnets above are the **reference design**
range control checks against. Teams may propose their own plan in
the design review (Part 1); range control approves it before anyone
builds.

The gateways are inside the lab. rsw-01's internet port stays switched
off, so no zone reaches the internet: the event's "internet uplink" is
simulated by ep-10's stream ingest.

#### How it fits together

```
                              [ rsw-01 ]  core router, zone gateways, firewall
    ether2  adm-01 (range control, zone 0)
    ether3  sen-N1 (zone 0)
    ether4  ep-01  judges' desk (zone 2)
    ether5  vela-01  NOC server (zone 0)
    ether6  ap-01 --(Wi-Fi)-- gameday-staff: ep-04   gameday-guest: spectators
    ether7  sen-N1 capture port  <== mirror of ether6 and ether8
    ether8  trunk to sw-01 (zones 0, 1, 2)
                 |
             [ sw-01 ]  stage switch
         ether2  ops-01  NOC seat (zone 0)
         ether3  ep-02   player A (zone 1)
         ether4  ep-03   player B (zone 1)
         ether5  ep-10   event server (zone 2)
```

### The event

The Harbor Cup final: the **Foundry Forge** from Foundry Tech High against
the **Eastside Riptide** from Eastside High, at Pier 9 Arena, with
Glitch & Grind running the event. Two player
stations compete on stage, the judges' desk keeps the official score and
pushes the livestream, the event staff run the floor on tablets,
spectators use guest Wi-Fi, and the merch table sells Harbor Cup jerseys from
the G&G Shop. If the players' connection stutters, a match can be lost on lag.
If the stream drops, the online audience leaves. If a spectator can reach
the scoreboard, the results can't be trusted.

Your team is the event's network crew. You plan the network, build it,
prove it works, and then watch it from the NOC while the match runs.

### Range control: before you start

Students never do these steps. Everything here starts from devices
already provisioned with their guides and checked to **READY**.

| Item | Ready when |
|---|---|
| Provisioned devices | rsw-01, ap-01, vela-01, sen-N1 (with its capture adapter), adm-01, ep-01 to ep-03, ep-10 and sen-RT1 each pass their check script; ep-04 (a fourth Pi 4GB kit, provisioned like ep-01) and ops-01 ([Provision ops-01](../../setup/provision-ops-01.md)) too |
| sw-01 | Provisioned as a plain stage switch at 10.44.0.2 ([Provision sw-01](../../setup/provision-sw-01.md)). Today we use the second MikroTik hEX S; see "Choosing the hardware" |
| Saved settings | rsw-01, sw-01 and ap-01 each have a saved copy of their provisioned settings (the provisioning guides' last step), so they can be put back after the lab |
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench) works end to end in LIVE mode: the reference range with classroom Wi-Fi, sw-01 on ether8, and the sensor copying ether6 and ether8 |
| Game Day kit | Installed on ep-10, ep-01 to ep-04 (gameday.play, run with vela-play) |
| Authorization | LIVE mode: the school administrator sign-off and each student's acceptable-use agreement are on file ([classroom use](../../classroom-use.md)). sen-RT1 runs only from adm-01's instructions, inside the closed lab |
| Instructor packet | The game day injects and the reference build are on the instructor site (sign-in only) |
| Cables | 9 Ethernet cables (Cat 6, 1 to 2 m): the 8 in the port map plus one spare for the red cell |

<details>
<summary><b>Choosing the hardware.</b> Every box is one we already provision; sw-01 is a hEX S until a larger switch arrives.</summary>

The stage switch needs VLANs (802.1Q) and five ports. We use the second
MikroTik [hEX S](https://mikrotik.com/product/hex_s) as sw-01 today.
Any managed switch with VLAN support works. A 24-port switch with
hardware port mirroring (we plan a MikroTik
[CRS326-24G-2S+IN](https://mikrotik.com/product/crs326_24g_2s_in)) lets
more player stations join and lets the sensor watch the stage directly;
the rest of this lab stays the same.

ep-04 is the only Wi-Fi endpoint. It is a Pi 4GB kit like every other
endpoint (build once, reuse all year), connected to Wi-Fi instead of a
cable.

</details>

<details>
<summary><b>Putting it back.</b> One reset at the end returns every device to its provisioned state.</summary>

At the end of the lab, restore rsw-01, sw-01 and ap-01 from their saved
settings, and run the zone reset on each endpoint with sudo vela-zone 0,
which puts its lab address back to zone 0 with no gateway. Then run each device's check script to READY. The range is
then ready for any other lab.

</details>

### What you learn

- **Planning from requirements:** turning user groups and performance
  needs into zones, an address plan, port counts and rules.
- **Segmentation:** VLANs and subnets keep user groups apart; a router
  joins them only where the rules allow.
- **Wireless design:** one access point, two networks (SSIDs), each on
  its own VLAN, guests isolated from each other.
- **Filtering:** ordered firewall rules, default deny between zones.
- **Performance:** what lag, jitter and loss do to a live match, and how
  a bandwidth limit on guests protects players and the stream.
- **Monitoring:** where a sensor must sit to see what matters, and what
  it can't see.
- **Operations:** running a live event from a NOC, logging every
  change, and handling incidents with a runbook.

### Roles

Assign them in Part 1 and keep them to the end. Everyone does a shift at
the NOC seat on game day.

| Role | Owns |
|---|---|
| Network lead | The design, the design review, sign-off on every change |
| Switching and Wi-Fi | sw-01, ap-01, VLANs and SSIDs |
| Routing and security | rsw-01: zone gateways, DHCP for guests, firewall rules, guest limits |
| NOC analyst | Vela, the sensor's placement, the game day log |
| Documentation | The event network document, the change log, the as-built diagram |

### Steps

#### Part 0. Learn it

Open Unit 3 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-3/) (topic Unit 3 review). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - Planning: endpoints and connections for each user group
  - Switching, topologies and segmentation methods
  - Addressing, DHCP pools and the guest network
  - Subnets and VLANs, with least privilege
  - Firewall rules between zones
  - Document, diagnose, fix
- **Practice together:**
  - Each crew member reteaches one campaign or phase from this unit to the team in five minutes, with one bench example.
- **Briefing.** Answer the briefing questions on your own before Part 1.

#### Part 1. Requirements and design

1. Read the event brief (the scenario 3A student version) and this lab's
   box list. List every **user group**, every **device**, and what each
   one needs: who must talk to whom, on which service, and how fast.
2. Fill in the **zone plan**: zone, VLAN, subnet, gateway, devices, and
   how each device connects (wired or Wi-Fi) with a reason.
3. Fill in the **port plan** for rsw-01 and sw-01: every port, which
   device, which zone, access or trunk.
4. Write the **traffic rules** as a table: from zone, to zone, service
   (protocol and port), allow or drop, and why. Put them **in order**:
   the router reads them from the top and stops at the first match. The
   last rule drops everything else between zones.

   | Service on game day | Where it runs | Protocol and port |
   |---|---|---|
   | Match server | ep-10 | UDP 7777 |
   | Scoreboard (web) | ep-10 | TCP 8088 |
   | Stream ingest | ep-10 | TCP 5201 |
   | Merch store, the G&G Shop | ep-10 | TCP 3000 |
   | Vela dashboard | vela-01 | TCP 8040 |
   | Router management (WinBox, ssh) | rsw-01, sw-01, ap-01 | TCP 8291, TCP 22 |

5. **Optional, with an approved AI tool:** prompt for an event network
   design using only the made-up event details, then mark what you keep,
   change or reject, and why. No real addresses or passwords go into the
   prompt (or skip this and evaluate the printed AI design).
6. **Design review.** Present the plan to the "event director" (the
   range control). Expect questions like "what happens if sw-01 fails?"
   and "can a spectator reach the scoreboard?". Build nothing until the
   plan is signed off.

#### Part 2. Build the zones on the wire

All configuration is done from **ops-01** in WinBox. Turn on **Safe
Mode** in WinBox before every change: if you lock yourself out, the
router undoes the change when the connection drops. Log every change in
the change log (time, device, what, why, who).

7. On **rsw-01**: create a VLAN interface for each zone on the bridge,
   give each one its gateway address (10.44.Z.1/24), set the ports from
   your port plan (access ports carry one zone untagged; the trunk to
   sw-01 carries zones 1 and 2 tagged), and turn on VLAN filtering on
   the bridge last.
8. On **sw-01**: make ether1 the trunk to rsw-01, ether2 the management
   access port for ops-01, ether3 and ether4 player access ports
   (zone 1), ether5 the event-server access port (zone 2). Turn on VLAN
   filtering last.
9. **Checkpoint A:** from ops-01, ping rsw-01 (10.44.0.1), sw-01
   (10.44.0.2), ap-01 (10.44.0.3) and vela-01 (10.44.0.10). All four
   must answer before you go on. Get the network lead's sign-off.

#### Part 3. Move the devices and light the Wi-Fi

10. Move each endpoint into its zone **(vela-zone)**. On one
    player station, do it by hand first so everyone sees what changes:
    the address, the subnet mask and the gateway. Then check with:

```
ip -br address
ip route
```

11. On **ap-01**: add the SSID **gameday-staff** on VLAN 30 and the SSID
    **gameday-guest** on VLAN 40, both WPA2/WPA3, with client isolation
    on the guest network. Tag VLANs 30 and 40 on rsw-01 ether6.
12. On **rsw-01**: DHCP for the guest zone only (10.44.4.200 to .254,
    gateway 10.44.4.1, no DNS server). Every other zone uses fixed
    addresses.
13. Join ep-04 to gameday-staff, then to gameday-guest. On the guest
    network, check that it got an address from the pool.
14. **Checkpoint B:** the reachability matrix. From one device in each
    zone, try every service in the table from step 4 and record
    **reached** or **blocked**. Before the firewall is on, almost
    everything is reached: that is the point. Keep this sheet.

#### Part 4. Rules, limits and the sensor

15. Write your firewall rules on rsw-01 in the order of your table:
    allow established and related connections first, then each allowed
    service, then drop and log everything else between zones. Protect
    the router itself: management only from zone 0.
16. Rerun the reachability matrix. Every cell must now match your rule
    table. Fix any rule that is out of order (a broad rule above a
    narrow one is the usual cause).
17. **Sensor placement.** Decide which rsw-01 ports sen-N1's capture
    port (ether7) must copy. Mirror both ap-01's port (ether6) and the
    trunk to sw-01 (ether8). In Vela, confirm you see traffic from every
    zone. Then answer: **what can't the sensor see?** (Hint: two player
    stations talking to each other on sw-01.)
18. **Dress rehearsal.** Start the Game Day kit: the
    match runs between ep-02 and ep-03 through ep-10, ep-01 pushes the
    stream, and ep-04 on guest Wi-Fi makes crowd traffic. Watch the
    players' **latency, jitter and loss** on the scoreboard and in Vela.
19. **Guest limit.** Add a bandwidth limit for the guest zone on rsw-01
    (a simple queue) so the crowd can't starve the match or the stream.
    Rerun the rehearsal and compare the numbers.
20. **Checkpoint C:** the dress rehearsal holds the match under your
    latency target with the crowd running. Export each device's
    settings for your as-built record (remove passwords first).

#### Part 5. Game day

21. The match runs for real. One team member is always at the NOC seat
    watching Vela and the scoreboard; the others stand by.
22. The event director (range control) will cause **incidents**
    during the match. You don't know what or when. For each one:
    - write the time and what you noticed first (Vela, the scoreboard,
      a person reporting it)
    - find the cause with evidence: Vela, rsw-01's logs, the bridge's
      MAC table (which device is on which port), ping
    - fix or contain it with the smallest safe change, logged
    - confirm the match and the stream recovered
23. Keep the NOC log running the whole match.

#### Part 6. Game day 2: crews swap the NOC and the injects

- **Crew A runs the NOC; crew B runs the injects.** Crew B picks four
  incidents from the inject list on the [range pack](range-pack/project-09-game-day-network.md) that don't
  need sen-RT1: for example a pulled uplink, a spare home router plugged
  into a player port as a rogue access point, a rule moved above another,
  a guest flooding downloads. Range control approves and times them.
- The NOC crew handles each one exactly as on game day and keeps the NOC
  log. Then swap for a second match.

#### Part 7. The event network document and design review

- Finish the event network document (below).
- **Design review.** Present it to range control and the other crew as
  the event director's team. Expect questions like "what fails if sw-01
  dies?" and "how many more guests can you take?" Log each question and
  your answer.

#### Part 8. After-action and reset

24. Update the **event network document** with anything the design
    review changed, and check the as-built diagram matches the gear.
25. **After-action review:** for each incident (both game days), what happened, how long
    until you noticed, how long until it was fixed, and what you would
    change in the design.
26. Help range control put the range back (see "Putting it back").

### Evidence of learning

The **event network document**, one per team:

- device list by user group, and wired or Wi-Fi for each with a reason
- the segmentation diagram (zones, VLANs, subnets, SSIDs), planned and
  as built
- switch, port and access point counts, and the port plans
- the addressing plan: subnets, gateways, the guest DHCP pool, fixed
  addresses
- the firewall rules in order, and the guest controls
- the reachability matrix before and after the rules
- the sensor placement and its blind spots
- the dress rehearsal numbers before and after the guest limit, and the
  bandwidth the stream needed
- the change log, the NOC log and the after-action review
- if AI was used: the redacted prompt, the AI's design, and your
  evaluation of it

Review version of this phase: [Game Day network](archive/project-3-game-day-network.md).

## How you'll be scored

Your team's products are scored with these rubrics. Read them before you start; your teacher uses the same ones.

### The event network document

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Devices and connections | Incomplete list | Most devices, few reasons | Every device with a reason for its connection | Also plans for failures and growth |
| Segmentation and addressing | Missing | Doesn't match the needs | Zones, subnets and the guest pool fit every group | Sized with room to grow, with reasons |
| Firewall and guest controls | Missing | Out of order or gaps | Ordered rules keep groups apart; guests limited | Rules tested on the bench, before-and-after matrix |
| Evaluating the AI design (if used) | Accepted as given | Obvious errors only | Errors, gaps and overcomplication found; corrected | Compared designs from different prompts |
| Streaming needs | Missing | Bandwidth named, not protected | Stream bandwidth measured and protected | Plus rehearsal numbers before and after the limit |
| Protecting network data | Real details in AI or documents | Some internal details shared | Placeholders; exports with passwords removed | Wrote a guideline other teams could follow |
| Operations | No logs | Change log only | Change log, NOC log, after-action | After-action ties each incident to a design change |

## Safety

- Faults are planted only by range control, only from the deck.
- Safe Mode on for every change; log every change.
- The practice router stays connected to nothing.
- Everything stays on the closed lab network. No device in this campaign
  joins the school network or the internet.
- Only range control runs sen-RT1. Students never touch it.
- Exports and screenshots stay on the range: no passwords or Wi-Fi
  keys in documents (remove them before saving an export).

## Debrief

Answer on your own, with your evidence. Then reread your briefing answers.

1. Pick two faults with similar symptoms. Which evidence told them apart?
2. Which design decision did you change once you built it, and why?
3. On game day, which incident took longest to notice, and what would have shown it sooner?
4. In game day 2, which inject did the NOC catch fastest, and what in your design made it easy to see?
5. Your event network was one site. What would change if it had to connect to a second venue across town?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this campaign needs

| Tool | What it does | Status |
|---|---|---|
| rsw-lab net-3-5 | Builds the zones and rules, and resets them | built (not yet run on gear) |
| rsw-fault | port-off, dhcp-off, wifi-off, plus pool-shrink (a shrunken pool), rule-up (a rule moved up), poe-cycle (PoE power cycling on ether6) and ap-channel (ap-01's channel) | built (the four new faults not yet run on gear) |
| vela-fault | wrong-mask, duplicate-address, dhcp-no-answer and wrong-gateway (2026-12-20) built | built |
| Fault deck | Cards with plant, symptom and reset | drafted 2026-12-18: [range pack](range-pack/project-09-game-day-network.md) |
| Game Day kit | On ep-10: a match server (UDP 7777), a scoreboard page (TCP 8088) and a stream ingest (TCP 5201). On ep-02 and ep-03: a player client that sends match traffic and reports latency, jitter and loss. On ep-01: a steady stream upload. On ep-04: crowd traffic. ep-10's target guard now allows TCP 8088 and UDP 7777 | built (gameday.play) |
| vela-zone | Moves an endpoint to 10.44.Z.<its number> with gateway 10.44.Z.1, and back to zone 0 with no gateway | built 2026-12-15 (not yet run on gear) |
| [Provision ops-01](../../setup/provision-ops-01.md) | The team's engineering and NOC seat: Debian 13 with Xfce, WinBox, Brave and Wireshark, at 10.44.0.91 | built 2026-12-15 (not yet run on gear) |
| [Provision sw-01](../../setup/provision-sw-01.md) | The stage switch: name, 10.44.0.2, ports labeled, settings saved | built 2026-12-15 (not yet run on gear) |
| Instructor packet | The game day incidents and the reference build, on the instructor site | written |

## Open questions for parallax

1. **Power fault.** Switching ap-01's PoE off and on is safe for the
   cAP ax, but it does drop the Wi-Fi for everyone. OK for this lab?
2. **Stage switch.** Use the second hEX S as sw-01 until a larger switch
   arrives, or keep the hEX S pair for routing work?
3. **ep-04.** It needs a fourth Pi 4GB kit (the three we have are ep-01
   to ep-03, and the fourth is sen-N1). Buy one, or use a student
   workstation on Wi-Fi?
4. **ops-01.** The spare HP G4 is the obvious box. OK to make it ops-01?
5. **Red cell.** Should a student team ever run sen-RT1 here (under
   supervision), or is it always range control in AP Networking?
6. **Router logs in Vela.** Do you want rsw-01's firewall log sent to
   vela-01, so dropped traffic shows on the dashboard? That is a new
   Vela data source.
