# Lab 2.1: Missed connection

> **Archived 2026-12-15: review material.** Now part of [Project 4: Small office rescue](../project-04-small-office-rescue.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

A small office calls: "The Internet is down." It isn't, not for
everyone. One desk has no link light, one computer has a strange
address, one is painfully slow, and the laptop drops off now and then.
Your team finds each cause from the evidence a small office network
gives you (lights, ping and address settings), fixes it with the
simplest safe change, and proves it's fixed.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 5
(see the day plan). **Range control:** the instructor, or a crew the
instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. When "the Internet is down" at home, what do you check first, and why that first?
2. What does it mean when a device has no IP address?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What do indicator lights, ping results and address settings each tell you about a network problem?
2. What does an APIPA address (169.254.x.x) mean, and what does a device with only a loopback address tell you?
3. Which fix fits which cause, and how do you prove it worked?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: SOHO symptoms and quick fixes |
| 2 | Part 1. Read the healthy network |
| 3 | Part 2. Round one: crew A fixes, crew B watches |
| 4 | Part 3. Round two: crews swap, with and without AI |
| 5 | Part 4. The office's quick-fix card; debrief |

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| rsw-01 | **The office router**: its lights and its DHCP server | 10.44.0.1 |
| ep-01 | Office desktop (rsw-01 ether4) | 10.44.0.61 |
| ep-02 | Office desktop (sw-01 ether3) | 10.44.0.62 |
| ep-03 | **The DHCP desktop**: gets its address from the router for this lab (sw-01 ether4) | from the pool, .200 to .254 |
| ep-04 | Office laptop (Wi-Fi) | 10.44.0.64 |
| ops-01 | **Your seat**: ssh, WinBox (read only), Vela | 10.44.0.91 |

## Range control: before you start

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench), TEST mode |
| ep-03 | Switched to DHCP with a link-local fallback, the way most laptops behave (vela-fault dhcp-no-answer, with the router's DHCP server on) |
| Faults | The round cards from the range pack (to build); the fault tools **(vela-fault, rsw-fault)** |
| Speed test | iperf3 on the endpoints (built into vela-setup) |

Faults in the rounds: a cable pulled or moved to a dead port, a link
forced to 10 Mb/s with a big transfer running, the DHCP server turned
off, a network adapter turned off, the laptop moved to a weak-signal
spot. At the end, run each reset, set ep-03 back to its fixed address,
and check with vela-check and rsw-check.

## What students learn

- Likely **root causes** of a SOHO problem: hardware failure from the
  **lights**, congestion or failure from **ping** times and packet loss,
  wrong IP settings from **ip addr** (ipconfig on Windows).
- **APIPA** (169.254.x.x) means the device asked for an address and got
  no answer. **Loopback only** means the adapter is off.
- **Fixes**: swap the cable or port, go wired, pause big downloads or
  move closer when pings are over 100 ms or loss is over 1 to 2 percent,
  release and renew, enable the adapter. Then verify.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 2.1 |
| CompTIA Network+ (N10-009) | 5.1, 5.2, 5.3, 5.5 |
| Cisco CCNA (200-301) | 1.10 |
| AI Education | NET-1 |

## Steps

### Part 0. Learn it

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

### Part 1. Read the healthy network

1. **Lights.** Look at rsw-01 and sw-01. Write which ports have a link
   light, which blink, and what color each is. Match them to the
   [bench table](../../../student-labs.md#the-ap-networking-bench).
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

### Part 2. Round one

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

### Part 3. Round two, with and without AI

7. **Swap.** Crew B works three new faults from the round two card;
   crew A plays the users.
8. **One crew member uses an approved AI tool** on one problem: give it
   the symptoms and the ping numbers, with placeholders for every
   address. Test its suggestions by hand. Everyone else works without AI.
   Compare times and wrong turns.

### Part 4. The office's quick-fix card

9. **Write a one-page card** for the office: for each of the five
   problems you saw, the symptom a user notices, the first two checks
   anyone can do, and when to call the help desk.
10. **Test the card** on someone outside your crew: give them a symptom
    and see if the card gets them to the right first check.

## Evidence of learning

- The healthy baseline table from Part 1.
- The round logs: symptom, evidence, cause, fix, verification.
- The quick-fix card.
- The AI log.

## Safety

- Faults are planted only by range control.
- Read-only access on rsw-01 and sw-01; the fixes are on the endpoints,
  cables and ports only, unless range control says otherwise.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. For one fault, which piece of evidence (lights, ping, address) pointed to the cause first?
2. Explain the 169.254 address you saw: what did the device try, and what didn't happen?
3. Which fix was the "simplest safe" one, and how did you verify it?
4. In Lab 1.1 the problem was inside one device. How did you decide this week whether a problem was the device or the network?
5. You read addresses this week without knowing what every part means. What do you think the numbers in an address and its mask stand for?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| vela-fault | Endpoint faults: dhcp-no-answer (ep-03 on DHCP), slow-link | built 2026-12-15 (not yet run on gear) |
| Adapter-off fault | Turns an endpoint's network adapter off and back on after a set time (range control can do it by hand on the device's screen until then) | **to build** |
| rsw-fault | Router faults: dhcp-off, port-off | built 2026-12-15 (not yet run on gear) |
| lab-read user | Read-only RouterOS sign-in | **to build** |
| Range pack | Round cards and user cards | **to build** |

## Open questions for parallax

1. **Windows practice.** The course names ipconfig. Should one endpoint
   be a Windows machine for this unit, or is the comparison on the
   Learn-it card enough?
