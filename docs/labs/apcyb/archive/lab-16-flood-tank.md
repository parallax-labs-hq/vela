# Lab 16: Flood tank

> **Archived 2026-12-15: review material.** Now part of [Campaign 5: Attacks on the wire](../project-05-attacks-on-the-wire.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Needs the flood tank kit and range play flood *(to build)*.

Some attacks don't sneak; they **flood**. Fill a switch's address table
and it starts sending everyone's traffic everywhere. Send a burst of pings
to a broadcast address and every device answers the victim at once. The
team builds a small, **separate flood tank** (a spare switch and two
endpoints, cabled to nothing else), watches each flood happen in
controlled, rate-limited bursts, and sets the limits that stop them.
Allow three class periods (about 150 minutes).

Leans on College Board topics 3.1 (network attacks: MAC flooding, Smurf
and DDoS) and 3.5 (detecting them).

| | |
|---|---|
| Unit | 3 · Securing Networks |
| Mode | LIVE, on the flood tank only |
| Team | Builders, red operator (1), analysts |
| Devices | The flood tank: sw-02 (a small spare switch), ep-04, ep-05, and sen-RT1 moved into the tank for this lab; sen-N1 on the tank's mirror port; vela-01 and analyst seats on the main network |

> **Authorization, isolation, consent.** Floods run **only** inside the
> tank, which has no cable to the main lab network except sen-N1's
> capture port (receive only). Every flood is short and rate-limited by
> range play flood. Flooding any real network is a denial-of-service
> attack: illegal and harmful.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- What happens to a road when far more cars arrive than it can carry?
- How do you think a switch knows which port to send a message out of?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. How do MAC flooding and a broadcast ping flood (Smurf) work, and what
   evidence shows each?
2. Which limits on the switch and router stop them, and what do they
   cost?

## Range setup: before you start

The team's **range lead** builds the tank with the builders. A
**supervising adult** signs off and is in the room while sen-RT1 runs.

| Item | Ready when |
|---|---|
| The tank *(to build)* | sw-02 (a small MikroTik switch kept only for this tank, set once as a plain switch at 10.44.40.2; a hEX S works) with ep-04 (10.44.40.64), ep-05 (10.44.40.65) and sen-RT1 (10.44.40.48 for this lab); its port 5 mirrors to sen-N1's capture port. **No other cable** to the main lab |
| Red | Range play **flood** on sen-RT1: **mac** (random source MACs at a fixed, low rate for 20 seconds) and **smurf** (pings to the tank's broadcast address with ep-04's address as the source, 20 seconds) |
| Baseline | sw-02's configuration saved as **baseline-lab16** |

## What you learn

- A switch learns **which MAC is on which port** in a table; when the
  table is full, it **floods** frames to every port, so others can read
  them.
- A **Smurf** attack sends pings to a broadcast address with a forged
  source, so every device replies to the victim; a **DDoS** uses many
  devices to overwhelm one.
- Evidence: a host table filling with addresses nobody owns, a surge of
  ICMP replies toward one address, an event-rate spike.
- Limits: **port security** (a maximum number of addresses per port),
  **storm control**, not answering pings to broadcast.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 3.1.A, 3.1.B, 3.2.A, 3.5.E, 3.5.A; Network+ 4.2, 4.3; Security+ 2.4.

## Part A: Build and baseline (40 minutes)

1. **Build the tank** from the setup table and check: ep-04 can ping
   ep-05, and nothing in the tank can reach 10.44.0.10.
2. **Record normal.** On sw-02 (WinBox or WebFig, Bridge → Hosts), count
   the entries in the host table. In Vela at http://10.44.0.10:8040, note
   the event rate from sen-N1.

## Part B: MAC flood (40 minutes)

3. **The red operator runs** the short burst:

   ```
   sudo vela-play flood mac
   ```

4. **Watch the table.** Refresh Bridge → Hosts during the burst.

   **You should see:** the host table fill with hundreds of addresses
   nobody owns, and the event rate in Vela jump.
5. **Test the leak.** During a second burst, ep-05 runs a capture:

   ```
   sudo tcpdump -i eth0 -c 20 host 10.44.40.64
   ```

   Does ep-05 see ep-04's traffic it shouldn't? Write what you saw.
6. **Set the limit.** Limit learning on each access port (port security:
   a small maximum of learned addresses per port) on sw-02. Write the
   setting, run the burst again, and record the result.

## Part C: Broadcast ping flood (40 minutes)

7. **The red operator runs** the second burst:

   ```
   sudo vela-play flood smurf
   ```

8. **Find the victim.** In Vela's Event rate and Top talkers, and in
   ep-04's own view (sudo tcpdump -i eth0 icmp -c 20), work out who is
   being flooded and from where.

   **You should see:** many ICMP echo replies to 10.44.40.64 from the
   other tank devices.
9. **Stop the amplifier.** On ep-05, stop answering broadcast pings:

   ```
   sudo sysctl -w net.ipv4.icmp_echo_ignore_broadcasts=1
   ```

   Run the burst again and compare.

## Part D: Report (30 minutes)

10. **Write the incident notes** for both floods: evidence, impact on the
    victim and on everyone else, the limit you set and the result.
11. **Weigh the cost** of each limit: what breaks if port security is too
    strict, and what a real DDoS from the internet needs instead (an
    upstream provider's help).

## Evidence of learning

- The before and during host-table counts and the capture.
- The Smurf evidence and the effect of the fix.
- The incident notes with costs.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** How do MAC flooding and a broadcast ping flood
   (Smurf) work, and what evidence shows each? Cite the evidence that
   proves your answer.
2. **Mission question 2.** Which limits on the switch and router stop
   them, and what do they cost? Cite the evidence that proves your
   answer.
3. Think ahead: today's limits are rules written by people. What would it
   take to write a rule that alerts on "far more traffic than usual"
   without anyone listing the attack in advance?

## Reset

Restore **baseline-lab16** on sw-02, undo the sysctl on ep-05
(sudo sysctl -w net.ipv4.icmp_echo_ignore_broadcasts=0 only if it was 0
before), take the tank apart, and return sen-RT1 to its lab address with
sudo vela-setup.

## Notes for parallax (draft only)

- New role use: sw-02 (a small MikroTik used only as the tank switch, not the branch router rtr-02), and
  ep-04/ep-05 (two Pis). Zone 10.44.40.0/24 for the tank. Logged for
  veto.
- Range play flood *(to build)*: macof-style and hping3-style bursts with
  a hard rate cap and a 20-second limit, tank addresses only.
- Debian's default already ignores broadcast pings; the play may need to
  flip it to 0 on ep-05 first so the lab shows the amplifier.
