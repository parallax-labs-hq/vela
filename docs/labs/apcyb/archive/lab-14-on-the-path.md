# Lab 14: On the path

> **Archived 2026-12-15: review material.** Now part of [Campaign 5: Attacks on the wire](../project-05-attacks-on-the-wire.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Uses range play arp-path and a Vela ARP rule *(to build)*.

A Left Coast Boardshop staff computer copies files from the office file server every
few minutes. Today a device on the same network **places itself between
them** by lying about addresses (ARP poisoning). Students find the lie in
the address tables and the capture, read what the attacker could see,
and then make the lie stop working. Allow two class periods (about 100
minutes).

Leans on College Board topics 3.1 (network attacks) and 3.5 (detecting
network attacks), with Left Coast's office as the setting.

| | |
|---|---|
| Unit | 3 · Securing Networks |
| Mode | LIVE on the closed lab network |
| Teams | Groups of three: red operator (turns at sen-RT1), endpoint analyst, network analyst |
| Devices | rsw-01, sw-01, vela-01, sen-N1, sen-RT1, ep-01 (staff computer), ep-02 (file server), analyst seats |

> **Authorization, isolation, consent.** The attack runs only from
> sen-RT1 and only between ep-01 and ep-02, through range play arp-path,
> which refuses any other address. It is a person-in-the-middle attack:
> outside a lab it is illegal and it breaks networks. The "files" are
> made up.

## Briefing

What you already know. Answer in two or three lines each before you start; there are no wrong answers.

- How does a computer find another device on its own local network?
- What happens when two devices claim the same address?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them in view while you work.

1. How does an attacker get between two devices on the same network, and what evidence proves it?
2. Which defenses prevent the attack, which only detect it, and which limit the damage?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../../range-builds.md), before the lab starts. A
**supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../../classroom-use.md)).

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Background traffic | Range play **office-traffic** on ep-01 fetches a made-up file from ep-02 over plain HTTP (port 8000) every 30 seconds, and signs in to it once a minute |
| Red team | Range play **arp-path** ready on sen-RT1, aimed at 10.44.0.61 and 10.44.0.62 only |
| Students on ep-01 | A **student** account on ep-01 that can read its ARP table (ip neigh needs no sudo) |
| Paperwork | LIVE sign-off and lab agreements on file |

## What students learn

- **ARP** turns an IP address into a hardware (MAC) address on the local
  network, and it believes whatever answer arrives, which is why it can
  be poisoned.
- An on-path attacker sees, and can change, everything that is not
  **encrypted**.
- The evidence: **one MAC address claiming two IP addresses**, a flood of
  unrequested ARP replies, and a gateway or server whose MAC suddenly
  changed.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 3.1.A, 3.1.B, 3.2.A,
3.3.B, 3.5.E, skill 3.D; Security+ 2.4, 2.5.

## Part A: Normal (15 minutes)

1. **Record the truth.** On ep-01 (signed in as **student**):

   ```
   ip neigh show
   ```

   Write the MAC address listed for 10.44.0.62 (the file server). Then
   find each device's real MAC in Vela's Discovered hosts panel and
   confirm they match.
2. **Read normal traffic.** In Vela's Packet viewer, open a capture of
   ep-01 fetching the file. Write which packets are ARP and what they ask.

## Part B: The attack (25 minutes)

3. **The red operator starts arp-path** on sen-RT1:

   ```
   sudo vela-play arp-path --start
   ```

4. **The endpoint analyst checks again:**

   ```
   ip neigh show
   ```

   **You should see:** 10.44.0.62 now listed with a **different** MAC,
   the same MAC as 10.44.0.48 (sen-RT1).
5. **The network analyst checks the network's view.** In Vela, open the
   Alert queue and the Packet viewer.

   **You should see:** the alert **VELA ARP: one MAC claims two
   addresses** *(rule to build)* and, in the capture, ARP replies nobody
   asked for, every second or two, from sen-RT1's MAC.
6. **What can the attacker read?** The red operator opens Wireshark on
   sen-RT1, filters on http, and reads one file request and the sign-in.
   The group writes exactly what was exposed.
7. **Stop the attack:**

   ```
   sudo vela-play arp-path --stop
   ```

   Run ip neigh show on ep-01 again and time how long until the real MAC
   returns.

## Part C: Make the lie stop working (45 minutes)

Pick **two** defenses, apply them, then run the attack again.

| Defense | Where | How you prove it works |
|---|---|---|
| A static ARP entry for the file server | ep-01 (the range lead applies the line you write) | ip neigh show keeps the real MAC during the attack |
| Encrypt the file transfer (SSH copy instead of HTTP) | ep-01 and ep-02 | The red operator's capture shows only encrypted data |
| Port security: one known MAC per port | sw-01 (the range lead applies the settings you write) | sen-RT1's port drops frames that claim another device's MAC |
| An alert on MAC changes | Vela (already on from step 5) | Detects, does not prevent: note the time from start to alert |

8. **Write each change exactly** before it is applied (the command or the
   setting and its value).
9. **Attack again** and record what changed in the endpoint's table, the
   capture and the alerts.
10. **Rate the defenses:** which prevents, which detects, which limits the
    damage, and what each costs to run on 200 office computers.

## Evidence of learning

- The before, during and after ARP tables with the MACs that changed.
- The alert and the capture lines that prove the attack.
- The defense table: change, proof, rating.

## Debrief

What you learned. Answer each mission question with evidence from this lab, then the last question.

1. **Mission question 1.** How does an attacker get between two devices on the same network, and what evidence proves it? Cite the evidence that proves your answer.
2. **Mission question 2.** Which defenses prevent the attack, which only detect it, and which limit the damage? Cite the evidence that proves your answer.
3. The attacker had to be on the same network segment. Think ahead: how would splitting staff computers and servers into separate networks change who can even try this attack?

## Reset

Run arp-path --stop and office-traffic --stop. Remove any static ARP
entry from ep-01 and the port-security settings from sw-01, or restore
sw-01's saved baseline.

## Notes for parallax (draft only)

- Range plays arp-path and office-traffic *(to build)*. arp-path wraps
  arpspoof (dsniff) or bettercap, pinned to the two addresses, with
  forwarding on so the office traffic keeps flowing.
- The ARP rule *(to build)*: Zeek or a small Vela check that raises an
  alert when one MAC answers for two lab addresses.
- RouterOS port security on sw-01 (CRS326): bridge port settings or
  switch rules that pin a MAC per port; confirm the exact method on the
  real switch.
