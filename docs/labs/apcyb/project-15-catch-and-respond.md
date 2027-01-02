# Project 15: Catch and respond

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Built from the single-topic labs listed below, now archived as
> review material. Tools marked *(to build)* don't exist yet; see
> [Tools to build](README.md#tools-to-build).

Prevention will fail eventually; the question is how fast you notice and how well you respond. Your team at Seawall Security sets tripwires (a honeypot, honeypot files and a hash baseline) and times them against the red cell, hunts a week of web logs for attacks and turns the best searches into detections, and then runs a full incident response when customer data from **WorstBuy**, the electronics chain in [Kestrel Bay](../kestrel-bay.md) and a Seawall client, turns up on a paste site and **The Daily Gull**, the city's news site, calls for comment.

| | |
|---|---|
| Unit | 5 |
| Days | 9 (about 450 minutes) |
| Mode | LIVE, TEST |
| Team | Trap setters (2), red cell (2), log hunters (pairs), incident lead (1), communications (1 to 2), scribe |
| Devices | sen-H1, ep-02, sen-RT1, sen-N1, vela-01, ops-01, ep-10, analyst seats |
| Missions | A. Tripwires (3 days); B. Log hunt (3 days); C. Breach response (3 days) |

> **Authorization, isolation, consent.** Every mission below states its
> own rules. They all come down to one: attacks run only from sen-RT1,
> only against the lab targets in the loaded scope
> (sudo vela-play scope cyb-p15), on the closed lab network,
> with a supervising adult in the room. Every person and record is made up.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- Why would a bank keep a stack of marked bills in the drawer?
- A store you shop at gets hacked. What do you want them to tell you, and how soon?

## Mission questions

Your team must be able to answer these by the end of the campaign. Keep
them in view while you work: each mission adds evidence.

1. How do honeypots, hashes and log searches each detect an attack on data, and how do you measure them?
2. How does a team confirm, scope and contain a breach?
3. Who must the organization tell, what must it say, and when?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../range-builds.md) before each mission.
A **supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../classroom-use.md)).

### For Mission A: Tripwires

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Honeypot | sen-H1 at 10.44.0.45 runs a fake file server (SSH, an FTP file share, telnet and a storage box's web sign-in page; every sign-in is refused and recorded) and reports every touch to Vela as an alert ([Provision sen-H1](../../setup/provision-sen-h1.md), draft) |
| Animus | Running on ep-02: sudo vela-animus start --ack owner-or-consent --bind 10.44.0.62 |
| File server | Range play **file-server** on ep-02 creates /srv/share with made-up folders (contracts, payroll, menus) and the made-up staff accounts |
| Red | The practice card (instructor site) gives the red cell its mission and one leaked staff password |

### For Mission B: Log hunt

| Item | Ready when |
|---|---|
| Vela | In **TEST** mode |
| The week | Range play **web-week** creates a random week of store access logs (access.log, about 50,000 lines) on the team share and loads the same lines into Vela's **Event stream**. It saves the hidden answer list to the instructor site only |

### For Mission C: Breach response

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| The breach | The day before, range play **store-breach** on sen-RT1 signs in to the store with a reused staff password, downloads the made-up customer export and plants a copy on a fake "paste site" page on sen-RT1. It picks a random set of fields each run (names, emails, addresses, partial or full made-up card numbers, order history) |
| The store's web log | Saved right after the breach play. On ep-10, run: sudo docker cp vela-juice-shop:/juice-shop/logs/. ~/store-logs. The store deletes its log after about two days, and a store reset clears it, so a breach staged on Friday could be gone by Monday |
| The email | The customer's email is in the team share's inbox folder |
| Notice rules | The team share has the made-up "state rules card" (what this made-up state requires and when); range play **state-rules** |

## What you learn

### Mission A: Tripwires

- **Honeypot**: a decoy system with no real job; any traffic to it is
  suspicious. **Honeypot file** (honeyfile): a decoy file with a tempting
  name; any read is suspicious.
- **Hashes** (SHA-256) fingerprint a file: change one byte, the hash
  changes completely. A **baseline** of hashes catches changes, not
  reads.
- **Access logs** record who opened what. Each control has a different
  speed and a different blind spot; together they're stronger.

### Mission B: Log hunt

- A **web server access log** line: client address, time, method, path,
  status code, size, referrer, user agent.
- **Fingerprints**: SQL words and quote marks (injection), script tags
  (XSS), ../ sequences or encoded versions (traversal), extremely long
  values (overflow attempts), and scanner user agents.
- A search is a **detection**: measure its hits, false positives and
  false negatives before you trust it.

### Mission C: Breach response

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

## Objectives this campaign meets

Kept in [labs.json](../labs.json): AP Cybersecurity 5.1.B, 5.1.C, 5.2.A, 5.2.B, 5.6.A, 5.6.B, 5.6.C, 5.6.D, 5.6.E, skill 3.D; Security+ 1.2, 2.4, 3.3, 4.4, 4.8, 4.9, 5.4.

## Mission A: Tripwires (3 days)

A tripwire is something nobody should ever touch, so anyone who touches
it is suspect. The team sets three kinds: a **honeypot** device that
looks like a file server, **honeypot files** with tempting names on a
real server, and a **hash baseline** that notices when an important file
changes. The red cell gets a mission to find and take the store's
supplier contracts. The team measures how fast each tripwire fired, and
what got past all three. Allow three class periods (about 150 minutes).

Leans on College Board topic 5.6 (detecting attacks on data: honeypot
files, hashes and access logs).

**Roles for this mission:** Trap setters (2 to 3), red cell (2), watch floor (1 to 2), timekeeper.

> **Authorization, isolation, consent.** The red cell works only from
> sen-RT1 against sen-H1 and ep-02, with the made-up accounts on the
> practice card. Every file is made up.

### Part A: Set the tripwires (50 minutes)

1. **Honeypot.** Confirm sen-H1 shows up in Vela at
   http://10.44.0.10:8040 (**Discovered hosts**) and that a test touch
   from an analyst seat raises an alert. Note how long it took.
2. **Honeypot files.** On ep-02, plant two files with names an attacker
   can't resist, and watch them with the audit system:

   ```
   sudo cp /srv/share/menus/spring.txt "/srv/share/contracts/ALL-SUPPLIER-CONTRACTS-2027.txt"
   sudo auditctl -w "/srv/share/contracts/ALL-SUPPLIER-CONTRACTS-2027.txt" -p r -k honeyfile
   ```

   Official manual: [auditctl](https://manpages.debian.org/trixie/auditd/auditctl.8.en.html).

   Then let **Animus** raise an alert on the same file, and on every file in
   the folder:

   ```
   sudo vela-watch add /srv/share/contracts
   ```

   It shows at http://10.44.0.62:8040 within a minute: **READ**, **CHANGED**,
   **GONE** or **NEW**. It can't say who did it. The audit log can. The hash
   baseline in step 3 reads every contract, so run it first, or expect alerts.
3. **Hash baseline.** Fingerprint every real contract and save the list
   off the server:

   ```
   sudo find /srv/share/contracts -type f -exec sha256sum {} + > ~/baseline.sha256
   ```

### Part B: The mission (50 minutes)

4. **The red cell** has 30 minutes to find the supplier contracts and
   change one price in one contract, using only the leaked password.
   It doesn't know which machine is real.
5. **The watch floor** calls out each alert. The timekeeper logs:

   | Tripwire | Fired? | Time after the red cell started | What it showed |
   |---|---|---|---|
   | Honeypot (sen-H1) | | | |
   | Honeypot file | | | |
   | Hash check | | | |
   | Access log | | | |

6. **Run the hash check** every 5 minutes:

   ```
   sha256sum -c --quiet ~/baseline.sha256
   ```

   (The audit log for the honeyfile is sudo ausearch -k honeyfile. This check
   reads every file, so Animus shows **READ** for them too. Which alerts are
   yours?)

### Part C: Count the misses (50 minutes)

7. **The red cell tells all**: every step, which machine it touched first,
   and which file it changed.
8. **Compare**: which steps did no tripwire catch? Why? What would have
   caught them?
9. **Recommend**: for the store's file server, which detection controls,
   checked how often, and who reads the alerts?

### Evidence from Mission A

- The tripwire table with times.
- The hash check output showing the changed file.
- The misses list and the recommendation.

Review material: the archived lab [Tripwires](archive/lab-41-tripwires.md) has its own briefing and debrief questions for practice.

## Mission B: Log hunt (3 days)

A week of web server logs is tens of thousands of lines, and somewhere
in it are a few attacks. The team hunts them: injection attempts,
directory traversal, and overflow attempts (absurdly long inputs). Pairs
write a search for each attack, test it against the week, count what it
caught and what it falsely flagged, and turn the best searches into
detections for Vela. Each run of the generator hides a different set of
attacks, so no team can copy another's answers. Allow three class
periods (about 150 minutes).

Leans on College Board topic 5.6 (finding application attacks in web
server logs).

**Roles for this mission:** Hunt pairs (one per attack type), detection writer (1), lead analyst (1, owns the report).

> **Authorization, isolation, consent.** Every log line is made up by the
> generator. Nothing is sent to any system.

### Part A: Learn the log (30 minutes)

1. **Read the first 20 lines** on ops-01 and label every field:

   ```
   head -n 20 access.log
   ```

2. **Get the big picture**: the top addresses, paths and status codes:

   ```
   awk '{print $1}' access.log | sort | uniq -c | sort -rn | head
   awk '{print $9}' access.log | sort | uniq -c | sort -rn
   ```

### Part B: Hunt (70 minutes)

3. **Each pair writes a search** for its attack type, starting simple:

   ```
   grep -i -E "union|select|%27|' or" access.log | wc -l
   grep -E "\.\./|%2e%2e" access.log | wc -l
   awk 'length($7) > 500' access.log | wc -l
   ```

4. **Check every hit** by eye (or a sample of 20 if there are many).
   Count the false positives. Then make the search sharper and run it
   again.
5. **Fill the hunt table**:

   | Attack type | Search | Hits | False positives (from your check) | Attacker addresses | First and last time |
   |---|---|---|---|---|---|
   | | | | | | |

6. **Find the same attacks in Vela.** Open **Hunt** and search the **Event
   stream**. It shows the hits, the first and last time, and the addresses:

   | Search | Finds |
   |---|---|
   | path:union\|select\|%27 | Any of these words in the page address |
   | path:../\|%2e%2e | Someone climbing out of the web folder |
   | length(path)>500 | Very long requests |
   | status:200 from:10.44.0.48 | What worked, from one address |
   | path:union -status:500 | A minus sign leaves something out |

   Which was faster: the command line or the panel?

### Part C: Turn it into detections (50 minutes)

7. **The detection writer** turns the two best searches into Vela
   detections: search, then **Save as detection**. Under **Saved detections**,
   **Test on stored events** runs one against the week, and from then on new
   matches raise an alert.
8. **Score**: the range lead reveals the hidden answer count per attack
   type (not the lines). Work out each search's false negatives.
9. **The lead analyst writes the report**: what attacked the store this
   week, when, from where, whether any attack succeeded (look at the
   status codes) and the detections the store should keep.

### Evidence from Mission B

- The hunt table, before and after sharpening.
- The scored detections with false positives and false negatives.
- The weekly report.

Review material: the archived lab [Log hunt](archive/lab-42-log-hunt.md) has its own briefing and debrief questions for practice.

## Mission C: Breach response (3 days)

It's Monday morning at WorstBuy. A WorstBuy Perks member emails: "Why is my
order history on a paste site?" The store calls Seawall, and your team runs the response: confirm the
breach, find which data left and which rules cover it, contain it, and
write the notices to customers, Clamshell Pay, the payment processor, and the
owner. The clock is running, and some answers won't be certain when the
notices are due. Allow three class periods (about 150 minutes).

Leans on College Board topics 5.1 (assessing application and data risk)
and 5.2 (data classification and managerial controls).

**Roles for this mission:** Incident lead (1), investigators (2), containment (1 to 2), communications (1 to 2), scribe.

> **Authorization, isolation, consent.** The breach is staged on ep-10
> only, from sen-RT1, by a range play. Every customer record is made up.
> Notices you write stay on the team share and are never sent anywhere.

### Part A: Confirm and scope (50 minutes)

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

### Part B: Contain (30 minutes)

4. **Containment** disables the staff account used, forces a password
   reset for all staff, and blocks sen-RT1's address on ep-10 while the
   investigation runs. Write each action and its time in the case.
5. **Decide**: take the store offline or keep it running? Write the
   trade-off and the owner's decision (the incident lead plays the
   owner).

### Part C: Notify (50 minutes)

6. **Communications drafts three notices**: to customers, to the payment
   card company and to the owner's leadership. Each says what happened,
   what data, what you've done, what they should do and how to reach
   you. Use the state rules card for deadlines and required content.
7. **Hard part**: one fact is still uncertain (for example, whether full
   card numbers were in the export). Write how each notice handles not
   knowing yet.

### Part D: Learn (20 minutes)

8. **Root cause** in one sentence, and three changes that would have
   prevented or limited it (one technical, one managerial, one about
   people).

### Evidence from Mission C

- The case timeline in Vela.
- The scoped data table.
- The three notices.
- The root cause and three changes.

Review material: the archived lab [Breach response](archive/lab-35-breach-response.md) has its own briefing and debrief questions for practice.

## Evidence of learning

Scored with the [campaign rubric](README.md#how-campaigns-are-scored).

Everything listed under each mission's evidence, plus the campaign's
deliverable:

- The tripwire scorecard, the scored log detections, and the breach case: timeline, scoped data table, containment log and three notices.

## Debrief

What you learned. Answer each mission question with evidence from this
campaign (name the mission it came from), then the last question.

1. **Mission question 1.** How do honeypots, hashes and log searches each detect an attack on data, and how do you measure them? Cite the evidence that proves your answer.
2. **Mission question 2.** How does a team confirm, scope and contain a breach? Cite the evidence that proves your answer.
3. **Mission question 3.** Who must the organization tell, what must it say, and when? Cite the evidence that proves your answer.
4. Think ahead: you have now attacked, defended and watched every layer: people, spaces, networks, devices, applications and data. If two full teams faced each other on this range, which control from this course would you set up first, and why?

## Reset

### After Mission A

Remove the watch and the planted files, and reset the file server:

```
sudo auditctl -W "/srv/share/contracts/ALL-SUPPLIER-CONTRACTS-2027.txt" -p r -k honeyfile
```

Run range play **file-server --reset** on ep-02 and **honeypot --reset**
on sen-H1.

### After Mission B

Run range play **web-week --remove** to delete the files and the loaded
events. Return Vela to its usual mode.

### After Mission C

Run range play **store-breach --clean** (removes the paste page and the
planted sign-ins, restores the staff accounts) and close the case.

On ep-10, delete the copied web log so the next team starts clean:

```
sudo rm -r ~/store-logs
```

## Notes for parallax (draft only)

- Merged 2026-12-15 from Labs 41, 42, 35 (now in [archive](archive/)) into one campaign (parallax chose 16 campaigns).

### From Mission A

- Honeypot on sen-H1: built 2026-12-19 with OpenCanary ([Provision sen-H1](../../setup/provision-sen-h1.md), draft);
  about 60 MB of RAM on a Pi. Sign-ins are refused, not accepted (the
  older plan said the "guest" sign-in would work; that needs Cowrie).
  The **honeypot --reset** range play is **built** (2026-12-29, draft): it clears the touch log and restarts the fake services between teams.
- auditd adds small CPU cost on ep-02 with one watch.
- Animus file watch: **built 2026-12-29 (draft)**, the command vela-watch. The
  auditctl step stays, because Animus can't say who read a file.

### From Mission B

- Range play web-week is **built** (2026-12-29, draft): about 50,000 Combined
  Log Format lines with made-up addresses in 10.44.0.0/16 and .example
  hostnames, written to the team share and bulk-loaded to Vela (tag
  vela.batch web-week); paths stay URL-encoded so Hunt searches like
  path:union|select|%27 and length(path)>500 work. Hidden answers saved for
  the instructor only; --remove clears the events and the log. Tested in the
  cloud against a local vela-store: the SQLi and overflow counts the hunt
  finds matched the hidden answers exactly.
- Vela detections from a saved search: **built 2026-12-29 (draft)**. Students
  need an analyst sign-in. Tested in the cloud with 50,000 made-up log lines.
- The foreshadow question hints at the capstone without naming it.

### From Mission C

- Range play store-breach is **built** (2026-12-29, draft): it hits the
  store for the breach log entries but plants a made-up customer export and
  never keeps the store's own account data; the random field set changes
  what is regulated each run, so answers differ between teams.
- The web log step was fixed 2026-12-28: docker logs shows only the
  store's start-up messages, not web requests. The new commands were
  tested in the cloud on the real store image (20.5.0) with the WorstBuy
  look, not yet on ep-10 itself. The search no longer looks for "admin",
  because every visit to the home page puts that word in the log.
- State rules card is **built** (range play **state-rules**, 2026-12-29, draft):
  a made-up state's (Pacifica) rules modeled on typical U.S. breach laws, so no
  real legal advice is implied; matches the sample in the Project 15 key.
- Good lead-in to the Unit 5 scenario campaign.
