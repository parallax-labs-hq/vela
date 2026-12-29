# Range pack: Project 3, Lock it down

> **Status: DRAFT for review (2026-12-18).** Cards for
> [Project 3: Lock it down](../project-03-lock-it-down.md). Answer notes
> (the email verdicts, the password ranking) are in the instructor packet.

## Phase 1 range card: what could go wrong

**Before class**

- Bench in **TEST** mode. Reset the practice apps on ep-10 to fresh
  ([provision ep-10](../../../setup/provision-ep-10.md)).
- ClamAV on ep-02: [add it once](../../../range-tools.md#add-ons-for-ep-02-clamav-and-file-sharing),
  then update its definitions with sudo vela-setup on the update network.
- Print, per crew: the three practice emails, the passphrase card, the
  EICAR card.

**Reset:** reset the practice apps on ep-10; on ep-02, delete
~/eicar.txt if a crew left it.

### Where the default login is published (Part 1, step 1)

The store's admin practice site on ep-10 port 80 is **DVWA** (Damn
Vulnerable Web Application). Its maker publishes the default login in the
project's own documentation: the README at
<https://github.com/digininja/DVWA>. Students look it up there, from a
school computer, and then sign in at http://10.44.0.70 from ops-01.

### The three practice emails (Part 1, step 2)

Print each on its own page, like a printed email. Crews decide **real or
phishing** for each and mark every clue. Don't tell them how many are
phishing.

**Email 1**

```
From:    G&G Shop Orders <orders@glitchandgrind.example>
To:      rosa@glitchandgrind.example
Subject: New order #10482: 2 x Harbor Cup hoodie

Hi Rosa,
A new order came in on the G&G Shop at 9:14 AM.
  2 x Harbor Cup hoodie (L)     $78.00
  Pickup at the café counter
Open the shop's admin page from your bookmarks to print the packing slip.
- G&G Shop
```

**Email 2**

```
From:    Clamshell Pay Security <security@clamshell-pay-alerts.example>
To:      rosa@glitchandgrind.example
Subject: URGENT: Your merchant account will be suspended in 2 hours

Dear Merchant,
We detected unusual activity on your account. To avoid suspension of
card payments, verify your identity within 2 hours:
  https://clamshellpay.verify-merchant.example/login
You will need your account password and the code we text you.
Failure to act will stop all payments at your store today.
Clamshell Pay Trust & Safety
```

**Email 3**

```
From:    Nadia Ferro <nadia.ferro@tidewire-tech.example>
To:      rosa@glitchandgrind.example
Subject: Quick favor before the tournament

Rosa, I'm stuck in a meeting and can't talk. Can you buy four $100 gift
cards for the tournament prizes and send me the codes by reply? I'll
pay you back tonight. Please keep this between us for now, it's a
surprise for the team.
Nadia
Sent from my phone
```

### Passphrase card (Part 1, step 3)

The typist types this into a text editor on ops-01 while the watcher
watches. It's a practice phrase, used nowhere:

```
copper-gull-latte-47-pier
```

### EICAR card (Part 1, step 4)

The EICAR test file is a harmless line of text that every antimalware
product agrees to report as if it were malware, so you can test a scanner
safely. **Print the string from the official page,
<https://www.eicar.org/download-anti-malware-testfile/>, onto this card.**
It isn't stored in this repo, so school antimalware doesn't flag the repo
or the guides. Type it into ~/eicar.txt on ep-02 exactly, on one line,
then scan.

## Phase 2 range card: lock down the endpoint

**Before class**

- Bench in **LIVE** mode with sen-RT1 on sw-01 ether4, authorization on
  file, the instructor present.
- Plant the "exposed" services on ep-01: sudo vela-fault plant exposed
- Print a scan request ticket for each team (below) and the ten sample
  passwords.
- Choose the weak password for lab-weak from the instructor packet (it is
  one of the twenty the guessing play tries) and hand it to the crew on
  paper when they create the account.

### Scan request ticket

```
SCAN REQUEST                                Ticket #: ______
Requested by (team, crew): ________________________________
Target (role name and address): ___________________________
Ports: [ ] all TCP   [ ] list: ____________________________
Window: from ______ to ______  (no more than 10 minutes)
Why we need it: ___________________________________________
Approved by range control: ________   Run at: ______
```

Range control runs the same scan for every approved ticket, from sen-RT1
with the instructor present. Load the scope once per class, then run the
port-scan play, which runs nmap -sS -sV -p- 10.44.0.61 only after the
scope and guard checks, and logs it:

```
sudo vela-play scope net-p03
sudo vela-play port-scan --start --target 10.44.0.61 --full
```

The results land in /var/lib/vela/play-state/port-scan/ on sen-RT1; hand
the crew the printout.

For Part 3's guessing attempt (twenty common passwords against lab-weak),
same scope, instructor present:

```
sudo vela-play guess-ssh --start --target 10.44.0.61 --user lab-weak --list data/pw-net-p03.txt
sudo vela-play guess-ssh --status
```

The twenty-word list comes in the instructor play pack (install it once
with sudo vela-play install FILE).

### Ten sample passwords (Part 0)

Rate from weakest to strongest and say why. None of them is used anywhere.

```
1. Password1!
2. gullwing2026
3. Tr0ub4dor&3
4. correct-horse-battery-staple
5. qwertyuiop
6. Rosa1985
7. GlitchGrind!
8. 8#kP!2v
9. sunny-ferry-plum-orbit-31
10. kestrelbay
```

### Lockout PAM lines (Part 3)

Test this on one Pi before class. **Keep a second ssh session open as an
administrator while you edit**, so a mistake can't lock you out.

1. In /etc/security/faillock.conf set deny = 5 and unlock_time = 300 (the
   project's table).
2. In /etc/pam.d/common-auth, make the auth lines read like this (the two
   pam_faillock lines are new, and success=1 on the pam_unix line becomes
   success=2 so a correct password skips both the failure line and the
   deny line):

```
auth    requisite                       pam_faillock.so preauth
auth    [success=2 default=ignore]      pam_unix.so nullok
auth    [default=die]                   pam_faillock.so authfail
auth    requisite                       pam_deny.so
auth    required                        pam_permit.so
```

3. In /etc/pam.d/common-account, add at the top:

```
account required                        pam_faillock.so
```

4. From the second session, check a good login still works before closing
   the first one.

Undo: remove the three pam_faillock lines and put success=1 back.

### Practice router (Part 4)

Any spare home router from the practice kit, reset to factory settings,
**never cabled to the bench or the school network**. Write its model and
where its default login is printed here: ______________________.

**Reset (whole phase):**

```
sudo vela-fault clear exposed
sudo vela-fault reset-firewall --table lab_host
sudo deluser lab-weak
sudo vela-check
```

Undo the PAM lines if the crew didn't, turn back on any service ep-01
needs that a team disabled, and factory reset the practice router.
(Use the table name the crew actually made with reset-firewall.)
