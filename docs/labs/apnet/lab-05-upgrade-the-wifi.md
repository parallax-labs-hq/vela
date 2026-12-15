# Lab 5: Upgrade the Wi-Fi

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

Users say the Wi-Fi is "fine near the door and useless at the back",
and one person's video upload makes everyone else crawl. Management will
pay for an upgrade, but only with numbers behind it. Your team measures
the Wi-Fi, tunes what can be tuned, adds one advanced feature that fixes
the "one user hogs it" problem, and writes an upgrade recommendation.

Teams of 3 or 4, two class periods.

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. Why is Wi-Fi often slower than a cable to the same router?
2. What changes when many people in one room use the same Wi-Fi at once?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What limits the lab Wi-Fi, and which change helps most?
2. Why don't signal strength and speed always move together?
3. How can one heavy user be kept from slowing everyone else, and what does that cost?

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| ap-01 | **The access point you tune** (SSID vela-lab) | 10.44.0.3 |
| ep-04 | **The Wi-Fi test client**: you carry it around the room | 10.44.0.64 |
| ep-10 | **Speed test server** (wired) | 10.44.0.70 |
| ep-01 | **The "heavy user"**: makes steady upload traffic when asked | 10.44.0.61 |
| rsw-01 | The router and switch: where the bandwidth limit goes | 10.44.0.1 |
| sen-N1, vela-01 | Watch the Wi-Fi traffic through the mirror port | 10.44.0.21, 10.44.0.10 |
| ops-01 | **Your seat**: WinBox, ssh, Vela | 10.44.0.91 |

## Administrator: before class

| Item | Ready when |
|---|---|
| Station | The [reference station](../../setup/reference-station.md) with [classroom Wi-Fi](../../setup/classroom-wifi.md) runs in LIVE mode; ep-04 joined to vela-lab; ep-10 on a free lab port |
| Speed test | iperf3 server on ep-10 and the client on ep-01 and ep-04 **(to build: lab tools add-on)** |
| Approved settings | School IT's approved channels and power for ap-01 are written on the board. Students change ap-01 only within that list |
| Saved settings | ap-01 and rsw-01 each have a saved copy of their provisioned settings |
| Room map | A floor plan of the room with 5 or 6 numbered test spots |
| ep-04 power | A USB-C power bank so ep-04 can move around the room |

At the end, restore ap-01 and rsw-01 from their saved settings and run
both check scripts to READY.

## What students learn

- **What limits Wi-Fi**: distance and walls (signal strength), the
  channel and its width, other networks on the same channel, and how
  many clients share the air.
- **Measure, change one thing, measure again.**
- **An advanced feature**: a bandwidth limit (a port rate limit) keeps
  one heavy user from starving everyone else.
- **Upgrade decisions** are a trade-off between performance, cost and
  what the building allows.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 1.2, 2.3, 2.4 |
| CompTIA Network+ (N10-009) | 2.1, 2.3, 5.4 |
| Cisco CCNA (200-301) | 1.11 |

## Steps

### Period 1. Measure

1. **Survey the air.** In WinBox on ap-01, open WiFi and run a **scan**
   on wifi1 for 30 seconds (clients drop briefly while it scans: warn
   the room). List the other networks you see: channel, signal. Which
   channels are busiest?
2. **Record ap-01's current settings**: band, channel, channel width,
   transmit power.
3. **Walk the room.** At each numbered spot, with ep-04:
   - in WinBox, ap-01's registration table: ep-04's **signal** (dBm)
     and **rates**
   - over ssh to ep-04: a 10-second speed test to the wired server

```
iperf3 -c 10.44.0.70 -t 10
```

   Mark signal and speed on the room map. Where does it fall off?
4. **The heavy user.** Leave ep-04 at a middle spot. Start a steady
   upload on ep-01:

```
iperf3 -c 10.44.0.70 -t 120
```

   While it runs, rerun ep-04's speed test and a ping to ep-10. Write
   down how much ep-04 lost. Find the heavy user in Vela's top talkers.

### Period 2. Tune, add a feature, recommend

5. **Tune one setting at a time** (only within the approved list):
   channel, then channel width. After each change, rerun the test at
   your worst spot and your middle spot. Keep the best and log why.
6. **Add a bandwidth limit.** The heavy user and ep-04 share one path:
   ep-10's port. On rsw-01 in WinBox, open Switch, Port, select ep-01's
   port (ether4) and set an **ingress rate** your team chooses (for
   example 100M). The switch chip then drops ep-01's traffic above that
   rate, at full speed, without the router's processor. Rerun step 4.
   Did ep-04 get its speed back? What did the heavy user lose?
7. **Optional, with an approved AI tool:** ask for a Wi-Fi upgrade plan
   for a made-up room your size (no real names or addresses). Mark what
   you keep, change or reject based on your measurements.
8. **Write the upgrade recommendation** (one page): the heat map, the
   before-and-after numbers, the settings you kept, the rate limit, and what
   you would buy or change next (a second access point, its spot on the
   map, the channel plan) with the reason.

## Evidence of learning

- The room map with signal and speed at every spot.
- The change log with before-and-after numbers.
- The upgrade recommendation.

## Safety

- Change ap-01 only within the channels and power school IT approved.
- ep-04 stays on vela-lab: it never joins another network.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Which setting change made the biggest difference, and what does
   that tell you about what was really limiting the Wi-Fi?
2. Signal strength and speed didn't always move together on your map.
   Give one reason why.
3. The rate limit helped one user by taking from another. Who decides
   what's fair on a shared network, and how should that decision be
   written down?
4. You protected users from each other by limiting one device's speed.
   Some users need to be kept apart for safety, not speed. What would
   that take?
5. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| Lab tools add-on | iperf3 client on endpoints, iperf3 server on ep-10 | **to build** |
| Provision ops-01 | The team seat | **to build** |

## Open questions for parallax

1. **2.4 GHz.** ap-01 is provisioned with 2.4 GHz off. Allow students to
   switch it on to compare bands (needs it on the approved list)?
2. **Rate limit on rsw-01.** Traffic between two ports of rsw-01 is
   switched by the switch chip, so a router queue never sees it. The
   lab uses the switch chip's port ingress rate instead. MikroTik
   documents rate limiting for its switch chips; it still needs a test
   on the RB5009 (88E6393X) before this lab runs. If it fails there,
   the fallback is a limit on ep-01 itself (tc).
