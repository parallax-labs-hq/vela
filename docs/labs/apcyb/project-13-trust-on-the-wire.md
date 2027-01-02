# Project 13: Trust on the wire

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Built from the single-topic labs listed below, now archived as
> review material. Tools marked *(to build)* don't exist yet; see
> [Tools to build](README.md#tools-to-build).

Left Coast Boardshop, the online skate and snowboard company in [Kestrel Bay](../kestrel-bay.md), runs on **Nimbus Nest**, a cloud host, and WorstBuy's web store is moving to HTTPS. Both are clients of Seawall Security, the firm you work for. Encryption on a disk is one thing; encryption between two people who have never met is harder. Your team exchanges public keys, seals files for each other and catches a swapped file by its hash. Then you run your own certificate authority, put WorstBuy's web store on HTTPS and learn to read the browser warning when the red cell steps into the path with a fake certificate.

| | |
|---|---|
| Unit | 5 |
| Days | 6 (about 300 minutes) |
| Mode | LIVE |
| Team | Key exchangers (pairs), CA operators (2), web admins (2), red cell (1 to 2) |
| Devices | ep-01, ep-02, ep-10, sen-RT1, vela-01, sen-N1, ops-01, analyst seats |
| Missions | A. Sealed messages (3 days); B. Certificates (3 days) |

> **Authorization, isolation, consent.** Every mission below states its
> own rules. They all come down to one: attacks run only from sen-RT1,
> only against the lab targets in the loaded scope
> (sudo vela-play scope cyb-p13), on the closed lab network,
> with a supervising adult in the room. Every person and record is made up.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- How would you send a secret to someone you've never met, through a messenger you don't trust?
- What does the padlock in your browser tell you? What doesn't it tell you?

## Mission questions

Your team must be able to answer these by the end of the campaign. Keep
them in view while you work: each mission adds evidence.

1. Which key encrypts, which signs and which checks, and why can't an attacker forge them?
2. How do hashes and signatures prove a file or a website wasn't changed?
3. What does a certificate warning mean, and what happens if users click past it?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../range-builds.md) before each mission.
A **supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../classroom-use.md)).

### For Mission A: Sealed messages

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Drop server | Range play **drop-server** on ep-10 serves http://10.44.0.70:8090/ where anyone on the lab network can upload and download files (plain HTTP on purpose) |
| Accounts | Partner A signs in to ep-01 and partner B to ep-02 as **student**, each in a folder named for the pair (~/lab36-PAIR) |
| Paperwork | LIVE sign-off and lab agreements on file |

### For Mission B: Certificates

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Names | Every analyst seat resolves store.lab.example to 10.44.0.70 (a line in /etc/hosts, or the lab DNS if your range runs it) |
| HTTPS front door | Range play **https-door** on ep-10 can put a web proxy on port 443 in front of the store, using a certificate file the team provides |
| Red | Range play **fake-cert** ready on sen-RT1: places sen-RT1 on the path between one analyst seat and ep-10 and serves the store with a self-made certificate |

## What you learn

### Mission A: Sealed messages

- **Symmetric** encryption (AES) uses one shared key: fast, but the key
  must be shared safely.
- **Asymmetric** encryption (RSA) uses a key pair: encrypt with the
  **receiver's public key**, and only the receiver's **private key**
  decrypts. Real systems use RSA to protect an AES key.
- **Key length** sets the work: an n-bit key has 2ⁿ possible keys.
- A **hash** shows whether a file changed; a **signature** shows who sent
  it.

### Mission B: Certificates

- **Public key** shares, **private key** stays secret. To **encrypt**
  for someone, use their public key. To **sign**, use your own private
  key; anyone checks it with your public key.
- A **certificate** is a public key plus a name, **signed** by a CA. The
  browser trusts it because it trusts the CA that signed it (the
  **chain of trust**).
- A **warning** means the chain or the name didn't check out. Clicking
  past it removes the protection that stops an on-path attacker.

## Objectives this campaign meets

Kept in [labs.json](../labs.json): AP Cybersecurity 5.2.B, 5.3.A, 5.3.B, 5.4.A, 5.4.B, 5.4.C, 5.6.D; Security+ 1.4.

## Mission A: Sealed messages (3 days)

Seawall's analysts and Left Coast Boardshop's engineers need to send each other
incident notes across a network they don't fully trust. Students work in pairs to
**generate key pairs, swap public keys, and send encrypted files** over
the lab network, watch what an eavesdropper sees, and then catch a file
the red team **swapped** on the way by checking its hash and signature.
Allow three class periods (about 150 minutes).

Leans on College Board Scenario 5B, Sending Encrypted Messages.

**Roles for this mission:** Pairs: partner A on ep-01, partner B on ep-02; the red operator rotates at sen-RT1.

> **Authorization, isolation, consent.** Messages are made up. Private
> keys never leave the machine they were made on and are deleted at the
> end of class. The red team may only replace files on the lab drop
> server, never touch a partner's machine.

### Part A: Plain first (15 minutes)

1. **Partner A writes a made-up note** and uploads it as plain text:

   ```
   echo "Made-up incident note: rotate the lab router password tonight." > note.txt
   curl -F "file=@note.txt" http://10.44.0.70:8090/upload
   ```

2. **Look at it on the wire.** In Vela (http://10.44.0.10:8040), open
   the Packet viewer and the newest capture from ep-01 to ep-10.

   **You should see:** the note's words in readable text.

### Part B: Keys (30 minutes)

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

### Part C: Seal and send (40 minutes)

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

### Part D: The swap (35 minutes)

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

### Part E: The engineer's note (30 minutes)

15. Write a half-page note for Left Coast's engineers: which key to use for
    encrypting and for signing, why AES and RSA work together, how to
    share public keys safely (and why reading the hash aloud helped), and
    how to protect private keys.

### Evidence from Mission A

- The plaintext and encrypted captures (your own made-up note).
- Every command and its output, including "Verified OK".
- The swap detection and the engineer's note.

Review material: the archived lab [Sealed messages](archive/lab-36-sealed-messages.md) has its own briefing and debrief questions for practice.

## Mission B: Certificates (3 days)

The padlock in a browser means two things: the connection is encrypted,
and the site proved who it is. The team runs its own certificate
authority (CA), issues the practice store a certificate, puts the store
on HTTPS, and teaches the lab's computers to trust the lab CA. Then the
red cell steps into the path with a fake certificate, and the team
learns to read what the browser is warning about. Allow three class
periods (about 150 minutes).

Leans on College Board topic 5.4 (asymmetric encryption: which key does
what).

**Roles for this mission:** CA operators (2), web admins (2), red cell (1 to 2), users (the rest, on analyst seats).

> **Authorization, isolation, consent.** The lab CA is trusted only on
> lab computers and removed at the end. The fake certificate is used only
> on the lab network, from sen-RT1, against the lab's own users.

### Part A: Build the lab CA (40 minutes)

1. **CA operators** make the CA's private key and self-signed root
   certificate on ops-01:

   ```
   openssl req -x509 -newkey rsa:3072 -sha256 -days 30 -nodes -keyout lab-ca.key -out lab-ca.crt -subj "/CN=Parallax Lab CA"
   ```

2. **Web admins** make the store's key and a signing request, and hand
   only the request to the CA:

   ```
   openssl req -newkey rsa:2048 -nodes -keyout store.key -out store.csr -subj "/CN=store.lab.example" -addext "subjectAltName=DNS:store.lab.example"
   ```

3. **The CA signs it:**

   ```
   openssl x509 -req -in store.csr -CA lab-ca.crt -CAkey lab-ca.key -CAcreateserial -days 30 -sha256 -copy_extensions copy -out store.crt
   openssl x509 -in store.crt -noout -text
   ```

   Official manual: [openssl-x509](https://docs.openssl.org/master/man1/openssl-x509/).
   Which key signed store.crt? Which key will a browser use to check it?

### Part B: HTTPS and trust (40 minutes)

4. **Web admins** run range play **https-door** with store.crt and
   store.key. Users open https://store.lab.example/ and write down what
   the browser says.
5. **Trust the lab CA** on each analyst seat. Add it to the system store
   first; if Brave still warns after a restart, import lab-ca.crt in Brave
   (Settings, Privacy and security, Security, Manage certificates,
   Authorities, Import) and tick "Trust this certificate for identifying websites":

   ```
   sudo cp lab-ca.crt /usr/local/share/ca-certificates/parallax-lab-ca.crt
   sudo update-ca-certificates
   ```

   Reload the page. What changed, and why?
6. **On the wire.** In Vela's **Packet viewer**, compare a request to the
   old http://10.44.0.70:3000 with one to the HTTPS store. What can the
   sensor still see?

### Part C: The fake certificate (50 minutes)

7. **The red cell** runs range play **fake-cert** against one user's
   seat. The user opens the store as normal.
8. **Read the warning**: open the certificate details. Who signed it? Does
   the name match? Write exactly what is wrong.
9. **What if they click through?** The red cell shows what it captured
   from a test sign-in with a made-up password.
10. **Blue hunts** the on-path attack in Vela (look back at what an
    on-path attack looked like on the network).

### Evidence from Mission B

- The certificate text with the signer and name marked.
- The before and after screenshots of the warning when the lab CA was
  trusted.
- The fake certificate's details and what was wrong with it.

Review material: the archived lab [Certificates](archive/lab-37-certificates.md) has its own briefing and debrief questions for practice.

## Evidence of learning

Scored with the [campaign rubric](README.md#how-campaigns-are-scored).

Everything listed under each mission's evidence, plus the campaign's
deliverable:

- The key exchange log with the caught swap, the certificate chain with signer and name marked, and the fake certificate's details explained.

## Debrief

What you learned. Answer each mission question with evidence from this
campaign (name the mission it came from), then the last question.

1. **Mission question 1.** Which key encrypts, which signs and which checks, and why can't an attacker forge them? Cite the evidence that proves your answer.
2. **Mission question 2.** How do hashes and signatures prove a file or a website wasn't changed? Cite the evidence that proves your answer.
3. **Mission question 3.** What does a certificate warning mean, and what happens if users click past it? Cite the evidence that proves your answer.
4. Think ahead: the connection to the store is now encrypted and verified. Does that make the store itself safe? What could still go wrong once the request arrives?

## Reset

### After Mission A

Each student deletes their lab folder, private key included:

```
rm -r ~/lab36-PAIR
```

Run range play **drop-server --stop** on ep-10 (it deletes every upload).

### After Mission B

Remove the lab CA from every analyst seat, and turn the front door off:

```
sudo rm /usr/local/share/ca-certificates/parallax-lab-ca.crt
sudo update-ca-certificates --fresh
```

Run range plays **https-door --off** and **fake-cert --stop**. Shred
lab-ca.key.

## Notes for parallax (draft only)

- Merged 2026-12-15 from Labs 36, 37 (now in [archive](archive/)) into one campaign (parallax chose 16 campaigns).

### From Mission A

- Range play drop-server: **built** (2026-12-15; Python 3.13 fix 2026-12-20): a tiny upload and download page on
  ep-10, plain HTTP on purpose, wiped on stop.
- The course's lab platform lists OpenSSL on analyst workstations; Debian
  and Raspberry Pi OS include it, so no install step is needed.
- Check the OpenSSL version on the endpoints (3.x expected) during the dry
  run.

### From Mission B

- Range play https-door **built** (2026-12-22, draft): a small Python TLS reverse proxy on
  ep-10 using the team's cert (--port, default 443); tiny RAM cost.
- Range play fake-cert **built** (2026-12-22, draft): builds on the ARP on-path setup from
  Campaign 5; sen-RT1 runs a TLS proxy with a self-signed cert for
  store.lab.example, with an nft redirect. Lab-only, one target seat.
- The 30-day certificate life is deliberate (short-lived certs are the
  modern practice).
