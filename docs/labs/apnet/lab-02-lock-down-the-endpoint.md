# Lab 2: Lock down the endpoint

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

ep-01 works again (Lab 1), but nobody has asked what it exposes. Before
it goes back on the network, the security team wants it hardened. Your
team finds every way in, closes what the device doesn't need, and then
**requests a scan** from the security team to prove the work, the way
an organization does it: the people who harden a system are not the
people who test it.

Teams of 2 or 3, two class periods.

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. What is a port, and why would a computer have any open?
2. Name one way someone could get into a computer without knowing its password.

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. Which doors (ports and services) does ep-01 need for its job, and which should be closed?
2. How do the inside view (what's listening) and the outside view (a scan) differ?
3. How do you prove a device is hardened to someone who doesn't trust your word?

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| ep-01 | **The device to harden**: the administrator has added a few extra services to it | 10.44.0.61 |
| ops-01 | **Your seat**: you work on ep-01 over ssh and watch Vela | 10.44.0.91 |
| sen-RT1 | **The security team's scanner**: the administrator runs it when you request a scan | 10.44.0.48 |
| sen-N1, vela-01 | Watch the scan on the wire | 10.44.0.21, 10.44.0.10 |
| rsw-01 | The lab network | 10.44.0.1 |

## Administrator: before class

| Item | Ready when |
|---|---|
| Station | The [reference station](../../setup/reference-station.md) runs in LIVE mode; sen-RT1 is cabled to rsw-01 ether8 as in [Provision sen-RT1](../../setup/provision-sen-rt1.md) |
| Extra services | Planted on ep-01 from the instructor packet **(to build: vela-fault, "exposed" set)**: labeled, harmless services that listen on the lab port |
| Scan requests | A paper or shared-form request ticket per team (target, ports, time window, who asked) |
| Authorization | sen-RT1 runs only from adm-01's instructions, only against ep-01, only inside the closed lab ([classroom use](../../classroom-use.md)) |

The scan the administrator runs from sen-RT1 for each request (one
line, the same every time):

```
nmap -sS -sV -p- 10.44.0.61
```

At the end: clear the "exposed" set with the fault tool, remove the
students' firewall rules with the fault tool's reset (it removes only
the table the students made), turn back on any service a team disabled
that ep-01 needs, and run sudo vela-check on ep-01 to READY.

## What students learn

- **Attack surface**: every listening port is a door; a device should
  open only the doors its job needs.
- **Threats to a device**: weak or default passwords, unneeded services,
  missing updates, physical access.
- **Controls**: turn off what isn't needed, a host firewall, strong
  credentials, least privilege.
- **Verify from the outside**: a hardening job isn't done until an
  independent scan agrees.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 1.3, 1.4 |
| CompTIA Network+ (N10-009) | 1.4, 4.1, 4.3 |
| Cisco CCNA (200-301) | 5.1 |
| AP Cybersecurity | 4.1 |

## Steps

### Period 1. Find the doors

1. **Request a baseline scan.** Fill in a scan request for ep-01 (target,
   "all ports", a 10-minute window). While it runs, watch Vela at
   http://10.44.0.10:8040: what alerts appear, and what severity?
2. **List the doors from the inside.** On ep-01:

```
sudo ss -tulpn
```

   Make a table: port, protocol (TCP or UDP), the program listening,
   and whether it listens on every address (0.0.0.0) or only on the
   device itself (127.0.0.1).
3. **Compare** your table with the scan results the administrator hands
   back. Which ports appear in both? Any that appear in only one, and
   why?
4. **Decide.** ep-01's job is to be a watched endpoint that administrators
   reach over ssh. For each port, write **keep** or **close**, with a
   reason. Then list other risks you see: the account's password, who
   has sudo, the last update date (ls -l /var/lib/apt/lists shows it).

### Period 2. Close them and prove it

5. **Turn off what isn't needed.** For each service you marked close:

```
sudo systemctl disable --now SERVICE-NAME
```

   (Put the service's name in place of SERVICE-NAME; ss showed it.) Log
   each one.
6. **Add a host firewall** that allows only what you kept. Write the
   rule set as a table first (allow ssh from the admin and ops seats,
   allow replies to ep-01's own connections, drop the rest), then build
   it with nftables, one rule at a time, testing ssh from ops-01 after
   each rule so you never lock yourself out.
7. **Request the after scan.** Same target, same ports. Watch Vela again.
8. **Compare** before and after: ports, alerts, and what an attacker
   would now see.
9. **Write the hardening record**: what you found, what you changed and
   why, the before and after scans, and the risks that remain.

## Evidence of learning

- The door table, the keep or close decisions, and the firewall rule
  table.
- The before-and-after scan comparison with Vela's alerts.
- The hardening record.

## Safety

- Only the administrator runs sen-RT1. Students never scan anything.
- Test ssh after every firewall rule. If you lose access, tell the
  administrator: adm-01 can still reach ep-01.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. In one sentence, what is ep-01's job, and how did that sentence
   decide which ports you kept?
2. Your ss list and the outside scan didn't match exactly. What does
   each view show that the other can't?
3. Why should someone other than the person who hardened a system run
   the test that proves it?
4. Lab 1 asked whether ep-01 was fast. This lab asked whether it was
   safe. Name one change you made today that could have made ep-01
   slower or harder to support, and whether it was worth it.
5. A host firewall protects one computer. What would protect every
   device on the network at once, and where would it have to sit?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| vela-fault, "exposed" set | Adds and removes labeled, harmless services that listen on the lab port, and resets the students' host firewall | **to build** |
| Provision ops-01 | The team seat | **to build** |

## Open questions for parallax

1. **Who runs the scan?** The administrator from sen-RT1 (written this
   way), or a student "security team" under supervision?
2. **Host firewall tool.** nftables directly (what Debian ships), or ufw
   as a simpler first step?
