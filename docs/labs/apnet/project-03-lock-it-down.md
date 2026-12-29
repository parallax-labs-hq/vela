# Project 3: Lock it down

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.
> Range control's cards, setup steps and resets: [range pack](range-pack/project-03-lock-it-down.md).

Rosa Vance, owner of **Glitch & Grind**, the gaming café in [Kestrel Bay](../kestrel-bay.md),
just opened **the G&G Shop**, the café's online merch store. She asks
your Tidewire crew: "What could actually happen to us, and what do we do
about it?" Behind her, Mr. Gary Pendergast, a Foundry Tech High teacher and Glitch & Grind regular, admits his password is on a sticky
note, "but it's hidden." First you try the classic weak spots yourselves,
on the lab's practice store and computers. Then you lock down one of the
store's computers and a Wi-Fi
router, and prove each lock works, including against a real
password-guessing attempt.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 10 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. If someone got your school login, what could they do with it?
2. Has anyone in your home ever changed the Wi-Fi router's admin password? How would you know?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What harm can weak passwords, phishing, shoulder surfing and malware do to a person and to a small business?
2. Which controls fit each threat, and how do you choose them with and without AI?
3. How do you prove a device and an access point are locked down to someone who doesn't trust your word?

## Phases and day plan

| Phase | What it covers | Days |
|---|---|---|
| 1. [What could go wrong](#phase-1-what-could-go-wrong) | Topic 1.3 | 4 |
| 2. [Lock down the endpoint](#phase-2-lock-down-the-endpoint) | Topic 1.4 | 6 |

| Day | What happens |
|---|---|
| 1 | Phase 1: Part 0. Learn it: attacks and their impacts |
| 2 | Phase 1: Part 1. Four weak spots, tried for real |
| 3 | Phase 1: Part 2. Controls, with and without AI |
| 4 | Phase 1: Part 3. The owner's briefing |
| 5 | Phase 2: Part 0. Learn it: passwords, account practices, wireless security |
| 6 | Phase 2: Part 1. Find the doors |
| 7 | Phase 2: Part 2. Close them and prove it |
| 8 | Phase 2: Part 3. Passwords and lockout |
| 9 | Phase 2: Part 4. Secure an access point |
| 10 | Phase 2: Phase check: the mission questions so far, and practice questions |

## Objectives this campaign meets

| Framework | Objectives |
|---|---|
| AP Networking | 1.3, 1.4 |
| CompTIA Network+ (N10-009) | 4.1, 4.2, 1.4, 4.3 |
| Cisco CCNA (200-301) | 5.1 |
| AI Education | NET-3 |
| AP Cybersecurity | 4.1 |

## Phase 1: What could go wrong

The G&G Shop, Glitch & Grind's online merch store, runs on one server
and a few office computers. The owner, Rosa Vance, asks your team: "What could actually happen
to us?" You'll try the four classic weak spots yourselves, on the lab's
practice store and computers: a default password, a convincing email, a
watched keyboard, and a malware test file. Then you choose the controls
the owner should buy or switch on, once on your own and once with AI,
and compare.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| ep-10 | **The store's server**: the practice web apps (the G&G Shop on port 3000, the admin practice site on port 80) | 10.44.0.70 |
| ep-02 | **An office computer** with antimalware (sw-01 ether3) | 10.44.0.62 |
| ops-01 | **Your seat**: Brave, ssh and Vela | 10.44.0.91 |
| vela-01 | Watches the store's traffic | 10.44.0.10 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench), TEST mode |
| ep-10 | Practice apps running, reset to fresh ([provision ep-10](../../setup/provision-ep-10.md)) |
| ep-02 | Antimalware (ClamAV) installed with definitions: [the ClamAV add-on](../../range-tools.md#add-ons-for-ep-02-clamav-and-file-sharing) |
| Emails | The three practice emails from the [range pack](range-pack/project-03-lock-it-down.md), printed |

At the end, reset the practice apps on ep-10 and delete the test file on ep-02.

### What you learn

- **Impacts** of attacks on a device: fraud and identity misuse from
  stolen credentials, harm to a small business's reputation and
  operations, and what malware does.
- **Controls**: strong passwords, MFA and biometrics for weak
  authentication; email filtering and training for phishing; privacy
  screens and awareness for shoulder surfing; antimalware and updates
  for malware.
- Comparing a control list written **with and without AI**.

### Steps

#### Part 0. Learn it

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

#### Part 1. Four weak spots, tried for real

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

#### Part 2. Controls, with and without AI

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

#### Part 3. The owner's briefing

10. **Write a one-page briefing** for the store's owner: the four
    threats, what each could cost the business, and your top five
    controls in order, with why.
11. **Present** it to range control (as the owner) in five minutes.

### Evidence of learning

- The Part 1 notes for all four weak spots.
- Both control lists, the comparison and the AI log.
- The owner's briefing.

Review version of this phase: [What could go wrong](archive/lab-1-3-what-could-go-wrong.md).

## Phase 2: Lock down the endpoint

ep-01 works again (the sluggish endpoint phase of Campaign 2), but nobody has asked what it exposes. Before
it goes back on the network, the security team wants it hardened. Your
team finds every way in, closes what the device doesn't need, and then
**requests a scan** from the security team to prove the work, the way
an organization does it: the people who harden a system are not the
people who test it.

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| ep-01 | **The device to harden**: range control has added a few extra services to it | 10.44.0.61 |
| ops-01 | **Your seat**: you work on ep-01 over ssh and watch Vela | 10.44.0.91 |
| sen-RT1 | **The security team's scanner**: range control runs it when you request a scan | 10.44.0.48 |
| sen-N1, vela-01 | Watch the scan on the wire | 10.44.0.21, 10.44.0.10 |
| rsw-01 | The lab network | 10.44.0.1 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench) runs in LIVE mode, with sen-RT1 on sw-01 ether4 |
| Extra services | Planted on ep-01 from the instructor packet **(vela-fault, "exposed" set)**: labeled, harmless services that listen on the lab port |
| Scan requests | A paper or shared-form request ticket per team (target, ports, time window, who asked) |
| Authorization | sen-RT1 runs only from adm-01's instructions, only against ep-01, only inside the closed lab ([classroom use](../../classroom-use.md)) |

The scan range control runs from sen-RT1 for each request (one
line, the same every time):

```
nmap -sS -sV -p- 10.44.0.61
```

At the end: clear the "exposed" set with the fault tool, remove the
students' firewall rules with the fault tool's reset (it removes only
the table the students made), turn back on any service a team disabled
that ep-01 needs, and run sudo vela-check on ep-01 to READY.

### What you learn

- **Attack surface**: every listening port is a door; a device should
  open only the doors its job needs.
- **Threats to a device**: weak or default passwords, unneeded services,
  missing updates, physical access.
- **Controls**: turn off what isn't needed, a host firewall, strong
  credentials, least privilege.
- **Verify from the outside**: a hardening job isn't done until an
  independent scan agrees.

### Steps

#### Part 0. Learn it

Open Unit 1 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-1/) (topic 1.4). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it, and teaches it to the team in three minutes with an example from the bench:
  - Passphrases: why length beats complexity, and what never goes in a password
  - Lockout after failed attempts: what it stops and what it costs
  - Account practices: unique passwords, MFA, screen locks, changing default credentials
  - Secure connections and updates: HTTPS, VPN, and why patches matter
  - Wireless security: WPA3 recommended, WPA2 the minimum, WEP and WPA broken; a unique SSID and a long passphrase
- **Practice together:**
  - Rate ten sample passwords from the [range pack](range-pack/project-03-lock-it-down.md) from weakest to strongest and say why.
  - For each of your own accounts (in your head, not on paper), which practice above is missing?
- **Briefing.** Answer the briefing questions on your own before Part 1.

#### Part 1. Find the doors

1. **Request a baseline scan.** Fill in a scan request for ep-01 (target,
   "all ports", a 10-minute window). While it runs, watch Vela at
   http://10.44.0.10:8040: what alerts appear, and what severity?
2. **List the doors from the inside.** On ep-01:

```
sudo ss -tulpn
```

   Make a table: port, protocol (TCP or UDP), the program listening,
   and whether it listens on every address (0.0.0.0) or only on the
   device itself (127.0.0.1).
3. **Compare** your table with the scan results range control hands
   back. Which ports appear in both? Any that appear in only one, and
   why?
4. **Decide.** ep-01's job is to be a watched endpoint that administrators
   reach over ssh. For each port, write **keep** or **close**, with a
   reason. Then list other risks you see: the account's password, who
   has sudo, the last update date (ls -l /var/lib/apt/lists shows it).

#### Part 2. Close them and prove it

5. **Turn off what isn't needed.** For each service you marked close:

```
sudo systemctl disable --now SERVICE-NAME
```

   (Put the service's name in place of SERVICE-NAME; ss showed it.) Log
   each one.
6. **Add a host firewall** that allows only what you kept. Write the
   rule set as a table first (allow ssh from the admin and ops seats,
   allow replies to ep-01's own connections, drop the rest), then build
   it with nftables, one rule at a time, testing ssh from ops-01 after
   each rule so you never lock yourself out.
7. **Request the after scan.** Same target, same ports. Watch Vela again.
8. **Compare** before and after: ports, alerts, and what an attacker
   would now see.
9. **Write the hardening record**: what you found, what you changed and
   why, the before and after scans, and the risks that remain.

#### Part 3. Passwords and lockout

- **Set the trap.** On ep-01, create a practice account with the weak
  password printed on the range card:

```
sudo adduser lab-weak
```

- **Watch a guessing attack.** With the instructor present, range
  control runs a short password-guessing attempt (twenty common
  passwords) from sen-RT1 against ep-01's SSH. Watch the failed logins
  arrive on ep-01:

```
sudo journalctl -u ssh -f
```

  Did it get in? How many tries did it take?
- **Fix it twice.** Give lab-weak a long passphrase, then turn on lockout
  after five failed attempts for five minutes. Open the lockout settings
  file:

```
sudo nano /etc/security/faillock.conf
```

  and set these values (remove the # in front of each):

| Setting | Value |
|---|---|
| deny | 5 |
| unlock_time | 300 |

  The range card lists the matching PAM lines for this system.
- **Run it again.** Range control repeats the attempt. Show the lockout
  in the log and with:

```
sudo faillock --user lab-weak
```

- **Clean up**: delete lab-weak when done (sudo deluser lab-weak).

#### Part 4. Secure an access point

This part uses the **practice router** from the practice kit: any spare
home Wi-Fi router, reset to factory settings, never connected to the
bench or the school network.

- **Log in the way an attacker would**: with the default password on its
  label or in its maker's manual. Write down how long that took.
- **Lock it down** and log every setting:

| Setting | Value |
|---|---|
| Admin password | A new, long passphrase (write it on the range card, nowhere else) |
| Wireless security | WPA3-Personal, or WPA2-Personal (AES) if WPA3 isn't offered |
| SSID | A unique name that doesn't identify the owner or the router model |
| Wi-Fi passphrase | At least 16 characters, not a word or phrase from the room |
| WPS | Off |
| Remote management | Off |

- **Verify** from ep-04 (or a lab laptop): the old settings no longer
  work, the new ones do, and the router's page shows WPA3 or WPA2.
- **Factory reset** the practice router when done.

### Evidence of learning

- The door table, the keep or close decisions, and the firewall rule
  table.
- The before-and-after scan comparison with Vela's alerts.
- The hardening record.

Review version of this phase: [Lock down the endpoint](archive/lab-1-4-lock-down-the-endpoint.md).

## How you'll be scored

Your team's products are scored with these rubrics. Read them before you start; your teacher uses the same ones.

### Owner's briefing

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Threats and impact | Lists threats, no impact | Impact for some | All four, with cost to the business | Plus customers and reputation, using their own evidence |
| Controls | Generic list | Controls without reasons | Top five in order, each with why | Plus cost and effort, and why something was left out |
| Fit for a small store | Not considered | Some enterprise controls kept | Fits a small store's budget | Says what the AI overdid and why it was cut |
| Plain language | Jargon throughout | Some jargon explained | An owner can act on it | One page, actionable, every term explained |

### Hardening record

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Findings | Ports listed, no programs | Ports and programs | Every door with keep or close and a reason | Plus other risks (sudo, updates, physical) |
| Changes | Vague | Listed, no reasons | Each change logged with why | Firewall rule table before building, tested one rule at a time |
| Proof | None | Inside view only | Before-and-after scans compared | Explains any difference between the inside and outside scans |
| Remaining risk | Missing | "None" | At least two remaining risks | Remaining risks with a next step for each |

## Safety

- Only ep-10's practice apps, only the login the maker publishes. No
  other passwords are tried on anything.
- The EICAR test file is harmless by design; no real malware ever comes
  into the lab.
- Nothing real goes into an AI tool.
- Only range control runs sen-RT1. Students never scan anything.
- Test ssh after every firewall rule. If you lose access, tell the
  range control: adm-01 can still reach ep-01.

## Debrief

Answer on your own, with your evidence. Then reread your briefing answers.

1. Which weak spot would hurt the store most, and who besides the store would it hurt?
2. Name one control the AI's list got right that your crew missed, or the other way round. How did you check it?
3. The guessing attack and the default router password both stopped working after your fixes, for different reasons. What was each reason?
4. How do the inside view of a device (what's listening) and the outside view (a scan) differ, and why do you need both?
5. You protected one device and one router. What would protect every device on a network at once?
6. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this campaign needs

| Tool | What it does | Status |
|---|---|---|
| [ClamAV](../../range-tools.md#add-ons-for-ep-02-clamav-and-file-sharing) | Antimalware with definitions on ep-02, added by vela-setup | built 2026-12-29 (not yet run on gear) |
| Range pack | Practice emails, EICAR card, passphrase card | drafted 2026-12-18: [range pack](range-pack/project-03-lock-it-down.md) |
| ep-10 practice apps | The G&G Shop and the admin practice site | built ([provision ep-10](../../setup/provision-ep-10.md)) |
| vela-fault, "exposed" set | Adds and removes labeled, harmless services that listen on the lab port, and resets the students' host firewall | built 2026-12-15 (not yet run on gear) |
| [Provision ops-01](../../setup/provision-ops-01.md) | The team seat | built 2026-12-15 (not yet run on gear) |

## Open questions for parallax

1. **ClamAV definitions** come in only over the update network, at build
   time. Are definitions a few months old fine for a test file? (They
   are for EICAR.)
2. **Who runs the scan?** Range control from sen-RT1 (written this
   way), or a student "security team" under supervision?
3. **Host firewall tool.** nftables directly (what Debian ships), or ufw
   as a simpler first step?
