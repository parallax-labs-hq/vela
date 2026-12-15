# Lab 4.6: Built to last

> **Archived 2026-12-15: review material.** Now part of [Project 11: Branch office](../project-11-branch-office.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

The organization's leaders ask two questions about the network's
future: "Will we run out of addresses?" and "What happens when
something breaks at the worst moment?" Your team turns on the next
version of addressing alongside the current one, rehearses rebuilding a
router from its backup against the clock, sets up an alert that fires
before users call, and writes the plan for growth, including the AI
service the school wants to add.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 4
(see the day plan). **Range control:** the instructor, or a crew the
instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. An IPv4 address has 32 bits. Roughly how many addresses is that, and is it enough for every device on Earth?
2. If the router died right now, how long would it take to get the network back?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. How does IPv6 write addresses, and why do modern networks need it?
2. Which changes make a network more reliable and available, and how do you prove one works?
3. What does the network need before an AI service is added?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it; Part 1. IPv6 beside IPv4 |
| 2 | Part 2. The restore drill; Part 3. An alert before the call |
| 3 | Part 4. The reliability and growth plan |
| 4 | Part 5. Crews review each other's plans; debrief |

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| rsw-01 | **The router**: adds IPv6 to the lab network | 10.44.0.1; 2001:db8:44::1 |
| ep-01, ep-02, ep-10 | Endpoints that pick up IPv6 addresses | 10.44.0.61, .62, .70 |
| rtr-02 | **The router you rebuild** in the restore drill | 10.44.10.1 |
| ops-01 | **Your seat**: WinBox, ssh, Wireshark, Vela | 10.44.0.91 |

## Range control: before you start

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench), TEST mode |
| IPv6 | The lab profile adds a documentation IPv6 network (2001:db8:44::/64) to rsw-01 with router advertisements on **(to build: rsw-lab net-4-6)** |
| rtr-02 | Its provisioned export saved on ops-01; unplugged from the bench |
| Access | The crew may reset and restore rtr-02, and add one Netwatch entry on rsw-01 |

At the end, reset the IPv6 profile, remove the Netwatch entry, check
rtr-02 against its export, and run the check scripts.

## What students learn

- **IPv6**: 128-bit addresses in eight groups of four hex digits
  (hextets), rules for shortening them, a huge address space, and
  simpler headers and routing.
- **Reliability and availability**: redundancy (backup power, backup
  links and devices), monitoring and alerting, security controls, and
  documented updates and patches.
- **Planning for an AI service** on a school network, in the cloud or
  local.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 4.6 |
| CompTIA Network+ (N10-009) | 1.7, 3.2, 3.3 |
| Cisco CCNA (200-301) | 1.8, 1.9 |
| AI Education | NET-6 |

## Steps

### Part 0. Learn it

Open Unit 4 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-4/) (topic 4.6). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes:
  - IPv6 hextets and the two shortening rules
  - why IPv4 ran out, and what IPv6's simpler header changes
  - redundancy: power, links, devices
  - monitoring and alerting, and documented updates
  - what a cloud AI and a local AI each need from a school network
- **Practice together:** shorten five IPv6 addresses from the range card
  and expand five shortened ones back to full length.

### Part 1. IPv6 beside IPv4

1. **Look before.** On ep-01, list its addresses:

```
ip -br addr
```

   Which IPv6 address does it already have (starting with fe80)? What is
   it for?
2. **Range control turns on the lab IPv6 network.** Wait a minute and
   list again. Which new address appeared, and how did ep-01 get it
   without DHCP? (Look at IP, IPv6, ND on rsw-01 in WinBox.)
3. **Use it.** Ping ep-02's IPv6 address from ep-01:

```
ping -6 -c 4 <ep-02's 2001:db8:44 address>
```

4. **Compare the headers.** Capture an IPv4 ping and an IPv6 ping on
   ep-02 and open both in Wireshark. Count the fields in each header.
   Which IPv4 fields are gone in IPv6?
5. **Count it.** Write how many addresses one /64 network holds, as a
   power of two, and compare with all of IPv4.

### Part 2. The restore drill

6. **Predict** how long it would take to rebuild rtr-02 from its backup.
7. **The drill.** One crew resets rtr-02 to a blank state (range card has
   the one-line reset); the other crew restores it from its saved export
   with a timer running. Verify it matches the export.
8. **Swap** and try to beat the time. What slowed you down? What would
   make it faster in a real outage (labels, a printed procedure, a
   spare unit)?

### Part 3. An alert before the call

9. **Set up a watch** on rsw-01: a Netwatch entry that checks the store
   (10.44.0.70) every ten seconds and writes a log line when it goes
   down and comes back.
10. **Test it.** Range control stops the store for one minute. How long
    until your log line appeared? Would that have beaten a user's call?

### Part 4. The reliability and growth plan

11. **Write the plan** for the organization:
    - addressing: when and how to add IPv6 alongside IPv4
    - redundancy: which single failures your bench can't survive today,
      and the fix for each (a UPS, a second link, a spare router)
    - monitoring and alerting: what you'd watch and who gets told
    - updates and patches: how they're scheduled and recorded
    - the AI service: for a school adding an AI tutor for every
      student, the bandwidth, server and security needs of a cloud
      option and a local option, and your recommendation

### Part 5. Crews review each other's plans

12. **Swap plans.** Each crew plays the leadership team: three questions
    and the one change they'd fund first. Authors answer in writing.

## Evidence of learning

- The IPv6 notes, header comparison and address count.
- The restore drill times and what slowed you down.
- The Netwatch log lines.
- The plan, with the other crew's questions and your answers.

## Safety

- IPv6 uses the documentation range in the closed lab only.
- Only rtr-02 is reset; rsw-01 gets one Netwatch entry and nothing else.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Write one of your IPv6 addresses in full and shortened, and explain how ep-01 got it.
2. Which reliability change would you fund first, and what did your drill or alert prove about it?
3. Cloud or local AI tutor: what did each need from the network, and which did you choose?
4. In Lab 4.4 you measured an outage when a link failed. How would today's alert have changed that story?
5. Everyone who keeps this network running in a real organization has a job title. Which of today's tasks do you think AI tools will take over first, and which will stay with people?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| rsw-lab net-4-6 | Adds and removes the lab IPv6 network on rsw-01 | **to build** |
| rtr-02 export | The saved provisioned settings | built ([Provision rtr-02](../../../setup/provision-rtr-02.md)) |

## Open questions for parallax

1. **IPv6 prefix.** The repo's data rules use 2001:db8::/32 for examples,
   so the lab uses 2001:db8:44::/64. A real private network would use a
   unique local prefix (fd00::/8 with a random part). Keep the
   documentation prefix for the lab?
