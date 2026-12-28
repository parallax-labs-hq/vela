# Lab 13: Scan before they do

> **Archived 2026-12-15: review material.** Now part of [Campaign 5: Attacks on the wire](../project-05-attacks-on-the-wire.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.

**Harbor Point Clinic** (a made-up clinic) runs a public web portal for
appointments and bills and an internal file server for patient records.
Before it buys new firewalls, it borrows Left Coast Boardshop's security team for an
**authorized vulnerability assessment**. Students scan the clinic's lab
stand-ins from sen-RT1, turn raw scan output into rated risks, and, in
the same period, sit on the other side and watch their classmates' scans
arrive in Vela. Allow two class periods (about 100 minutes).

Leans on College Board Scenario 3A, Protecting Patient Medical Data (the
assessment before the design).

| | |
|---|---|
| Unit | 3 · Securing Networks |
| Mode | LIVE on the closed lab network |
| Teams | Pairs; each pair takes one turn as **scanners** at sen-RT1 and one as **watchers** in Vela |
| Devices | vela-01, sen-N1, sen-RT1, ep-10 (the patient portal), ep-02 (the records file server), analyst seats |

> **Authorization, isolation, consent.** The clinic's written scope for
> this lab is the scope file on sen-RT1: **10.44.0.70 and 10.44.0.62
> only**, today, during class. Scanning anything else, on any network,
> breaks the lab agreement and, outside a lab, the law. The clinic, its
> patients and its records are made up.

## Briefing

What you already know. Answer in two or three lines each before you start; there are no wrong answers.

- What is the difference between a locksmith checking your locks and a burglar trying them?
- What does an open port on a computer let other computers do?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them in view while you work.

1. What does a vulnerability scan reveal, and what makes it an assessment and not an attack?
2. How do raw scan findings become rated risks a manager can act on?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../../range-builds.md), before the lab starts. A
**supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../../classroom-use.md)).

| Item | Ready when |
|---|---|
| Range | Every listed device ends vela-check in **READY**; Vela in **LIVE** mode |
| Scope file | Loaded on sen-RT1 with sudo vela-play scope cyb-13 (it lists 10.44.0.70 and 10.44.0.62 and lands in /etc/vela/scope.txt) |
| Records server stand-in | On ep-02, range play **clinic-server** starts a plain HTTP file listing on port 8000 and an FTP service with made-up "records" (no real data) |
| Scanner seat | sen-RT1 signed in as **parallax**; a terminal open in /srv/redteam/lab13 |
| Paperwork | LIVE sign-off and lab agreements on file |

## What students learn

- A **vulnerability scan** finds open ports, the services behind them and
  their versions; that is the same reconnaissance an attacker does, with
  permission.
- Raw findings become **risk**: how bad if exploited, how easy to
  exploit, and whether attackers already exploit it in the wild.
- Scans are **loud**: a monitored network sees them, which is why
  attackers slow down and defenders watch.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 3.1, 3.1.B, 3.1.C,
3.5.A, 3.5.E, skill 3.D; Security+ 2.3, 4.3, 4.4.

## Part A: Scope and plan (10 minutes)

1. **Read the scope.** On sen-RT1:

   ```
   cat /etc/vela/scope.txt
   ```

   Write the two addresses and what each stands for at the clinic.
2. **Plan three scans** and predict, before you run them, what each will
   show: which hosts are up, which ports are open, which versions run.

## Part B: Scan (scanners, 25 minutes)

Official manual: [Nmap reference guide](https://nmap.org/book/man.html).

3. **Which hosts are up?**

   ```
   nmap -sn -iL /etc/vela/scope.txt
   ```

4. **Which ports are open?**

   ```
   sudo nmap -sS --top-ports 1000 -iL /etc/vela/scope.txt -oN ports.txt
   ```

5. **What runs on them?**

   ```
   sudo nmap -sV -p PORTS -iL /etc/vela/scope.txt -oN versions.txt
   ```

   Replace PORTS with the open ports from step 4, separated by commas.

   **You should see:** a table per host of port, state, service and
   version.

## Part C: Watch (watchers, during the other pair's scans)

6. **Open Vela** at http://10.44.0.10:8040.
7. **Catch each scan.** For each of the scanners' three steps, record the
   alert and the time it arrived:

   **You should see:** **VELA Ping sweep** for step 3 and **VELA Port
   scan: many ports probed in a short time** for step 4; step 5 may raise
   fewer alerts. Note which step was quietest and why.
8. **Swap roles** and repeat Parts B and C.

## Part D: From findings to risk (40 minutes)

9. **List every finding:** host, port, service, version, and what the
   service exposes (for example, an FTP service that allows anonymous
   sign-in, a web page listing files).
10. **Look up the versions.** In Vela, open the Lookups panel and search
    each product and version.

    **You should see:** matching CVE records (if any), whether CISA lists
    them as **known exploited**, and an EPSS score (how likely
    exploitation is in the next 30 days).
11. **Rate each finding:**

    | Finding | Impact if exploited (high, moderate, low) | How hard to exploit | Known exploited? | Overall risk | Recommended fix |
    |---|---|---|---|---|---|

12. **Write the assessment summary** for the clinic's manager (half a
    page): the top three risks, why patient data raises the stakes
    (health records are regulated data), and the fix for each.

## Evidence of learning

- ports.txt and versions.txt (lab output only; stays on sen-RT1's lab
  folder).
- The watchers' alert log with times.
- The rated findings table and the assessment summary.

## Debrief

What you learned. Answer each mission question with evidence from this lab, then the last question.

1. **Mission question 1.** What does a vulnerability scan reveal, and what makes it an assessment and not an attack? Cite the evidence that proves your answer.
2. **Mission question 2.** How do raw scan findings become rated risks a manager can act on? Cite the evidence that proves your answer.
3. Think ahead: the clinic will now put firewalls in front of the portal and the records. Based on your findings, which ports should a firewall leave reachable from outside, and which should it hide?

## Reset

Run range play **clinic-server --stop** on ep-02. Delete
/srv/redteam/lab13 on sen-RT1 after grading.

## Notes for parallax (draft only)

- Range play clinic-server *(to build)* starts and stops the records
  stand-in on ep-02 (HTTP listing on 8000, FTP with anonymous read).
- The Lookups panel needs its offline CVE, KEV and EPSS data loaded on
  vela-01; versions on ep-10 may not match real CVEs, so the play can
  run deliberately old, harmless service versions for richer lookups.
- Scope files follow the range tools convention: scripts/range/scopes/cyb-NN.txt, loaded with sudo vela-play scope cyb-NN.
