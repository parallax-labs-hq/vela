# Project 9: Patch and harden

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Built from the single-topic labs listed below, now archived as
> review material. Tools marked *(to build)* don't exist yet; see
> [Tools to build](README.md#tools-to-build).

Left Coast Boardshop, the online skate and snowboard company in [Kestrel Bay](../kestrel-bay.md), still runs **Ticket Desk** version 1.0 from **Patchwork Software** on ep-02, and has asked Seawall Security, the firm you work for, to fix that. ep-02 is out of date and built to be easy, not safe. The red cell finds its outdated software first, from the outside. Your team matches each version to its known flaws, decides what to patch first and patches through the lab's own package shelf. Then you audit the host, close the doors it doesn't need, add a host firewall and prove the machine still does its job.

| | |
|---|---|
| Unit | 4 |
| Days | 6 (about 300 minutes) |
| Mode | LIVE |
| Team | Red cell (1 to 2), vulnerability analysts (2), patch and hardening crew (2), change manager (1) |
| Devices | ep-02, ep-10, sen-RT1, vela-01, sen-N1, ops-01, analyst seats |
| Missions | A. Patch day (3 days); B. Harden the host (3 days) |

> **Authorization, isolation, consent.** Every mission below states its
> own rules. They all come down to one: attacks run only from sen-RT1,
> only against the lab targets in the loaded scope
> (sudo vela-play scope cyb-p09), on the closed lab network,
> with a supervising adult in the room. Every person and record is made up.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- Your phone says "Update available." Why do people put it off?
- A firewall exists on the router already. Why would one computer need its own?

## Mission questions

Your team must be able to answer these by the end of the campaign. Keep
them in view while you work: each mission adds evidence.

1. How does an attacker turn an outdated version or an open service into a way in?
2. How do you decide what to patch and harden first, and prove the change worked without breaking anything?
3. How does a host-based firewall protect one device?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../range-builds.md) before each mission.
A **supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../classroom-use.md)).

### For Mission A: Patch day

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Package shelf | On vela-01, the shelf holds the current Debian updates for ep-02, downloaded over the update network before class; the update path is then closed. ep-02 points apt at http://10.44.0.10:8041/debian |
| Outdated app | Range play **legacy-app** installs the made-up "Ticket Desk" version 1.0 on ep-02 (a web page on port 8080 that shows its version and accepts a default sign-in). Version 1.1 is on the shelf with a made-up advisory |
| Lookups | Vela's Lookups panel loaded with a recent CVE, KEV and EPSS snapshot before class |

### For Mission B: Harden the host

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| ep-02 | Range play **soft-host** turns on the "easy" settings: extra services (a print service, a file share, an old FTP server), root sign-in over SSH allowed, no host firewall. It saves the starting config first |
| Lynis | Installed on ep-02 before class over the update network (sudo apt install lynis) |
| The job | The service owner card on the team share says what ep-02 must keep doing: serve SSH to ops-01 and the web page on port 8080 to the lab |

## What you learn

### Mission A: Patch day

- **Vulnerability** (a flaw), **exploit** (code that uses it),
  **CVE** (the flaw's public ID), **CVSS** (how bad), **KEV** (known to be
  used by attackers right now), **EPSS** (how likely to be used soon).
- **Zero-day** versus **known** vulnerabilities, and why most attacks use
  known ones.
- **Patch management**: inventory, prioritize, test, schedule a change
  window, patch, verify, keep a rollback.

### Mission B: Harden the host

- **Hardening**: remove what you don't need, lock what you keep, log
  what happens. Each service is a door; fewer doors, fewer ways in.
- **Host-based firewall** (nftables on Linux): default-deny inbound,
  allow only what the job needs, from only who needs it.
- **Secure remote sign-in**: no root over SSH, keys instead of
  passwords where possible.
- An **audit score** is a guide, not a goal: a change that breaks the
  job isn't a fix.

## Objectives this campaign meets

Kept in [labs.json](../labs.json): AP Cybersecurity 4.1.C, 4.3.A, 4.3.C, 4.3.D; Security+ 2.3, 2.5, 4.1, 4.3.

## Mission A: Patch day (3 days)

Most break-ins don't use clever new tricks. They use a flaw that was
fixed months ago on a machine nobody patched. The red cell finds the
outdated software first, from the outside. The blue cell matches each
version to its known flaws, decides what to patch first, patches through
the lab's own package shelf (never the internet), and proves the fix with
the same scan the red cell used. Allow three class periods (about 150
minutes).

Leans on College Board topics 4.1 (how adversaries exploit device
vulnerabilities) and 4.3 (why updates and patches improve security).

**Roles for this mission:** Red cell (1 to 2, version scan), vulnerability analysts (2), patch crew (2), change manager (1, owns the plan and the rollback).

> **Authorization, isolation, consent.** The red cell's version scan runs
> only from sen-RT1 against ep-02 and ep-10. Patches come only from the
> package shelf on vela-01; the lab network never reaches the internet.

### Part A: The red cell looks first (30 minutes)

1. **Version scan** from sen-RT1 with range play **scan-versions**
   against ep-02 and ep-10. The play prints each open port,
   the software and its version.
2. **Blue watches** the scan arrive in Vela at http://10.44.0.10:8040
   (**Alert queue**, **Event stream**) and writes down what the attacker
   just learned.

### Part B: Match versions to flaws (40 minutes)

3. **List what's outdated** on ep-02 (ask the shelf what is newer):

   ```
   sudo apt update
   apt list --upgradable
   ```

4. **Look each one up** in Vela's **Lookups** panel by package and
   version: its CVEs, CVSS score, KEV yes or no, and EPSS. Read the
   made-up Patchwork Software advisory for Ticket Desk on the team share too.
5. **Fill the triage table** and sort it:

   | Software | Version now | Fixed in | CVE or advisory | CVSS | KEV? | EPSS | Reachable from the network? | Priority |
   |---|---|---|---|---|---|---|---|---|
   | | | | | | | | | |

   Official sources: [CISA KEV catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog),
   [FIRST EPSS](https://www.first.org/epss/), [NVD](https://nvd.nist.gov/).

### Part C: Patch day (50 minutes)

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

### Part D: Prove it (30 minutes)

9. **The red cell scans again** with **scan-versions**. Compare the two
   scans line by line.
10. **Close the ticket**: what changed, what is still outdated and why
    (for example, no fix exists yet), and when you'll check again.

### Evidence from Mission A

- The red cell's before and after scans.
- The sorted triage table with reasons for the order.
- The change plan and the closed ticket.

Review material: the archived lab [Patch day](archive/lab-26-patch-day.md) has its own briefing and debrief questions for practice.

## Mission B: Harden the host (3 days)

A fresh install is built to be easy, not safe. The team audits ep-02 with
a hardening tool and writes down its score, closes the findings one at a
time (unused services, a host firewall, remote sign-in settings), and
lets the red cell scan before and after. The goal is a higher score
**and** a machine that still does its job. Allow three class periods
(about 150 minutes).

Leans on College Board topic 4.3 (protecting devices: host-based
firewall and other controls).

**Roles for this mission:** Auditors (2), hardeners (2), red cell (1 to 2), service owner (1, says what ep-02 must keep doing).

> **Authorization, isolation, consent.** The red cell scans only ep-02
> from sen-RT1. Keep one SSH session open from ops-01 the whole time
> you change firewall or SSH settings, so a mistake can't lock you out.

### Part A: Score the soft host (40 minutes)

1. **The red cell scans** ep-02 with range play **port-scan** and posts
   the list of open ports.
2. **Audit** on ep-02 and write down the hardening index:

   ```
   sudo lynis audit system --quick | tee ~/lynis-before.txt
   ```

   Official site: [Lynis by CISOfy](https://cisofy.com/lynis/).
3. **Pick your targets**: from the warnings and suggestions, choose the
   eight that matter most for this machine's job. Write why for each.

### Part B: Close the doors (60 minutes)

4. **Remove what the job doesn't need.** List running services, then
   stop and disable the extras:

   ```
   systemctl list-units --type=service --state=running
   sudo systemctl disable --now <service-name>
   ```

5. **Lock remote sign-in.** In /etc/ssh/sshd_config set PermitRootLogin
   no, then test from ops-01 in a **second** session before closing the
   first:

   ```
   sudo nano /etc/ssh/sshd_config
   sudo systemctl reload ssh
   ```

6. **Add a host firewall** that allows SSH only from ops-01 and port 8080
   from the lab network, and drops everything else inbound:

   ```
   sudo nft add table inet host
   sudo nft add chain inet host input '{ type filter hook input priority 0; policy drop; }'
   sudo nft add rule inet host input ct state established,related accept
   sudo nft add rule inet host input iif lo accept
   sudo nft add rule inet host input ip saddr 10.44.0.91 tcp dport 22 accept
   sudo nft add rule inet host input ip saddr 10.44.0.0/24 tcp dport 8080 accept
   sudo nft list ruleset
   ```

   Official manual: [nftables wiki](https://wiki.nftables.org/).

### Part C: Prove it (50 minutes)

7. **Audit again** and compare the index:

   ```
   sudo lynis audit system --quick | tee ~/lynis-after.txt
   ```

8. **The red cell scans again.** Which ports are gone? Which are
   filtered? Can sen-RT1 still reach SSH?
9. **The service owner tests the job**: SSH from ops-01 works, the page
   on 8080 loads from an analyst seat. If anything broke, fix it and say
   what it cost.
10. **Watch the drops** in Vela at http://10.44.0.10:8040: what does a
    blocked scan look like from the sensor's side?

### Evidence from Mission B

- Before and after hardening index, and the eight chosen findings.
- Before and after red-cell scans.
- The firewall ruleset with one line explaining each rule.
- The service owner's sign-off.

Review material: the archived lab [Harden the host](archive/lab-27-harden-the-host.md) has its own briefing and debrief questions for practice.

## Evidence of learning

Scored with the [campaign rubric](README.md#how-campaigns-are-scored).

Everything listed under each mission's evidence, plus the campaign's
deliverable:

- The triage table and change plan, before-and-after audits and scans, and the host firewall rules with one line explaining each.

## Debrief

What you learned. Answer each mission question with evidence from this
campaign (name the mission it came from), then the last question.

1. **Mission question 1.** How does an attacker turn an outdated version or an open service into a way in? Cite the evidence that proves your answer.
2. **Mission question 2.** How do you decide what to patch and harden first, and prove the change worked without breaking anything? Cite the evidence that proves your answer.
3. **Mission question 3.** How does a host-based firewall protect one device? Cite the evidence that proves your answer.
4. Think ahead: ep-02 is now patched and locked down, yet anyone with a staff password can still sign in. What would make a stolen password worth less?

## Reset

### After Mission A

Run range play **legacy-app --reset** on ep-02 to put Ticket Desk 1.0
back for the next team. Leave the Debian updates installed.

### After Mission B

Run range play **soft-host --reset** on ep-02. It restores the saved
starting config, removes the nftables table and puts the extra services
back for the next team.

## Notes for parallax (draft only)

- Merged 2026-12-15 from Labs 26, 27 (now in [archive](archive/)) into one campaign (parallax chose 16 campaigns).

### From Mission A

- Package shelf on vela-01 is **built** (2026-12-29, draft) as `vela-shelf`:
  apt-cacher-ng served on 10.44.0.10:8041 with a /debian remap; filled over
  the update network before class, then closed (offline mode). Cost on
  vela-01 is disk only (a few hundred MB). The live fill needs the update
  network.
- Ticket Desk **built** (2026-12-22, draft) as range play legacy-app: the web app itself
  at 1.0/1.1 (the patch is legacy-app --upgrade). Packaging it as a real .deb
  on the package shelf is still to build.
- Lookups snapshot must be refreshed before class; KEV and EPSS change
  daily.

### From Mission B

- Range play soft-host **built** (2026-12-22, draft): enables cups, samba and vsftpd if
  installed (else a labelled stand-in listener on each port), sets
  PermitRootLogin yes, saves the starting state to /etc/vela/soft-host/ for --reset.
- The nftables lines are not saved across reboot on purpose; saving them
  (/etc/nftables.conf) is an extension.
- Lynis on a Pi: a quick audit takes about a minute of CPU, no lasting
  cost.
