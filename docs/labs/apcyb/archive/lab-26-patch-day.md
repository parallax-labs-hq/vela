# Lab 26: Patch day

> **Archived 2026-12-15: review material.** Now part of [Project 9: Patch and harden](../project-09-patch-and-harden.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Uses Vela's Lookups panel (CVE, KEV, EPSS), a lab package shelf on
> vela-01 *(to build)* and one made-up outdated app *(to build)*.

Most break-ins don't use clever new tricks. They use a flaw that was
fixed months ago on a machine nobody patched. The red cell finds the
outdated software first, from the outside. The blue cell matches each
version to its known flaws, decides what to patch first, patches through
the lab's own package shelf (never the internet), and proves the fix with
the same scan the red cell used. Allow three class periods (about 150
minutes).

Leans on College Board topics 4.1 (how adversaries exploit device
vulnerabilities) and 4.3 (why updates and patches improve security).

| | |
|---|---|
| Unit | 4 · Securing Devices |
| Mode | LIVE on the closed lab network |
| Team | Red cell (1 to 2, version scan), vulnerability analysts (2), patch crew (2), change manager (1, owns the plan and the rollback) |
| Devices | ep-02, ep-10, sen-RT1, vela-01, sen-N1, analyst seats |

> **Authorization, isolation, consent.** The red cell's version scan runs
> only from sen-RT1 against ep-02 and ep-10. Patches come only from the
> package shelf on vela-01; the lab network never reaches the internet.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- Your phone says "Update available." Why do people put it off, and what
  could happen while they wait?
- If a company announces a flaw and its fix on the same day, who learns
  about the flaw at the same moment as the customers?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. How does an attacker turn an outdated version number into a way in?
2. How do you decide what to patch first, and how do you prove a patch
   worked without breaking anything?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../station-builds.md). A **supervising adult** signs
off LIVE mode and is in the room while sen-RT1 runs.

| Item | Ready when |
|---|---|
| Station | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Package shelf *(to build)* | On vela-01, the shelf holds the current Debian updates for ep-02, downloaded over the update network before class; the update path is then closed. ep-02 points apt at http://10.44.0.10:8041/debian |
| Outdated app *(to build)* | Range play **legacy-app** installs the made-up "Ticket Desk" version 1.0 on ep-02 (a web page on port 8080 that shows its version and accepts a default sign-in). Version 1.1 is on the shelf with a made-up advisory |
| Lookups | Vela's Lookups panel loaded with a recent CVE, KEV and EPSS snapshot before class |

## What you learn

- **Vulnerability** (a flaw), **exploit** (code that uses it),
  **CVE** (the flaw's public ID), **CVSS** (how bad), **KEV** (known to be
  used by attackers right now), **EPSS** (how likely to be used soon).
- **Zero-day** versus **known** vulnerabilities, and why most attacks use
  known ones.
- **Patch management**: inventory, prioritize, test, schedule a change
  window, patch, verify, keep a rollback.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 4.1.C, 4.3.A, 4.3.C; Security+ 2.3, 4.3.

## Part A: The red cell looks first (30 minutes)

1. **Version scan** from sen-RT1 with range play **scan-versions**
   *(to build)* against ep-02 and ep-10. The play prints each open port,
   the software and its version.
2. **Blue watches** the scan arrive in Vela at http://10.44.0.10:8040
   (**Alert queue**, **Event stream**) and writes down what the attacker
   just learned.

## Part B: Match versions to flaws (40 minutes)

3. **List what's outdated** on ep-02 (ask the shelf what is newer):

   ```
   sudo apt update
   apt list --upgradable
   ```

4. **Look each one up** in Vela's **Lookups** panel by package and
   version: its CVEs, CVSS score, KEV yes or no, and EPSS. Read the
   made-up Ticket Desk advisory on the team share too.
5. **Fill the triage table** and sort it:

   | Software | Version now | Fixed in | CVE or advisory | CVSS | KEV? | EPSS | Reachable from the network? | Priority |
   |---|---|---|---|---|---|---|---|---|
   | | | | | | | | | |

   Official sources: [CISA KEV catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog),
   [FIRST EPSS](https://www.first.org/epss/), [NVD](https://nvd.nist.gov/).

## Part C: Patch day (50 minutes)

6. **The change manager writes the plan**: what, in what order, who, how
   you'll test, and the rollback. Back up first:

   ```
   dpkg -l > ~/before-patch.txt
   ```

7. **Patch** in priority order:

   ```
   sudo apt install --only-upgrade ticket-desk
   sudo apt upgrade
   ```

8. **Test**: is Ticket Desk still working on port 8080? Do the services
   that were running before still run?

## Part D: Prove it (30 minutes)

9. **The red cell scans again** with **scan-versions**. Compare the two
   scans line by line.
10. **Close the ticket**: what changed, what is still outdated and why
    (for example, no fix exists yet), and when you'll check again.

## Evidence of learning

- The red cell's before and after scans.
- The sorted triage table with reasons for the order.
- The change plan and the closed ticket.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** How does an attacker turn an outdated version
   number into a way in? Cite the first scan and one Lookups entry.
2. **Mission question 2.** How do you decide what to patch first, and
   how do you prove a patch worked without breaking anything? Cite your
   triage order and the second scan.
3. Look back: in Lab 24 the antivirus missed what it had no signature
   for. What does a zero-day have in common with that, and what other
   controls still help when no patch exists?

## Reset

Run range play **legacy-app --reset** on ep-02 to put Ticket Desk 1.0
back for the next team. Leave the Debian updates installed.

## Notes for parallax (draft only)

- Package shelf on vela-01 *(to build)*: apt-cacher-ng or a plain apt
  mirror of only ep-02's packages, served on 10.44.0.10:8041; filled over
  the update network before class. Cost on vela-01 is disk only (a few
  hundred MB).
- Ticket Desk *(to build)*: a tiny made-up web app packaged as .deb 1.0
  and 1.1 with a made-up advisory, so every team has at least one finding
  even when ep-02 is fully updated.
- Lookups snapshot must be refreshed before class; KEV and EPSS change
  daily.
