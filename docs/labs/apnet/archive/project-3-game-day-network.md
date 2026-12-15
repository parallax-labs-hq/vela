# Project 3: Game Day network (capstone)

> **Archived 2026-12-15: review material.** Now part of [Project 9: Game Day network (capstone)](../project-09-game-day-network.md).

> **Status: DRAFT for review (2026-12-15).** AP Networking capstone.
> Written first so the full box list is visible while devices are
> provisioned. Items marked **(to build)** are tools or guides that do
> not exist yet; they are listed under "Tools this lab needs". Open
> questions are at the end.

Inspired by the College Board's AP Networking Scenario 3A ([course page](https://apcentral.collegeboard.org/courses/ap-networking/about)). The scenario itself stays with the College Board; this is our own hands-on version.
In the course scenario, teams write a design document. In this lab they
**build the event network for real**, on the lab gear, then run it as the
event's network operations center (NOC) while a live tournament plays on
it. Every box in the lab has a job on game day.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 10 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## The event

Your school is hosting a regional esports tournament. Two player
stations compete on stage, the judges' desk keeps the official score and
pushes the livestream, the event staff run the floor on tablets,
spectators use guest Wi-Fi, and the merch table sells shirts from a web
store. If the players' connection stutters, a match can be lost on lag.
If the stream drops, the online audience leaves. If a spectator can reach
the scoreboard, the results can't be trusted.

Your team is the event's network crew. You plan the network, build it,
prove it works, and then watch it from the NOC while the match runs.

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. What is a VLAN, and what does a firewall rule between two VLANs control?
2. Why does lag ruin an online match even when the download speed is high?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. Does your built network match your plan, and what did building it teach you that planning didn't?
2. Can every user group reach only what it needs, and how do you prove it?
3. Does the match stay playable when the crowd is busy, and what keeps it that way?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: the unit, retaught |
| 2 | Part 1. Requirements and design |
| 3 | Part 2. Build the zones on the wire |
| 4 | Part 3. Move the devices and light the Wi-Fi |
| 5 | Part 4. Rules, limits and the sensor |
| 6 | Part 5. Game day |
| 7 | Part 6. Game day 2: crews swap the NOC and the injects |
| 8 | Part 7. The event network document and design review |
| 9 | Part 8. After-action and reset |
| 10 | Debrief, then the unit's practice questions |

## Every box and its job on game day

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
| ep-10 | **Event server**: match server, scoreboard, stream ingest and the merch store (Parallax Supply Co.) | 2 | 10.44.2.70 | sw-01 ether5 |
| sen-RT1 | **Red cell**: run by range control only, on game day | 1, when it appears | (range control's choice) | (a player port) |
| adm-01 | **Range control's console**; never part of the exercise | 0 | 10.44.0.51 | rsw-01 ether2 |

Spectators' devices are simulated: ep-04 joins the guest network and
the Game Day kit makes crowd traffic from it **(to build)**.

### Zones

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

### How it fits together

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

## Range control: before you start

Students never do these steps. Everything here starts from devices
already provisioned with their guides and checked to **READY**.

| Item | Ready when |
|---|---|
| Provisioned devices | rsw-01, ap-01, vela-01, sen-N1 (with its capture adapter), adm-01, ep-01 to ep-03, ep-10 and sen-RT1 each pass their check script; ep-04 (a fourth Pi 4GB kit, provisioned like ep-01) and ops-01 ([Provision ops-01](../../../setup/provision-ops-01.md)) too |
| sw-01 | Provisioned as a plain stage switch at 10.44.0.2 ([Provision sw-01](../../../setup/provision-sw-01.md)). Today we use the second MikroTik hEX S; see "Choosing the hardware" |
| Saved settings | rsw-01, sw-01 and ap-01 each have a saved copy of their provisioned settings (the provisioning guides' last step), so they can be put back after the lab |
| Station | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench) works end to end in LIVE mode: the reference station with classroom Wi-Fi, sw-01 on ether8, and the sensor copying ether6 and ether8 |
| Game Day kit | Installed on ep-10, ep-01 to ep-04 **(to build)** |
| Authorization | LIVE mode: the school administrator sign-off and each student's acceptable-use agreement are on file ([classroom use](../../../classroom-use.md)). sen-RT1 runs only from adm-01's instructions, inside the closed lab |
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
settings, and run the zone reset on each endpoint **(to build:
vela-zone 0)**, which puts its lab address back to zone 0 with no
gateway. Then run each device's check script to READY. The station is
then ready for any other lab.

</details>

## What students learn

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

## Objectives this lab meets

Draft tags, kept in [labs.json](../../labs.json):

| Framework | Objectives |
|---|---|
| AP Networking | 3.1, 3.2, 3.3, 3.4, 3.5, 3.6, 4.5 |
| CompTIA Network+ (N10-009) | 1.6, 1.7, 2.2, 2.3, 4.3, 5.4 |
| Cisco CCNA (200-301) | 1.6, 2.1, 2.2, 5.6 |
| AP Cybersecurity | 3.3 |

## Roles

Assign them in Part 1 and keep them to the end. Everyone does a shift at
the NOC seat on game day.

| Role | Owns |
|---|---|
| Network lead | The design, the design review, sign-off on every change |
| Switching and Wi-Fi | sw-01, ap-01, VLANs and SSIDs |
| Routing and security | rsw-01: zone gateways, DHCP for guests, firewall rules, guest limits |
| NOC analyst | Vela, the sensor's placement, the game day log |
| Documentation | The event network document, the change log, the as-built diagram |

## Steps

### Part 0. Learn it

Open Unit 3 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-3/) (topic Unit 3 review). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - Planning: endpoints and connections for each user group
  - Switching, topologies and segmentation methods
  - Addressing, DHCP pools and the guest network
  - Subnets and VLANs, with least privilege
  - Firewall rules between zones
  - Document, diagnose, fix
- **Practice together:**
  - Each crew member reteaches one lab from this unit to the team in five minutes, with one bench example.
- **Briefing.** Answer the briefing questions on your own before Part 1.

### Part 1. Requirements and design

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
   | Merch store, Parallax Supply Co. | ep-10 | TCP 3000 |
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

### Part 2. Build the zones on the wire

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

### Part 3. Move the devices and light the Wi-Fi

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

### Part 4. Rules, limits and the sensor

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
18. **Dress rehearsal.** Start the Game Day kit **(to build)**: the
    match runs between ep-02 and ep-03 through ep-10, ep-01 pushes the
    stream, and ep-04 on guest Wi-Fi makes crowd traffic. Watch the
    players' **latency, jitter and loss** on the scoreboard and in Vela.
19. **Guest limit.** Add a bandwidth limit for the guest zone on rsw-01
    (a simple queue) so the crowd can't starve the match or the stream.
    Rerun the rehearsal and compare the numbers.
20. **Checkpoint C:** the dress rehearsal holds the match under your
    latency target with the crowd running. Export each device's
    settings for your as-built record (remove passwords first).

### Part 5. Game day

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

### Part 6. Game day 2: crews swap the NOC and the injects

- **Crew A runs the NOC; crew B runs the injects.** Crew B picks four
  incidents from the inject list on the range pack (to build) that don't
  need sen-RT1: for example a pulled uplink, a spare home router plugged
  into a player port as a rogue access point, a rule moved above another,
  a guest flooding downloads. Range control approves and times them.
- The NOC crew handles each one exactly as on game day and keeps the NOC
  log. Then swap for a second match.

### Part 7. The event network document and design review

- Finish the event network document (below).
- **Design review.** Present it to range control and the other crew as
  the event director's team. Expect questions like "what fails if sw-01
  dies?" and "how many more guests can you take?" Log each question and
  your answer.

### Part 8. After-action and reset

24. Update the **event network document** with anything the design
    review changed, and check the as-built diagram matches the gear.
25. **After-action review:** for each incident (both game days), what happened, how long
    until you noticed, how long until it was fixed, and what you would
    change in the design.
26. Help range control put the station back (see "Putting it back").

## Evidence of learning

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

## Safety and authorization

- Everything stays on the closed lab network. No device in this lab
  joins the school network or the internet.
- Only range control runs sen-RT1. Students never touch it.
- Exports and screenshots stay on the station: no passwords or Wi-Fi
  keys in documents (remove them before saving an export).

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Which design decision from Part 1 did you change once you built it,
   and what did the build show you that the plan didn't?
2. A spectator could have reached the scoreboard if one rule were
   missing or out of order. Which rule was it, and where did it sit in
   your list?
3. The guest limit protected the match. In your own words, why does
   lag hurt a live match more than it hurts a download?
4. Name the sensor's blind spot in your design. Was it acceptable for
   this event? What would you change at a bigger event?
5. Look back at the sluggish endpoint and the disconnected lab: which
   habit from those labs helped most on game day, and which one did
   you skip under pressure?
6. On game day the red cell was one surprise among several, and your
   job was to keep the event running. Imagine the attacker is the main
   event and your job is to find out exactly what they did and stop
   them. What would you need from Vela that you didn't use today?
7. In game day 2, which inject did the NOC catch fastest, and what in your design made it easy to see?
8. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| Game Day kit | On ep-10: a match server (UDP 7777), a scoreboard page (TCP 8088) and a stream ingest (TCP 5201). On ep-02 and ep-03: a player client that sends match traffic and reports latency, jitter and loss. On ep-01: a steady stream upload. On ep-04: crowd traffic. Needs ep-10's target guard to allow the three new ports | **to build** |
| vela-zone | Moves an endpoint to 10.44.Z.<its number> with gateway 10.44.Z.1, and back to zone 0 with no gateway | built 2026-12-15 (not yet run on gear) |
| [Provision ops-01](../../../setup/provision-ops-01.md) | The team's engineering and NOC seat: Debian 13 with Xfce, WinBox, Brave and Wireshark, at 10.44.0.91 | built 2026-12-15 (not yet run on gear) |
| [Provision sw-01](../../../setup/provision-sw-01.md) | The stage switch: name, 10.44.0.2, ports labeled, settings saved | built 2026-12-15 (not yet run on gear) |
| Instructor packet | The game day incidents and the reference build, on the instructor site | written |

## Open questions for parallax

1. **Stage switch.** Use the second hEX S as sw-01 until a larger switch
   arrives, or keep the hEX S pair for routing work?
2. **ep-04.** It needs a fourth Pi 4GB kit (the three we have are ep-01
   to ep-03, and the fourth is sen-N1). Buy one, or use a student
   workstation on Wi-Fi?
3. **ops-01.** The spare HP G4 is the obvious box. OK to make it ops-01?
4. **Red cell.** Should a student team ever run sen-RT1 here (under
   supervision), or is it always range control in AP Networking?
5. **Router logs in Vela.** Do you want rsw-01's firewall log sent to
   vela-01, so dropped traffic shows on the dashboard? That is a new
   Vela data source.
