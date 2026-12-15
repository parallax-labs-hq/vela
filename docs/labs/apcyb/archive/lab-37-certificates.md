# Lab 37: Certificates

> **Archived 2026-12-15: review material.** Now part of [Project 13: Trust on the wire](../project-13-trust-on-the-wire.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Uses OpenSSL, a lab-only certificate authority, an HTTPS front door for
> the practice store *(to build)* and a fake-certificate range play
> *(to build)*.

The padlock in a browser means two things: the connection is encrypted,
and the site proved who it is. The team runs its own certificate
authority (CA), issues the practice store a certificate, puts the store
on HTTPS, and teaches the lab's computers to trust the lab CA. Then the
red cell steps into the path with a fake certificate, and the team
learns to read what the browser is warning about. Allow three class
periods (about 150 minutes).

Leans on College Board topic 5.4 (asymmetric encryption: which key does
what).

| | |
|---|---|
| Unit | 5 · Securing Applications and Data |
| Mode | LIVE on the closed lab network |
| Team | CA operators (2), web admins (2), red cell (1 to 2), users (the rest, on analyst seats) |
| Devices | ops-01 (the lab CA), ep-10 (the store), sen-RT1, sen-N1, vela-01, analyst seats |

> **Authorization, isolation, consent.** The lab CA is trusted only on
> lab computers and removed at the end. The fake certificate is used only
> on the lab network, from sen-RT1, against the lab's own users.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- What does the padlock in your browser tell you? What doesn't it tell
  you?
- A stranger hands you an ID card. Why do you believe it, or not?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. Which key signs a certificate, which key checks it, and why can't an
   attacker forge one?
2. What does a certificate warning mean, and what could happen if users
   click past it?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../station-builds.md). A **supervising adult** signs
off LIVE mode and is in the room while sen-RT1 runs.

| Item | Ready when |
|---|---|
| Station | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Names | Every analyst seat resolves store.lab.example to 10.44.0.70 (a line in /etc/hosts, or the lab DNS if your range runs it) |
| HTTPS front door *(to build)* | Range play **https-door** on ep-10 can put a web proxy on port 443 in front of the store, using a certificate file the team provides |
| Red | Range play **fake-cert** *(to build)* ready on sen-RT1: places sen-RT1 on the path between one analyst seat and ep-10 and serves the store with a self-made certificate |

## What you learn

- **Public key** shares, **private key** stays secret. To **encrypt**
  for someone, use their public key. To **sign**, use your own private
  key; anyone checks it with your public key.
- A **certificate** is a public key plus a name, **signed** by a CA. The
  browser trusts it because it trusts the CA that signed it (the
  **chain of trust**).
- A **warning** means the chain or the name didn't check out. Clicking
  past it removes the protection that stops an on-path attacker.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 5.2.B, 5.4.A, 5.4.C; Security+ 1.4.

## Part A: Build the lab CA (40 minutes)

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

## Part B: HTTPS and trust (40 minutes)

4. **Web admins** run range play **https-door** with store.crt and
   store.key. Users open https://store.lab.example/ and write down what
   the browser says.
5. **Trust the lab CA** on each analyst seat (Brave reads the system
   store on Linux):

   ```
   sudo cp lab-ca.crt /usr/local/share/ca-certificates/parallax-lab-ca.crt
   sudo update-ca-certificates
   ```

   Reload the page. What changed, and why?
6. **On the wire.** In Vela's **Packet viewer**, compare a request to the
   old http://10.44.0.70:3000 with one to the HTTPS store. What can the
   sensor still see?

## Part C: The fake certificate (50 minutes)

7. **The red cell** runs range play **fake-cert** against one user's
   seat. The user opens the store as normal.
8. **Read the warning**: open the certificate details. Who signed it? Does
   the name match? Write exactly what is wrong.
9. **What if they click through?** The red cell shows what it captured
   from a test sign-in with a made-up password.
10. **Blue hunts** the on-path attack in Vela (look back at what an
    on-path attack looked like on the network).

## Evidence of learning

- The certificate text with the signer and name marked.
- The before and after screenshots of the warning when the lab CA was
  trusted.
- The fake certificate's details and what was wrong with it.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** Which key signs a certificate, which key checks
   it, and why can't an attacker forge one? Cite Part A.
2. **Mission question 2.** What does a certificate warning mean, and what
   could happen if users click past it? Cite Part C.
3. Look back: in Lab 36 you checked a file with a hash and a signature.
   How is a certificate the same idea applied to a whole website?

## Reset

Remove the lab CA from every analyst seat, and turn the front door off:

```
sudo rm /usr/local/share/ca-certificates/parallax-lab-ca.crt
sudo update-ca-certificates --fresh
```

Run range plays **https-door --off** and **fake-cert --stop**. Shred
lab-ca.key.

## Notes for parallax (draft only)

- Range play https-door *(to build)*: a Caddy or nginx container on ep-10
  port 443 using the team's cert; small RAM cost.
- Range play fake-cert *(to build)*: builds on the ARP on-path setup from
  Lab 14; sen-RT1 runs a TLS proxy with a self-signed cert for
  store.lab.example. Lab-only, one target seat.
- The 30-day certificate life is deliberate (short-lived certs are the
  modern practice).
