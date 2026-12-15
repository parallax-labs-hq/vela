# Lab 1.3: What could go wrong

> **Archived 2026-12-15: review material.** Now part of [Project 3: Lock it down](../project-03-lock-it-down.md).

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.

A small online store, Parallax Supply Co., runs on one server and a few
office computers. The owner asks your team: "What could actually happen
to us?" You'll try the four classic weak spots yourselves, on the lab's
practice store and computers: a default password, a convincing email, a
watched keyboard, and a malware test file. Then you choose the controls
the owner should buy or switch on, once on your own and once with AI,
and compare.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 4
(see the day plan). **Range control:** the instructor, or a crew the
instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. If someone got your school login, what could they do with it?
2. How do you decide whether an email is real?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What harm can weak passwords, phishing, shoulder surfing and malware do to a person and to a small business?
2. Which control fits each threat, and why?
3. How did your control list differ with and without AI, and which do you trust?

## Day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it: attacks and their impacts |
| 2 | Part 1. Four weak spots, tried for real |
| 3 | Part 2. Controls, with and without AI |
| 4 | Part 3. The owner's briefing; debrief |

## Devices

| Device | Job in this lab | Address |
|---|---|---|
| ep-10 | **The store's server**: the practice web apps (Parallax Supply Co. on port 3000, the admin practice site on port 80) | 10.44.0.70 |
| ep-02 | **An office computer** with antimalware (sw-01 ether3) | 10.44.0.62 |
| ops-01 | **Your seat**: Brave, ssh and Vela | 10.44.0.91 |
| vela-01 | Watches the store's traffic | 10.44.0.10 |

## Range control: before you start

| Item | Ready when |
|---|---|
| Station | The [AP Networking bench](../../../student-labs.md#the-ap-networking-bench), TEST mode |
| ep-10 | Practice apps running, reset to fresh ([provision ep-10](../../../setup/provision-ep-10.md)) |
| ep-02 | Antimalware (ClamAV) installed with current definitions **(to build: add ClamAV to vela-setup)** |
| Emails | The three practice emails from the range pack (to build), printed |

At the end, reset the practice apps on ep-10 and delete the test file on ep-02.

## What students learn

- **Impacts** of attacks on a device: fraud and identity misuse from
  stolen credentials, harm to a small business's reputation and
  operations, and what malware does.
- **Controls**: strong passwords, MFA and biometrics for weak
  authentication; email filtering and training for phishing; privacy
  screens and awareness for shoulder surfing; antimalware and updates
  for malware.
- Comparing a control list written **with and without AI**.

## Objectives this lab meets

| Framework | Objectives |
|---|---|
| AP Networking | 1.3 |
| CompTIA Network+ (N10-009) | 4.1, 4.2 |
| Cisco CCNA (200-301) | 5.1 |
| AI Education | NET-3 |

## Steps

### Part 0. Learn it

Open Unit 1 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-1/) (topic 1.3). Then:

- **Split the ideas.** Each crew member takes one threat, reads up on
  it, and teaches it to the team in three minutes: what it is, one real
  news story about it (no names of private people), and what it cost:
  - stolen or guessed credentials
  - phishing
  - shoulder surfing and other physical attacks
  - malware
- **Practice together:** for each threat, list who gets hurt: the
  person, the business, the business's customers.

### Part 1. Four weak spots, tried for real

1. **The default password.** The store's admin practice site runs on
   ep-10 port 80. Its maker publishes the default login in its own
   documentation. Find it there (range card has the link), then open
   http://10.44.0.70 in Brave on ops-01 and sign in. How long did it
   take? List three things an attacker could do as this admin.
2. **The convincing email.** Each crew gets the three practice emails.
   For each: real or phishing? Mark every clue (sender address, links,
   urgency, requests). Then compare with the other crew.
3. **The watched keyboard.** One person types a practice passphrase from
   the range card into a text editor on ops-01 while another watches from
   two meters away, then from behind. How much did the watcher get? Try
   again with the screen angled away and the hand covering the keys.
4. **The malware test file.** On ep-02, create the industry's harmless
   antimalware test file (the EICAR test string, on the range card) and
   scan it:

```
nano ~/eicar.txt
clamscan ~/eicar.txt
```

   What did the scanner report? What would real malware have done
   instead (pick two from your Part 0 research)? Delete the file.
5. **Evidence check.** In Vela, find your sign-in to the store's admin
   site. What does the dashboard show, and what doesn't it show?

### Part 2. Controls, with and without AI

6. **Crew A, no AI.** For each of the four weak spots, choose at least
   two controls and say why each fits. Use only your Part 0 research.
7. **Crew B, with an approved AI tool.** Ask it for controls for a small
   online store facing these four threats. Describe the business in
   general terms only: no addresses, names or passwords. Log the prompt
   and the answer.
8. **Compare** the two lists side by side. Mark where they agree, what
   the AI added, what it got wrong or overdid for a small store, and
   what it missed. Then swap: crew A checks crew B's AI list, crew B
   checks crew A's.
9. **One list.** Merge them into the team's final list, with cost and
   effort for each control (low, medium, high).

### Part 3. The owner's briefing

10. **Write a one-page briefing** for the store's owner: the four
    threats, what each could cost the business, and your top five
    controls in order, with why.
11. **Present** it to range control (as the owner) in five minutes.

## Evidence of learning

- The Part 1 notes for all four weak spots.
- Both control lists, the comparison and the AI log.
- The owner's briefing.

## Safety

- Only ep-10's practice apps, only the login the maker publishes. No
  other passwords are tried on anything.
- The EICAR test file is harmless by design; no real malware ever comes
  into the lab.
- Nothing real goes into an AI tool.

## Debrief

Answer on your own. Questions 1 to 3 answer the mission questions; use your evidence. The rest look back at the briefing and beyond.

1. Which of the four weak spots would hurt the store most, and who else would it hurt?
2. Pick one threat and explain why your top control fits it better than the others.
3. Name one thing the AI's list got right that your crew missed, or the other way round. How did you check it?
4. In Lab 1.2 you checked which Wi-Fi network was real. How is that like spotting a phishing email?
5. Knowing which controls you want, how would you prove a device actually has them switched on?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this lab needs

| Tool | What it does | Status |
|---|---|---|
| ClamAV | Antimalware with definitions on ep-02, added by vela-setup | **to build** |
| Range pack | Practice emails, EICAR card, passphrase card | **to build** |
| ep-10 practice apps | Parallax Supply Co. and the admin practice site | built ([provision ep-10](../../../setup/provision-ep-10.md)) |

## Open questions for parallax

1. **ClamAV definitions** come in only over the update network, at build
   time. Are definitions a few months old fine for a test file? (They
   are for EICAR.)
