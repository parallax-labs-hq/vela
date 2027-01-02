# Project 12: Data at rest

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Built from the single-topic labs listed below, now archived as
> review material. Tools marked *(to build)* don't exist yet; see
> [Tools to build](README.md#tools-to-build).

Gus Moreno, manager of WorstBuy's Gullwing Mall store in [Kestrel Bay](../kestrel-bay.md), left his laptop on the bus. Mr. Gary Pendergast found it and wants to return it, but first he reads the files "to find the owner", and he doesn't need the password. WorstBuy asks Seawall Security, the firm you work for, how bad that is. Your team plays the finder, then encrypts files and a whole drive and tries again. A key race shows why real keys are long. Finally the team controls who can read what on Left Coast Labs' shared server, using least privilege and a honeypot file that tells you when someone looks where they shouldn't.

| | |
|---|---|
| Unit | 5 |
| Days | 8 (about 400 minutes) |
| Mode | TEST, LIVE |
| Team | Finders (2), data owners and key keepers (2 to 3), access admins (2), scribe |
| Devices | ep-01, ops-01, ep-02, analyst seats |
| Missions | A. Lost laptop (3 days); B. Key length race (2 days); C. Need to know (3 days) |

> **Authorization, isolation, consent.** Every mission below states its
> own rules. They all come down to one: attacks run only from sen-RT1,
> only against the lab targets each mission names, on the closed lab network,
> with a supervising adult in the room. Every person and record is made up.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- Your phone asks for a code to unlock. If someone takes the storage chip out, does the code still protect your photos?
- Who in a school should be able to read student grades? Who shouldn't?

## Mission questions

Your team must be able to answer these by the end of the campaign. Keep
them in view while you work: each mission adds evidence.

1. What does a sign-in password protect on a lost device, and how does encryption change that?
2. Why does key length matter, and what happens if the key is weak or lost?
3. How do access controls and least privilege protect data on a shared system, and how do you catch someone looking?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../range-builds.md) before each mission.
A **supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../classroom-use.md)).

### For Mission A: Lost laptop

| Item | Ready when |
|---|---|
| USB stick | Range play **lost-laptop** fills the stick with made-up store files: a staff list, a supplier price sheet, a customer export with made-up card numbers, and a note with a Wi-Fi password |
| ep-01 and ops-01 | OpenSSL and cryptsetup installed (both are in Debian: sudo apt install openssl cryptsetup) |

### For Mission B: Key length race

| Item | Ready when |
|---|---|
| Race script | vela-race on every analyst seat and ops-01: it locks a made-up message with a key of N bits and brute-forces it, printing tries and time |
| Graph | A spreadsheet app on one seat per pair |

### For Mission C: Need to know

| Item | Ready when |
|---|---|
| ep-02 | Range play **research-lab34** creates the made-up staff accounts and groups (table below) and the folders under /srv/research, all owned by root with permissions 777 (the mess students fix) |
| Admin access | Each pair signs in to ep-02 as **sysadmin** (sudo allowed) from ops-01, with its own copy of the tree (/srv/research-PAIR) |
| auditd | Installed on ep-02 (sudo apt install -y auditd) and running |
| Animus | Running on ep-02: sudo vela-animus start --ack owner-or-consent --bind 10.44.0.62 |
| Paperwork | Lab agreements on file |

### The made-up Left Coast Labs staff and folders

| Person (account) | Job | Group |
|---|---|---|
| Ana Ruiz (aruiz) | Lead researcher | research |
| Ben Okafor (bokafor) | Researcher | research |
| Cleo Park (cpark) | Patent reviewer | legal |
| Dev Shah (dshah) | Summer intern | interns |
| Eli Moss (emoss) | IT administrator | it |

| Folder | Holds | Classification |
|---|---|---|
| /srv/research/prototypes | Designs for unreleased boards | Confidential |
| /srv/research/patents | Patent drafts | Confidential |
| /srv/research/handbook | Lab safety handbook | Internal |
| /srv/research/intern-projects | Intern work | Internal |

## What you learn

### Mission A: Lost laptop

- **Data states**: at rest (on a drive), in transit (on the network), in
  use (in memory). This mission is about **at rest**.
- **Symmetric encryption**: the same key locks and unlocks. **AES** is the
  standard. A password becomes a key through a slow **key derivation
  function** (PBKDF2), so guessing is expensive.
- **File encryption** protects one file; **full-disk encryption** (LUKS on
  Linux, BitLocker on Windows, FileVault on Mac) protects everything,
  including files you forgot about.
- Lose the key, lose the data. **Key management** is the hard part.

### Mission B: Key length race

- **Brute force** tries every key. **Key space** = 2 to the power of the
  key length, so each extra bit **doubles** the work.
- **Symmetric** keys (AES): 128 bits is out of reach of brute force.
  **Asymmetric** keys (RSA) are attacked by factoring, a shortcut, so they
  must be much longer for the same strength.
- Guidance changes as computers improve; organizations follow published
  key-length guidance such as NIST's.

### Mission C: Need to know

- Data is protected by its **state** (at rest, in transit, in use) and
  its **classification**.
- **Access control models**: role-based, rule-based, discretionary,
  mandatory, and **least privilege** above all.
- Linux permissions: owner, group, others; read, write, execute; numeric
  (750) and symbolic (u=rwx,g=rx,o=) forms; **ACLs** for exceptions.
- **Detection** for data: access logs and honeypot files.

## Objectives this campaign meets

Kept in [labs.json](../labs.json): AP Cybersecurity 5.1.A, 5.2.A, 5.2.C, 5.2.D, 5.3.A, 5.3.B, 5.4.B, 5.6.A, 5.6.B; Security+ 1.4, 3.3, 4.6.

## Mission A: Lost laptop (3 days)

A store manager's laptop was left on a bus. The finder doesn't need the
password: they pull the drive and read it from another computer. The team
plays the finder first, on a USB stick of made-up store files, and sees
how much a lost device gives away. Then the team encrypts single files
with a password, builds an encrypted drive, "loses" it again, and tries
to read it. Allow three class periods (about 150 minutes).

Leans on College Board topic 5.3 (how encryption protects files;
symmetric encryption with OpenSSL).

**Roles for this mission:** Finders (2), data owners (2), key keepers (1 to 2), scribe.

> **Authorization, isolation, consent.** Every file is made up and comes
> from the range play. Wipe the USB stick at the end. Never try to open
> a drive you found that isn't yours: return it.

### Part A: Be the finder (30 minutes)

1. **Plug the stick into ops-01** (the finder's computer) and look:

   ```
   lsblk
   ls -la /media/$USER/*
   ```

2. **List everything a finder could use**, and classify each file:
   public, internal, confidential or regulated.

### Part B: Encrypt files (40 minutes)

3. **Data owners encrypt** each confidential file on ep-01 with AES and a
   passphrase the key keepers choose:

   ```
   openssl enc -aes-256-cbc -pbkdf2 -iter 600000 -salt -in customers.csv -out customers.csv.enc
   shred -u customers.csv
   ```

   Official manual: [openssl-enc](https://docs.openssl.org/master/man1/openssl-enc/).
4. **Look inside** the encrypted file. What can you tell from it?

   ```
   head -c 64 customers.csv.enc | xxd
   ```

5. **Decrypt** with the right passphrase, then try a wrong one. What
   happens?

   ```
   openssl enc -d -aes-256-cbc -pbkdf2 -iter 600000 -in customers.csv.enc -out customers.csv
   ```

### Part C: Encrypt the whole drive (50 minutes)

6. **Build an encrypted drive** as a file on ep-01, so no real disk is
   ever at risk:

   ```
   fallocate -l 64M vault.img
   sudo cryptsetup luksFormat vault.img
   sudo cryptsetup open vault.img vault
   sudo mkfs.ext4 /dev/mapper/vault
   sudo mkdir -p /mnt/vault && sudo mount /dev/mapper/vault /mnt/vault
   ```

   Official manual: [cryptsetup](https://gitlab.com/cryptsetup/cryptsetup).
7. **Move every store file in**, unmount and close it, copy vault.img to
   the USB stick, and hand the stick to the finders:

   ```
   sudo umount /mnt/vault && sudo cryptsetup close vault
   ```

8. **Finders try again** on ops-01. What can they see now?

### Part D: Lose the key (30 minutes)

9. **The key keepers "forget"** the passphrase. Can anyone get the files
   back? Write a key management plan for the store: where passphrases
   and recovery keys live, who can use them, what happens when someone
   leaves.

### Evidence from Mission A

- The finder's list from Part A, classified.
- The encrypted file's first bytes and the failed wrong-passphrase
  attempt.
- The finder's second attempt against the encrypted drive.
- The key management plan.

Review material: the archived lab [Lost laptop](archive/lab-32-lost-laptop.md) has its own briefing and debrief questions for practice.

## Mission B: Key length race (2 days)

How long is long enough? The team races: each pair brute-forces a message
locked with a tiny key (8 bits, then 16, then 24, then 32) and times how
long each one takes. Then the team graphs the times, works out how long
a 128-bit key would take, and finds out why real keys are long and why
the advice on key length keeps changing. Allow two class periods (about
100 minutes).

Leans on College Board topic 5.4 (why key length affects security).

**Roles for this mission:** Pairs: one runs the race, one times and graphs.

> **Authorization, isolation, consent.** The race only cracks messages the
> script itself made. Nothing here touches another system.

### Part A: The race (40 minutes)

1. **Run each size** and fill the table:

   ```
   vela-race --bits 8
   vela-race --bits 16
   vela-race --bits 24
   vela-race --bits 32
   ```

   | Key length (bits) | Keys to try (2 to the N) | Tries it took | Time | Tries per second |
   |---|---|---|---|---|
   | 8 | 256 | | | |
   | 16 | 65,536 | | | |
   | 24 | | | | |
   | 32 | | | | |

2. **Final race.** Run 32 bits on ops-01 too. How much faster is it than
   a Pi?

### Part B: Do the math (30 minutes)

3. **Graph time against key length.** What shape is it?
4. **Extrapolate.** Using your tries per second, how long for 40 bits?
   56 bits (the old DES standard)? 128 bits? Write the 128-bit answer in
   years and compare it with the age of the universe (about 14 billion
   years).
5. **Add a million computers.** Does that change your 128-bit answer
   enough to matter?

### Part C: Why RSA needs more (30 minutes)

6. **Tiny RSA.** Factor a small RSA modulus:

   ```
   vela-race --rsa 32
   vela-race --rsa 48
   ```

   Factoring finds the private key without trying every key. Compare the
   times with the AES race at the same bit counts.
7. **Read the guidance**: [NIST SP 800-57 Part 1](https://csrc.nist.gov/pubs/sp/800/57/pt1/r5/final)
   compares key strengths. Find the RSA size it lists as about as strong
   as AES-128.

### Evidence from Mission B

- The race table and graph.
- The extrapolation to 128 bits with your working.
- The tiny-RSA times and the NIST comparison.

Review material: the archived lab [Key length race](archive/lab-33-key-length-race.md) has its own briefing and debrief questions for practice.

## Mission C: Need to know (3 days)

Left Coast Boardshop's board design team keeps its prototype research on a computer with
**no network connection to the rest of the company**. Researchers,
reviewers and a summer intern all share it. Students set the folder
permissions so each person gets **exactly** the access their job needs,
prove it by signing in as each one, and plant a **honeypot file** that
tells them when someone goes looking where they shouldn't. Allow three
class periods (about 150 minutes).

Leans on College Board Scenario 5A, Protecting Sensitive Data (set at
Left Coast Labs, the shop's design workshop).

**Roles for this mission:** Pairs.

> **Authorization, isolation, consent.** Only ep-02 and the made-up
> staff accounts and files this mission creates. The "research" is made-up
> text. Act as a staff member only with sudo -u on ep-02, never with
> anyone's real account.

### Part A: Decide who needs what (30 minutes)

1. **Write the access matrix**: for each person and folder, none, read,
   or read and write. Justify every "read and write" with the person's
   job.
2. **Choose the model.** Which access control model does your matrix use,
   and where do you need an exception that groups alone can't express?
3. **Classify the data's states.** For the prototype designs, write one
   protection for each state: at rest, in transit (if it ever leaves the
   computer), in use.

### Part B: Set it (50 minutes)

Official manuals: [chmod](https://manpages.debian.org/trixie/coreutils/chmod.1.en.html),
[chown](https://manpages.debian.org/trixie/coreutils/chown.1.en.html),
[setfacl](https://manpages.debian.org/trixie/acl/setfacl.1.en.html),
[getfacl](https://manpages.debian.org/trixie/acl/getfacl.1.en.html).

4. **See the mess.**

   ```
   ls -l /srv/research-PAIR
   ```

   **You should see:** every folder as drwxrwxrwx root root.
5. **Set owner and group** for each folder, for example:

   ```
   sudo chown aruiz:research /srv/research-PAIR/prototypes
   ```

6. **Set permissions** with both forms at least once:

   ```
   sudo chmod 770 /srv/research-PAIR/prototypes
   sudo chmod u=rwx,g=rx,o= /srv/research-PAIR/intern-projects
   ```

7. **Add the exceptions with ACLs**, for example read-only for the
   patent reviewer on prototypes:

   ```
   sudo setfacl -m u:cpark:rx /srv/research-PAIR/prototypes
   getfacl /srv/research-PAIR/prototypes
   ```

8. **Prove it.** For every cell of your matrix, test as that person:

   ```
   sudo -u dshah ls /srv/research-PAIR/prototypes
   sudo -u bokafor touch /srv/research-PAIR/prototypes/test.txt
   ```

   Fill a proof table: person, folder, expected, result. Fix any cell
   that doesn't match and test it again.

### Part C: The honeypot file (40 minutes)

9. **Plant a file** nobody has a reason to open, somewhere an insider
   might look:

   ```
   echo "made-up bait" | sudo tee /srv/research-PAIR/patents/2027-launch-pricing.txt
   ```

10. **Watch it.** Tell auditd to record every read of it:

    ```
    sudo auditctl -w /srv/research-PAIR/patents/2027-launch-pricing.txt -p r -k honeyfile-PAIR
    ```

    Vela can watch it too. **Animus** raises an alert when the file is read
    or changed, but it can't say who did it:

    ```
    sudo vela-watch add /srv/research-PAIR/patents/2027-launch-pricing.txt
    ```

    Wait one minute before the next step. Open Animus at
    http://10.44.0.62:8040.
11. **The insider test.** Another pair (playing the curious intern, as
    sudo -u dshah, and the reviewer, as sudo -u cpark) tries to read
    every file in your tree.
12. **Catch them:**

    ```
    sudo ausearch -k honeyfile-PAIR -i
    ```

    **You should see:** a record of who tried to open the bait, when, and
    whether it was allowed. In Animus, **This machine** shows **READ** only if
    someone really opened the file. Which of the two would you want to wake
    you up, and which would you want in court?
13. **Weigh detection controls** for the hardware lab: honeypot files,
    full access logging, and file hashes. For each: cost, how fast it
    finds a problem, legal or contract requirements it helps meet, and
    what it would miss.

### Evidence from Mission C

- The access matrix, the model choice and the data-states table.
- Every command you ran, with the proof table.
- The ausearch record and the detection comparison.

Review material: the archived lab [Need to know](archive/lab-34-need-to-know.md) has its own briefing and debrief questions for practice.

## Evidence of learning

Scored with the [campaign rubric](README.md#how-campaigns-are-scored).

Everything listed under each mission's evidence, plus the campaign's
deliverable:

- The finder's before-and-after lists, the key race graph and extrapolation, and the access control matrix with test results and the honeypot alert.

## Debrief

What you learned. Answer each mission question with evidence from this
campaign (name the mission it came from), then the last question.

1. **Mission question 1.** What does a sign-in password protect on a lost device, and how does encryption change that? Cite the evidence that proves your answer.
2. **Mission question 2.** Why does key length matter, and what happens if the key is weak or lost? Cite the evidence that proves your answer.
3. **Mission question 3.** How do access controls and least privilege protect data on a shared system, and how do you catch someone looking? Cite the evidence that proves your answer.
4. Look back: in Campaign 5 you watched data read off the wire. Which of today's protections would help there, and which wouldn't?

## Reset

### After Mission A

Wipe the stick and remove the practice files:

```
sudo cryptsetup close vault 2>/dev/null; rm -f vault.img *.enc
```

Run range play **lost-laptop --wipe** with the stick plugged in.

### After Mission B

Nothing to reset. Delete the race output files if you saved any.

### After Mission C

Remove the audit rule and the pair's tree, then run range play
**research-lab34 --remove**:

```
sudo auditctl -D
sudo rm -r /srv/research-PAIR
```

## Notes for parallax (draft only)

- Merged 2026-12-15 from Labs 32, 33, 34 (now in [archive](archive/)) into one campaign (parallax chose 16 campaigns).

### From Mission A

- Range play lost-laptop **built** (2026-12-22, draft): writes made-up files to the stick
  (card numbers from the published test-card ranges only).
- A 64 MB LUKS file on a Pi formats in seconds; LUKS2 uses Argon2 and
  takes about 1 GB RAM briefly while opening, fine on a Pi 4 GB kit.

### From Mission B

- vela-race **built** (2026-12-22, draft): a small Python script; toy cipher for 8 to 40
  bits (XOR stream from a key-seeded generator) and tiny RSA via
  trial division or Pollard rho. Runs in seconds on a Pi up to about 28
  bits; 32 bits takes minutes, which is the point.
- Could be a browser page instead, so it also runs on Chromebooks.

### From Mission C

- Range play research-lab34 **built** (2026-12-22, draft) creates the made-up accounts,
  groups and folders, one tree per pair.
- Animus file watch: **built 2026-12-29 (draft)**, the command vela-watch. It
  raises the alert in the This machine view, but can't name the person, so the
  auditd steps stay.
- The made-up staff names are new; logged for your veto.
