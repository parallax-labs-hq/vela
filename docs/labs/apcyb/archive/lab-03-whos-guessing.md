# Lab 3: Who's guessing?

> **Archived 2026-12-15: review material.** Now part of [Campaign 2: Left Coast's bad week](../project-02-left-coasts-bad-week.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> The red-team step uses a range play *(to build)*; until then the
> range lead runs the same tools by hand on sen-RT1.

Someone is trying to sign in to Left Coast Boardshop's staff server over and over.
Students watch a **password-guessing attack** happen live, read the
evidence it leaves on the network and on the server, and then find out
which of their own made-up passwords would have survived. Allow two class
periods (about 100 minutes).

Leans on College Board Scenario 1B, Detecting Unauthorized Logins.

| | |
|---|---|
| Unit | 1 · Introduction to Security |
| Mode | LIVE on the closed lab network |
| Teams | Pairs |
| Devices | vela-01, sen-N1, sen-RT1 (range lead as red team), ep-01 (the staff server), analyst seats |

> **Authorization, isolation, consent.** The only target is ep-01, and
> only the made-up accounts this lab creates on it. sen-RT1's guard keeps
> every attack on the lab network. Every password is made up: never type
> a password you use anywhere else, not even as an example. Guessing
> passwords on any system you don't own is a crime.

## Briefing

What you already know. Answer in two or three lines each before you start; there are no wrong answers.

- How do you choose passwords for accounts you don't care much about?
- Where could a stranger learn your pet's name or your birthday?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them in view while you work.

1. What pattern in the evidence shows a password-guessing attack, and not a person who forgot their password?
2. Why do some passwords fall to guessing in minutes while others survive?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../../range-builds.md), before the lab starts. A
**supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../../classroom-use.md)).

| Item | Ready when |
|---|---|
| Range | vela-01, sen-N1, sen-RT1 and ep-01 each end vela-check in **READY**; Vela in **LIVE** mode |
| Lab accounts on ep-01 | The made-up accounts for this lab exist (the range play **accounts-lab3** creates them; each pair gets one account name) |
| Profile page | The made-up "Meet the team" page for those accounts (names, pets, birthdays, teams) is open on the analyst seats |
| Red team | You sit at sen-RT1. Range play **guess-ssh** is ready, aimed at ep-01 only |
| Paperwork | LIVE sign-off and lab agreements on file |

## What students learn

- An online password attack leaves a **pattern**: many failed sign-ins in
  a short time, at odd hours, from one place, against one account or
  many.
- Passwords built from **personal details** fall first, because
  attackers build word lists from what people post.
- **Long, random, unique** passphrases, a password manager and
  multi-factor authentication (MFA) defeat guessing.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 1.2.A, 1.2.B, 1.2.C,
3.5.E, 4.4.D, skill 3.D; Security+ 2.4, 4.6.

## Part A: Set a password (10 minutes)

1. **Read your account's profile** on the "Meet the team" page. Each pair
   is one made-up staff member.
2. **Choose a password the way a busy person would.** Write it on the
   slip the range lead hands out and fold it. Use only the profile's
   details or a common word, **nothing real**. The range lead sets it
   on ep-01 for your account.

## Part B: Watch the attack (30 minutes)

3. **Open Vela** at http://10.44.0.10:8040 and keep the Alert queue and
   Event rate panels in view.
4. **The red team starts.** The range lead runs range play
   **guess-ssh** on sen-RT1: it builds a word list from the "Meet the
   team" page and tries it against every lab account on ep-01's SSH
   service, slowly enough to watch.

   **You should see:** within a minute, the alert **VELA SSH login
   guessing: many connections to SSH**, with sen-RT1's address as the
   source and ep-01 as the destination, and the event rate climbing.
5. **Fill the evidence table** while it runs:

   | Question | Your answer | Proof (panel and line) |
   |---|---|---|
   | Which address is guessing? | | |
   | Which service and port? | | |
   | When did it start? | | |
   | How many tries per minute? | | |
   | Is it one account or many? | | |

6. **Look from the server's side.** The range lead projects ep-01's
   sign-in log (sudo journalctl -u ssh --since "10 min ago"). Find a
   failed line for your account and copy its time and source address.
   **You should see:** lines that read "Failed password for" with an
   account name and "from 10.44.0.48".
7. **The play ends** and prints which accounts it got into. Did yours
   fall? Write which detail from the profile gave it away.

## Part C: Beat it (40 minutes)

8. **Rate every password in the class** (from the play's summary) as
   weak, fair or strong, and say why for each weak one: personal detail,
   common word, short, or reused pattern.
9. **Make a passphrase.** Pick four random words (roll dice or use the
   word cards), add nothing personal, and write it on a new slip. The
   range lead sets it and runs guess-ssh again.

   **You should see:** the same alert in Vela (the attack is still
   visible), but no account falls.
10. **Estimate the math.** A word list of 10,000 words and a four-word
    passphrase: how many combinations? At the play's rate per minute,
    about how long would a full search take?
11. **Recommend three controls** for Left Coast Boardshop's staff server (for
    example: lock an account after several failures, require MFA, allow
    SSH only from the admin network). For each, say which part of the
    evidence table it would have changed.

## Evidence of learning

- The evidence table with proof for every answer.
- The password ratings and the passphrase calculation.
- Three recommended controls tied to the evidence.

## Debrief

What you learned. Answer each mission question with evidence from this lab, then the last question.

1. **Mission question 1.** What pattern in the evidence shows a password-guessing attack, and not a person who forgot their password? Cite the evidence that proves your answer.
2. **Mission question 2.** Why do some passwords fall to guessing in minutes while others survive? Cite the evidence that proves your answer.
3. Vela saw the attack even when every guess failed. Think ahead: if an attacker stole the file where the server stores passwords instead of guessing online, what would no longer slow them down?

## Reset

Run range play **accounts-lab3 --remove** on ep-01 to delete the lab
accounts, and shred the password slips.

## Notes for parallax (draft only)

- Range plays guess-ssh and accounts-lab3 are *(to build)*. guess-ssh
  wraps CeWL (word list from the profile page) and Hydra against ep-01 SSH
  only, with a fixed rate; accounts-lab3 creates and removes the made-up
  accounts.
- Expected results per account go on the instructor site.
- Check that the VELA SSH login guessing rule fires at the play's rate.
