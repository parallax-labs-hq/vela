# Lab 33: Key length race

> **Archived 2026-12-15: review material.** Now part of [Project 12: Data at rest](../project-12-data-at-rest.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Uses a small race script *(to build)* that runs on any analyst seat.

How long is long enough? The team races: each pair brute-forces a message
locked with a tiny key (8 bits, then 16, then 24, then 32) and times how
long each one takes. Then the team graphs the times, works out how long
a 128-bit key would take, and finds out why real keys are long and why
the advice on key length keeps changing. Allow two class periods (about
100 minutes).

Leans on College Board topic 5.4 (why key length affects security).

| | |
|---|---|
| Unit | 5 · Securing Applications and Data |
| Mode | TEST (made-up messages, no network needed) |
| Team | Pairs: one runs the race, one times and graphs |
| Devices | analyst seats, ops-01 (the fastest computer in the room, for the final race) |

> **Authorization, isolation, consent.** The race only cracks messages the
> script itself made. Nothing here touches another system.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- A bike lock has 3 dials of 0 to 9. How many tries to open it for sure?
  What about 4 dials?
- Computers get faster every year. What does that mean for a lock that
  is "safe" today?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. How does each extra bit of key length change the work of guessing it?
2. Why are symmetric keys like AES 128 or 256 bits while RSA keys are
   2048 bits or more?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../station-builds.md).

| Item | Ready when |
|---|---|
| Race script *(to build)* | vela-race on every analyst seat and ops-01: it locks a made-up message with a key of N bits and brute-forces it, printing tries and time |
| Graph | A spreadsheet app on one seat per pair |

## What you learn

- **Brute force** tries every key. **Key space** = 2 to the power of the
  key length, so each extra bit **doubles** the work.
- **Symmetric** keys (AES): 128 bits is out of reach of brute force.
  **Asymmetric** keys (RSA) are attacked by factoring, a shortcut, so they
  must be much longer for the same strength.
- Guidance changes as computers improve; organizations follow published
  key-length guidance such as NIST's.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 5.3.A, 5.4.B; Security+ 1.4.

## Part A: The race (40 minutes)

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

## Part B: Do the math (30 minutes)

3. **Graph time against key length.** What shape is it?
4. **Extrapolate.** Using your tries per second, how long for 40 bits?
   56 bits (the old DES standard)? 128 bits? Write the 128-bit answer in
   years and compare it with the age of the universe (about 14 billion
   years).
5. **Add a million computers.** Does that change your 128-bit answer
   enough to matter?

## Part C: Why RSA needs more (30 minutes)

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

## Evidence of learning

- The race table and graph.
- The extrapolation to 128 bits with your working.
- The tiny-RSA times and the NIST comparison.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** How does each extra bit of key length change
   the work of guessing it? Cite your table.
2. **Mission question 2.** Why are symmetric keys like AES 128 or 256 bits
   while RSA keys are 2048 bits or more? Cite Part C.
3. Look back: in Lab 32 a passphrase became the AES key. If AES-256 is
   out of reach, what is the easier thing for an attacker to guess?

## Reset

Nothing to reset. Delete the race output files if you saved any.

## Notes for parallax (draft only)

- vela-race *(to build)*: a small Python script; toy cipher for 8 to 40
  bits (XOR stream from a key-seeded generator) and tiny RSA via
  trial division or Pollard rho. Runs in seconds on a Pi up to about 28
  bits; 32 bits takes minutes, which is the point.
- Could be a browser page instead, so it also runs on Chromebooks.
