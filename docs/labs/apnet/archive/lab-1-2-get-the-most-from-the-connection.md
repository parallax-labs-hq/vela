# Lab 1.2: Get the most from the connection

> **Archived 2026-12-15: review material.** Now part of [Project 2: Help desk](../project-02-help-desk.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

A new laptop (ep-04) needs to join the office Wi-Fi. Someone has set up
a network with a name that looks almost right. Join the real one, prove
it's the real one, then find out how good the connection actually is:
how fast, how steady, and how that changes with distance and walls.
Finish with advice a coworker can use for working, streaming and gaming.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 4
(see the day plan). **Range control:** the instructor, or a crew the
instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. When your Wi-Fi feels slow, what do you usually do about it, and does it work?
2. Is "more bars" the same as "faster"? Why or why not?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. How do you know you've joined the right Wi-Fi network, and that the connection is secure?
2. What's the difference between bandwidth and connection strength, and how does each change with distance and obstacles?
3. What would you change to make a connection better for working, streaming or gaming?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: SSIDs, passwords, bandwidth, signal |
| 2 | Part 1. Join the right network |
| 3 | Part 2. Measure the connection |
| 4 | Part 3. Advice for the user; debrief |

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| ep-04 | **The new laptop**: a Wi-Fi endpoint | 10.44.0.64 once joined |
| ap-01 | **The office Wi-Fi** (SSID vela-lab) | 10.44.0.3 |
| ep-01 | A wired office computer, for comparison | 10.44.0.61 |
| ep-02 | **The test server** for speed tests (sw-01 ether3) | 10.44.0.62 |
| Practice router | **The lookalike network**, on its own, connected to nothing | none |
| ops-01 | **Your seat**: ssh and Vela | 10.44.0.91 |

## Range control: before you start

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench), TEST mode |
| ep-04 | Forgotten from vela-lab (no saved network), reachable by its own screen and keyboard, or by ssh over a cable to ops-01 |
| Lookalike | The practice router broadcasting a name that looks like vela-lab (range card), with a password, and no cable to anything |
| Speed test | iperf3 on ep-01, ep-02 and ep-04 (built into vela-setup); an iperf3 server running on ep-02 (iperf3 -s) |

At the end, power off the practice router and factory reset it.

## What students learn

- To join a network **securely**: choose the trusted SSID, enter the
  case-sensitive password, and verify the connection.
- **Bandwidth** (how much data per second) and **connection strength**
  (signal) are different things, and both matter.
- Strategies that improve **speed, reliability and performance**: wired
  instead of Wi-Fi, closer to the access point, fewer walls, fewer big
  downloads at once.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 1.2 |
| CompTIA Network+ (N10-009) | 2.3, 5.4 |
| Cisco CCNA (200-301) | 1.11 |

## Steps

### Part 0. Learn it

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

### Part 1. Join the right network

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

### Part 2. Measure the connection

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

### Part 3. Advice for the user

10. **Three users.** Write one paragraph for each: a remote worker on
    video calls, a student streaming lectures, a gamer. Use your numbers
    to say where they should sit, wired or Wi-Fi, and what to pause
    while they work.
11. **Swap and check.** Each crew reads the other's advice and finds one
    claim the numbers don't support.

## Evidence of learning

- The network list from step 1 with your evidence for the real network.
- The measurement table and graph.
- The three paragraphs of advice.

## Safety

- Nobody connects the practice router to anything.
- Don't join the lookalike network.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. What told you which network was real, besides its name?
2. Where did signal and throughput disagree in your measurements, and why might that happen?
3. What's the single change you'd make for the gamer, and which number supports it?
4. In Lab 1.1 you checked a slow device's CPU, memory and storage. How would you now decide whether "it's slow" is the device or the connection?
5. Someone nearby could set up a lookalike network on purpose. What else could go wrong for a device that joins the wrong network?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| Lab tools | iperf3 and tcpdump on the endpoints | built into vela-setup 2026-12-15 |
| Practice router | Any spare home Wi-Fi router, never connected to the bench | have |
| ep-04 | The Wi-Fi endpoint | needs a fifth Pi 4GB kit |

## Open questions for parallax

1. **Lookalike name.** A name with an underscore (vela_lab) or a trailing
   space? The range card picks one; either works.
