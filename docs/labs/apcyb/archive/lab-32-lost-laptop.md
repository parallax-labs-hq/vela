# Lab 32: Lost laptop

> **Archived 2026-12-15: review material.** Now part of [Project 12: Data at rest](../project-12-data-at-rest.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Uses OpenSSL and cryptsetup (LUKS), both from Debian, and made-up files
> only.

A store manager's laptop was left on a bus. The finder doesn't need the
password: they pull the drive and read it from another computer. The team
plays the finder first, on a USB stick of made-up store files, and sees
how much a lost device gives away. Then the team encrypts single files
with a password, builds an encrypted drive, "loses" it again, and tries
to read it. Allow three class periods (about 150 minutes).

Leans on College Board topic 5.3 (how encryption protects files;
symmetric encryption with OpenSSL).

| | |
|---|---|
| Unit | 5 · Securing Applications and Data |
| Mode | TEST (made-up data, no network needed) |
| Team | Finders (2), data owners (2), key keepers (1 to 2), scribe |
| Devices | ep-01 (the manager's laptop stand-in), ops-01 (the finder's computer), analyst seats, one USB stick per team |

> **Authorization, isolation, consent.** Every file is made up and comes
> from the range play. Wipe the USB stick at the end. Never try to open
> a drive you found that isn't yours: return it.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- Your phone asks for a code to unlock. If someone takes the storage
  chip out, does the code still protect your photos?
- What is the difference between hiding a key under the mat and not
  having a lock?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. What does a sign-in password protect on a lost device, and what does
   it not protect?
2. How does symmetric encryption protect files at rest, and what happens
   if the key is weak or lost?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../station-builds.md).

| Item | Ready when |
|---|---|
| USB stick | Range play **lost-laptop** *(to build)* fills the stick with made-up store files: a staff list, a supplier price sheet, a customer export with made-up card numbers, and a note with a Wi-Fi password |
| ep-01 and ops-01 | OpenSSL and cryptsetup installed (both are in Debian: sudo apt install openssl cryptsetup) |

## What you learn

- **Data states**: at rest (on a drive), in transit (on the network), in
  use (in memory). This lab is about **at rest**.
- **Symmetric encryption**: the same key locks and unlocks. **AES** is the
  standard. A password becomes a key through a slow **key derivation
  function** (PBKDF2), so guessing is expensive.
- **File encryption** protects one file; **full-disk encryption** (LUKS on
  Linux, BitLocker on Windows, FileVault on Mac) protects everything,
  including files you forgot about.
- Lose the key, lose the data. **Key management** is the hard part.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 5.2.A, 5.3.A, 5.3.B; Security+ 1.4, 3.3.

## Part A: Be the finder (30 minutes)

1. **Plug the stick into ops-01** (the finder's computer) and look:

   ```
   lsblk
   ls -la /media/$USER/*
   ```

2. **List everything a finder could use**, and classify each file:
   public, internal, confidential or regulated.

## Part B: Encrypt files (40 minutes)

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

## Part C: Encrypt the whole drive (50 minutes)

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

## Part D: Lose the key (30 minutes)

9. **The key keepers "forget"** the passphrase. Can anyone get the files
   back? Write a key management plan for the store: where passphrases
   and recovery keys live, who can use them, what happens when someone
   leaves.

## Evidence of learning

- The finder's list from Part A, classified.
- The encrypted file's first bytes and the failed wrong-passphrase
  attempt.
- The finder's second attempt against the encrypted drive.
- The key management plan.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** What does a sign-in password protect on a lost
   device, and what does it not protect? Cite the finder's list.
2. **Mission question 2.** How does symmetric encryption protect files at
   rest, and what happens if the key is weak or lost? Cite Parts C and D.
3. Look back: in Lab 14 you saw data in transit read on the wire. Which
   of today's tools would help there, and which would not?

## Reset

Wipe the stick and remove the practice files:

```
sudo cryptsetup close vault 2>/dev/null; rm -f vault.img *.enc
```

Run range play **lost-laptop --wipe** with the stick plugged in.

## Notes for parallax (draft only)

- Range play lost-laptop *(to build)*: writes made-up files to the stick
  (card numbers from the published test-card ranges only).
- A 64 MB LUKS file on a Pi formats in seconds; LUKS2 uses Argon2 and
  takes about 1 GB RAM briefly while opening, fine on a Pi 4 GB kit.
