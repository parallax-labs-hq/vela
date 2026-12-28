# Lab 39: Clean the inputs

> **Archived 2026-12-15: review material.** Now part of [Campaign 14: Secure the store](../project-14-secure-the-store.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.

Left Coast Boardshop's web team is reviewing an old internal web app before it goes
back online. Students attack it the way an attacker would, **from the
red-team workstation, against the lab copy only**, then read the same
attacks in the **web server's logs** and in Vela, switch the app to its
secure version, and attack again to prove the fix. Allow three class
periods (about 150 minutes).

Leans on College Board topics 5.1 (application attacks), 5.5 (protecting
applications) and 5.6 (detecting attacks on applications).

| | |
|---|---|
| Unit | 5 · Securing Applications and Data |
| Mode | LIVE on the closed lab network |
| Teams | Groups of three: attacker (sen-RT1), log analyst (ep-10's logs), network analyst (Vela) |
| Devices | ep-10 (DVWA, the old web app), sen-RT1, vela-01, sen-N1, analyst seats |

> **Authorization, isolation, consent.** The only target is DVWA on
> ep-10, at http://10.44.0.70/, which is vulnerable on purpose and
> reachable only on the lab network. The inputs you use come from the
> lab's practice card. Trying them on any other website, including your
> school's, is an attack on someone else's system: illegal, and against
> your lab agreement.

## Briefing

What you already know. Answer in two or three lines each before you start; there are no wrong answers.

- What happens when a website treats what you type as instructions instead of plain text?
- Where would a web server keep a record of every request?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them in view while you work.

1. How do injection attacks work, and what fingerprints do they leave in logs?
2. How does input sanitization stop a whole class of attack, and why keep detecting after the fix?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../../range-builds.md), before the lab starts. A
**supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../../classroom-use.md)).

| Item | Ready when |
|---|---|
| Range | ep-10, sen-RT1, vela-01 and sen-N1 end vela-check in **READY**; Vela in **LIVE** mode |
| DVWA | Reset (DVWA → Setup → Create / Reset Database) and its security level set to **low** |
| Practice card | Each group has the Lab 39 practice card (instructor site): one input per attack type for DVWA |
| Log access | The log analyst signs in to ep-10 as **parallax** from ops-01 (or reads the projected logs) |
| Paperwork | LIVE sign-off and lab agreements on file |

## What students learn

- **Injection attacks** succeed when an app treats a user's input as
  code: **SQL injection** (database), **cross-site scripting** (XSS,
  reflected and stored; the browser), **directory traversal** (the file
  system).
- Each attack leaves **fingerprints** in web server logs and on the
  network: quote marks, SQL words, script tags, ../ sequences.
- **Input sanitization** (validating input and rejecting or escaping
  dangerous characters) and **secure by design** stop the whole class of
  attack, not one input.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 5.1.B, 5.1.C, 5.5.A,
5.5.B, 5.6.E, skill 3.D; Security+ 2.3, 2.4, 2.5.

## Part A: Attack at low security (50 minutes)

1. **Sign in to DVWA** from sen-RT1's browser at http://10.44.0.70/ with
   the account on the practice card.
2. **Run each attack** on its DVWA page with the input from your card,
   and record what happened:

   | Attack | DVWA page | What the app did | Why it worked (one line) |
   |---|---|---|---|
   | SQL injection | SQL Injection | | |
   | Reflected XSS | XSS (Reflected) | | |
   | Stored XSS | XSS (Stored) | | |
   | Directory traversal | File Inclusion | | |

3. **Read the source.** On each page, click **View Source** and find the
   line that trusts your input.

## Part B: Read the evidence (40 minutes)

4. **The log analyst reads the web server's log** on ep-10:

   ```
   sudo docker logs --since 30m vela-dvwa
   ```

   For each attack, copy the log line that shows it and underline the
   fingerprint.
5. **The network analyst opens Vela** at http://10.44.0.10:8040.

   **You should see:** **VELA SQL injection attempt in a web request**
   for the SQL attack, with sen-RT1 as the source. Note which of the
   other attacks raised an alert and which did not.
6. **Write a detection rule in words** for one attack Vela missed: what
   to look for, where (log or network), and what could cause a false
   alarm.

## Part C: Fix it and attack again (40 minutes)

7. **Raise the security level.** In DVWA → DVWA Security, set
   **impossible** and submit.
8. **Read the new source** on each page. Write what changed: input
   checked against a pattern, special characters escaped, a
   parameterized query, an allow-list of files.
9. **Repeat every attack** from Part A with the same inputs.

   **You should see:** each attack fail, while normal input still works.
10. **Check the evidence again.** The attack still appears in the logs
    and in Vela. Explain why detection still matters after the fix.

## Part D: Risk and recommendation (20 minutes)

11. **Rate each vulnerability** (at low security) as high, moderate or
    low risk for Left Coast Boardshop, given what data the app could expose.
12. **Recommend** in five lines how Left Coast's web team should build apps
    from now on: secure by design (security in every phase), secure by
    default (safe settings out of the box), input validation, code
    review, and logging that an analyst can use.

## Evidence of learning

- The attack table and the trusted-input source lines.
- The log lines with fingerprints and the Vela alerts.
- The before-and-after comparison, risk ratings and recommendation.

## Debrief

What you learned. Answer each mission question with evidence from this lab, then the last question.

1. **Mission question 1.** How do injection attacks work, and what fingerprints do they leave in logs? Cite the evidence that proves your answer.
2. **Mission question 2.** How does input sanitization stop a whole class of attack, and why keep detecting after the fix? Cite the evidence that proves your answer.
3. In Lab 2 you found a lure in network evidence; today you found attacks in web server logs. What does an analyst gain by having both kinds of evidence for the same event?

## Reset

Set DVWA back to **low** and reset its database (DVWA → Setup → Create /
Reset Database), so stored XSS from this class is gone.

## Notes for parallax (draft only)

- The practice card (one standard DVWA input per attack) and expected
  outcomes go on the instructor site, not in this repository.
- Juice Shop (WorstBuy's web store) fits a follow-up challenge for fast
  groups: its built-in score board tracks solved challenges.
- Check that docker logs shows DVWA's Apache access log on the real
  image; if not, the log lives inside the container.
