# Lab 28: Lock the door

> **Archived 2026-12-15: review material.** Now part of [Campaign 10: Prove who you are](../project-10-prove-who-you-are.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> The red-team test uses range play guess-ssh *(to build)*.

Left Coast Boardshop is setting up a **drop-in office computer** for visiting staff.
Students are the junior system administrators Seawall Security sends: they configure its
password and lockout settings to match Left Coast's written policy, look
at how the computer stores passwords, and then let the red team try to
get in, online and offline. Allow three class periods (about 150
minutes).

Leans on College Board Scenario 4B, Configuring Authentication Settings.

| | |
|---|---|
| Unit | 4 · Securing Devices |
| Mode | LIVE on the closed lab network |
| Teams | Pairs; the red operator role rotates at sen-RT1 |
| Devices | ep-02 (the drop-in computer), sen-RT1, vela-01, sen-N1, analyst seats |

> **Authorization, isolation, consent.** Only ep-02 and the made-up
> accounts this lab creates. Online guessing runs from sen-RT1 through a
> range play limited to ep-02. The offline test uses a copy of ep-02's
> password file containing **only made-up lab accounts**, and the copy is
> deleted at the end of class. Never test or crack a password you did not
> make up for this lab.

## Briefing

What you already know. Answer in two or three lines each before you start; there are no wrong answers.

- How do you think a website checks your password without keeping a copy of it?
- What should happen after someone types a wrong password ten times?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them in view while you work.

1. How does a computer store passwords, and why do two identical passwords look different?
2. Which sign-in settings stop online attacks, which help against offline ones, and how do you prove them?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../../range-builds.md), before the lab starts. A
**supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../../classroom-use.md)).

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| ep-02 | Range play **accounts-lab28** creates the made-up accounts (visitor1 to visitor8, two of them with the same made-up password) and saves ep-02's PAM files as a baseline |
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

## What students learn

- Passwords are stored as **salted hashes**: one-way, fixed length, and
  different for two people with the same password because each gets its
  own random salt.
- **Online** attacks guess against a live sign-in and run into lockouts;
  **offline** attacks guess against a stolen hash file as fast as the
  hardware allows.
- **Login settings** (length, complexity, history, age, lockout) and
  **multi-factor authentication** shut down the common attacks.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 4.2.A, 4.2.B, 4.2.C,
4.2.D, 4.4.D; Security+ 4.6, 2.4.

## Part A: How ep-02 stores passwords (25 minutes)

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

## Part B: Configure the policy (50 minutes)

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
   | Lockout | /etc/security/faillock.conf | |
   | Root over SSH | /etc/ssh/sshd_config | |

4. **Install the password quality module** if it is missing:

   ```
   sudo apt install -y libpam-pwquality
   ```

5. **Edit each file** with sudo nano and set the values from your table.
   Keep a copy of every file before you change it (sudo cp FILE
   FILE.bak).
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

## Part C: The red team tests it (45 minutes)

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
   john --wordlist=/srv/redteam/wordlists/lab28.txt /srv/redteam/lab28/hashes.txt
   john --show /srv/redteam/lab28/hashes.txt
   ```

   Record which made-up passwords fell. Did your lockout setting slow
   this attack at all? Why not?
10. **Unlock** the accounts after the test:

    ```
    sudo faillock --user visitor5 --reset
    ```

## Part D: Recommend (30 minutes)

11. **MFA.** The policy has no second factor. Name the factor types
    (knowledge, possession, biometric, location), say which two you
    would combine for the drop-in computer, and why.
12. **Write the configuration record** for Left Coast Boardshop: every setting, its
    value, the proof it works, and one policy line you would change
    (for example, maximum age) with your reason.

## Evidence of learning

- The salted-hash explanation.
- The policy-to-settings table and the verification table.
- The online and offline results, and the configuration record.

## Debrief

What you learned. Answer each mission question with evidence from this lab, then the last question.

1. **Mission question 1.** How does a computer store passwords, and why do two identical passwords look different? Cite the evidence that proves your answer.
2. **Mission question 2.** Which sign-in settings stop online attacks, which help against offline ones, and how do you prove them? Cite the evidence that proves your answer.
3. In Lab 3 you watched guessing from the network's side. Today you set the rules on the machine. Which of today's settings would have changed the evidence you saw back then, and how?

## Reset

Run range play **accounts-lab28 --remove** (it deletes the accounts and
restores the PAM baseline), restore the .bak files, and delete
/srv/redteam/lab28 on sen-RT1.

## Notes for parallax (draft only)

- Range play accounts-lab28 *(to build)* creates made-up accounts with a
  mix of weak and strong made-up passwords; the list and expected results
  go on the instructor site.
- Debian 13 enables pam_faillock through pam-auth-update; the dry run
  should confirm the exact file edits for Debian 13 and Raspberry Pi OS.
- A Windows version (Local Security Policy on a Windows lab machine)
  would match the CB scenario more literally; it could be an ops-01
  variant.
