# Lab 35: Breach response

> **Archived 2026-12-15: review material.** Now part of [Campaign 15: Catch and respond](../project-15-catch-and-respond.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> The breach is staged by range play store-breach *(to build)* against
> the practice store on ep-10. All customer data is made up.

It's Monday morning at Parallax Supply Co. A customer emails: "Why is my
order history on a paste site?" The team runs the response: confirm the
breach, find which data left and which rules cover it, contain it, and
write the notices to customers, the payment card company and the
owner. The clock is running, and some answers won't be certain when the
notices are due. Allow three class periods (about 150 minutes).

Leans on College Board topics 5.1 (assessing application and data risk)
and 5.2 (data classification and managerial controls).

| | |
|---|---|
| Unit | 5 · Securing Applications and Data |
| Mode | LIVE on the closed lab network |
| Team | Incident lead (1), investigators (2), containment (1 to 2), communications (1 to 2), scribe |
| Devices | ep-10 (the store), sen-RT1, sen-N1, vela-01, ops-01, analyst seats |

> **Authorization, isolation, consent.** The breach is staged on ep-10
> only, from sen-RT1, by a range play. Every customer record is made up.
> Notices you write stay on the team share and are never sent anywhere.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- A store you shop at gets hacked. What do you want them to tell you, and
  how soon?
- Is a leaked email address as serious as a leaked card number? Why or
  why not?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them
in view while you work.

1. Which data was exposed, how sensitive is it, and which rules decide
   what the store must do?
2. How does a team contain a breach and decide who to tell, what to say
   and when?

## Range setup: before you start

The team's **range lead** gets the range ready with the
[setup guides](../../../range-builds.md). A **supervising adult** signs
off LIVE mode and is in the room while sen-RT1 runs.

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| The breach *(to build)* | The day before, range play **store-breach** on sen-RT1 signs in to the store with a reused staff password, downloads the made-up customer export and plants a copy on a fake "paste site" page on sen-RT1. It picks a random set of fields each run (names, emails, addresses, partial or full made-up card numbers, order history) |
| The email | The customer's email is in the team share's inbox folder |
| Notice rules | The team share has the made-up "state rules card" (what this made-up state requires and when) *(to build)* |

## What you learn

- **Data classification**: public, internal, confidential, regulated.
  **Regulated** data (payment cards, health records, student records,
  personal information) comes with legal duties.
- **Incident response** phases: prepare, detect and analyze, contain,
  eradicate, recover, learn. Official guide:
  [NIST SP 800-61 Rev. 3](https://csrc.nist.gov/pubs/sp/800/61/r3/final).
- **Notification**: who must be told (customers, card brands, regulators,
  the owner), how fast and what a notice must say. U.S. rules vary by
  state; see the FTC's
  [Data Breach Response guide](https://www.ftc.gov/business-guidance/resources/data-breach-response-guide-business).

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 5.1.C, 5.2.A, 5.2.B; Security+ 3.3, 4.8, 5.4.

## Part A: Confirm and scope (50 minutes)

1. **Open a case** in Vela at http://10.44.0.10:8040 (**Cases**) and
   start a timeline. The scribe owns it.
2. **Investigators confirm** the breach: find the sign-in from an
   unusual address, the export download and the outbound copy in
   **Event stream** and **Alert queue**, and in the store's own web log.
   The store keeps that log inside its container, so on ep-10 copy it out
   first, then search your copy:

   ```
   sudo docker cp vela-juice-shop:/juice-shop/logs/. ~/store-logs
   grep -h -i -E "login|export|authentication-details" ~/store-logs/access.log*
   ```

   Each line starts with the address that asked. Times are in UTC (+0000),
   so convert them before you add them to the timeline. The store's
   administration page asks for authentication-details, the list of
   customers.

3. **Scope the data**: open the copy on the fake paste page and list
   every field. Classify each field and count the records.

   | Field | Example (made up) | Class | Regulated by | Records |
   |---|---|---|---|---|
   | | | | | |

## Part B: Contain (30 minutes)

4. **Containment** disables the staff account used, forces a password
   reset for all staff, and blocks sen-RT1's address on ep-10 while the
   investigation runs. Write each action and its time in the case.
5. **Decide**: take the store offline or keep it running? Write the
   trade-off and the owner's decision (the incident lead plays the
   owner).

## Part C: Notify (50 minutes)

6. **Communications drafts three notices**: to customers, to the payment
   card company and to the owner's leadership. Each says what happened,
   what data, what you've done, what they should do and how to reach
   you. Use the state rules card for deadlines and required content.
7. **Hard part**: one fact is still uncertain (for example, whether full
   card numbers were in the export). Write how each notice handles not
   knowing yet.

## Part D: Learn (20 minutes)

8. **Root cause** in one sentence, and three changes that would have
   prevented or limited it (one technical, one managerial, one about
   people).

## Evidence of learning

- The case timeline in Vela.
- The scoped data table.
- The three notices.
- The root cause and three changes.

## Debrief

What you learned. Answer each mission question with evidence from this
lab, then the last question.

1. **Mission question 1.** Which data was exposed, how sensitive is it,
   and which rules decide what the store must do? Cite your data table.
2. **Mission question 2.** How does a team contain a breach and decide
   who to tell, what to say and when? Cite the timeline and one notice.
3. Look back: in Lab 32 encryption made a lost drive useless to the
   finder. Would encryption at rest have helped here? Why or why not?

## Reset

Run range play **store-breach --clean** (removes the paste page and the
planted sign-ins, restores the staff accounts) and close the case.

## Notes for parallax (draft only)

- Range play store-breach *(to build)*: uses Juice Shop's own data with
  made-up customers; the random field set changes what is regulated each
  run, so answers differ between teams.
- State rules card *(to build)*: a made-up state's rules modeled on
  typical U.S. breach laws, so no real legal advice is implied.
- Good lead-in to the Unit 5 scenario project.
