# Lab 1: The sluggish endpoint

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

Based on the College Board's **Scenario 1A · The Case of the Sluggish
Device**. A help desk ticket says ep-01 is "really slow": pages crawl,
copies take forever. Your team is the help desk. Find the root cause
with evidence, fix it, prove it's fixed, and write the walkthrough that
teaches the next technician your process.

Teams of 2 or 3, two class periods.

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. When a computer feels slow, what are three different things that could be causing it?
2. What's the difference between "the computer is slow" and "the network is slow"? How could you tell them apart?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What is making ep-01 slow, and what evidence proves it?
2. How do you know your fix worked, and that nothing else is still wrong?
3. What process would you teach a new technician so they find the cause without guessing?

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| ep-01 | **The sluggish device**: the administrator has planted one or more problems on it | 10.44.0.61 |
| ops-01 | **Your help desk seat**: you work on ep-01 from here, over ssh | 10.44.0.91 |
| ep-10 | **Speed test server**: the known-good machine you measure against | 10.44.0.70 |
| rsw-01 | The lab network | 10.44.0.1 |
| vela-01 | The Vela dashboard, for the network side of the story | 10.44.0.10 |

## Administrator: before class

| Item | Ready when |
|---|---|
| Station | The [reference station](../../setup/reference-station.md) is running in LIVE mode; ep-10 is cabled to a free lab port as in [Provision ep-10](../../setup/provision-ep-10.md) |
| ops-01 | Provisioned, at 10.44.0.91 **(to build: Provision ops-01)** |
| Speed test server | iperf3 answers on ep-10, TCP 5201, and the iperf3 client is on ep-01 **(to build: lab tools add-on)** |
| The planted problems | Set on ep-01 from the instructor packet with the fault tool **(to build: vela-fault)**. Each team gets its own mix |
| Accounts | Each team has the lab account for ep-01 **(see open question 1)** |
| Authorization | Administrator sign-off and acceptable-use agreements on file ([classroom use](../../classroom-use.md)) |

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

Draft tags, kept in [labs.json](../labs.json):

| Framework | Objectives |
|---|---|
| AP Networking | 1.1, 1.1.B, 1.2 |
| CompTIA Network+ (N10-009) | 5.1, 5.2, 5.4, 5.5 |
| Cisco CCNA (200-301) | 1.4, 1.10 |

## Steps

### Period 1. Investigate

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

### Period 2. Fix, verify, document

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
5. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| vela-fault | Plants and clears named, harmless faults on an endpoint (a busy process, a full disk, a slow link setting) | **to build** |
| Lab tools add-on | iperf3 client on endpoints, iperf3 server on ep-10 (TCP 5201) with its target guard opened for that port | **to build** |
| Provision ops-01 | The team seat: Debian 13 with Xfce, WinBox, Brave, Wireshark | **to build** |

## Open questions for parallax

1. **Student sign-in on endpoints.** Students need an account on ep-01.
   Use the provisioned parallax account (simple, but it is the admin
   account), or add a lab account with limited sudo (safer, a change to
   vela-setup)?
2. **Heat.** A Pi 5 with its active cooler rarely overheats. Do you want
   a "fan unplugged" fault, or leave heat as a reading only?
