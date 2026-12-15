# Lab 25: The connected tractor

> **Archived 2026-12-15: review material.** Now part of [Project 8: Know your devices](../project-08-know-your-devices.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Needs the IoT controller simulator on ep-03 *(to build)*.

**Prairie Line Equipment** (made up) is about to ship a tractor whose
controller talks to the farm office over the network: speed, location,
seeding rate, remote stop. Students are the security engineers asked to
sign off before launch. They **assess** a working stand-in of the
controller, show what an attacker could do with it, **harden** it, and
prove every fix with a rescan. Allow three class periods (about 150
minutes).

Leans on College Board Scenario 4A, Designing Secure Connected Farm
Equipment.

| | |
|---|---|
| Unit | 4 · Securing Devices |
| Mode | LIVE on the closed lab network |
| Teams | Groups of three: assessor (sen-RT1), engineer (ep-03 console), analyst (Vela) |
| Devices | ep-03 (the tractor controller), ep-01 (the farm office computer), sen-RT1, vela-01, sen-N1, analyst seats |

> **Authorization, isolation, consent.** The controller is a simulator on
> ep-03; nothing drives a real machine. Scans and sign-in attempts go
> only to 10.44.0.63 from sen-RT1. Never test a real vehicle, farm
> machine or other connected device: in the real world that is illegal
> and can hurt people.

## Briefing

What you already know. Answer in two or three lines each before you start; there are no wrong answers.

- Name three things in a home or on a farm that connect to the internet but are not computers.
- Who updates the software on those devices, and how often?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them in view while you work.

1. What makes a connected device risky, and why does its job (its criticality) change the rating?
2. Which hardening changes close the most risk, and how do you prove they worked?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../../station-builds.md), before the lab starts. A
**supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../../classroom-use.md)).

| Item | Ready when |
|---|---|
| Station | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Controller simulator *(to build)* | Range play **tractor --reset** on ep-03 starts the controller as shipped: a web panel on port 80 with a default sign-in, Telnet on 23 with the same default, plain-text telemetry to ep-01 every 5 seconds on UDP 5005, and a "remote stop" command with no sign-in |
| Engineer access | Each group's engineer signs in to ep-03 as **engineer** (sudo allowed for this lab) from ops-01 |
| Paperwork | LIVE sign-off and lab agreements on file |

## What students learn

- **IoT and embedded devices** often ship with default passwords, old
  services such as Telnet and unencrypted messages, and they are hard to
  patch once sold.
- Risk depends on the device's **criticality**: a tractor that can be
  stopped or steered remotely is a safety problem, not only a data one.
- **Hardening**: change defaults, close unneeded ports and services,
  encrypt or authenticate commands, add a host firewall, plan for
  updates.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 4.1, 4.1.A, 4.1.C,
4.1.D, 4.3.A, 4.3.C, 4.3.D, 4.4.B; Security+ 2.3, 4.1.

## Part A: Assess (45 minutes)

1. **What does it expose?** At sen-RT1:

   ```
   sudo nmap -sS -sV -p 1-10000 10.44.0.63
   sudo nmap -sU -p 5005 10.44.0.63
   ```

   **You should see:** ports 23 and 80 open, and UDP 5005.
2. **Read the telemetry.** The analyst opens Vela at
   http://10.44.0.10:8040, Packet viewer, newest capture from ep-03 to
   ep-01. Write what one telemetry message says.

   **You should see:** readable text with speed, location and seeding
   rate.
3. **Try the default.** The assessor looks up the default sign-in in the
   made-up Prairie Line manual (on the lab share) and tries it on the web
   panel at http://10.44.0.63 from sen-RT1's browser.
4. **Remote stop.** With the range lead watching, the assessor sends
   the stop command described in the manual from sen-RT1. The
   simulator's screen shows the tractor stopping.
5. **Watch from the defense.** The analyst records every alert and
   events for 10.44.0.63 during steps 1 to 4. Which steps did Vela see,
   and which looked like normal traffic?
6. **Rate the risks:**

   | Weakness | What an attacker could do | Device criticality | Risk (high, moderate, low) |
   |---|---|---|---|

## Part B: Harden (60 minutes)

The engineer makes the changes on ep-03; the group decides them first.

7. **Change the default password** in the controller's web panel to a
   made-up passphrase.
8. **Turn off Telnet** in the controller's settings page (or stop its
   service):

   ```
   sudo systemctl disable --now tractor-telnet
   ```

9. **Require a key for remote stop** (the controller's "command key"
   setting) and turn on **encrypted telemetry** (the "TLS telemetry"
   setting).
10. **Add a host firewall** that allows only what the farm office needs.
    Write the rule table first (port, protocol, from where, allow or
    drop), then apply it with nftables. The first lines:

    ```
    sudo nft add table inet farm
    sudo nft add chain inet farm input '{ type filter hook input priority 0; policy drop; }'
    sudo nft add rule inet farm input ct state established,related accept
    ```

    Add one accept rule per line in your table, for example only the
    farm office at 10.44.0.61 to the web panel.
11. **Plan updates.** Write how Prairie Line should deliver fixes to
    tractors already in fields (signed updates, how farmers learn of
    them, what happens to a tractor that never updates).

## Part C: Prove it (35 minutes)

12. **Rescan** from sen-RT1 with the same commands as step 1, and retry
    steps 3 and 4.

    **You should see:** port 23 closed, port 80 filtered for sen-RT1,
    the default sign-in refused, and remote stop rejected.
13. **Read the telemetry again** in the Packet viewer.

    **You should see:** a TLS handshake and unreadable data.
14. **Fill the before-and-after table** for every weakness: the fix, the
    test, the result, the evidence.

## Evidence of learning

- The assessment table with evidence.
- Every hardening change, written exactly.
- The before-and-after table and the update plan.
- A one-page memo to the Prairie Line manager: ship or don't ship, and
  why.

## Debrief

What you learned. Answer each mission question with evidence from this lab, then the last question.

1. **Mission question 1.** What makes a connected device risky, and why does its job (its criticality) change the rating? Cite the evidence that proves your answer.
2. **Mission question 2.** Which hardening changes close the most risk, and how do you prove they worked? Cite the evidence that proves your answer.
3. Think ahead: an embedded controller may never run antivirus or detailed logging. If an attacker did get in, where else could you look for evidence that something changed?

## Reset

Flush the host firewall and reset the controller to its shipped state:

```
sudo nft delete table inet farm
sudo vela-play tractor --reset
```

## Notes for parallax (draft only)

- IoT controller simulator *(to build)*: a small Python service on ep-03
  with a web panel, a Telnet front, UDP telemetry, a stop command, and
  settings for password, command key and TLS telemetry, all reset by one
  command. No real control protocol needed.
- The made-up Prairie Line manual and expected scan results go on the
  instructor site.
- Prairie Line Equipment is a new made-up name; logged for your veto.
