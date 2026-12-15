# Lab 40: Secure by design sprint

> **Archived 2026-12-15: review material.** Now part of [Project 14: Secure the store](../project-14-secure-the-store.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Uses a small, deliberately flawed web app, "Supply Notes" *(to build)*,
> written in Python with Flask, that the team fixes in its own copy.

Finding flaws is half the job. Fixing them **the right way** is the
other half: not by blocking one bad input, but by building the app so a
whole kind of attack can't work. The team gets the source code of a
small note-taking app the store's staff use, finds its flaws in the
code, fixes them by design, and hands the fixed app to the red cell. The
red cell gets one round to break it. Allow three class periods (about
150 minutes).

Leans on College Board topic 5.5 (secure by design, secure by default,
input sanitization).

| | |
|---|---|
| Unit | 5 · Securing Applications and Data |
| Mode | LIVE on the closed lab network |
| Team | Developers (2 to 3, in pairs at one keyboard), code reviewer (1), red cell (1 to 2), product owner (1, says what the app must still do) |
| Devices | ep-02 (runs the team's copy of the app), sen-RT1, sen-N1, vela-01, analyst seats |

> **Authorization, isolation, consent.** The red cell attacks only the
> team's copy of Supply Notes on ep-02, at http://10.44.0.62:5000/, from
> sen-RT1, with the inputs on the practice card.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- Is it cheaper to put a lock on a house while building it or after
  someone breaks in? Why?
- What should a brand-new app do if the person installing it changes
  no settings at all?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. What's the difference between patching one bad input and fixing a
   flaw by design?
2. What does "secure by default" look like in a real app's settings?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../station-builds.md). A **supervising adult** signs
off LIVE mode and is in the room while sen-RT1 runs.

| Item | Ready when |
|---|---|
| Station | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| The app *(to build)* | Range play **supply-notes --install** on ep-02 copies the app's source to /srv/supply-notes and runs it on port 5000. Its flaws: SQL built by joining strings, notes shown without escaping, a download link that takes any file path, debug mode on, a default admin password |
| Editor | Each developer pair edits on ep-02 over SSH from an analyst seat (nano, or any editor the team knows) |
| Practice card | The red cell has the Lab 40 practice card (instructor site) |

## What you learn

- **Secure by design**: decide the safe structure before writing code
  (parameterized database queries, an allow-list of files, templates
  that escape output).
- **Secure by default**: the safe choice is the one you get without
  changing anything (debug off, no default passwords, least privilege).
- **Input sanitization**: validate (is it the shape you expect?),
  then escape or reject. Official guides:
  [OWASP Cheat Sheet Series](https://cheatsheetseries.owasp.org/),
  [CISA Secure by Design](https://www.cisa.gov/securebydesign).

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 5.1.B, 5.5.A, 5.5.B; Security+ 2.3, 4.1.

## Part A: Read the code (40 minutes)

1. **Run it** and use it: sign in, write a note, search notes, download
   an attachment.
2. **The code reviewer leads a read-through** of app.py. For every place
   user input goes somewhere (database, page, file system), mark it.
3. **List the flaws**:

   | Line | Input goes to | Flaw | Attack it allows | Fix by design |
   |---|---|---|---|---|
   | | | | | |

## Part B: Fix by design (60 minutes)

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

## Part C: One round with the red cell (40 minutes)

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

## Evidence of learning

- The flaw table with fixes.
- A before and after of the search code.
- The red cell's results against the fixed app.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** What's the difference between patching one bad
   input and fixing a flaw by design? Cite your search fix.
2. **Mission question 2.** What does "secure by default" look like in a
   real app's settings? Cite Part B step 5.
3. Look back: in Lab 39 you switched an app to a secure setting and
   attacked it again. Today you wrote the fix yourself. What did you have
   to understand today that you didn't need then?

## Reset

Run range play **supply-notes --reset** on ep-02 to put back the flawed
source for the next team. Save your fixed app.py on the team share first.

## Notes for parallax (draft only)

- Supply Notes *(to build)*: about 150 lines of Flask + SQLite with five
  flaws, a systemd unit and a reset; a reference fix goes on the
  instructor site, never public. RAM on a Pi: tens of MB.
- Flask's built-in server is fine for a lab; say so in the app's README.
