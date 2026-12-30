# The Open Door: Null Society's 32 locks

> **Status: DRAFT for review (2026-12-28).** Not yet run with a class or on
> real gear. Every lock was solved from start to finish in the cloud.

Null Society has a dare for the people of Kestrel Bay. It took the old
computer from the ferry terminal, put 32 locks on it and left it running.
Each lock hides the key to the next. You start at lock 32 and count down to
zero.

> **Device names.** Every Vela device is named for its role, such as ep-10, and
> this guide uses only those names. Running a second set of devices on the same
> network as a class? Put **px-** in front of the name and add 100 to the
> address: px-ep-10 is 10.44.0.170. Do the same wherever this guide shows a
> name or an address.

You learn the Linux command line by using it: finding files, searching logs,
opening strange formats, and talking to services. These are the same moves a
security analyst makes every day.

| | |
|---|---|
| Time | About 6 class periods of 50 minutes. Faster and slower are both fine |
| Mode | None: the game sends nothing to the network |
| Team | Alone, or in a team |
| Devices | ep-10 (the game) and any computer on the lab network with a terminal |
| Leads into | [Campaign 10: Prove who you are](project-10-prove-who-you-are.md) |

> **Authorization.** You have permission for one computer: your seat in this
> game. The skills work on real systems too. Using them on any computer
> without written permission can break the law, and it breaks your lab
> agreement.

## Briefing

Answer in two or three lines before you start. There are no wrong answers.

- When you're locked out of something, what do you try first?
- What could somebody learn about you from an old computer you gave away?

## Mission questions

1. Which mistakes left the keys where you could find them?
2. How do you work out a command nobody has taught you?
3. Null Society says this is for the people of Kestrel Bay. What does it gain?

## Get in

1. Open the game's page:

```
http://10.44.0.70:2200
```

2. Pick your seat. The page writes your sign-in line. For student-01 it is:

```
ssh lock32@10.44.0.70 -p 2221
```

3. Open a terminal: **PowerShell** on Windows, **Terminal** on a Mac or Linux.
   Paste the line and press Enter.
4. The first time, type **yes**. The password is **nothing**. You won't see it
   as you type.

   **You should see:** a banner and the message for lock 32.

5. Find the key. It looks like salt-lantern-4417: two words and a number.
6. Type **exit**, then sign in to **lock31** on the same port. The key is its
   password.

## When you are stuck

Go down this list in order.

1. Read the lock's message again. Which word haven't you used yet?
2. Type **ls -la**. Did you miss a file?
3. Read the manual: type **man** and the name of a command. Press **q** to leave.
4. Open a hint for your lock on the game's page. Take one, then try for five minutes.
5. Ask a classmate how they think about it. Their key won't open your lock.
6. Ask your instructor. If your seat acts broken, they can repair it, and you keep your progress.

## Play at home

There's a home version at
[the-open-door.parallax-labs.org](https://the-open-door.parallax-labs.org). It runs in your web
browser, so there's nothing to install.

- It has 32 locks too. Some are different from the ones in class, and they come in a gentler order. Each one opens the next.
- The site makes up a callsign and a passphrase for you. Write both down. It doesn't ask for your name.
- Every lock you open gives you a code. Bring your codes to class. They earn no points, and they show your instructor what you did.
- Opening all 32 lets you into [Platform Zero](https://platform-zero.parallax-labs.org).

## The climb

These are the locks in class.

| Locks | What you practice |
|---|---|
| 32 to 29 | Moving around and reading files, even ones with hidden or awkward names |
| 28 to 24 | Finding one thing among hundreds: by words, by size, by date, by what's inside |
| 23 to 21 | Joining commands together to answer a question from a log |
| 20 to 18 | Encodings, an old cipher, and files packed inside files |
| 17 to 14 | Permissions, links and fingerprints |
| 13 to 9 | Patterns, sums, settings, running programs and signals |
| 8 to 5 | Ports, encrypted connections and a script that runs every minute |
| 4 to 1 | Old versions, a web page that trusts too much, a guessed password, and your own tool |
| zero | What was behind the door |

## Lock log

One row per lock. Write how you did it, **never the key itself**.

| Lock | What was hiding the key | Commands that worked | What I tried first | Hints used |
|---|---|---|---|---|
| | | | | |

## Debrief

Write your own answers, with evidence from your lock log.

1. **Mission question 1.** Pick four locks. For each, name the mistake that left the key there, and how you would fix it.
2. **Mission question 2.** Choose the lock that took you longest. How did you get unstuck?
3. **Mission question 3.** What does Null Society gain from a game like this? Use its letter and what you found at zero.
4. Which lock would a security tool have noticed you opening? What would the evidence be?
5. If you were in a team: what did you share that helped someone without giving it away?

## How it is scored

With the [campaign rubric](README.md#how-campaigns-are-scored): your lock log
is the evidence, and the Debrief answers count the most. **The number of locks
you open is not graded, and using hints never lowers a score.** CTFd shows points
for fun.

Objectives: AP Cybersecurity 4.4.A, 5.2.C, 5.2.D, 5.3.B, 5.6.D; Network+ 1.4,
5.5; Security+ 1.4, 4.7, 4.9.

## For the instructor

- **Set it up:** [put the game on ep-10](../../range-tools.md#put-the-game-on-ep-10), about 20 minutes the first time.
- **Answers:** the [instructor answer key](https://instructor.parallax-labs.org/the-open-door/) has every solution, and where students get stuck.
- **The home version** has [its own answer key](https://instructor.parallax-labs.org/the-open-door/home.html). Home play is practice: everyone there has the same keys.
- **Play the first ten locks yourself.** You will get stuck where your students do.
- **Finishing opens CTFd,** Null Society's next place. To let a class in early, use **Let everyone in** on the [CTFd panel](../../range-tools.md#who-may-sign-in).

*The idea of a game like this comes from [Bandit](https://overthewire.org/wargames/bandit/)
by OverTheWire. Every lock and every word here is our own.*
