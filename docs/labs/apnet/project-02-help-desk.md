# Project 2: Help desk

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.
> Range control's cards, setup steps and resets: [range pack](range-pack/project-02-help-desk.md).

Inspired by the College Board's AP Networking Scenario 1A ([course page](https://apcentral.collegeboard.org/courses/ap-networking/about)). The scenario itself stays with the College Board; this is our own hands-on version.

**Tidewire ticket from Mr. Gary Pendergast:** "Oh no. My computer broke
again." Mr. Pendergast teaches history at Foundry Tech High and grades
papers every afternoon at **Glitch & Grind**, the gaming café in [Kestrel Bay](../kestrel-bay.md)
whose help desk your Tidewire crew runs. He is its most loyal regular.
The tickets start simple: one computer is painfully slow. Then a new laptop has to join the
Wi-Fi, and someone has set up a network with a name that looks almost
right. By the end of the campaign you run a full shift of tickets, with
the other crew playing the users, and you write the recovery walkthrough
that lets the next technician fix the same problem without you.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 16 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. When a computer or the Wi-Fi feels slow, what do you usually do about it, and does it work?
2. What makes instructions easy to follow for someone who has never done the task?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. How does the troubleshooting process find the real cause of a slow device or a slow connection, with and without AI?
2. What's the difference between bandwidth and connection strength, and how do you improve each for a user's task?
3. What makes a recovery walkthrough good enough that someone else can follow it alone?

## Phases and day plan

| Phase | What it covers | Days |
|---|---|---|
| 1. [The sluggish endpoint](#phase-1-the-sluggish-endpoint) | Topic 1.1 | 5 |
| 2. [Get the most from the connection](#phase-2-get-the-most-from-the-connection) | Topic 1.2 | 4 |
| 3. [Help desk shift](#phase-3-help-desk-shift) | Unit project | 7 |

| Day | What happens |
|---|---|
| 1 | Phase 1: Part 0. Learn it: the troubleshooting process |
| 2 | Phase 1: Part 1. Investigate |
| 3 | Phase 1: Part 2. Fix, verify, document |
| 4 | Phase 1: Part 3. Swap: with and without AI |
| 5 | Phase 1: Phase check: the mission questions so far, and practice questions |
| 6 | Phase 2: Part 0. Learn it: SSIDs, passwords, bandwidth, signal |
| 7 | Phase 2: Part 1. Join the right network |
| 8 | Phase 2: Part 2. Measure the connection |
| 9 | Phase 2: Part 3. Advice for the user |
| 10 | Phase 3: Part 0. Learn it: the unit, retaught; walkthroughs |
| 11 | Phase 3: Part 1. Shift one: crew A on the desk, crew B the users |
| 12 | Phase 3: Part 1, continued: fix, verify, close the tickets |
| 13 | Phase 3: Part 2. Shift two: crews swap |
| 14 | Phase 3: Part 3. Write the walkthrough |
| 15 | Phase 3: Part 4. Test it on the other crew |
| 16 | Phase 3: Part 5. Present |

## Objectives this campaign meets

| Framework | Objectives |
|---|---|
| AP Networking | 1.1, 1.1.B, 1.2 |
| CompTIA Network+ (N10-009) | 5.1, 5.2, 5.4, 5.5, 2.3 |
| Cisco CCNA (200-301) | 1.4, 1.10, 1.11 |
| AI Education | NET-1 |

## Phase 1: The sluggish endpoint

A help desk ticket says ep-01 is "really slow": pages crawl,
copies take forever. Your team is the help desk. Find the root cause
with evidence, fix it, prove it's fixed, and write the walkthrough that
teaches the next technician your process.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| ep-01 | **The sluggish device**: range control has planted one or more problems on it | 10.44.0.61 |
| ops-01 | **Your help desk seat**: you work on ep-01 from here, over ssh | 10.44.0.91 |
| ep-10 | **Speed test server**: the known-good machine you measure against | 10.44.0.70 |
| rsw-01 | The lab network | 10.44.0.1 |
| vela-01 | The Vela dashboard, for the network side of the story | 10.44.0.10 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench) runs in LIVE mode (ep-10 on sw-01 ether5) |
| ops-01 | Provisioned, at 10.44.0.91 ([Provision ops-01](../../setup/provision-ops-01.md)) |
| Speed test server | iperf3 answers on ep-10, TCP 5201, and the iperf3 client is on ep-01 (built into vela-setup) |
| The planted problems | Set on ep-01 from the instructor packet with the fault tool **(vela-fault)**. Each team gets its own mix |
| Accounts | Each team has the lab account for ep-01 **(see open question 1)** |
| Authorization | School administrator sign-off and acceptable-use agreements on file ([classroom use](../../classroom-use.md)) |

At the end, clear every planted problem with the fault tool and run
sudo vela-check on ep-01 to READY.

### What you learn

- A **structured troubleshooting process**: identify the problem, form
  a theory, test it, plan and carry out the fix, verify, document.
- **Baselines**: "slow" means nothing until you compare it to a
  known-good number.
- Where slowness comes from: **CPU, memory, storage, heat, the network
  link**, or more than one at once.
- **Change one thing at a time**, and log it.

### Steps

#### Part 0. Learn it

Open Unit 1 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-1/) (topic 1.1). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - The process: gather information, try quick well-known fixes, form a theory with diagnostic tools, rank and test fixes (simple and nondisruptive first), fix, verify, document
  - CPU and memory: when sustained use above 80 to 90 percent means trouble, and how top and free show it
  - Storage: why less than 10 percent free slows a device, and how df shows it
  - Connection and heat: weak Wi-Fi, a slow link, overheating, and the tools that show each
  - Verify: what proof that a fix worked looks like, from the user's side
- **Practice together:**
  - Sort the symptom cards from the [range pack](range-pack/project-02-help-desk.md) into likely causes, and say which tool would prove each one.
  - Write the seven steps of the process on one card each and put them in order without notes.
- **Briefing.** Answer the briefing questions on your own before Part 1.

#### Part 1. Investigate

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

#### Part 2. Fix, verify, document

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

#### Part 3. Swap: with and without AI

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

### Evidence of learning

- The troubleshooting log, with before-and-after numbers.
- The ranked list of theories, and which one(s) were right.
- The walkthrough.
- If AI was used: what it suggested, how you checked it, what you kept.

Review version of this phase: [The sluggish endpoint](archive/lab-1-1-sluggish-endpoint.md).

## Phase 2: Get the most from the connection

Rosa Vance, Glitch & Grind's owner, has a new laptop (ep-04) that needs to join the café's staff Wi-Fi. Someone has set up
a network with a name that looks almost right. Join the real one, prove
it's the real one, then find out how good the connection actually is:
how fast, how steady, and how that changes with distance and walls.
Finish with advice a coworker can use for working, streaming and gaming.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| ep-04 | **The new laptop**: a Wi-Fi endpoint | 10.44.0.64 once joined |
| ap-01 | **The office Wi-Fi** (SSID vela-lab) | 10.44.0.3 |
| ep-01 | A wired office computer, for comparison | 10.44.0.61 |
| ep-02 | **The test server** for speed tests (sw-01 ether3) | 10.44.0.62 |
| Practice router | **The lookalike network**, on its own, connected to nothing | none |
| ops-01 | **Your seat**: ssh and Vela | 10.44.0.91 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench), TEST mode |
| ep-04 | Forgotten from vela-lab (no saved network), reachable by its own screen and keyboard, or by ssh over a cable to ops-01 |
| Lookalike | The practice router broadcasting a name that looks like vela-lab (range card), with a password, and no cable to anything |
| Speed test | iperf3 on ep-01, ep-02 and ep-04 (built into vela-setup); an iperf3 server running on ep-02 (iperf3 -s) |

At the end, power off the practice router and factory reset it.

### What you learn

- To join a network **securely**: choose the trusted SSID, enter the
  case-sensitive password, and verify the connection.
- **Bandwidth** (how much data per second) and **connection strength**
  (signal) are different things, and both matter.
- Strategies that improve **speed, reliability and performance**: wired
  instead of Wi-Fi, closer to the access point, fewer walls, fewer big
  downloads at once.

### Steps

#### Part 0. Learn it

Open Unit 1 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-1/) (topic 1.2). Then:

- **Split the ideas.** Each crew member takes one idea and teaches it to
  the team in three minutes with an example from the bench:
  - SSIDs, and why a name alone doesn't prove which network you're on
  - Wi-Fi passwords: case-sensitive, and what WPA2 and WPA3 protect
  - bandwidth and throughput, measured in megabits per second
  - signal strength in dBm (closer to zero is stronger) and what weakens it
  - latency and jitter, and why gaming cares about them more than streaming does
- **Practice together:** put five signal readings (from -45 to -85 dBm)
  in order from best to worst and say which would be fine for a video
  call.

#### Part 1. Join the right network

1. **Look before you join.** On ep-04, list the networks it can hear:

```
nmcli device wifi list
```

   Write each SSID, its signal, its security (WPA2, WPA3) and its BSSID
   (the access point's MAC address). Two names look alike. Which one is
   the office's? What evidence do you have besides the name? (Hint: the
   office's access point is ap-01; compare its MAC address in WinBox.)
2. **Join with the wrong case.** Try the vela-lab password with one
   letter in the wrong case (range card has the password):

```
nmcli device wifi connect vela-lab password "<password from the range card>"
```

   What happens? Then join with the right password.
3. **Verify.** Show the address, the gateway and the link:

```
ip -br addr show wlan0
ip route
iw dev wlan0 link
```

   Ping the gateway (10.44.0.1). Confirm in WinBox (read only) that ep-04
   appears in ap-01's registration table.
4. **The lookalike.** What could the owner of the lookalike network see
   if you had joined it? Write two signs that would warn a user.

#### Part 2. Measure the connection

5. **Wired baseline.** From ep-01, test the speed to ep-02 for ten
   seconds and the round trip for twenty pings:

```
iperf3 -c 10.44.0.62 -t 10
ping -c 20 10.44.0.62
```

   Write the throughput, and the ping's minimum, average and maximum.
6. **Wi-Fi, close.** Repeat from ep-04 one meter from ap-01. Also note
   the signal from step 3.
7. **Wi-Fi, far and blocked.** Move ep-04 to three more places the range
   card lists (across the room, behind a metal cabinet, in the next
   room). At each place: signal, throughput, ping average and the gap
   between the fastest and slowest ping (jitter, roughly).
8. **Graph it.** Signal on one axis, throughput on the other. Is the
   relationship a straight line? Where does it fall off?
9. **Busy network.** While ep-04 runs a ping, start a long iperf3 from
   ep-01 to ep-02 (60 seconds). Does ep-04's ping change? Why or why not?

#### Part 3. Advice for the user

10. **Three users.** Write one paragraph for each: a remote worker on
    video calls, a student streaming lectures, a gamer. Use your numbers
    to say where they should sit, wired or Wi-Fi, and what to pause
    while they work.
11. **Swap and check.** Each crew reads the other's advice and finds one
    claim the numbers don't support.

### Evidence of learning

- The network list from step 1 with your evidence for the real network.
- The measurement table and graph.
- The three paragraphs of advice.

Review version of this phase: [Get the most from the connection](archive/lab-1-2-get-the-most-from-the-connection.md).

## Phase 3: Help desk shift

Your team runs the help desk for a week. Tickets arrive from users: a
computer that crawls, a laptop that won't stay on the Wi-Fi, a device
that someone thinks was broken into. One crew works the tickets while
the other crew plays the users and plants the problems, then you swap.
At the end, each crew writes a **device recovery walkthrough**: the
guide that lets the next technician fix the same problem without you.

### Devices

| Device | Job in this campaign | Address |
|---|---|---|
| ep-01 | **A user's desktop** (wired, rsw-01 ether4) | 10.44.0.61 |
| ep-04 | **A user's laptop** (Wi-Fi) | 10.44.0.64 |
| ep-02 | **Another user's desktop** (sw-01 ether3) | 10.44.0.62 |
| ops-01 | **The help desk seat**: ssh, WinBox (read only), Vela | 10.44.0.91 |
| vela-01 | The monitoring the help desk can check | 10.44.0.10 |
| adm-01 | Range control plants the faults from here | 10.44.0.51 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench), TEST mode |
| Fault deck | The campaign's fault cards ([range pack](range-pack/project-02-help-desk.md)), each with how to plant it, the user card, and the reset |
| Fault tool | **(vela-fault)** plants and removes faults on endpoints |
| Practice router | Ready for any Wi-Fi security tickets (never connected to the bench) |

The fault deck mixes the problems from Phases 1 and 2: high CPU, a full disk, memory pressure, a slow link, a wrong Wi-Fi password saved, a weak signal spot. At the end, run each fault's reset and check with
vela-check.

### What you learn

- The **troubleshooting process** from start to finish, under time and
  with real users asking questions.
- Telling **performance**, **connection** and **security** problems apart
  by their evidence.
- **Verifying** from the user's side, and **documenting** so someone
  else can repeat the fix.
- Working a shift as a team: handoffs, a ticket log, clear updates to
  the user.

### Team roles

| Role | Owns |
|---|---|
| Desk lead | The ticket queue: which ticket next, who takes it |
| Technician (one or two) | The hands-on work and the evidence |
| Communicator | Updates to the user, in plain words |
| Writer | The ticket log, and later the walkthrough |

The user crew: one person per ticket, reading from the user card and
answering questions the way a user would (not the way a technician
would).

### Steps

#### Part 0. Learn it

Open Unit 1 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-1/). Then:

- **Reteach the campaign so far.** Each crew member takes one part of
  Phase 1 or Phase 2 and reteaches it to the team in five minutes, with
  one bench example.
- **What a walkthrough holds:** the symptom as the user tells it, the
  evidence to collect (with commands), the likely causes in order, the
  fix, how to verify, and how to stop it coming back. Look at the
  course's Unit 1 project page for the format the course uses.

#### Part 1. Shift one

1. **Open the desk.** Crew A sets up the ticket log: ticket number, time
   opened, user, symptom, evidence, cause, fix, verified, time closed.
2. **Tickets arrive.** Crew B (the users) and range control plant three
   faults from the deck, one at a time, about every twenty minutes. The
   user hands over the user card and answers questions.
3. **Work each ticket** with the full process: gather, quick fixes,
   theory with tools, test, fix, verify with the user, document. Update
   the user at least once while you work.
4. **Close it** only when the user agrees it's fixed. Range control
   checks the fault is really gone.
5. **Optional, with an approved AI tool:** on one ticket, ask an AI for
   likely causes from the symptom only (no addresses or names) and log
   what it suggested and what you found.

#### Part 2. Shift two

6. **Swap.** Crew B runs the desk; crew A plays the users and plants
   three different faults from the deck with range control.

#### Part 3. Write the walkthrough

7. **Pick the hardest ticket** your crew fixed. Write the device
   recovery walkthrough for it: symptom, evidence to collect, causes in
   order, the fix, verification, prevention. Use role names and
   placeholders, never real passwords.
8. **Add a decision point**: where the evidence could point two ways,
   say what to check next and why.

#### Part 4. Test it on the other crew

9. Range control plants the same fault again. A technician from the
   **other** crew fixes it using **only your walkthrough**. Your crew
   watches silently and notes every place they hesitated or went wrong.
10. **Revise** the walkthrough using what you saw.

#### Part 5. Present

11. Each crew presents its walkthrough in five minutes: the problem, the
    one step that's easiest to get wrong, and what the test run changed.

### Evidence of learning

- The ticket logs from both shifts.
- The walkthrough, before and after the test run.
- The AI log, if used.

Review version of this phase: [Help desk shift](archive/project-1-help-desk-shift.md).

## How you'll be scored

Your team's products are scored with these rubrics. Read them before you start; your teacher uses the same ones.

### The device recovery walkthrough

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Troubleshooting process | Guesses at fixes | Some steps, out of order | A complete process, logged step by step | Complete and logged, with clear reasons for each choice |
| Evidence and verification | No data | Data collected but not used to verify | Before-and-after readings prove the fix | Proves the fix and rules out other causes |
| Prevention and security | Missing | A general tip | Clear prevention tips and one security improvement | Tips and a security improvement, each with a reason |
| Walkthrough for beginners | Hard to follow | Followable with help | A beginner could follow it | A beginner could follow it, and the test run improved it |
| AI use (if used) | Applied AI suggestions without testing | Tested some suggestions | Tested every suggestion before acting; logged | Shows an AI suggestion that was wrong and how the process caught it |

## Safety

- Screen recordings show only lab devices: no passwords on screen.
- Change one thing at a time. Never reboot ep-01 unless your log says why.
- Nobody connects the practice router to anything.
- Don't join the lookalike network.
- Faults are planted only by range control, only from the fault deck.
- Users answer from the user card; they never touch the device during a
  ticket.
- Nothing real goes into an AI tool.

## Debrief

Answer on your own, with your evidence. Then reread your briefing answers.

1. Pick one ticket. Walk through the troubleshooting steps you used and the evidence that found the cause.
2. Where did the AI save time and where did it cost time? What did you need to know to catch its mistakes?
3. Where did signal and throughput disagree in your measurements, and what advice did that change?
4. Where did the other crew get stuck on your walkthrough, and what did you change?
5. Every ticket in this campaign was on one device. What would change if three users on the same network reported the same problem at once?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this campaign needs

| Tool | What it does | Status |
|---|---|---|
| vela-fault | Plants and clears named, harmless faults on an endpoint (a busy process, a full disk, a slow link setting) | built 2026-12-15 (not yet run on gear) |
| Lab tools | iperf3 client on endpoints, iperf3 server on ep-10 (TCP 5201) with its target guard opened for that port | built into vela-setup 2026-12-15 |
| [Provision ops-01](../../setup/provision-ops-01.md) | The team seat: Debian 13 with Xfce, WinBox, Brave, Wireshark | built 2026-12-15 (not yet run on gear) |
| Practice router | Any spare home Wi-Fi router, never connected to the bench | have |
| ep-04 | The Wi-Fi endpoint | needs a fifth Pi 4GB kit |
| vela-fault | Plants and removes endpoint faults | built 2026-12-15 (not yet run on gear) |
| Fault deck | Fault cards with plant, user card and reset | drafted 2026-12-18: [range pack](range-pack/project-02-help-desk.md) |

## Open questions for parallax

1. **Student sign-in on endpoints.** Students need an account on ep-01.
   Use the provisioned parallax account (simple, but it is the admin
   account), or add a lab account with limited sudo (safer, a change to
   vela-setup)?
2. **Heat.** A Pi 5 with its active cooler rarely overheats. Do you want
   a "fan unplugged" fault, or leave heat as a reading only?
3. **Lookalike name.** A name with an underscore (vela_lab) or a trailing
   space? The range card picks one; either works.
4. **Grading the walkthrough.** Use the course's Unit 1 project rubric, or
   a lab rubric of our own?
