# Project 10: Prove who you are

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Built from the single-topic labs listed below, now archived as
> review material. Tools marked *(to build)* don't exist yet; see
> [Tools to build](README.md#tools-to-build).

Passwords are the most attacked control there is, and Left Coast Boardshop, the online skate and snowboard company in [Kestrel Bay](../kestrel-bay.md), wants proof that its accounts can survive Null Society. It asked Seawall Security, the firm you work for, to get it. Your team reads how ep-02 stores passwords, sets the password and lockout policy the written policy asks for, and lets the red cell guess online and crack offline. Then you add a time-based one-time code as a second factor, hand the red cell a real stolen password, and watch it fail.

| | |
|---|---|
| Unit | 4 |
| Days | 6 (about 300 minutes) |
| Mode | LIVE |
| Team | Identity admins (2), test users (2), red cell (1 to 2), help desk (1) |
| Devices | ep-02, sen-RT1, vela-01, sen-N1, ops-01, analyst seats |
| Missions | A. Lock the door (3 days); B. Second factor (3 days) |

> **Authorization, isolation, consent.** Every mission below states its
> own rules. They all come down to one: attacks run only from sen-RT1,
> only against the lab targets in the loaded scope
> (sudo vela-play scope cyb-p10), on the closed lab network,
> with a supervising adult in the room. Every person and record is made up.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- Why do people reuse passwords, even when they know they shouldn't?
- Name one thing you know, one thing you have and one thing you are that could prove who you are.

## Mission questions

Your team must be able to answer these by the end of the campaign. Keep
them in view while you work: each mission adds evidence.

1. How are passwords stored and attacked, and which settings slow each attack?
2. Why does a second factor stop an attacker who already has the password?
3. What do stronger sign-in controls cost users, and how can attackers still get around them?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../range-builds.md) before each mission.
A **supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../classroom-use.md)).

### For Mission A: Lock the door

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| ep-02 | The made-up accounts (visitor1 to visitor8, two of them with the same made-up password) exist: on ep-02, **sudo vela-play scope cyb-p10** then **sudo vela-play accounts --start** (from the instructor play pack). Then save the PAM baseline: **sudo cp -a /etc/pam.d /etc/pam.d.vela-bak** |
| Admin access | Each pair signs in to ep-02 as **sysadmin** (sudo allowed) from ops-01 |
| Policy | Left Coast Boardshop's made-up "Workstation sign-in policy" handed out (below) |
| Paperwork | LIVE sign-off and lab agreements on file |

### Left Coast Boardshop workstation sign-in policy (made up)

| Setting | Value |
|---|---|
| Minimum length | 14 characters |
| Complexity | At least 3 of: lowercase, uppercase, digits, symbols |
| Password history | Cannot reuse the last 5 |
| Maximum age | 365 days (change sooner if compromise is suspected) |
| Lockout | 5 failed attempts within 15 minutes locks the account for 15 minutes |
| Root | No direct sign-in over SSH |

### For Mission B: Second factor

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| ep-02 | Made-up accounts in place (**sudo vela-play accounts --start**, as in Mission A); libpam-google-authenticator installed before class over the update network; PAM and SSH files backed up: **sudo cp -a /etc/pam.d /etc/pam.d.vela-mfa** and **sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.vela-mfa** |
| Analyst seats | oathtool installed (sudo apt install oathtool) so each test user can make codes on their own seat |
| Clocks | ep-02 and the analyst seats agree on the time within 30 seconds (time-based codes depend on it) |

## What you learn

### Mission A: Lock the door

- Passwords are stored as **salted hashes**: one-way, fixed length, and
  different for two people with the same password because each gets its
  own random salt.
- **Online** attacks guess against a live sign-in and run into lockouts;
  **offline** attacks guess against a stolen hash file as fast as the
  hardware allows.
- **Login settings** (length, complexity, history, age, lockout) and
  **multi-factor authentication** shut down the common attacks.

### Mission B: Second factor

- **Factors**: something you know (password), have (a code generator, a
  key), are (fingerprint). Two of the **same** kind is not multifactor.
- **TOTP** (time-based one-time password): a shared secret plus the
  current time makes a six-digit code that changes every 30 seconds.
  Official standard: [RFC 6238](https://datatracker.ietf.org/doc/html/rfc6238).
- **Weak spots**: codes sent by text message can be redirected, users
  can be tricked into reading a code to an attacker, push prompts can be
  spammed until someone taps yes; recovery is a back door if it's weak.

## Objectives this campaign meets

Kept in [labs.json](../labs.json): AP Cybersecurity 4.2.A, 4.2.B, 4.2.C, 4.2.D, 4.4.D; Security+ 2.4, 4.6.

## Mission A: Lock the door (3 days)

Left Coast Boardshop is setting up a **drop-in office computer** for visiting staff.
Students are the junior system administrators Seawall sends: they configure its
password and lockout settings to match Left Coast's written policy, look
at how the computer stores passwords, and then let the red team try to
get in, online and offline. Allow three class periods (about 150
minutes).

Leans on College Board Scenario 4B, Configuring Authentication Settings.

**Roles for this mission:** Pairs; the red operator role rotates at sen-RT1.

> **Authorization, isolation, consent.** Only ep-02 and the made-up
> accounts this mission creates. Online guessing runs from sen-RT1 through a
> range play limited to ep-02. The offline test uses a copy of ep-02's
> password file containing **only made-up lab accounts**, and the copy is
> deleted at the end of class. Never test or crack a password you did not
> make up for this mission.

### Part A: How ep-02 stores passwords (25 minutes)

1. **Look at two hashes.** On ep-02:

   ```
   sudo grep -E '^visitor(3|4):' /etc/shadow
   ```

   visitor3 and visitor4 have the **same** made-up password. Compare the
   two lines: the hash method (the part between the first two $ signs),
   the salt and the hash.

   **You should see:** two completely different hashes.
2. **Explain why** in two sentences, using the words salt and rainbow
   table.

### Part B: Configure the policy (50 minutes)

Official manuals: [pam_pwquality](https://manpages.debian.org/trixie/libpam-pwquality/pam_pwquality.8.en.html),
[pam_faillock](https://manpages.debian.org/trixie/libpam-modules/pam_faillock.8.en.html),
[pam_pwhistory](https://manpages.debian.org/trixie/libpam-modules/pam_pwhistory.8.en.html),
[login.defs](https://manpages.debian.org/trixie/login/login.defs.5.en.html).

3. **Map the policy to settings.** Fill this table before you change
   anything:

   | Policy line | File | Setting and value |
   |---|---|---|
   | Minimum length | /etc/security/pwquality.conf | |
   | Complexity | /etc/security/pwquality.conf | |
   | History | /etc/pam.d/common-password | |
   | Maximum age | /etc/login.defs and chage | |
   | Lockout | /etc/security/faillock.conf, and the pam_faillock lines in /etc/pam.d/common-auth and common-account (Debian does not add them for you) | |
   | Root over SSH | /etc/ssh/sshd_config | |

4. **Install the password quality module** if it is missing:

   ```
   sudo apt install -y libpam-pwquality
   ```

5. **Edit each file** with sudo nano and set the values from your table.
   Keep a copy of every file before you change it (sudo cp FILE
   FILE.bak).
   For lockout, faillock.conf only takes effect once pam_faillock is in
   the sign-in stack. In /etc/pam.d/common-auth, put the first line above
   the pam_unix line and the other two right after it, and add the last
   line to /etc/pam.d/common-account:

   ```
   auth     required        pam_faillock.so preauth
   auth     [default=die]   pam_faillock.so authfail
   auth     sufficient      pam_faillock.so authsucc
   account  required        pam_faillock.so
   ```

   Keep a second sign-in session open while you test, in case you lock
   yourself out.
6. **Set the maximum age** for the existing visitor accounts:

   ```
   sudo chage -M 365 visitor1
   ```

   Repeat for visitor2 to visitor8.
7. **Verify each setting** and write the proof:

   | Test | Command | Expected | Result |
   |---|---|---|---|
   | Too short is refused | sudo passwd visitor1, type a 10-character password | Refused, with the reason | |
   | Reuse is refused | Change visitor2's password twice, then back to the first | Refused | |
   | Age is set | sudo chage -l visitor1 | Maximum 365 | |
   | Lockout works | Five wrong passwords for visitor5 over ssh from ops-01 | Account locked | |
   | Lockout shows | sudo faillock --user visitor5 | Five failures listed | |

### Part C: The red team tests it (45 minutes)

8. **Online.** The red operator runs range play **guess-ssh** on sen-RT1
   against ep-02's visitor accounts.

   **You should see:** in Vela (http://10.44.0.10:8040), the **VELA SSH
   login guessing** alert, and on ep-02 (sudo faillock) accounts locking
   after five tries. Record how many guesses got through before each
   lock.
9. **Offline.** The range lead copies ep-02's hash file for the
   made-up accounts to sen-RT1 (/srv/redteam/lab28/hashes.txt). The red
   operator runs John the Ripper with the course's short word list for
   5 minutes:

   ```
   john --wordlist=/var/lib/vela/plays/data/pw-cyb-p10.txt /srv/redteam/lab28/hashes.txt
   john --show /srv/redteam/lab28/hashes.txt
   ```

   Record which made-up passwords fell. Did your lockout setting slow
   this attack at all? Why not?
10. **Unlock** the accounts after the test:

    ```
    sudo faillock --user visitor5 --reset
    ```

### Part D: Recommend (30 minutes)

11. **MFA.** The policy has no second factor. Name the factor types
    (knowledge, possession, biometric, location), say which two you
    would combine for the drop-in computer, and why.
12. **Write the configuration record** for Left Coast: every setting, its
    value, the proof it works, and one policy line you would change
    (for example, maximum age) with your reason.

### Evidence from Mission A

- The salted-hash explanation.
- The policy-to-settings table and the verification table.
- The online and offline results, and the configuration record.

Review material: the archived lab [Lock the door](archive/lab-28-lock-the-door.md) has its own briefing and debrief questions for practice.

## Mission B: Second factor (3 days)

In the last lab the red cell got a password. Now the team makes a stolen
password worth much less. The team adds a time-based one-time code as a
second factor to SSH sign-in on ep-02, gives the red cell a real stolen
password, and watches it fail. Then the team weighs what the second
factor costs users and where it still falls short. Allow three class
periods (about 150 minutes).

Leans on College Board topic 4.2 (authentication factors and
multifactor authentication).

**Roles for this mission:** Identity admins (2), test users (2), red cell (1 to 2), help desk (1, handles a "lost my code" call).

> **Authorization, isolation, consent.** The red cell signs in only to
> ep-02, only with the made-up accounts, from sen-RT1. Keep one root
> session open from ops-01 while you change sign-in settings, so a
> mistake can't lock you out.

### Part A: Set up the second factor (50 minutes)

1. **Each test user enrolls** on ep-02 (signed in as their made-up
   account). Answer the prompts: time-based yes, update the file yes,
   disallow reuse yes, rate-limit yes. Save the secret key and the
   emergency codes on paper, not on the computer:

   ```
   google-authenticator
   ```

   Official campaign: [google-authenticator-libpam](https://github.com/google/google-authenticator-libpam).
2. **Make a code** on the test user's own seat from the secret key:

   ```
   oathtool --totp -b <secret-key>
   ```

   Official manual: [OATH Toolkit](https://www.nongnu.org/oath-toolkit/).
3. **Identity admins turn it on** for SSH. Add one line to
   /etc/pam.d/sshd, directly **after** the line @include common-auth (so SSH asks for the password first, then the code), and set two SSH settings, then reload:

   ```
   sudo nano /etc/pam.d/sshd
   ```

   Add: auth required pam_google_authenticator.so nullok

   ```
   sudo nano /etc/ssh/sshd_config
   ```

   Set: KbdInteractiveAuthentication yes and UsePAM yes

   ```
   sudo systemctl reload ssh
   ```

4. **Test** from ops-01 in a **new** session: password, then code.

### Part B: The stolen password (50 minutes)

5. **The red cell gets the password** of one enrolled test user (the
   test user writes it on a card and hands it over, as if it leaked).
6. **The red cell signs in** from sen-RT1 with the stolen password and
   any code it can think of. Then it runs range play **guess-ssh** at the
   same account.
7. **Blue watches** in Vela at http://10.44.0.10:8040 and in the sign-in
   log on ep-02:

   ```
   sudo journalctl -u ssh --since "-20 min" | grep -i -E "verification|failed|accepted"
   ```

   What does a right password with a wrong code look like in the log?
   Why is that a stronger warning than a wrong password?

### Part C: Costs and weak spots (50 minutes)

8. **Help desk call.** One test user "loses" their code generator. The
   help desk must get them back in without handing the account to an
   attacker who calls pretending to be them. Write the steps.
9. **Social engineering.** The red cell phones a test user (in the room,
   on a script) asking them to read out "the code we just sent." Did it
   work? What should the user have said?
10. **Weigh it.** For SMS codes, code apps, hardware keys and push
    prompts, fill:

    | Method | What the user has to do | Cost | What still beats it |
    |---|---|---|---|
    | | | | |

### Evidence from Mission B

- Sign-in log lines: the stolen password stopped by the second factor.
- The help desk recovery steps.
- The methods table with your pick for the store's staff.

Review material: the archived lab [Second factor](archive/lab-29-second-factor.md) has its own briefing and debrief questions for practice.

## Evidence of learning

Scored with the [campaign rubric](README.md#how-campaigns-are-scored).

Everything listed under each mission's evidence, plus the campaign's
deliverable:

- The sign-in policy as configured, the red cell's results before and after, the second-factor setup with log evidence and the help desk recovery steps.

## Debrief

What you learned. Answer each mission question with evidence from this
campaign (name the mission it came from), then the last question.

1. **Mission question 1.** How are passwords stored and attacked, and which settings slow each attack? Cite the evidence that proves your answer.
2. **Mission question 2.** Why does a second factor stop an attacker who already has the password? Cite the evidence that proves your answer.
3. **Mission question 3.** What do stronger sign-in controls cost users, and how can attackers still get around them? Cite the evidence that proves your answer.
4. Look back: in Campaign 2 a phishing message asked for a password. Rewrite that attack for a world where everyone uses a second factor. What would the attacker ask for now?

## Reset

### After Mission A

On ep-02, run **sudo vela-play accounts --remove** (it deletes the
accounts), put the PAM baseline back with
**sudo cp -a /etc/pam.d.vela-bak/. /etc/pam.d/** and then
**sudo rm -rf /etc/pam.d.vela-bak**, and restore the other .bak files.
Delete /srv/redteam/lab28 on sen-RT1.

### After Mission B

On ep-02, put back the PAM and SSH files and remove each test user's
code secret, then shred the paper secrets:

```
sudo cp -a /etc/pam.d.vela-mfa/. /etc/pam.d/
sudo cp /etc/ssh/sshd_config.vela-mfa /etc/ssh/sshd_config
sudo systemctl reload ssh
sudo rm -f /home/*/.google_authenticator
sudo rm -rf /etc/pam.d.vela-mfa /etc/ssh/sshd_config.vela-mfa
```

## Notes for parallax (draft only)

- Merged 2026-12-15 from Labs 28, 29 (now in [archive](archive/)) into one campaign (parallax chose 16 campaigns).

### From Mission A

- Range play accounts: **built** (2026-12-15); the cyb-p10 account list,
  word list and expected results are in the instructor play pack and key
  (2026-12-20). The PAM baseline is a plain copy, no play needed.
- Debian 13 enables pam_faillock through pam-auth-update; the dry run
  should confirm the exact file edits for Debian 13 and Raspberry Pi OS.
- A Windows version (Local Security Policy on a Windows lab machine)
  would match the CB scenario more literally; it could be an ops-01
  variant.

### From Mission B

- nullok lets accounts without enrollment still sign in with a password,
  so admin access isn't lost if enrollment fails. Removing nullok is the
  "enforce" step real organizations take; consider it as an extension.
- No mfa-backup play needed (2026-12-20): the setup copies /etc/pam.d and
  sshd_config by hand and the reset copies them back.
