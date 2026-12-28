# Lab 15: Wrong answers

> **Archived 2026-12-15: review material.** Now part of [Campaign 5: Attacks on the wire](../project-05-attacks-on-the-wire.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Needs a lab DNS service on srv-01 and range play rogue-dhcp *(to
> build)*.

Every device that joins a network asks two questions it rarely checks:
"what are my settings?" (DHCP) and "where is this name?" (DNS). Today a
device on Left Coast Boardshop's office network starts **answering those questions
with lies**. The team catches the rogue DHCP server and the forged DNS
answers in the evidence, sees where a victim's traffic went, and then
switches on the switch feature that only lets the real server answer.
Allow two class periods (about 100 minutes).

Leans on College Board topics 3.1 (network attacks, DNS poisoning) and
3.5 (detecting network attacks).

| | |
|---|---|
| Unit | 3 · Securing Networks |
| Mode | LIVE on the closed lab network |
| Team | Red cell (1 to 2 at sen-RT1), blue cell (the rest) |
| Devices | rsw-01, sw-01, vela-01, sen-N1, sen-RT1, ep-02 (the victim laptop), ep-10, analyst seats |

> **Authorization, isolation, consent.** The rogue server runs only from
> sen-RT1 through range play rogue-dhcp, on the lab network, and answers
> only ep-02. A rogue DHCP or DNS server on any real network breaks it
> for everyone and is illegal: never try it outside the lab.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- When your laptop joins Wi-Fi, how does it know which address to use?
- If someone changed the phone book, how would you know the number was
  wrong?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. How can a rogue DHCP server or forged DNS answer send a victim's
   traffic to the attacker, and what evidence shows it?
2. Which switch and network controls stop the lie, and how do you prove
   they work?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../range-builds.md). A **supervising adult** signs
off LIVE mode and is in the room while sen-RT1 runs.

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Lab DNS *(to build)* | srv-01 (10.44.0.11, the lab services server) answers lab names (leftcoastboardshop.example → 10.44.0.70) on port 53 for the lab network only, and rsw-01's DHCP hands it out as the DNS server. A small range can run the same service on vela-01 instead |
| ep-02 | Set to DHCP for this lab (range play **dhcp-client ep-02**), so it asks for its settings |
| Red cell | Range play **rogue-dhcp** ready on sen-RT1: answers ep-02's DHCP requests faster than rsw-01, naming sen-RT1 as the DNS server, and answers leftcoastboardshop.example with sen-RT1's own address |
| Baseline | sw-01's configuration saved as **baseline-lab15** |

## What you learn

- **DHCP** hands out address, gateway and DNS server; any device can
  answer, and the first answer usually wins.
- **DNS poisoning** gives a wrong address for a name, sending the victim
  to the attacker's server.
- **Evidence**: two DHCP servers offering, a DNS server that isn't the
  real one, a name resolving to an unexpected address.
- **DHCP snooping** lets DHCP offers in only from trusted switch ports.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 3.1.A, 3.1.B, 3.2.A, 3.5.E, skill 3.D; Network+ 4.3; Security+ 2.4, 2.5.

## Part A: Normal (15 minutes)

1. **Renew ep-02's settings** and record them:

   ```
   sudo nmcli con down vela-lab; sudo nmcli con up vela-lab
   nmcli dev show eth0 | grep -E 'IP4.ADDRESS|IP4.DNS'
   getent hosts leftcoastboardshop.example
   ```

   **You should see:** an address from rsw-01's pool, srv-01
   (10.44.0.11) as DNS, and leftcoastboardshop.example at 10.44.0.70.

## Part B: The lie (30 minutes)

2. **The red cell starts rogue-dhcp** on sen-RT1:

   ```
   sudo vela-play rogue-dhcp --start
   ```

3. **Renew ep-02 again** with the same three lines. What changed?
4. **Open the store** from ep-02's browser at http://leftcoastboardshop.example:3000.
   Where did it go? The red cell shows the request arriving on sen-RT1.
5. **Find the evidence in Vela** at http://10.44.0.10:8040: in the Event
   stream, filter for DHCP and DNS.

   **You should see:** DHCP offers from two different servers for the
   same request, and a DNS answer for leftcoastboardshop.example that came
   from 10.44.0.48.
6. **Fill the evidence table**: the real server and the rogue, their
   MACs and switch ports, the time of each offer, and the forged answer.

## Part C: Stop it (40 minutes)

Official manual: [MikroTik DHCP snooping](https://help.mikrotik.com/docs/display/ROS/Bridging+and+Switching).

7. **Plan the fix**: which sw-01 ports are trusted for DHCP (only the
   uplink to rsw-01), and what happens to offers from every other port.
8. **Turn on DHCP snooping** on sw-01's bridge and mark only the uplink
   port **trusted**. Write every setting first.
9. **Attack again** (red cell restarts rogue-dhcp) and renew ep-02.

   **You should see:** only rsw-01's offer reaches ep-02, and the right
   DNS server.
10. **Rate other defenses** in a sentence each: fixed addresses and DNS
    on important devices, DNSSEC for real domains, HTTPS with
    certificates, alerting on any new DHCP server.

## Evidence of learning

- The before, during and after settings on ep-02.
- The evidence table and the Vela events.
- The snooping settings and the retest.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** How can a rogue DHCP server or forged DNS
   answer send a victim's traffic to the attacker, and what evidence
   shows it? Cite the evidence that proves your answer.
2. **Mission question 2.** Which switch and network controls stop the
   lie, and how do you prove they work? Cite the evidence that proves
   your answer.
3. In Lab 14 the attacker lied about MAC addresses. Today they lied about
   settings and names. What do both attacks have in common, and why does
   encryption help against both?

## Reset

Stop the play, restore sw-01 and give ep-02 its fixed address back:

```
sudo vela-play rogue-dhcp --stop
```

Restore **baseline-lab15** on sw-01, then run **sudo vela-setup** on
ep-02.

## Notes for parallax (draft only)

- Lab DNS on vela-01 *(to build)*: dnsmasq or unbound serving only lab
  names on the lab port. Note: the range design has "no DNS anywhere";
  this lab adds a lab-only resolver for the lesson, then removes it.
  That is a design change for you to accept or veto.
- Range plays dhcp-client and rogue-dhcp *(to build)*.
- RouterOS bridge DHCP snooping exists on CRS3xx; confirm field names on
  the real sw-01.
