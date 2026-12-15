# Lab 29: Second factor

> **Archived 2026-12-15: review material.** Now part of [Project 10: Prove who you are](../project-10-prove-who-you-are.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Uses the Debian packages libpam-google-authenticator (a free time-based
> one-time code module) and oathtool. No phones are needed.

In the last lab the red cell got a password. Now the team makes a stolen
password worth much less. The team adds a time-based one-time code as a
second factor to SSH sign-in on ep-02, gives the red cell a real stolen
password, and watches it fail. Then the team weighs what the second
factor costs users and where it still falls short. Allow three class
periods (about 150 minutes).

Leans on College Board topic 4.2 (authentication factors and
multifactor authentication).

| | |
|---|---|
| Unit | 4 · Securing Devices |
| Mode | LIVE on the closed lab network |
| Team | Identity admins (2), test users (2), red cell (1 to 2), help desk (1, handles a "lost my code" call) |
| Devices | ep-02, ops-01, sen-RT1, vela-01, sen-N1, analyst seats |

> **Authorization, isolation, consent.** The red cell signs in only to
> ep-02, only with the made-up accounts, from sen-RT1. Keep one root
> session open from ops-01 while you change sign-in settings, so a
> mistake can't lock you out.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- A bank texts you a code when you sign in from a new phone. What is the
  code protecting you from?
- Name one thing you **know**, one thing you **have** and one thing you
  **are** that could prove who you are.

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. Why does a second factor stop an attacker who already has the
   password?
2. What does multifactor authentication cost, and how can an attacker
   still get around it?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../station-builds.md). A **supervising adult** signs
off LIVE mode and is in the room while sen-RT1 runs.

| Item | Ready when |
|---|---|
| Station | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| ep-02 | Made-up accounts in place (range play **accounts-lab28**); libpam-google-authenticator installed before class over the update network; PAM and SSH files backed up (range play **mfa-backup** *(to build)*) |
| Analyst seats | oathtool installed (sudo apt install oathtool) so each test user can make codes on their own seat |
| Clocks | ep-02 and the analyst seats agree on the time within 30 seconds (time-based codes depend on it) |

## What you learn

- **Factors**: something you know (password), have (a code generator, a
  key), are (fingerprint). Two of the **same** kind is not multifactor.
- **TOTP** (time-based one-time password): a shared secret plus the
  current time makes a six-digit code that changes every 30 seconds.
  Official standard: [RFC 6238](https://datatracker.ietf.org/doc/html/rfc6238).
- **Weak spots**: codes sent by text message can be redirected, users
  can be tricked into reading a code to an attacker, push prompts can be
  spammed until someone taps yes; recovery is a back door if it's weak.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 4.2.B, 4.2.C, 4.2.D, 4.4.D; Security+ 4.6.

## Part A: Set up the second factor (50 minutes)

1. **Each test user enrolls** on ep-02 (signed in as their made-up
   account). Answer the prompts: time-based yes, update the file yes,
   disallow reuse yes, rate-limit yes. Save the secret key and the
   emergency codes on paper, not on the computer:

   ```
   google-authenticator
   ```

   Official project: [google-authenticator-libpam](https://github.com/google/google-authenticator-libpam).
2. **Make a code** on the test user's own seat from the secret key:

   ```
   oathtool --totp -b <secret-key>
   ```

   Official manual: [OATH Toolkit](https://www.nongnu.org/oath-toolkit/).
3. **Identity admins turn it on** for SSH. Add one line at the top of
   /etc/pam.d/sshd and set two SSH settings, then reload:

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

## Part B: The stolen password (50 minutes)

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

## Part C: Costs and weak spots (50 minutes)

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

## Evidence of learning

- Sign-in log lines: the stolen password stopped by the second factor.
- The help desk recovery steps.
- The methods table with your pick for the store's staff.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** Why does a second factor stop an attacker who
   already has the password? Cite the log lines.
2. **Mission question 2.** What does multifactor authentication cost, and
   how can an attacker still get around it? Cite the help desk call and
   the phone script.
3. Look back: in Lab 2 a phishing email asked for a password. Rewrite
   that attack for a world where everyone uses a second factor. What
   would the attacker ask for now?

## Reset

Run range play **mfa-backup --restore** on ep-02: it puts back the PAM
and SSH files and removes each test user's ~/.google_authenticator.
Shred the paper secrets.

## Notes for parallax (draft only)

- nullok lets accounts without enrollment still sign in with a password,
  so admin access isn't lost if enrollment fails. Removing nullok is the
  "enforce" step real organizations take; consider it as an extension.
- Range play mfa-backup *(to build)*: copies /etc/pam.d/sshd and
  /etc/ssh/sshd_config to /etc/vela/mfa-backup/.
