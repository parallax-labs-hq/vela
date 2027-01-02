# Lab 36: Sealed messages

> **Archived 2026-12-15: review material.** Now part of [Campaign 13: Trust on the wire](../project-13-trust-on-the-wire.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> The shared drop server is range play drop-server *(to build)*.

Analysts at Seawall Security and engineers at Left Coast Boardshop need to send
each other incident notes across a network they don't fully trust. Students work in pairs to
**generate key pairs, swap public keys, and send encrypted files** over
the lab network, watch what an eavesdropper sees, and then catch a file
the red team **swapped** on the way by checking its hash and signature.
Allow three class periods (about 150 minutes).

Leans on College Board Scenario 5B, Sending Encrypted Messages.

| | |
|---|---|
| Unit | 5 · Securing Applications and Data |
| Mode | LIVE on the closed lab network |
| Teams | Pairs: partner A on ep-01, partner B on ep-02; the red operator rotates at sen-RT1 |
| Devices | ep-01, ep-02, ep-10 (the shared drop server), sen-RT1, vela-01, sen-N1, analyst seats |

> **Authorization, isolation, consent.** Messages are made up. Private
> keys never leave the machine they were made on and are deleted at the
> end of class. The red team may only replace files on the lab drop
> server, never touch a partner's machine.

## Briefing

What you already know. Answer in two or three lines each before you start; there are no wrong answers.

- How could two people who have never met agree on a secret code without anyone overhearing?
- How would you know if someone changed a file before you received it?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them in view while you work.

1. Which key encrypts and which decrypts, and why do real systems combine AES and RSA?
2. How do a hash and a signature show that a file was changed, and who sent it?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../../range-builds.md), before the lab starts. A
**supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../../classroom-use.md)).

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Drop server | Range play **drop-server** on ep-10 serves http://10.44.0.70:8090/ where anyone on the lab network can upload and download files (plain HTTP on purpose) |
| Accounts | Partner A signs in to ep-01 and partner B to ep-02 as **student**, each in a folder named for the pair (~/lab36-PAIR) |
| Paperwork | LIVE sign-off and lab agreements on file |

## What students learn

- **Symmetric** encryption (AES) uses one shared key: fast, but the key
  must be shared safely.
- **Asymmetric** encryption (RSA) uses a key pair: encrypt with the
  **receiver's public key**, and only the receiver's **private key**
  decrypts. Real systems use RSA to protect an AES key.
- **Key length** sets the work: an n-bit key has 2ⁿ possible keys.
- A **hash** shows whether a file changed; a **signature** shows who sent
  it.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 5.3.A, 5.3.B, 5.4.A,
5.4.B, 5.4.C, 5.6.D; Security+ 1.4.

Official manual for every command below:
[OpenSSL documentation](https://docs.openssl.org/3.0/man1/).

## Part A: Plain first (15 minutes)

1. **Partner A writes a made-up note** and uploads it as plain text:

   ```
   echo "Made-up incident note: rotate the lab router password tonight." > note.txt
   curl -F "file=@note.txt" http://10.44.0.70:8090/upload
   ```

2. **Look at it on the wire.** In Vela (http://10.44.0.10:8040), open
   the Packet viewer and the newest capture from ep-01 to ep-10.

   **You should see:** the note's words in readable text.

## Part B: Keys (30 minutes)

3. **Each partner makes a key pair** on their own machine:

   ```
   openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out private.pem
   openssl pkey -in private.pem -pubout -out public-NAME.pem
   ```

   Replace NAME with your first name. **private.pem never leaves your
   machine.**
4. **Swap public keys** through the drop server: upload yours, download
   your partner's.
5. **Key length.** A 3072-bit RSA key is believed as hard to break as a
   128-bit AES key. How many possible 128-bit keys are there? If a
   computer tried a trillion keys per second, about how many years would
   half of them take?

## Part C: Seal and send (40 minutes)

6. **Partner A encrypts the note with a fresh AES key:**

   ```
   openssl rand -hex 32 > aes.key
   openssl enc -aes-256-cbc -pbkdf2 -in note.txt -out note.enc -pass file:aes.key
   ```

7. **Partner A locks the AES key with partner B's public key** and signs
   the sealed note with their own private key:

   ```
   openssl pkeyutl -encrypt -pubin -inkey public-B.pem -in aes.key -out aes.key.enc
   openssl dgst -sha256 -sign private.pem -out note.sig note.enc
   sha256sum note.enc > note.enc.sha256
   ```

   Replace public-B.pem with your partner's public key file.
8. **Upload** note.enc, aes.key.enc and note.sig to the drop server.
   **Read note.enc.sha256 aloud** to your partner: that is the
   out-of-band copy.
9. **Look on the wire again** in the Packet viewer.

   **You should see:** unreadable data where the note was.
10. **Partner B opens it:**

    ```
    openssl dgst -sha256 -verify public-A.pem -signature note.sig note.enc
    openssl pkeyutl -decrypt -inkey private.pem -in aes.key.enc -out aes.key
    openssl enc -d -aes-256-cbc -pbkdf2 -in note.enc -out note.txt -pass file:aes.key
    cat note.txt
    ```

    **You should see:** "Verified OK", then the note.
11. **Swap roles** and send one back.

## Part D: The swap (35 minutes)

12. **The red operator replaces** one pair's note.enc on the drop server
    with a different file of the same name (any made-up file).
13. **Partner B checks before opening:**

    ```
    sha256sum note.enc
    openssl dgst -sha256 -verify public-A.pem -signature note.sig note.enc
    ```

    **You should see:** a hash that doesn't match the one read aloud, and
    "Verification failure".
14. **Explain** what each check proved, and what an attacker would need
    to fool the signature check.

## Part E: The engineer's note (30 minutes)

15. Write a half-page note for Left Coast Boardshop's engineers: which key to use for
    encrypting and for signing, why AES and RSA work together, how to
    share public keys safely (and why reading the hash aloud helped), and
    how to protect private keys.

## Evidence of learning

- The plaintext and encrypted captures (your own made-up note).
- Every command and its output, including "Verified OK".
- The swap detection and the engineer's note.

## Debrief

What you learned. Answer each mission question with evidence from this lab, then the last question.

1. **Mission question 1.** Which key encrypts and which decrypts, and why do real systems combine AES and RSA? Cite the evidence that proves your answer.
2. **Mission question 2.** How do a hash and a signature show that a file was changed, and who sent it? Cite the evidence that proves your answer.
3. In Lab 4 HTTPS hid a password on an evil twin. Using today's work, explain what is happening underneath HTTPS: what is shared publicly, and what never leaves a machine?

## Reset

Each student deletes their lab folder, private key included:

```
rm -r ~/lab36-PAIR
```

Run range play **drop-server --stop** on ep-10 (it deletes every upload).

## Notes for parallax (draft only)

- Range play drop-server *(to build)*: a tiny upload and download page on
  ep-10, plain HTTP on purpose, wiped on stop.
- The course's lab platform lists OpenSSL on analyst workstations; Debian
  and Raspberry Pi OS include it, so no install step is needed.
- Check the OpenSSL version on the endpoints (3.x expected) during the dry
  run.
