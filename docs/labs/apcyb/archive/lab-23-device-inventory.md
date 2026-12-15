# Lab 23: Device inventory

> **Archived 2026-12-15: review material.** Now part of [Project 8: Know your devices](../project-08-know-your-devices.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Uses Vela's Discovered hosts panel and a scoped discovery scan.

You can't protect a device you don't know you have. The team builds the
station's asset inventory from scratch: what Vela sees passively, what a
scoped discovery scan finds, and what the range's own records say. Then
the team classifies every device by type, rates each one's risk by how
critical it is and what data it holds, and hunts for the device that is
on the network but on nobody's list. Allow two class periods (about 100
minutes).

Leans on College Board topic 4.1 (devices, their vulnerabilities and
their risk).

| | |
|---|---|
| Unit | 4 · Securing Devices |
| Mode | LIVE on the closed lab network |
| Team | Passive watchers (2), scanners (2), records clerk, risk raters (the whole team in Part C) |
| Devices | vela-01, sen-N1, ops-01, ep-01, ep-02, ep-03, ep-10, ap-01, analyst seats |

> **Authorization, isolation, consent.** The discovery scan runs only from
> ops-01 and only against 10.44.0.0/24, the lab network this team owns.
> Never scan any other network: a scan of a network you don't own can be
> a crime, even if it changes nothing.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- How many devices in your home connect to the internet? Count them, then
  ask someone at home to count. Did you get the same number?
- Which of those devices would hurt most to lose, and why?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. What kinds of computing devices does an organization have, and how do
   you find all of them, including ones nobody listed?
2. How do you rate a device's risk, and which device on this station
   carries the most?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../station-builds.md). A **supervising adult** signs
off LIVE mode.

| Item | Ready when |
|---|---|
| Station | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Records | Range play **asset-sheet** puts the station's official asset list on the team share *(to build)*. It is out of date on purpose: one device is missing and one is listed that is gone |
| Stray device | Range play **stray --start** *(to build)* brings up one unlisted device on the lab network (a made-up camera on ep-03). The range lead does not say which one |
| Normal traffic | Range play **office-traffic** running on ep-01 |

## What you learn

- **Device types**: workstations, servers, network gear, mobile devices,
  and **IoT** (cameras, sensors, controllers) that often ship with weak
  defaults and no updates.
- **Discovery**: passive (watch the traffic) finds what talks; active (a
  scoped scan) finds what answers; records find what should be there.
  None of them alone finds everything.
- **Risk rating**: likelihood (how exposed and how weak) times impact
  (how critical, what data). Document it in an inventory so the next
  person doesn't start over.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 4.1.A, 4.1.C, 4.1.D; Security+ 4.1, 4.3.

## Part A: Three ways to look (40 minutes)

1. **Passive.** In Vela at http://10.44.0.10:8040, open **Discovered
   hosts**. Copy every address, MAC vendor and first-seen time into the
   team inventory sheet. Leave the panel open: new devices appear as they
   talk.
2. **Active.** On ops-01, run a discovery scan of the lab network only,
   then a service scan of what it found:

   ```
   sudo nmap -sn 10.44.0.0/24 -oN ~/discovery.txt
   sudo nmap -sV --top-ports 100 -iL <(grep -oE '10\.44\.0\.[0-9]+' ~/discovery.txt) -oN ~/services.txt
   ```

   Official manual: [Nmap host discovery](https://nmap.org/book/man-host-discovery.html).
3. **Records.** Open the asset list from the team share. Mark each row
   **seen passive**, **seen active**, **both** or **not seen**.

## Part B: Find the stray (20 minutes)

4. **Compare the three lists.** Which device is on the network but not
   in the records? Which is in the records but not on the network?
5. **Identify the stray.** Use its open ports, its MAC vendor and what it
   talks to in **Top talkers**. Write what you think it is and who you
   would ask about it in a real organization.

## Part C: Rate the risk (40 minutes)

6. **Classify** every device: workstation, server, network device, IoT
   or other.
7. **Rate each one** on two 1-to-3 scales and multiply:

   | Device | Type | Criticality (1 to 3) | Data it holds (1 to 3) | Exposure (open services, defaults, updates) | Risk score | Owner |
   |---|---|---|---|---|---|---|
   | | | | | | | |

8. **Pick the top three** and write one sentence each on the first thing
   you would fix.

## Evidence of learning

- The team inventory: every device, how it was found, type and owner.
- The stray device, identified with evidence.
- The risk table and the top three.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** What kinds of computing devices does an
   organization have, and how do you find all of them, including ones
   nobody listed? Cite which method found the stray.
2. **Mission question 2.** How do you rate a device's risk, and which
   device on this station carries the most? Cite your risk table.
3. Look back: in Lab 8 you built a risk register for a whole
   organization. How is rating one device the same, and what did you
   need here that you didn't need there?

## Reset

Run **stray --stop** and **office-traffic --stop**. Keep the inventory on
the team share: later labs use it.

## Notes for parallax (draft only)

- Range plays asset-sheet and stray *(to build)*: stray could be a second
  address on ep-03 with a fake camera web page and a made-up MAC from the
  documentation range.
- ops-01 has no provisioning guide yet; any analyst seat on the lab
  network with Nmap works for now.
- The inventory sheet is a natural starting point for the course's Unit 4
  scenario project.
