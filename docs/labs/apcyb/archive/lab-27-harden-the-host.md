# Lab 27: Harden the host

> **Archived 2026-12-15: review material.** Now part of [Project 9: Patch and harden](../project-09-patch-and-harden.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Uses Lynis (a free hardening audit tool) and nftables, both from Debian.

A fresh install is built to be easy, not safe. The team audits ep-02 with
a hardening tool and writes down its score, closes the findings one at a
time (unused services, a host firewall, remote sign-in settings), and
lets the red cell scan before and after. The goal is a higher score
**and** a machine that still does its job. Allow three class periods
(about 150 minutes).

Leans on College Board topic 4.3 (protecting devices: host-based
firewall and other controls).

| | |
|---|---|
| Unit | 4 · Securing Devices |
| Mode | LIVE on the closed lab network |
| Team | Auditors (2), hardeners (2), red cell (1 to 2), service owner (1, says what ep-02 must keep doing) |
| Devices | ep-02, ops-01, sen-RT1, vela-01, sen-N1, analyst seats |

> **Authorization, isolation, consent.** The red cell scans only ep-02
> from sen-RT1. Keep one SSH session open from ops-01 the whole time
> you change firewall or SSH settings, so a mistake can't lock you out.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- What's the difference between locking your front door and having no
  door you don't use?
- A firewall exists on the router already. Why would one computer need
  its own?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. What makes a default install easier to attack, and which changes
   reduce that the most?
2. How does a host-based firewall protect one device, and how do you
   prove it does?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../station-builds.md). A **supervising adult** signs
off LIVE mode and is in the room while sen-RT1 runs.

| Item | Ready when |
|---|---|
| Station | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| ep-02 | Range play **soft-host** *(to build)* turns on the "easy" settings: extra services (a print service, a file share, an old FTP server), root sign-in over SSH allowed, no host firewall. It saves the starting config first |
| Lynis | Installed on ep-02 before class over the update network (sudo apt install lynis) |
| The job | The service owner card on the team share says what ep-02 must keep doing: serve SSH to ops-01 and the web page on port 8080 to the lab |

## What you learn

- **Hardening**: remove what you don't need, lock what you keep, log
  what happens. Each service is a door; fewer doors, fewer ways in.
- **Host-based firewall** (nftables on Linux): default-deny inbound,
  allow only what the job needs, from only who needs it.
- **Secure remote sign-in**: no root over SSH, keys instead of
  passwords where possible.
- An **audit score** is a guide, not a goal: a change that breaks the
  job isn't a fix.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 4.1.C, 4.3.A, 4.3.D; Security+ 2.5, 4.1.

## Part A: Score the soft host (40 minutes)

1. **The red cell scans** ep-02 with range play **port-scan** and posts
   the list of open ports.
2. **Audit** on ep-02 and write down the hardening index:

   ```
   sudo lynis audit system --quick | tee ~/lynis-before.txt
   ```

   Official site: [Lynis by CISOfy](https://cisofy.com/lynis/).
3. **Pick your targets**: from the warnings and suggestions, choose the
   eight that matter most for this machine's job. Write why for each.

## Part B: Close the doors (60 minutes)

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

## Part C: Prove it (50 minutes)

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

## Evidence of learning

- Before and after hardening index, and the eight chosen findings.
- Before and after red-cell scans.
- The firewall ruleset with one line explaining each rule.
- The service owner's sign-off.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** What makes a default install easier to attack,
   and which changes reduce that the most? Cite the two audits.
2. **Mission question 2.** How does a host-based firewall protect one
   device, and how do you prove it does? Cite the second scan.
3. Look back: in Lab 21 you built firewalls between networks. If the
   network firewall already blocks an attacker, what does this host
   firewall still add?

## Reset

Run range play **soft-host --reset** on ep-02. It restores the saved
starting config, removes the nftables table and puts the extra services
back for the next team.

## Notes for parallax (draft only)

- Range play soft-host *(to build)*: installs and enables cups, samba and
  vsftpd (or lighter stand-ins), sets PermitRootLogin yes, saves configs
  to /etc/vela/soft-host/ for reset.
- The nftables lines are not saved across reboot on purpose; saving them
  (/etc/nftables.conf) is an extension.
- Lynis on a Pi: a quick audit takes about a minute of CPU, no lasting
  cost.
