# Lab 2: Phish in the queue

> **Archived 2026-12-15: review material.** Now part of [Campaign 2: Left Coast's bad week](../project-02-left-coasts-bad-week.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Needs the practice inbox and the lure page *(to build)*.

Left Coast Boardshop's help desk forwards a pile of messages staff reported as
suspicious. Students work the **phishing queue** like a security
operations center (SOC) analyst: sort real from fake by the evidence in
each message, then use Vela to answer the question that matters most:
**did anyone take the bait?** Allow two class periods (about 100
minutes).

Leans on College Board Scenario 1A, Detecting Phishing Messages.

| | |
|---|---|
| Unit | 1 · Introduction to Security |
| Mode | LIVE on the closed lab network |
| Teams | Pairs |
| Devices | vela-01, sen-N1, ep-01, ep-02, ep-10, analyst seats |

> **Authorization, isolation, consent.** Every message, name, link and
> account is made up for this lab. The lure page lives on ep-10 inside the
> closed lab network and keeps nothing anyone types. Never open, forward
> or test a real suspicious message from your own accounts: report it to
> the person who runs that account.

## Briefing

What you already know. Answer in two or three lines each before you start; there are no wrong answers.

- What makes you trust a message from someone you have never met?
- If one person at a company clicks a bad link, who else is at risk?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them in view while you work.

1. How can you tell a phishing message from a real one, using only evidence in the message?
2. Once one phish is reported, how does an analyst find out whether anyone took the bait?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../../range-builds.md), before the lab starts. A
**supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../../classroom-use.md)).

| Item | Ready when |
|---|---|
| Range | vela-01, sen-N1, ep-01, ep-02 and ep-10 each end vela-check in **READY**; Vela is in **LIVE** mode on the lab network |
| Practice inbox *(to build)* | vela-mail on vela-01 shows the Lab 2 message set (12 made-up messages to staff at leftcoastboardshop.example) at http://10.44.0.10:8025 |
| Lure page *(to build)* | The made-up Left Coast Boardshop sign-in page answers at http://10.44.0.70:8081 and is listed as a lure in the message set |
| The click | During Part B, from ep-02, open the lure link once (the "staff member who clicked"); ep-01 opens only the real staff page. Students must not know which endpoint clicked |
| Paperwork | LIVE sign-off and every student's lab agreement on file ([classroom use](../../../classroom-use.md)) |

## What students learn

- Phishing works on **people**: urgency, authority, fear and curiosity
  push someone to act before they check.
- A message carries **evidence**: the real sender address, the reply-to,
  where a link really goes, and what it asks you to do.
- One reported message is a **lead**. The analyst's next question is who
  else got it and **who clicked**, and the network can answer that.

## Objectives this lab meets

Kept in [labs.json](../../labs.json) (the guides site shows them as chips):
AP Cybersecurity 1.1.A, 1.1.B, 1.1.C, 2.1.A, skill 3.D; Security+ 2.2,
2.4, 5.6.

## Part A: Work the queue (40 minutes)

1. **Open the practice inbox.** In Brave, go to
   http://10.44.0.10:8025. You see the Left Coast Boardshop help desk's "Reported"
   folder.
2. **Read one message like an analyst.** Open the first message and find
   four pieces of evidence, writing each in your log:

   | Evidence | Where to find it |
   |---|---|
   | Real sender address | The address after the display name, not the name itself |
   | Reply-to | The message's headers (the "Headers" tab) |
   | Where each link goes | Hover over the link and read the address at the bottom of the window. **Do not click** |
   | What it asks you to do, and how fast | The body: a deadline, a threat, a prize, a request for a code |

3. **Sort the queue.** For every message, decide **phish**,
   **legitimate** or **can't tell yet**, and name the tactic (urgency,
   authority, intimidation, curiosity, familiarity) with the line of text
   that shows it.
4. **Check the links without clicking.** Copy one suspicious link into
   the [CyberChef](http://10.44.0.10:8040/cyberchef/) "Defang URL"
   recipe, which makes it safe to paste into a report. Note the host and
   path it points to.

   **You should see:** a defanged address such as hxxp://10[.]44[.]0[.]70...

## Part B: Did anyone click? (40 minutes)

The range lead tells the class: "One lure address is confirmed. Find
out whether anyone on the network opened it."

5. **Open Vela.** Go to http://10.44.0.10:8040 and find the LIVE banner
   (solid line, pulsing dot): this is the real lab network.
6. **Search the event stream for the lure's address and port.** Open the
   Event stream panel and filter for the lure host from step 4.

   **You should see:** HTTP events to that address, each with the source
   address of the machine that opened it.
7. **Name the endpoint.** Match the source address to a device with the
   [lab address table](../README.md#the-ap-cybersecurity-range). Write the
   time of the first visit.
8. **Check for a password.** Open the Alert queue. If someone typed into
   the lure, the alert **VELA Password sent over plain HTTP** shows the
   same source address. Read the alert's **What happened** and **Why it
   matters**.
9. **Open a case.** In the Cases panel, create a case named after the
   lure, add the HTTP events and any alert, and write a two-sentence
   summary: who clicked, when, and whether a password was sent.

## Part C: Respond and teach (20 minutes)

10. **Recommend the response.** For the endpoint that clicked, list the
    next three actions in order (for example: reset the account's
    password, check for other sign-ins, block the lure address at the
    router). Say which are **preventive**, **detective** or
    **corrective**.
11. **Write a staff guide.** Half a page for Left Coast Boardshop staff: the three
    signs that caught the most phish in your queue, and what to do with
    a suspicious message (report it, never forward it to friends).

## Evidence of learning

- The sorted queue with a tactic and a quoted line for each phish.
- The case in Vela: lure address, endpoint, time, password yes or no.
- The response list and the staff guide.

## Debrief

What you learned. Answer each mission question with evidence from this lab, then the last question.

1. **Mission question 1.** How can you tell a phishing message from a real one, using only evidence in the message? Cite the evidence that proves your answer.
2. **Mission question 2.** Once one phish is reported, how does an analyst find out whether anyone took the bait? Cite the evidence that proves your answer.
3. In Lab 1: Hello, Vela! you read alerts from a practice story. Today the story was real lab traffic. What did you check today that you would also check first in a real incident?

## Reset

Empty the inbox's "Handled" folder, clear the lure page's visit log and
restart vela-mail to reload the message set.

## Notes for parallax (draft only)

- Tools to build: the practice inbox (vela-mail, Mailpit or similar,
  bound to the lab port only) and the lure page on ep-10. Both are
  listed in [Tools to build](../README.md#tools-to-build).
- Port 8025 and 8081 and the CyberChef path are placeholders until the
  tools exist.
- The 12-message set (8 phish, 4 legitimate) and its answer key go on
  the instructor site.
