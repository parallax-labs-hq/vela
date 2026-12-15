# Lab 4: Computer lab disconnected

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

Based on the College Board's **Scenario 2A · Computer Lab Disconnected**.
In the middle of a class, things go wrong: one computer can't reach
anything, another reaches some things but not others, the Wi-Fi laptop
dropped off, and the monitoring dashboard went quiet. You're the
technology support team. Restore service as fast as you safely can, then
write the incident report.

The faults are real, on real gear. Some need more than one fix. One
symptom looks like something it isn't.

Teams of 4, three class periods.

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. What does an address that starts with 169.254 tell you about a computer?
2. What happens when two devices on the same network have the same IP address?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What are the root causes of each outage, and what evidence proves each one?
2. Which layer (cable and port, address, or service) was each fault in, and how did that narrow the search?
3. How do you restore service quickly without making things worse?

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| rsw-01 | The lab's router and switch | 10.44.0.1 |
| ap-01 | The lab's Wi-Fi (SSID vela-lab) | 10.44.0.3 |
| ep-01, ep-02 | Lab computers (wired) | 10.44.0.61, 10.44.0.62 |
| ep-04 | Lab laptop (Wi-Fi) | 10.44.0.64 |
| sen-N1, vela-01 | The monitoring system | 10.44.0.21, 10.44.0.10 |
| ops-01 | **Your support seat**: WinBox (full access), ssh, Vela | 10.44.0.91 |

## Administrator: before class

| Item | Ready when |
|---|---|
| Station | The [reference station](../../setup/reference-station.md) with [classroom Wi-Fi](../../setup/classroom-wifi.md) runs in LIVE mode, and ep-02 and ep-04 are provisioned and connected (ep-02 on rsw-01 ether8 in place of sen-RT1, ep-04 on vela-lab) |
| Saved settings | rsw-01 and ap-01 each have a saved copy of their provisioned settings |
| Faults | Planted from the instructor packet: router faults with the lab fault script **(to build: rsw-fault)**, endpoint faults with **(to build: vela-fault)**, and any cable faults by hand. Each team's mix differs |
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

### Period 1. Triage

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

### Period 2. Restore

4. **One theory, one test, one change.** For the top problem, write your
   theory, the test that would prove it, and the change you'll make.
   The incident lead approves; documentation logs it with the time.
5. **Verify from the user's side.** The verifier confirms the user's
   original complaint is gone, not just that a ping works.
6. **Repeat** for every problem. After each fix, recheck the devices you
   already fixed: one change can break another device.
7. **Watch for the decoy.** If a fix "should" work and doesn't, step
   back: is the symptom you're chasing really caused by what you think?

### Period 3. The incident report

8. Write the **incident report**:
   - the user descriptions and which devices were affected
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
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| rsw-fault | RouterOS script that plants a named set of faults on rsw-01 or ap-01 and records what it changed | **to build** |
| vela-fault | Plants and clears endpoint faults (wrong mask, an address that duplicates another device's, DHCP switched on with no answer) | **to build** |
| Provision ops-01 | The team seat | **to build** |

## Open questions for parallax

1. **Full router access for students.** This lab needs it, with the
   saved settings as the safety net. OK for AP Networking students?
2. **Cable faults.** Swapping a cable into the wrong port is the most
   realistic fault. Fine to do by hand, or keep every fault scripted?
