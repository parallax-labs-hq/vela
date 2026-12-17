# Lab 3.6: Swap and fix

> **Archived 2026-12-15: review material.** Now part of [Campaign 9: Game Day network (capstone)](../project-09-game-day-network.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

The office network now has zones and firewall rules, and it has started
to misbehave in ways a flat network never did. Your team documents the
network as it really is, then the two crews take turns breaking it for
each other with the problems a segmented network really has: an empty
address pool, a wrong gateway, a rule in the wrong order, a crowded Wi-Fi
channel, power that comes and goes. Find each one from the evidence, fix
it with the right change, and prove it.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 5
(see the day plan). **Range control:** the instructor, or a crew the
instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. Why is a problem harder to find on a network with several zones than on one flat network?
2. What could cause a device to work for an hour, drop off, and come back?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What does good documentation of a segmented network show, and how does it speed up a fix?
2. Which evidence points to each common cause: DHCP, gateway or mask, firewall rules, Wi-Fi, power?
3. Which fix matches each cause, and how do you prove it worked?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it; Part 1. Document the network as built |
| 2 | Part 2. Round one: crew B plants, crew A fixes |
| 3 | Part 2, continued: finish round one and review |
| 4 | Part 3. Round two: crews swap |
| 5 | Part 4. Update the documents; debrief |

## Devices

The network from Lab 3.5: zones 0, 1 and 2 on rsw-01 and sw-01, with the
firewall rules between them.

| Device | Job in this lab | Zone | Address |
|---|---|---|---|
| rsw-01 | **Router and firewall** | all | 10.44.0.1, 10.44.1.1, 10.44.2.1 |
| sw-01 | Second switch | 0 | 10.44.0.2 |
| ap-01 | Wi-Fi (powered by rsw-01 ether6) | 0 | 10.44.0.3 |
| ep-01, ep-02 | Staff computers | 1 | 10.44.1.61, .62 |
| ep-03 | **A DHCP computer** in zone 1 | 1 | from the zone 1 pool |
| ep-04 | Laptop on Wi-Fi | 0 | 10.44.0.64 |
| ep-10 | Server | 2 | 10.44.2.70 |
| ops-01 | **Your seat**: WinBox, ssh, Vela | 0 | 10.44.0.91 |

## Range control: before you start

| Item | Ready when |
|---|---|
| Zones | The Lab 3.5 build, from the lab profile **(to build: rsw-lab net-3-5)**, with a zone 1 DHCP pool |
| ep-03 | On DHCP in zone 1 (vela-fault dhcp-no-answer, with the zone 1 DHCP server on) |
| Fault deck | The lab's fault cards (range pack, to build), each with how to plant it, the symptom card and the reset |
| Practice router | For the crowded-channel fault: set to the same channel as ap-01, near it, connected to nothing |
| Access | The fixing crew has full WinBox access with Safe Mode, and logs every change |

The deck: a zone pool shrunk to addresses that are all leased, a wrong
gateway or mask on a static device, a deny rule moved above an allow
rule, ap-01 forced onto the practice router's channel, ap-01's power
switched off and on every few minutes (rsw-01 PoE). At the end, reset
the lab profile, restore ap-01's channel and power, and run rsw-check.

## What students learn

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

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 3.6 |
| CompTIA Network+ (N10-009) | 5.1, 5.3, 5.4 |
| Cisco CCNA (200-301) | 1.13, 4.3 |
| AI Education | NET-1 |

## Steps

### Part 0. Learn it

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

### Part 1. Document the network as built

1. **Collect it** from the gear, not from memory: rsw-01's VLANs,
   addresses, DHCP pools and firewall rules; sw-01's ports and VLANs;
   each endpoint's address, mask and gateway.
2. **Draw it**: one physical diagram (ports and cables) and one logical
   diagram (zones, subnets, the gateway in each, static devices
   marked). Use role names everywhere.
3. **The rules table**: each firewall rule in order, in plain words.
4. **Normal numbers.** From one device per zone, ping every other zone's
   gateway and record the times. These are your baseline.

### Part 2. Round one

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

### Part 3. Round two

9. **Swap.** Crew A picks three different faults; crew B fixes.
10. **Optional, with an approved AI tool**: one fixer gives an AI the
    symptoms with placeholders for every address and compares its
    suggestions with the evidence.

### Part 4. Update the documents

11. **Fix the documents.** Anything the rounds proved wrong or missing in
    your Part 1 documents gets corrected. Add a "known issues" list with
    a prevention for each cause you saw (for example a bigger pool,
    rule order comments, a channel plan, a UPS).

## Evidence of learning

- The diagrams and rules table, before and after.
- The round logs: symptom, evidence, cause, fix, proof.
- The review notes and the known-issues list.

## Safety

- Faults are planted only by range control, only from the deck.
- Safe Mode on for every change; log every change.
- The practice router stays connected to nothing.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Which part of your documents saved the most time in a round, and which part was missing when you needed it?
2. Pick two faults with similar symptoms. Which evidence told them apart?
3. For the power fault, what did you change in the lab, and what would you change in a real building?
4. In Lab 2.1 you fixed problems on one flat network. Which steps of your process were the same this time, and which were new?
5. Some of these faults made a service unavailable for minutes. Who in a real organization would that hurt most, and what might it cost?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| rsw-lab net-3-5 | Builds the zones and rules, and resets them | **to build** |
| rsw-fault | Built: port-off, dhcp-off, wifi-off. Still needed: a shrunken pool, a rule moved up, PoE power cycling on ether6, ap-01's channel | partly built; the four new faults are **to build** |
| vela-fault | wrong-mask, duplicate-address, dhcp-no-answer built; a wrong-gateway fault is **to build** | partly built |
| Fault deck | Cards with plant, symptom and reset | **to build** (range pack) |

## Open questions for parallax

1. **Power fault.** Switching ap-01's PoE off and on is safe for the
   cAP ax, but it does drop the Wi-Fi for everyone. OK for this lab?
