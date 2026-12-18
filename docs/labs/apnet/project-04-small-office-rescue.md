# Project 4: Small office rescue

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.
> Range control's cards, setup steps and resets: [range pack](range-pack/project-04-small-office-rescue.md).

Inspired by the College Board's AP Networking Scenario 2A ([course page](https://apcentral.collegeboard.org/courses/ap-networking/about)). The scenario itself stays with the College Board; this is our own hands-on version.

Rosa Vance, owner of **Glitch & Grind**, the gaming café in
[Kestrel Bay](../kestrel-bay.md), calls Tidewire: "The Internet is down!" Mr. Gary Pendergast, a Foundry Tech High teacher and Glitch & Grind regular, drinking coffee at the
counter, adds: "Mine too. I think it's the weather." It isn't down, not
for everyone, and **Kestrel Fiber**, the city's ISP, is fine. Your team gets it working, then discovers nobody ever
documented the network, so you build the documentation from the router's
own tables, including a device that was never on anyone's list. Finally
the café's whole game room goes down on a tournament night, with several faults at once,
and you restore it, write the incident report, and then design an
incident for the other crew to solve.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 21 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. When "the Internet is down" at home, what do you check first, and why that first?
2. What two addresses does every device on a network have, and what is each one for?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What do indicator lights, ping results and address settings each tell you about a network problem?
2. How are MAC and IPv4 addresses built, and which router tables tie an address to a device and a device to a port?
3. How do you restore several faults at once and report the incident so management understands it?

## Phases and day plan

| Phase | What it covers | Days |
|---|---|---|
| 1. [Missed connection](#phase-1-missed-connection) | Topic 2.1 | 5 |
| 2. [Map the shared network](#phase-2-map-the-shared-network) | Topic 2.2 | 8 |
| 3. [Computer lab disconnected](#phase-3-computer-lab-disconnected) | Unit project | 8 |

| Day | What happens |
|---|---|
| 1 | Phase 1: Part 0. Learn it: SOHO symptoms and quick fixes |
| 2 | Phase 1: Part 1. Read the healthy network |
| 3 | Phase 1: Part 2. Round one: crew A fixes, crew B watches |
| 4 | Phase 1: Part 3. Round two: crews swap, with and without AI |
| 5 | Phase 1: Part 4. The office's quick-fix card |
| 6 | Phase 2: Part 0. Learn it: hexadecimal and MAC addresses |
| 7 | Phase 2: Part 0, continued: IPv4 addresses, binary, masks and special ranges |
| 8 | Phase 2: Part 1. Collect the evidence |
| 9 | Phase 2: Part 2. Find the stranger and document |
| 10 | Phase 2: Part 3. Read every address |
| 11 | Phase 2: Part 4. Watch ARP and the switch learn |
| 12 | Phase 2: Part 5. Document with AI, safely |
| 13 | Phase 2: Phase check: the mission questions so far, and practice questions |
| 14 | Phase 3: Part 0. Learn it: incident reports and the unit's tools |
| 15 | Phase 3: Part 1. Triage |
| 16 | Phase 3: Part 2. Restore |
| 17 | Phase 3: Part 3. The incident report |
| 18 | Phase 3: Part 4. Crew swap: design an incident |
| 19 | Phase 3: Part 4, continued: run it and restore |
| 20 | Phase 3: Part 5. Second report, peer review, AI appendix |
| 21 | Phase 3: Present to management |

## Objectives this campaign meets

| Framework | Objectives |
|---|---|
| AP Networking | 2.1, 2.2 |
| CompTIA Network+ (N10-009) | 5.1, 5.2, 5.3, 5.5, 1.6, 1.7, 3.1, 3.4 |
| Cisco CCNA (200-301) | 1.10, 1.13, 2.3, 1.4, 4.3 |
| AI Education | NET-1 |

## Phase 1: Missed connection

Glitch & Grind's upstairs office calls: "The Internet is down." It isn't, not for
everyone. One desk has no link light, one computer has a strange
address, one is painfully slow, and the laptop drops off now and then.
Your team finds each cause from the evidence a small office network
gives you (lights, ping and address settings), fixes it with the
simplest safe change, and proves it's fixed.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| rsw-01 | **The office router**: its lights and its DHCP server | 10.44.0.1 |
| ep-01 | Office desktop (rsw-01 ether4) | 10.44.0.61 |
| ep-02 | Office desktop (sw-01 ether3) | 10.44.0.62 |
| ep-03 | **The DHCP desktop**: gets its address from the router for this lab (sw-01 ether4) | from the pool, .200 to .254 |
| ep-04 | Office laptop (Wi-Fi) | 10.44.0.64 |
| ops-01 | **Your seat**: ssh, WinBox (read only), Vela | 10.44.0.91 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench), TEST mode |
| ep-03 | Switched to DHCP with a link-local fallback, the way most laptops behave (vela-fault dhcp-no-answer, with the router's DHCP server on) |
| Faults | The round cards from the [range pack](range-pack/project-04-small-office-rescue.md); the fault tools **(vela-fault, rsw-fault)** |
| Speed test | iperf3 on the endpoints (built into vela-setup) |

Faults in the rounds: a cable pulled or moved to a dead port, a link
forced to 10 Mb/s with a big transfer running, the DHCP server turned
off, a network adapter turned off, the laptop moved to a weak-signal
spot. At the end, run each reset, set ep-03 back to its fixed address,
and check with vela-check and rsw-check.

### What you learn

- Likely **root causes** of a SOHO problem: hardware failure from the
  **lights**, congestion or failure from **ping** times and packet loss,
  wrong IP settings from **ip addr** (ipconfig on Windows).
- **APIPA** (169.254.x.x) means the device asked for an address and got
  no answer. **Loopback only** means the adapter is off.
- **Fixes**: swap the cable or port, go wired, pause big downloads or
  move closer when pings are over 100 ms or loss is over 1 to 2 percent,
  release and renew, enable the adapter. Then verify.

### Steps

#### Part 0. Learn it

Open Unit 2 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-2/) (topic 2.1). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes with an example from the bench:
  - indicator lights: link, activity, speed, and what "off" or "amber" means
  - ping: response time and packet loss, and the 100 ms and 1 to 2 percent rules of thumb
  - reading address settings: ip addr and ip route here, ipconfig and ipconfig /all on Windows
  - APIPA and loopback addresses
  - release and renew: ipconfig /release and /renew on Windows, and the Linux way on the range card
- **Practice together:** match eight symptom cards to their likely cause
  and first quick fix.

#### Part 1. Read the healthy network

1. **Lights.** Look at rsw-01 and sw-01. Write which ports have a link
   light, which blink, and what color each is. Match them to the
   [bench table](../../student-labs.md#the-ap-networking-bench).
2. **Addresses.** On each endpoint, from ops-01 over ssh, record the
   address, mask and gateway:

```
ip -br addr
ip route
```

   ep-03 got its address from the router. In WinBox (read only), find
   its lease under IP, DHCP Server, Leases.
3. **A healthy ping.** From each endpoint, ping the router twenty times
   and write the average time and the loss:

```
ping -c 20 10.44.0.1
```

   These are your normal numbers. Every round compares against them.

#### Part 2. Round one

4. **Range control plants three faults** from the round one card. Crew
   B gets the user cards and plays the users; crew A works the problems.
5. For each problem: write the symptom, check lights, then ping, then
   address settings, and write which evidence pointed to the cause.
   Pick the simplest safe fix, do it, and verify against your Part 1
   numbers.
6. **The strange address.** One device shows 169.254 something. Find out
   why from the router's side (is the DHCP server running? has it
   handed out leases?). After range control's fault is cleared, renew
   the address on ep-03 and show the new lease.

#### Part 3. Round two, with and without AI

7. **Swap.** Crew B works three new faults from the round two card;
   crew A plays the users.
8. **One crew member uses an approved AI tool** on one problem: give it
   the symptoms and the ping numbers, with placeholders for every
   address. Test its suggestions by hand. Everyone else works without AI.
   Compare times and wrong turns.

#### Part 4. The office's quick-fix card

9. **Write a one-page card** for the office: for each of the five
   problems you saw, the symptom a user notices, the first two checks
   anyone can do, and when to call the help desk.
10. **Test the card** on someone outside your crew: give them a symptom
    and see if the card gets them to the right first check.

### Evidence of learning

- The healthy baseline table from Part 1.
- The round logs: symptom, evidence, cause, fix, verification.
- The quick-fix card.
- The AI log.

Review version of this phase: [Missed connection](archive/lab-2-1-missed-connection.md).

## Phase 2: Map the shared network

Tidewire has taken over Glitch & Grind's network (the lab), and the
network documentation is missing. Before anyone can fix or upgrade
anything, you need to know **what is on the network, where it plugs in,
and what address it has**. You'll build that documentation from the
router's own tables and check it against what Vela sees. One device on
the network was not on anyone's list: find it.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| rsw-01 | **The office router**: its tables are your main evidence | 10.44.0.1 |
| sw-01 | **The back-room switch** on rsw-01 ether8 | 10.44.0.2 |
| ap-01 | **The office Wi-Fi** (SSID vela-lab) | 10.44.0.3 |
| ep-01 | An office computer (wired) | 10.44.0.61 |
| ep-04 | An office laptop (Wi-Fi) | 10.44.0.64 |
| sen-N1, vela-01 | The monitoring system | 10.44.0.21, 10.44.0.10 |
| ops-01 | **Your seat**: WinBox, read only, and Vela | 10.44.0.91 |
| adm-01 | Range control's console | 10.44.0.51 |
| ? | **The undocumented device**: range control plugs it in before class | ? |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench) runs in LIVE mode |
| ep-04 | Provisioned like ep-01 at 10.44.0.64 and joined to vela-lab |
| Read-only access | A read-only RouterOS user on rsw-01, sw-01 and ap-01 for the students **(to build: a "lab-read" user in the provisioning scripts)** |
| The undocumented device | Any provisioned device from the instructor packet, cabled to sw-01 ether4 without a label, powered on before students arrive |
| Labels | Port labels on rsw-01 covered with tape (the students rebuild them) |

At the end, unplug the undocumented device and peel off the tape.

### What you learn

- A network has **two maps**: the **physical** one (what plugs into
  which port) and the **logical** one (addresses and subnets).
- Where the evidence lives: the **ARP table** (address to MAC), the
  **MAC address table** (MAC to port), the **DHCP leases**, and
  **neighbor discovery** between network devices.
- A MAC address starts with the **maker's code** (OUI), so you can often
  tell what kind of device it is.
- Good documentation: device, role, address, MAC, port, how it connects.

### Steps

#### Part 0. Learn it

Open Unit 2 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-2/) (topic 2.2). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - Hexadecimal: base 16, and converting between decimal, binary and hex
  - MAC addresses: 48 bits, the maker's half (OUI) and the device half, and the ways they're written
  - The switch's MAC table (CAM table): how a switch learns which port a device is on
  - IPv4: 32 bits in four octets, the network part and the host part, and the subnet mask
  - Classful addressing (A, B, C) and the special ranges: private, public, APIPA (169.254) and loopback (127)
  - ARP: how a device finds the MAC address for an IP address on its own network
- **Practice together:**
  - Convert five MAC addresses from the bench to binary and back, and split each into its two halves.
  - Write 10.44.0.61 in binary, mark the network and host parts under a /24 mask, and say its class and whether it's private.
- **Briefing.** Answer the briefing questions on your own before Part 1.

#### Part 1. Collect the evidence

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

#### Part 2. Find the stranger and document

6. **The undocumented device.** One row has no name. Find out everything
   you can without touching it:
   - its port (Bridge, Hosts)
   - its maker, from the first half of its MAC address (Wireshark on
     ops-01 has the maker list: View, Name Resolution, or search the
     MAC on the IEEE's public OUI list later)
   - what it talks to, from Vela
   Write your best guess of what it is and whether it belongs. Then ask
   range control: were you right?
7. **Draw two diagrams.** A **physical** diagram (devices and the ports
   they plug into, cables and Wi-Fi) and a **logical** diagram (the
   subnet, each address, the gateway). Use role names.
8. **Write the documentation pack**: the device table, both diagrams,
   the port map (rebuild the labels the tape is hiding), and three
   things you would add to keep it current.
9. **Check it.** Swap packs with another team. Can they find ep-04's
   port and address from your pack alone in under a minute?

#### Part 3. Read every address

- For every IP address in your device table, write it in binary, mark
  the network and host parts under its mask, and label it private or
  public, and its class.
- **Find the special ones on the bench.** On ep-01, list its addresses:

```
ip -br addr
```

  Which one is loopback, and what is it for? Where on the bench might an
  APIPA (169.254) address appear, and what would it tell you?
- **Check each other.** Crew A writes five addresses for crew B to
  classify, and the other way around. Every miss gets a one-line
  correction in the team log.

#### Part 4. Watch ARP and the switch learn

- **ARP live.** On ep-01, empty the ARP cache, start a capture, and
  ping ep-02:

```
sudo ip neigh flush all
sudo tcpdump -n -e -i eth0 arp
```

  In a second window, ping 10.44.0.62 once. Find the request (who has
  it?) and the reply (I do, at this MAC). Which one was a broadcast?
- **The switch learns.** Open sw-01, Bridge, Hosts. Unplug ep-03 from
  sw-01 ether4, plug it into ether5 in place of ep-10 for a minute, and
  ping from it. How long until the table shows the
  new port? Put the cable back.
- Evidence: a screenshot of the request and reply, and the before and
  after rows of the MAC table.

#### Part 5. Document with AI, safely

- **Redact first.** Make a copy of your documentation pack with
  placeholders for every address, MAC address, device name and password
  (use the course's redaction checklist on the
  [course site](https://ap-networking.parallax-labs.org)).
- **Ask an approved AI tool** to suggest a clearer layout or what's
  missing. Paste only the redacted copy.
- **Check every line it gives back** against your evidence, then put the
  real values back by hand. Keep an AI log: what you asked, what it
  said, what you kept and why.
- Without AI: swap packs with the other crew and do the same review by
  hand. Compare the two reviews.

### Evidence of learning

- The evidence sheet with the router and access point tables.
- The documentation pack: device table, physical and logical diagrams,
  port map.
- The undocumented-device write-up.

Review version of this phase: [Map the shared network](archive/lab-2-2-map-the-shared-network.md).

## Phase 3: Computer lab disconnected

In the middle of a class, things go wrong: one computer can't reach
anything, another reaches some things but not others, the Wi-Fi laptop
dropped off, and the monitoring dashboard went quiet. You're the
technology support team. Restore service as fast as you safely can, then
write the incident report.

The faults are real, on real gear. Some need more than one fix. One
symptom looks like something it isn't.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| rsw-01 | The lab's router and switch | 10.44.0.1 |
| ap-01 | The lab's Wi-Fi (SSID vela-lab) | 10.44.0.3 |
| ep-01, ep-02 | Lab computers (wired) | 10.44.0.61, 10.44.0.62 |
| ep-04 | Lab laptop (Wi-Fi) | 10.44.0.64 |
| sen-N1, vela-01 | The monitoring system | 10.44.0.21, 10.44.0.10 |
| ops-01 | **Your support seat**: WinBox (full access), ssh, Vela | 10.44.0.91 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench) runs in LIVE mode, with ep-02 on sw-01 ether3 and ep-04 on vela-lab |
| Saved settings | rsw-01 and ap-01 each have a saved copy of their provisioned settings |
| Faults | Planted from the instructor packet: router faults with the lab fault script **(rsw-fault)**, endpoint faults with **(vela-fault)**, and any cable faults by hand. Each team's mix differs |
| User reports | The instructor packet's user-report cards, one per symptom |
| Access | A full-access RouterOS user for the team on rsw-01 and ap-01, removed after the lab |

At the end, restore rsw-01 and ap-01 from their saved settings, clear
the endpoint faults, re-seat any cables, and run every device's check
script to READY.

### What you learn

- **Work the method under pressure**: gather symptoms, scope the
  problem, test theories one at a time, fix, verify, document.
- **Read the clues**: link lights, a 169.254 address (no DHCP answer), a
  wrong subnet mask, two devices claiming one address, a port that's
  switched off, a cable in the wrong port.
- **Layer by layer**: is it the cable, the switch port, the address, or
  the service?
- **Two faults, one symptom**: fixing one cause doesn't mean you're done.

### Team roles

| Role | Owns |
|---|---|
| Incident lead | Priorities, the timeline, "who is doing what" |
| Diagnostics | Running the tests, reading the router |
| Documentation | The troubleshooting log and evidence |
| Verifier | Confirms each fix from the user's side; reviews any AI use |

### Steps

#### Part 0. Learn it

Open Unit 2 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-2/) (topic Unit 2 review). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - The parts of an incident report: timeline, symptoms, evidence, root causes, fixes, verification, recommendations
  - SOHO quick fixes and what each one proves: lights, cables, ping times and loss, address settings
  - The router's tables that tie users to devices and ports
  - Working with AI on a report: redacted inputs only, and every sentence checked
- **Practice together:**
  - Each crew member reteaches one part of Phase 1 or Phase 2 to the team in five minutes, with one bench example.
- **Briefing.** Answer the briefing questions on your own before Part 1.

#### Part 1. Triage

1. **Take the reports.** Read each user-report card. Write each symptom
   in the user's words, which device, and when.
2. **Scope it.** Which devices are affected, which are fine? What do the
   affected ones have in common (same port, same Wi-Fi, same service)?
   Rank the problems: what hurts the most people first.
3. **First look, no changes.** For each affected device, collect:

| Evidence | Where |
|---|---|
| Link light on the device and on rsw-01's port | Look at the hardware |
| Its address, mask and gateway | ip -br address on the device (ssh), or the device's screen |
| Can it reach the router? | ping -c 3 10.44.0.1 from the device |
| Port state, link speed, errors | WinBox: Interfaces, and Bridge, Ports |
| Who holds which address | WinBox: IP, ARP and IP, DHCP Server, Leases |
| Wi-Fi clients | ap-01 in WinBox: the Wi-Fi registration table |
| What the monitoring sees | Vela at http://10.44.0.10:8040 |

#### Part 2. Restore

4. **One theory, one test, one change.** For the top problem, write your
   theory, the test that would prove it, and the change you'll make.
   The incident lead approves; documentation logs it with the time.
5. **Verify from the user's side.** The verifier confirms the user's
   original complaint is gone, not just that a ping works.
6. **Repeat** for every problem. After each fix, recheck the devices you
   already fixed: one change can break another device.
7. **Watch for the decoy.** If a fix "should" work and doesn't, step
   back: is the symptom you're chasing really caused by what you think?

#### Part 3. The incident report

8. Write the **incident report**:
   - what each user reported and which devices it hit
   - the diagnostic data you gathered, with what each piece meant (link
     lights, ping results, addresses, router tables, Vela)
   - each root cause and the fix, with times
   - how you verified service was restored
   - recommendations so it doesn't happen again (labels, saved
     settings, monitoring alerts, change control)
9. **Optional AI collaboration appendix.** If the team uses an approved
   AI tool to organize notes or draft sections: redacted inputs only
   (placeholders for every address, MAC, device name and setting), the
   redaction check, what you kept, what you rejected and why.

#### Part 4. Crew swap: design an incident

- **Design.** Each crew picks three faults from the fault list on the
  [range pack](range-pack/project-04-small-office-rescue.md), at least one that needs two fixes and one whose
  symptom misleads. Write the user cards that describe each symptom the
  way a user would. Range control approves the plan and plants it with
  the fault tools.
- **Run it.** The designing crew plays the users and hands out the user
  cards. The other crew restores service using the same roles and steps
  as Parts 1 and 2. Then swap.

#### Part 5. Second report, peer review, AI appendix

- Write the second incident report.
- **Peer review**: the crew that designed the incident checks the report
  against what they planted, and marks anything the report got wrong or
  missed.
- **AI collaboration appendix**: if the crew used an approved AI tool,
  include the redacted inputs, what it produced, and what you changed.

### Evidence of learning

- The troubleshooting log with times, theories, tests and changes.
- The incident report.
- The AI collaboration appendix, if used.

Review version of this phase: [Computer lab disconnected](archive/project-2-computer-lab-disconnected.md).

## How you'll be scored

Your team's products are scored with these rubrics. Read them before you start; your teacher uses the same ones.

### Incident report

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Diagnosis and fix | Faults not found | Some faults fixed | Every fault found, fixed and logged | Every fault fixed, with the reason each fix worked |
| Evidence and verification | No data | Data collected but not explained | Data explained; every device proven working | Also shows why a misleading symptom was not the cause |
| Incident report | Missing parts | Most parts, unclear | All parts, clear for management | Clear, with recommendations tied to each cause |
| AI and network data | Shared secrets with AI | Avoided obvious secrets, shared internal details | All secrets kept out; redaction check shown | Wrote an AI-use guideline other teams could follow |
| Teamwork | No shared goals | Roles unclear | Shared goals, clear roles, work finished | Roles rotated well, team helped each other meet deadlines |

## Safety

- Faults are planted only by range control.
- Read-only access on rsw-01 and sw-01; the fixes are on the endpoints,
  cables and ports only, unless range control says otherwise.
- Read only. Nobody changes a setting on rsw-01 or ap-01 in this campaign.
- If AI is used to format the documentation, replace real addresses and
  MACs with placeholders first.
- One change at a time, logged. Never reset a device to factory settings
  to "make it work": that destroys the evidence and the device's role.
- Turn on WinBox **Safe Mode** before every router change.
- Nothing unredacted goes into an AI tool.

## Debrief

Answer on your own, with your evidence. Then reread your briefing answers.

1. For one fault, which piece of evidence (lights, ping, address) pointed to the cause first?
2. Explain the 169.254 address you saw: what did the device try, and what didn't happen?
3. You found each device's port by joining two tables. Which two, and which field did they share?
4. Pick one address from your documentation and show, in binary, whether it's on the same network as ep-01.
5. When your crew designed an incident, which fault was hardest for the other crew, and what did that teach you about how users describe problems?
6. Everything in this campaign was one flat network. When would that become a problem as the office grows?
7. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this campaign needs

| Tool | What it does | Status |
|---|---|---|
| vela-fault | Endpoint faults: dhcp-no-answer (ep-03 on DHCP), slow-link | built 2026-12-15 (not yet run on gear) |
| Adapter-off fault | Turns an endpoint's network adapter off and back on after a set time (range control can do it by hand on the device's screen until then) | **to build** |
| rsw-fault | Router faults: dhcp-off, port-off | built 2026-12-15 (not yet run on gear) |
| lab-read user | Read-only RouterOS sign-in | **to build** |
| Range pack | Round cards and user cards | drafted 2026-12-18: [range pack](range-pack/project-04-small-office-rescue.md) |
| [Provision ops-01](../../setup/provision-ops-01.md) | The team seat | built 2026-12-15 (not yet run on gear) |

## Open questions for parallax

1. **Windows practice.** The course names ipconfig. Should one endpoint
   be a Windows machine for this unit, or is the comparison on the
   Learn-it card enough?
2. **Fifth endpoint.** ep-04 needs a Pi 4GB kit we don't have yet. Until
   then, use a student workstation on classroom Wi-Fi?
3. **Full router access for students.** This lab needs it, with the
   saved settings as the safety net. OK for AP Networking students?
4. **Cable faults.** Swapping a cable into the wrong port is the most
   realistic fault. Fine to do by hand, or keep every fault scripted?
