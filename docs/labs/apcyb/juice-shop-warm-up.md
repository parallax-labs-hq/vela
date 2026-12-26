# Store warm-up: a first week with Juice Shop

> **Status: DRAFT for review (2026-12-25).** Not yet run with a class or on
> real gear. The store was tested in the cloud with Juice Shop 20.5.0.

WorstBuy's web store is **OWASP Juice Shop**, a free training store built
with security flaws on purpose. This warm-up is five class periods for a
team that has never used it. **Juice Shop's own tutorials teach the
hands-on part.** This page gives the team its jobs, its schedule, its
evidence sheets and the questions to answer.

| | |
|---|---|
| Time | 5 class periods of 50 minutes |
| Mode | LIVE |
| Team | 5 to 8 students, in the four jobs below |
| Devices | ep-10 (the store), sen-RT1, vela-01, sen-N1, analyst seats |
| Leads into | [Campaign 14: Secure the store](project-14-secure-the-store.md) |

> **Authorization, isolation, consent.** The only target is the practice
> store at http://10.44.0.70:3000/ (or your team's own store, at the address
> your instructor gives you), used only from sen-RT1, on the closed lab
> network, with a supervising adult in the room. Trying any of this on
> another website, including your school's, is illegal and breaks your lab
> agreement. Every person and record in the store is made up.

## Briefing

Answer in two or three lines before you start. There are no wrong answers.

- What do you trust a shopping site to keep private?
- How could a store owner find out that something on the site is broken?

## Mission questions

1. What kinds of mistakes do the people who build web stores make?
2. Who gets hurt by each mistake, and how badly?
3. What can a security team see while someone is testing the store, and what does it miss?

## Team jobs

Change jobs every day, so everyone sits in every seat. With more than four
students, double up on Watcher and Explainer.

| Job | Where | What you do |
|---|---|---|
| **Driver** | sen-RT1 | Follows the store's tutorial. Says out loud what they are about to do |
| **Navigator** | Beside the Driver | Reads the challenge and hints aloud, keeps the team on today's challenges only |
| **Watcher** | An analyst seat, Vela at http://10.44.0.10:8040 | Watches the Event stream and Alert queue, filtered to 10.44.0.70 |
| **Explainer** | Any seat | Fills in the evidence sheet and asks "why did that work?" until the answer makes sense |

## When you are stuck

Go down this list in order. Write down how far you got.

1. Read the challenge out loud again. Which word haven't you used yet?
2. On the Score Board, select the **graduation cap** on the challenge for its tutorial.
3. Select the **light bulb** for a hint. Take one, then try for five minutes.
4. Ask another job on your team what they noticed.
5. Write your question on the **question board** and move to the next challenge. Questions your instructor can't answer yet go there too: the class finds out together.

## The week

Each day: 5 minutes to set the jobs, 30 minutes on the challenges, 10
minutes on the evidence sheet, 5 minutes to share one thing.

| Day | Challenges (names on the Score Board) | Big idea | Exit question |
|---|---|---|---|
| 1. Look around | Score Board, Privacy Policy | A page with no link to it is hidden, not protected | What is the difference between hidden and locked? |
| 2. The store trusts what you type | DOM XSS | A site must treat what people type as text, never as instructions | Who would be harmed if this were a real store? |
| 3. The front door | Login Admin, Admin Section | Signing in proves who you are; permission decides what you may do | Which of the two failed today? |
| 4. Someone else's stuff | View Basket, Forged Feedback | The server must check every request, not trust the browser | What should the server have checked? |
| 5. Report to the owner | None: write and present | A finding only matters if the owner can act on it | Which fix would you pay for first, and why? |

**Day 1:** on the welcome screen, select **Help getting started**.

**Finished early?** Help the Explainer improve the "how to stop it" column. Don't
start other challenges without asking: some don't work in our closed lab.

## Evidence sheet

One row per challenge. Describe what happened, not the exact text you typed.

| Challenge | What went wrong in the store | Who could be hurt | Severity (low, moderate, high) | What Vela showed | How to stop it | Help used (tutorial, hints) |
|---|---|---|---|---|---|---|
| | | | | | | |

**Watcher's log**

| Time | What the Driver was doing | Events seen in Vela | Alert? (yes or no) | Would you have noticed without being told? |
|---|---|---|---|---|
| | | | | |

"No alert" is a finding. Write it down.

## Day 5: the owner's report

One page, then three minutes out loud to the class, who play the owner:

1. The most serious problem, in one sentence with no technical words.
2. Your top three findings, worst first, with who could be hurt.
3. The fix you would pay for first, and why.
4. One thing Vela did not show you.

## Debrief

Write your own answers, with evidence from your sheets.

1. **Mission question 1.** What kinds of mistakes did you find? Group your challenges by mistake.
2. **Mission question 2.** Who gets hurt by each one, and how badly?
3. **Mission question 3.** What did Vela show, and what did it miss?
4. Did using a hint make you learn more or less? Give one example.
5. One flaw came from trusting the browser. Where else have you seen a system trust something it should have checked?

## How it is scored

With the [campaign rubric](README.md#how-campaigns-are-scored): evidence,
Debrief answers and the owner's report. **Solved challenges are not scored,
and using hints or tutorials never lowers a score.**

Objectives: AP Cybersecurity 5.1.B, 5.1.C, 5.2.C, 5.5.B; Security+ 2.3, 2.5.

## For the instructor

You don't need to know Juice Shop first. Stay one day ahead of the class.

### The day before each class (about 20 minutes)

1. Do that day's challenges yourself, using the same tutorials.
2. Fill in one evidence row. That is your model answer for the day.
3. Write down where you got stuck. Students will get stuck there too.

### Before each class

| Check | How |
|---|---|
| ep-10 and sen-RT1 are ready | Run the check below on each. It ends in **READY** |
| Day 1 only: the store starts clean | Run the reset on ep-10. After that, progress is kept from day to day |
| sen-RT1 has its scope | Run the scope line on sen-RT1 |
| Paperwork | LIVE sign-off and lab agreements on file ([classroom use](../../classroom-use.md)) |

On ep-10 and sen-RT1:

```
sudo vela-check
```

On ep-10:

```
sudo vela-play store-reset
```

On sen-RT1:

```
sudo vela-play scope cyb-p14
```

### Good to know

- **One store has one Score Board.** Everyone who opens it sees the same solved challenges. With several teams, [give each team its own store](../../range-tools.md#vela-instances-a-juice-shop-for-every-team).
- **Skip these:** the chatbot and Web3 challenges need outside services, Bonus Payload plays a clip from the internet, and the Score Board marks 18 others as unavailable on Docker.
- **The store sells juice.** Only its name, colors and welcome message are WorstBuy's.
- **Not checked yet:** we opened the first tutorial in the WorstBuy version. Your day-before run is the first check of the others.

### When you don't know the answer

- "What did the screen do right before that?"
- "What did the store trust that it shouldn't have?"
- "I don't know yet. Put it on the question board, and we'll look tomorrow."

Official help: [Juice Shop project page](https://owasp.org/www-project-juice-shop/)
and the [trainer's guide](https://pwning.owasp-juice.shop/companion-guide/latest/part4/trainers.html).
