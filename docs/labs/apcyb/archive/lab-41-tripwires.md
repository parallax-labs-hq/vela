# Lab 41: Tripwires

> **Archived 2026-12-15: review material.** Now part of [Project 15: Catch and respond](../project-15-catch-and-respond.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Uses a honeypot on sen-H1 *(to build)*, honeypot files, and a hash
> baseline made with sha256sum.

A tripwire is something nobody should ever touch, so anyone who touches
it is suspect. The team sets three kinds: a **honeypot** device that
looks like a file server, **honeypot files** with tempting names on a
real server, and a **hash baseline** that notices when an important file
changes. The red cell gets a mission to find and take the store's
supplier contracts. The team measures how fast each tripwire fired, and
what got past all three. Allow three class periods (about 150 minutes).

Leans on College Board topic 5.6 (detecting attacks on data: honeypot
files, hashes and access logs).

| | |
|---|---|
| Unit | 5 · Securing Applications and Data |
| Mode | LIVE on the closed lab network |
| Team | Trap setters (2 to 3), red cell (2), watch floor (1 to 2), timekeeper |
| Devices | sen-H1 (the honeypot), ep-02 (the real file server), sen-RT1, sen-N1, vela-01, analyst seats |

> **Authorization, isolation, consent.** The red cell works only from
> sen-RT1 against sen-H1 and ep-02, with the made-up accounts on the
> practice card. Every file is made up.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- Why would a bank keep a stack of marked bills in the drawer?
- How could you tell if someone changed one word in a 50-page document
  while you were away?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. How do honeypots, honeypot files and hashes each detect an attack on
   data?
2. Which tripwire fired fastest, which missed, and what does a false
   negative cost?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../station-builds.md). A **supervising adult** signs
off LIVE mode and is in the room while sen-RT1 runs.

| Item | Ready when |
|---|---|
| Station | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Honeypot *(to build)* | sen-H1 at 10.44.0.45 runs a fake file server (SSH and a file share that accept the made-up "guest" sign-in) and reports every touch to Vela |
| File server | Range play **file-server** *(to build)* on ep-02 creates /srv/share with made-up folders (contracts, payroll, menus) and the made-up staff accounts |
| Red | The practice card (instructor site) gives the red cell its mission and one leaked staff password |

## What you learn

- **Honeypot**: a decoy system with no real job; any traffic to it is
  suspicious. **Honeypot file** (honeyfile): a decoy file with a tempting
  name; any read is suspicious.
- **Hashes** (SHA-256) fingerprint a file: change one byte, the hash
  changes completely. A **baseline** of hashes catches changes, not
  reads.
- **Access logs** record who opened what. Each control has a different
  speed and a different blind spot; together they're stronger.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 5.6.A, 5.6.B, 5.6.C, 5.6.D; Security+ 1.2, 4.4.

## Part A: Set the tripwires (50 minutes)

1. **Honeypot.** Confirm sen-H1 shows up in Vela at
   http://10.44.0.10:8040 (**Discovered hosts**) and that a test touch
   from an analyst seat raises an alert. Note how long it took.
2. **Honeypot files.** On ep-02, plant two files with names an attacker
   can't resist, and watch them with the audit system:

   ```
   sudo cp /srv/share/menus/spring.txt "/srv/share/contracts/ALL-SUPPLIER-CONTRACTS-2027.txt"
   sudo auditctl -w "/srv/share/contracts/ALL-SUPPLIER-CONTRACTS-2027.txt" -p r -k honeyfile
   ```

   Official manual: [auditctl](https://manpages.debian.org/trixie/auditd/auditctl.8.en.html).
3. **Hash baseline.** Fingerprint every real contract and save the list
   off the server:

   ```
   sudo find /srv/share/contracts -type f -exec sha256sum {} + > ~/baseline.sha256
   ```

## Part B: The mission (50 minutes)

4. **The red cell** has 30 minutes to find the supplier contracts and
   change one price in one contract, using only the leaked password.
   It doesn't know which machine is real.
5. **The watch floor** calls out each alert. The timekeeper logs:

   | Tripwire | Fired? | Time after the red cell started | What it showed |
   |---|---|---|---|
   | Honeypot (sen-H1) | | | |
   | Honeypot file | | | |
   | Hash check | | | |
   | Access log | | | |

6. **Run the hash check** every 5 minutes:

   ```
   sha256sum -c --quiet ~/baseline.sha256
   ```

   (The audit log for the honeyfile is sudo ausearch -k honeyfile.)

## Part C: Count the misses (50 minutes)

7. **The red cell tells all**: every step, which machine it touched first,
   and which file it changed.
8. **Compare**: which steps did no tripwire catch? Why? What would have
   caught them?
9. **Recommend**: for the store's file server, which detection controls,
   checked how often, and who reads the alerts?

## Evidence of learning

- The tripwire table with times.
- The hash check output showing the changed file.
- The misses list and the recommendation.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** How do honeypots, honeypot files and hashes
   each detect an attack on data? Cite the tripwire table.
2. **Mission question 2.** Which tripwire fired fastest, which missed,
   and what does a false negative cost? Cite the misses list.
3. Look back: in Lab 34 a single honeypot file caught a curious user.
   What did adding a honeypot device and hashes add, and what did they
   cost?

## Reset

Remove the watch and the planted files, and reset the file server:

```
sudo auditctl -W "/srv/share/contracts/ALL-SUPPLIER-CONTRACTS-2027.txt" -p r -k honeyfile
```

Run range play **file-server --reset** on ep-02 and **honeypot --reset**
on sen-H1.

## Notes for parallax (draft only)

- Honeypot on sen-H1 *(to build)*: a light honeypot (OpenCanary or
  Cowrie, both in or near Debian) reporting to Vela; tiny RAM cost on a
  Pi. Role sen-H1 at .45 is already in the range table.
- auditd adds small CPU cost on ep-02 with one watch.
- Animus file watch *(to build)* could replace the auditctl step later.
