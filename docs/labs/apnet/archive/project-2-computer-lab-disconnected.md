# Project 2: Computer lab disconnected

> **Archived 2026-12-15: review material.** Now part of [Project 4: Small office rescue](../project-04-small-office-rescue.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

Inspired by the College Board's AP Networking Scenario 2A ([course page](https://apcentral.collegeboard.org/courses/ap-networking/about)). The scenario itself stays with the College Board; this is our own hands-on version.
In the middle of a class, things go wrong: one computer can't reach
anything, another reaches some things but not others, the Wi-Fi laptop
dropped off, and the monitoring dashboard went quiet. You're the
technology support team. Restore service as fast as you safely can, then
write the incident report.

The faults are real, on real gear. Some need more than one fix. One
symptom looks like something it isn't.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 8 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. What does an address that starts with 169.254 tell you about a computer?
2. What happens when two devices on the same network have the same IP address?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What are the root causes of each outage, and what evidence proves each one?
2. Which layer (cable and port, address, or service) was each fault in, and how did that narrow the search?
3. How do you restore service quickly without making things worse?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: incident reports and the unit's tools |
| 2 | Part 1. Triage |
| 3 | Part 2. Restore |
| 4 | Part 3. The incident report |
| 5 | Part 4. Crew swap: design an incident |
| 6 | Part 4, continued: run it and restore |
| 7 | Part 5. Second report, peer review, AI appendix |
| 8 | Present to management; debrief |

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| rsw-01 | The lab's router and switch | 10.44.0.1 |
| ap-01 | The lab's Wi-Fi (SSID vela-lab) | 10.44.0.3 |
| ep-01, ep-02 | Lab computers (wired) | 10.44.0.61, 10.44.0.62 |
| ep-04 | Lab laptop (Wi-Fi) | 10.44.0.64 |
| sen-N1, vela-01 | The monitoring system | 10.44.0.21, 10.44.0.10 |
| ops-01 | **Your support seat**: WinBox (full access), ssh, Vela | 10.44.0.91 |

## Range control: before you start

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench) runs in LIVE mode, with ep-02 on sw-01 ether3 and ep-04 on vela-lab |
| Saved settings | rsw-01 and ap-01 each have a saved copy of their provisioned settings |
| Faults | Planted from the instructor packet: router faults with the lab fault script **(rsw-fault)**, endpoint faults with **(vela-fault)**, and any cable faults by hand. Each team's mix differs |
| User reports | The instructor packet's user-report cards, one per symptom |
| Access | A full-access RouterOS user for the team on rsw-01 and ap-01, removed after the lab |

At the end, restore rsw-01 and ap-01 from their saved settings, clear
the endpoint faults, re-seat any cables, and run every device's check
script to READY.

## What students learn

- **Work the method under pressure**: gather symptoms, scope the
  problem, test theories one at a time, fix, verify, document.
- **Read the clues**: link lights, a 169.254 address (no DHCP answer), a
  wrong subnet mask, two devices claiming one address, a port that's
  switched off, a cable in the wrong port.
- **Layer by layer**: is it the cable, the switch port, the address, or
  the service?
- **Two faults, one symptom**: fixing one cause doesn't mean you're done.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 2.1, 2.2 |
| CompTIA Network+ (N10-009) | 3.4, 5.1, 5.2, 5.3, 5.5 |
| Cisco CCNA (200-301) | 1.4, 1.10, 4.3 |

## Team roles

| Role | Owns |
|---|---|
| Incident lead | Priorities, the timeline, "who is doing what" |
| Diagnostics | Running the tests, reading the router |
| Documentation | The troubleshooting log and evidence |
| Verifier | Confirms each fix from the user's side; reviews any AI use |

## Steps

### Part 0. Learn it

Open Unit 2 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-2/) (topic Unit 2 review). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - The parts of an incident report: timeline, symptoms, evidence, root causes, fixes, verification, recommendations
  - SOHO quick fixes and what each one proves: lights, cables, ping times and loss, address settings
  - The router's tables that tie users to devices and ports
  - Working with AI on a report: redacted inputs only, and every sentence checked
- **Practice together:**
  - Each crew member reteaches one lab from this unit to the team in five minutes, with one bench example.
- **Briefing.** Answer the briefing questions on your own before Part 1.

### Part 1. Triage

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

### Part 2. Restore

4. **One theory, one test, one change.** For the top problem, write your
   theory, the test that would prove it, and the change you'll make.
   The incident lead approves; documentation logs it with the time.
5. **Verify from the user's side.** The verifier confirms the user's
   original complaint is gone, not just that a ping works.
6. **Repeat** for every problem. After each fix, recheck the devices you
   already fixed: one change can break another device.
7. **Watch for the decoy.** If a fix "should" work and doesn't, step
   back: is the symptom you're chasing really caused by what you think?

### Part 3. The incident report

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

### Part 4. Crew swap: design an incident

- **Design.** Each crew picks three faults from the fault list on the
  range pack (to build), at least one that needs two fixes and one whose
  symptom misleads. Write the user cards that describe each symptom the
  way a user would. Range control approves the plan and plants it with
  the fault tools.
- **Run it.** The designing crew plays the users and hands out the user
  cards. The other crew restores service using the same roles and steps
  as Parts 1 and 2. Then swap.

### Part 5. Second report, peer review, AI appendix

- Write the second incident report.
- **Peer review**: the crew that designed the incident checks the report
  against what they planted, and marks anything the report got wrong or
  missed.
- **AI collaboration appendix**: if the crew used an approved AI tool,
  include the redacted inputs, what it produced, and what you changed.

## Evidence of learning

- The troubleshooting log with times, theories, tests and changes.
- The incident report.
- The AI collaboration appendix, if used.

## Safety

- One change at a time, logged. Never reset a device to factory settings
  to "make it work": that destroys the evidence and the device's role.
- Turn on WinBox **Safe Mode** before every router change.
- Nothing unredacted goes into an AI tool.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Which symptom misled the team first, and what evidence finally
   pointed to the real cause?
2. Pick one fault and place it in a layer: the cable and port, the
   address, or the service. How did knowing the layer narrow your
   search?
3. Where did "one change at a time" save you, or where did breaking it
   cost you time?
4. Your documentation pack from mapping the network was a tool today.
   What was missing from it that would have saved the most time?
5. Several of today's faults would have been obvious on a dashboard
   that alerts the moment a port drops or an address is claimed twice.
   What should the network watch for automatically, so the next outage
   is caught before a user calls?
6. When your crew designed an incident, which fault was hardest for the other crew, and what did that teach you about how users describe problems?
7. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| rsw-fault | RouterOS script that plants a named set of faults on rsw-01 or ap-01 and records what it changed | built 2026-12-15 (not yet run on gear) |
| vela-fault | Plants and clears endpoint faults (wrong mask, an address that duplicates another device's, DHCP switched on with no answer) | built 2026-12-15 (not yet run on gear) |
| [Provision ops-01](../../../setup/provision-ops-01.md) | The team seat | built 2026-12-15 (not yet run on gear) |

## Open questions for parallax

1. **Full router access for students.** This lab needs it, with the
   saved settings as the safety net. OK for AP Networking students?
2. **Cable faults.** Swapping a cable into the wrong port is the most
   realistic fault. Fine to do by hand, or keep every fault scripted?
