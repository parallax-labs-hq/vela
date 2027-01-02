# Project 14: Secure the store

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Built from the single-topic labs listed below, now archived as
> review material. Tools marked *(to build)* don't exist yet; see
> [Tools to build](README.md#tools-to-build).

**WorstBuy**, the electronics chain in [Kestrel Bay](../kestrel-bay.md), hired Seawall Security, the firm you work for, to secure its web store before the holiday rush, and your team has the job. The red cell audits the store for broken access control and exposed data while the blue cell writes the store's security policies. Then the team attacks an old web app with injection, reads the attacks in its logs and switches on input handling. Finally the developers fix a small app's flaws in the code itself, by design, and the red cell gets one round to break it.

| | |
|---|---|
| Unit | 5 |
| Days | 9 (about 450 minutes) |
| Mode | LIVE |
| Team | Red cell (2, auditors and attackers on sen-RT1), blue cell (2 to 3, logs, policies and code), audit lead (1) |
| Devices | ep-10, sen-RT1, sen-N1, vela-01, ep-02, analyst seats |
| Missions | A. Store audit (3 days); B. Clean the inputs (3 days); C. Secure by design sprint (3 days) |

> **Authorization, isolation, consent.** Every mission below states its
> own rules. They all come down to one: attacks run only from sen-RT1,
> only against the lab targets in the loaded scope
> (sudo vela-play scope cyb-p14), on the closed lab network,
> with a supervising adult in the room. Every person and record is made up.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- On a shopping site, what should you be able to see about other customers? What should you never see?
- What happens when a website treats what you type as instructions instead of plain text?

## Mission questions

Your team must be able to answer these by the end of the campaign. Keep
them in view while you work: each mission adds evidence.

1. How do broken access control and injection attacks work, and what fingerprints do they leave?
2. What is the difference between blocking one bad input and fixing a flaw by design?
3. Which policies and controls keep a web store secure, and how would the owner know they're followed?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../range-builds.md) before each mission.
A **supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../classroom-use.md)).

### For Mission A: Store audit

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| The store | Reset to a clean start (range play **store-reset**; for a store per team, [vela-instances](../../range-tools.md#vela-instances-a-juice-shop-for-every-team)) |
| Practice card | The red cell has the Mission A practice card (instructor site): the audit scope and four starting hints, no answers |

### For Mission B: Clean the inputs

| Item | Ready when |
|---|---|
| Range | ep-10, sen-RT1, vela-01 and sen-N1 end vela-check in **READY**; Vela in **LIVE** mode |
| DVWA | Reset (DVWA → Setup → Create / Reset Database) and its security level set to **low** |
| Practice card | Each group has the Mission B practice card (instructor site): one input per attack type for DVWA |
| Log access | The log analyst signs in to ep-10 as **parallax** from ops-01 (or reads the projected logs) |
| Paperwork | LIVE sign-off and lab agreements on file |

### For Mission C: Secure by design sprint

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| The app | Range play **supply-notes --install** on ep-02 copies the app's source to /srv/supply-notes and runs it on port 5000. Its flaws: SQL built by joining strings, notes shown without escaping, a download link that takes any file path, debug mode on, a default admin password |
| Editor | Each developer pair edits on ep-02 over SSH from an analyst seat (nano, or any editor the team knows) |
| Practice card | The red cell has the Mission C practice card (instructor site) |

## What you learn

### Mission A: Store audit

- **Access control models**: discretionary, mandatory, role-based,
  attribute-based. **Least privilege**: each user gets only what the job
  needs.
- **Broken access control** is the top web app risk on the
  [OWASP Top 10](https://owasp.org/Top10/): changing a number in a link
  to see someone else's data, admin pages with no check, files served
  from the wrong folder.
- **Policies** for web apps: access reviews, secure configuration,
  data handling, encryption in transit, logging. A policy says what;
  controls make it so; monitoring proves it.

### Mission B: Clean the inputs

- **Injection attacks** succeed when an app treats a user's input as
  code: **SQL injection** (database), **cross-site scripting** (XSS,
  reflected and stored; the browser), **directory traversal** (the file
  system).
- Each attack leaves **fingerprints** in web server logs and on the
  network: quote marks, SQL words, script tags, ../ sequences.
- **Input sanitization** (validating input and rejecting or escaping
  dangerous characters) and **secure by design** stop the whole class of
  attack, not one input.

### Mission C: Secure by design sprint

- **Secure by design**: decide the safe structure before writing code
  (parameterized database queries, an allow-list of files, templates
  that escape output).
- **Secure by default**: the safe choice is the one you get without
  changing anything (debug off, no default passwords, least privilege).
- **Input sanitization**: validate (is it the shape you expect?),
  then escape or reject. Official guides:
  [OWASP Cheat Sheet Series](https://cheatsheetseries.owasp.org/),
  [CISA Secure by Design](https://www.cisa.gov/securebydesign).

## Objectives this campaign meets

Kept in [labs.json](../labs.json): AP Cybersecurity 5.1.A, 5.1.B, 5.1.C, 5.2.B, 5.2.C, 5.5.A, 5.5.B, 5.6.E, skill 3.D; Security+ 2.3, 2.4, 2.5, 4.1, 4.6.

## Mission A: Store audit (3 days)

WorstBuy hired Seawall Security to audit its web store
before the holiday rush. The red cell probes it from sen-RT1 for broken
access control and exposed data: pages that should need a sign-in, other
customers' baskets, files left where anyone can download them. The blue
cell turns every finding into a rule the store must follow and writes
the store's security policies. Allow three class periods (about 150
minutes).

Leans on College Board topics 5.1 (file and application vulnerabilities)
and 5.2 (access control and web application policies).

**Roles for this mission:** Red cell (2, auditors in the browser on sen-RT1), blue cell (2 to 3, policy writers), audit lead (1, owns the report).

> **Authorization, isolation, consent.** The only target is the practice
> store at http://10.44.0.70:3000/, reachable only on the lab network, and
> tested only from sen-RT1. The owner's written scope is the practice
> card. Testing any other website, including your school's, is an attack
> on someone else's system: illegal, and against your lab agreement.

### Part A: Audit (60 minutes)

1. **The red cell** registers a made-up customer account in the store
   from sen-RT1's browser and maps the site: every page, every link, and
   what changes in the address bar as you click.
2. **Test access control** with the four hints on the practice card. For
   each one, record:

   | Finding | Page or link | What you could see or do | Who should be allowed | Severity |
   |---|---|---|---|---|
   | | | | | |

3. **Blue watches** the audit in Vela at http://10.44.0.10:8040
   (**Event stream**, **Alert queue**, filtered to 10.44.0.70) and notes
   which findings left any trace at all.

### Part B: Turn findings into rules (50 minutes)

4. **For each finding**, the blue cell writes the rule that would stop
   it, the access control model it uses, and the role that owns it.
5. **Write the store's policies**, one page each, in plain language:
   - Access control policy (roles, least privilege, access reviews).
   - Data handling policy (what is confidential, where it may live).
   - Web application policy (secure configuration, changes, logging).

### Part C: The report (40 minutes)

6. **The audit lead** writes the report for the owner: a summary in
   three sentences, the findings table sorted by severity, the fix for
   each and the policy that covers it.
7. **Present** in five minutes. The rest of the team plays the owner and
   asks "what does this cost and what happens if we wait?"

### Evidence from Mission A

- The findings table.
- The three policies.
- The audit report.

Review material: the archived lab [Store audit](archive/lab-38-store-audit.md) has its own briefing and debrief questions for practice.

## Mission B: Clean the inputs (3 days)

Left Coast Boardshop's web team wants an old internal web app checked before it goes
back online, and sent it to Seawall. Students attack it the way an attacker would, **from the
red-team workstation, against the lab copy only**, then read the same
attacks in the **web server's logs** and in Vela, switch the app to its
secure version, and attack again to prove the fix. Allow three class
periods (about 150 minutes).

Leans on College Board topics 5.1 (application attacks), 5.5 (protecting
applications) and 5.6 (detecting attacks on applications).

**Roles for this mission:** Groups of three: attacker (sen-RT1), log analyst (ep-10's logs), network analyst (Vela).

> **Authorization, isolation, consent.** The only target is DVWA on
> ep-10, at http://10.44.0.70/, which is vulnerable on purpose and
> reachable only on the lab network. The inputs you use come from the
> lab's practice card. Trying them on any other website, including your
> school's, is an attack on someone else's system: illegal, and against
> your lab agreement.

### Part A: Attack at low security (50 minutes)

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

### Part B: Read the evidence (40 minutes)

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

### Part C: Fix it and attack again (40 minutes)

7. **Raise the security level.** In DVWA → DVWA Security, set
   **impossible** and submit.
8. **Read the new source** on each page. Write what changed: input
   checked against a pattern, special characters escaped, a
   parameterized query, an allow-list of files.
9. **Repeat every attack** from Part A with the same inputs.

   **You should see:** each attack fail, while normal input still works.
10. **Check the evidence again.** The attack still appears in the logs
    and in Vela. Explain why detection still matters after the fix.

### Part D: Risk and recommendation (20 minutes)

11. **Rate each vulnerability** (at low security) as high, moderate or
    low risk for Left Coast, given what data the app could expose.
12. **Recommend** in five lines how Left Coast's web team should build apps
    from now on: secure by design (security in every phase), secure by
    default (safe settings out of the box), input validation, code
    review, and logging that an analyst can use.

### Evidence from Mission B

- The attack table and the trusted-input source lines.
- The log lines with fingerprints and the Vela alerts.
- The before-and-after comparison, risk ratings and recommendation.

Review material: the archived lab [Clean the inputs](archive/lab-39-clean-the-inputs.md) has its own briefing and debrief questions for practice.

## Mission C: Secure by design sprint (3 days)

Finding flaws is half the job. Fixing them **the right way** is the
other half: not by blocking one bad input, but by building the app so a
whole kind of attack can't work. The team gets the source code of a
small note-taking app the store's staff use, finds its flaws in the
code, fixes them by design, and hands the fixed app to the red cell. The
red cell gets one round to break it. Allow three class periods (about
150 minutes).

Leans on College Board topic 5.5 (secure by design, secure by default,
input sanitization).

**Roles for this mission:** Developers (2 to 3, in pairs at one keyboard), code reviewer (1), red cell (1 to 2), product owner (1, says what the app must still do).

> **Authorization, isolation, consent.** The red cell attacks only the
> team's copy of Supply Notes on ep-02, at http://10.44.0.62:5000/, from
> sen-RT1, with the inputs on the practice card.

### Part A: Read the code (40 minutes)

1. **Run it** and use it: sign in, write a note, search notes, download
   an attachment.
2. **The code reviewer leads a read-through** of app.py. For every place
   user input goes somewhere (database, page, file system), mark it.
3. **List the flaws**:

   | Line | Input goes to | Flaw | Attack it allows | Fix by design |
   |---|---|---|---|---|
   | | | | | |

### Part B: Fix by design (60 minutes)

4. **Developers fix each flaw at its root**, not with a blocklist. For
   example, the search must use a parameterized query:

   ```
   cur.execute("SELECT title, body FROM notes WHERE title LIKE ?", ("%" + q + "%",))
   ```

   Official manual: [Python sqlite3 placeholders](https://docs.python.org/3/library/sqlite3.html#sqlite3-placeholders).
5. **Make it secure by default**: debug off, the default admin password
   replaced by a forced change on first sign-in, and files served only
   from the attachments folder.
6. **Restart and test** that every feature still works:

   ```
   sudo systemctl restart supply-notes
   ```

   The product owner signs off, or sends it back.

### Part C: One round with the red cell (40 minutes)

7. **The red cell attacks** the fixed app from sen-RT1's browser with the
   practice card inputs, then anything else it can think of in 20
   minutes.
8. **Blue watches** in Vela at http://10.44.0.10:8040 and the app's log
   on ep-02:

   ```
   sudo journalctl -u supply-notes --since "-30 min"
   ```

9. **Score it**: what held, what broke, and the fix for anything that
   broke.

### Evidence from Mission C

- The flaw table with fixes.
- A before and after of the search code.
- The red cell's results against the fixed app.

Review material: the archived lab [Secure by design sprint](archive/lab-40-secure-by-design-sprint.md) has its own briefing and debrief questions for practice.

## Evidence of learning

Scored with the [campaign rubric](README.md#how-campaigns-are-scored).

Everything listed under each mission's evidence, plus the campaign's
deliverable:

- The audit report with findings, fixes and policies, the injection log evidence before and after, and the fixed app with the red cell's results.

## Debrief

What you learned. Answer each mission question with evidence from this
campaign (name the mission it came from), then the last question.

1. **Mission question 1.** How do broken access control and injection attacks work, and what fingerprints do they leave? Cite the evidence that proves your answer.
2. **Mission question 2.** What is the difference between blocking one bad input and fixing a flaw by design? Cite the evidence that proves your answer.
3. **Mission question 3.** Which policies and controls keep a web store secure, and how would the owner know they're followed? Cite the evidence that proves your answer.
4. Look back: in Campaign 12 you set file permissions by role. Which of this campaign's findings is the same mistake in a web app?

## Reset

### After Mission A

Run range play **store-reset** to restore the store for the next team.
Delete the made-up customer accounts you created if the reset didn't.

### After Mission B

Set DVWA back to **low** and reset its database (DVWA → Setup → Create /
Reset Database), so stored XSS from this class is gone.

### After Mission C

Run range play **supply-notes --reset** on ep-02 to put back the flawed
source for the next team. Save your fixed app.py on the team share first.

## Notes for parallax (draft only)

- Merged 2026-12-15 from Labs 38, 39, 40 (now in [archive](archive/)) into one campaign (parallax chose 16 campaigns).

### From Mission A

- Juice Shop challenges that fit: viewing another user's basket, the
  administration page, the exposed /ftp folder, and the confidential
  document. The practice card gives hints only; answers go on the
  instructor site.
- Range play store-reset **built** (2026-12-22, draft): resets the class store and
  saves its progress first, with vela-instances since 2026-12-26.

### From Mission B

- The practice card (one standard DVWA input per attack) and expected
  outcomes go on the instructor site, not in this repository.
- Juice Shop (WorstBuy's web store) fits a follow-up challenge for fast
  groups: its built-in score board tracks solved challenges.
- Check that docker logs shows DVWA's Apache access log on the real
  image; if not, the log lives inside the container.

### From Mission C

- Supply Notes is **built** (2026-12-29, draft) as range play `supply-notes`:
  about 150 lines of Flask + SQLite with five flaws, a systemd unit and a
  reset; a reference fix goes on the instructor site, never public. All five
  flaws were tested against the running app. RAM on a Pi: tens of MB.
- Flask's built-in server is fine for a lab; say so in the app's README.
