# Lab 1.1: The sluggish endpoint

> **Archived 2026-12-15: review material.** Now part of [Project 2: Help desk](../project-02-help-desk.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

Inspired by the College Board's AP Networking Scenario 1A ([course page](https://apcentral.collegeboard.org/courses/ap-networking/about)). The scenario itself stays with the College Board; this is our own hands-on version. A help desk ticket says ep-01 is "really slow": pages crawl,
copies take forever. Your team is the help desk. Find the root cause
with evidence, fix it, prove it's fixed, and write the walkthrough that
teaches the next technician your process.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 5 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. When a computer feels slow, what are three different things that could be causing it?
2. What's the difference between "the computer is slow" and "the network is slow"? How could you tell them apart?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What is making ep-01 slow, and what evidence proves it?
2. How do you know your fix worked, and that nothing else is still wrong?
3. What process would you teach a new technician so they find the cause without guessing?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: the troubleshooting process |
| 2 | Part 1. Investigate |
| 3 | Part 2. Fix, verify, document |
| 4 | Part 3. Swap: with and without AI |
| 5 | Debrief, then the unit's practice questions |

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| ep-01 | **The sluggish device**: range control has planted one or more problems on it | 10.44.0.61 |
| ops-01 | **Your help desk seat**: you work on ep-01 from here, over ssh | 10.44.0.91 |
| ep-10 | **Speed test server**: the known-good machine you measure against | 10.44.0.70 |
| rsw-01 | The lab network | 10.44.0.1 |
| vela-01 | The Vela dashboard, for the network side of the story | 10.44.0.10 |

## Range control: before you start

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench) runs in LIVE mode (ep-10 on sw-01 ether5) |
| ops-01 | Provisioned, at 10.44.0.91 ([Provision ops-01](../../../setup/provision-ops-01.md)) |
| Speed test server | iperf3 answers on ep-10, TCP 5201, and the iperf3 client is on ep-01 (built into vela-setup) |
| The planted problems | Set on ep-01 from the instructor packet with the fault tool **(vela-fault)**. Each team gets its own mix |
| Accounts | Each team has the lab account for ep-01 **(see open question 1)** |
| Authorization | School administrator sign-off and acceptable-use agreements on file ([classroom use](../../../classroom-use.md)) |

At the end, clear every planted problem with the fault tool and run
sudo vela-check on ep-01 to READY.

## What students learn

- A **structured troubleshooting process**: identify the problem, form
  a theory, test it, plan and carry out the fix, verify, document.
- **Baselines**: "slow" means nothing until you compare it to a
  known-good number.
- Where slowness comes from: **CPU, memory, storage, heat, the network
  link**, or more than one at once.
- **Change one thing at a time**, and log it.

## Objectives this lab meets

Draft tags, kept in [labs.json](../../labs.json):

| Framework | Objectives |
|---|---|
| AP Networking | 1.1, 1.1.B, 1.2 |
| CompTIA Network+ (N10-009) | 5.1, 5.2, 5.4, 5.5 |
| Cisco CCNA (200-301) | 1.4, 1.10 |

## Steps

### Part 0. Learn it

Open Unit 1 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-1/) (topic 1.1). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - The process: gather information, try quick well-known fixes, form a theory with diagnostic tools, rank and test fixes (simple and nondisruptive first), fix, verify, document
  - CPU and memory: when sustained use above 80 to 90 percent means trouble, and how top and free show it
  - Storage: why less than 10 percent free slows a device, and how df shows it
  - Connection and heat: weak Wi-Fi, a slow link, overheating, and the tools that show each
  - Verify: what proof that a fix worked looks like, from the user's side
- **Practice together:**
  - Sort the symptom cards from the range pack (to build) into likely causes, and say which tool would prove each one.
  - Write the seven steps of the process on one card each and put them in order without notes.
- **Briefing.** Answer the briefing questions on your own before Part 1.

### Part 1. Investigate

1. **Read the ticket.** Write down the user's exact words and what
   "slow" could mean. Start your troubleshooting log: time, what you
   checked, what you saw, what it means.
2. **Get a baseline.** From ops-01, measure the speed test server
   itself:

```
ping -c 10 10.44.0.70
```

   Write down the average round-trip time. This is your known-good
   number.
3. **Measure the sluggish device.** Sign in to ep-01:

```
ssh 10.44.0.61
```

   Then run the same ping from ep-01 and a speed test to ep-10:

```
ping -c 10 10.44.0.70
iperf3 -c 10.44.0.70
```

4. **Check the device's resources**, one at a time, and log each
   reading:

| What | Command | What to look at |
|---|---|---|
| CPU and processes | top (press q to quit) | The load average and the process at the top of the list |
| Memory | free -h | "available" memory |
| Storage | df -h | Use% of the main disk (/) |
| Heat | vcgencmd measure_temp | The temperature, and throttled=0x0 from vcgencmd get_throttled |
| The network link | ethtool eth0 | Speed and Duplex: a gigabit link should say 1000Mb/s and Full |
| Link errors | ip -s link show eth0 | RX and TX errors and drops |

5. **Check the network side** in Vela at http://10.44.0.10:8040 in Brave.
   Find ep-01 in the top talkers or the event stream. Is ep-01 sending
   anything you didn't expect?
6. **Form your theories.** List every possible cause your evidence
   supports, ranked from most to least likely. Be ready for more than
   one problem.

### Part 2. Fix, verify, document

7. **Test your top theory** with the smallest change that proves or
   disproves it. Log it. Common fixes (use only the ones your evidence
   points to):
   - stop a runaway process: find its number in top, then sudo kill with
     that number
   - free disk space: find what filled it with sudo du -sh /var/log/*
   - put the link back to automatic speed: sudo ethtool -s eth0 autoneg on
8. **Verify.** Rerun every measurement from steps 3 and 4. Compare with
   your baseline. If anything is still off, go back to step 6.
9. **Prevent it.** Write one tip that would stop this problem coming
   back, and one security improvement you recommend for ep-01.
10. **Walkthrough.** Make a 3 to 5 minute walkthrough (narrated screen
    recording or annotated slides) that teaches another technician your
    process, using your log and your before-and-after numbers.

### Part 3. Swap: with and without AI

- **New faults.** Range control plants a fresh fault card on ep-01 for
  crew A and on ep-02 (sw-01 ether3) for crew B. Neither crew knows which.
- **Crew A works without AI**: the process and the tools from Part 1 only.
- **Crew B works with an approved AI tool**: give it the symptoms only,
  with no addresses or names, and test every suggestion by hand before
  you act on it. Log each suggestion as kept, tested and wrong, or not
  tested.
- **Swap methods** on a third fault if time allows.
- **Compare as a team:** time to the root cause, wrong turns, and one
  thing the AI got right and one it got wrong. The course's
  [Lab 1 page](https://ap-networking.parallax-labs.org/unit-1/lab-1/) has a worksheet for this comparison.
- Evidence: both crews' logs and the comparison table.

## Evidence of learning

- The troubleshooting log, with before-and-after numbers.
- The ranked list of theories, and which one(s) were right.
- The walkthrough.
- If AI was used: what it suggested, how you checked it, what you kept.

## Safety

- Screen recordings show only lab devices: no passwords on screen.
- Change one thing at a time. Never reboot ep-01 unless your log says why.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Your baseline ping to ep-10 was a number you trusted before you
   measured ep-01. Why does troubleshooting fall apart without a
   known-good number to compare against?
2. Which piece of evidence pointed you to the real cause, and which
   piece sent you the wrong way first? What would you check first next
   time?
3. If you found two problems, how did you know the first fix wasn't the
   whole answer?
4. Every reading you took was from inside ep-01 or from ep-01's link.
   Some problems hide on the network between devices, where no single
   computer can see them. What would you want to be able to watch to
   catch those?
5. In Part 3, where did the AI save time and where did it cost time? What did you need to know to catch its mistakes?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| vela-fault | Plants and clears named, harmless faults on an endpoint (a busy process, a full disk, a slow link setting) | built 2026-12-15 (not yet run on gear) |
| Lab tools | iperf3 client on endpoints, iperf3 server on ep-10 (TCP 5201) with its target guard opened for that port | built into vela-setup 2026-12-15 |
| [Provision ops-01](../../../setup/provision-ops-01.md) | The team seat: Debian 13 with Xfce, WinBox, Brave, Wireshark | built 2026-12-15 (not yet run on gear) |

## Open questions for parallax

1. **Student sign-in on endpoints.** Students need an account on ep-01.
   Use the provisioned parallax account (simple, but it is the admin
   account), or add a lab account with limited sudo (safer, a change to
   vela-setup)?
2. **Heat.** A Pi 5 with its active cooler rarely overheats. Do you want
   a "fan unplugged" fault, or leave heat as a reading only?
