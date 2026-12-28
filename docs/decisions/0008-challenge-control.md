# 0008. Challenge control: one admin panel per challenge tool

- **Status:** Accepted by parallax (2026-12-26). All five steps are built; none has run on ep-10 yet
- **Date:** 2026-12-25
- **Phase:** 6 (classroom tools)
- **Decided by:** parallax
- **Drafted with:** Claude (Anthropic), AI assistant

> **In short.** Vela's admins get a **Challenges** view with one panel for
> each challenge tool the pathway uses: Juice Shop, DVWA, CTFd and our own
> command-line game. From there they start, reset and hand out copies, and
> write challenges in one editor. Vela sends a short list of fixed commands to
> the machine that runs the tool. It never gets full control of that machine.

**Mockup:** [parallax-labs.org/vela-challenges](https://parallax-labs.org/vela-challenges/)
(clickable, made-up data).

## Context

parallax asked (2026-12-25) for an admin interface that controls CTFd, OWASP
Juice Shop, a clone of OverTheWire's Bandit for learning bash, and other
challenge tools that fit, with quick reset, edit and create. Vela does not
have to control everything on the network, but the tools the pathway relies
on are a must.

Today:

- ep-10 runs **one** Juice Shop and one DVWA for the whole class. Resetting
  them means signing in to ep-10.
- The dashboard's Admin view has switches, but they control nothing.
- ADR 0007 gives us an admin level that the server checks. It also records
  that the dashboard has no https yet.
- ADR 0006 says the dashboard never gets control of Docker for the RED
  sandbox. This record keeps to that.

## What each tool lets us control

Claude ran CTFd 3.8.9 and Juice Shop 20.5.0 on 2026-12-25 in a cloud Linux
machine. DVWA could not be downloaded there, so its row comes from reading its
source code. Nothing here has run on ep-10.

| Tool | Reset | Edit | Create | Knows who solved what |
|---|---|---|---|---|
| **Juice Shop** | Yes. A restart gives a clean store in about 2 seconds, and progress can be put back afterwards | Store name, look, and which challenges you assign | **No.** Its flaws are part of its code (118 challenges) | Yes. It can announce each solve to Vela by itself, with the flag |
| **DVWA** | Yes, from its Setup page, which a command can press | Starting security level | **No** | No. Students answer a question in CTFd instead |
| **CTFd** | Yes, one student or everyone | Everything: text, points, hints, flags, hidden or visible | Yes | Yes |
| **Our command-line game** | Yes, one seat or everyone | Everything, because it is ours | Yes | Yes |

So **"create" means something different per tool**. For Juice Shop and DVWA
you create an *assignment*: pick a flaw that already exists and add your own
story, hints and points. For CTFd and the command-line game you can create
the whole challenge.

**24 of the 118 Juice Shop challenges can't be used with ep-10's setup.**
Found by running our WorstBuy store settings in the cloud test; the other 94
were not each played through:

| Challenges | Why they don't work | What the panel does |
|---|---|---|
| 18 switched off, among them Reflected XSS and XXE Data Access | Juice Shop turns its riskiest ones off by itself when it runs in Docker, because some let a student run code or read files on the machine | Marks them. Turn them on only for a copy that is fenced off the way Ferry Terminal is (below) |
| 4 about the AI chatbot | Need an AI model running nearby | Marks them |
| Mint the Honey Pot, Wallet Depletion | Need the internet and an account key | Marks them |

## Which tools fit the pathway

| Tool | Courses | License | Plan |
|---|---|---|---|
| OWASP Juice Shop | AP Cybersecurity, AP Networking | MIT | **Panel.** One copy per team: its progress is not kept per student, and its makers say not to share a copy |
| DVWA | AP Cybersecurity | GPL-3.0 | **Panel** |
| CTFd | All | Apache-2.0 | **Panel.** The scoreboard for every other tool |
| Command-line game (ours) | All | Ours | **Panel** |
| RED missions, range plays, planted faults (already in Vela) | AP Cybersecurity, AP Networking | Ours | **Shown, not controlled.** Their own guards stay in charge |
| CyberChef | All | Apache-2.0 | **Link.** A web page served by Vela, nothing to reset |
| Learn Git Branching | Exploring CS, AP CS Principles | MIT | **Link**, same as CyberChef |
| WebGoat | AP Cybersecurity | GPL-2.0 or later | **Later.** Guided web lessons, overlaps with DVWA |
| crAPI, VAmPI | AP Cybersecurity | Apache-2.0, MIT | **Later.** Web API security |
| picoCTF | All | Terms forbid copying | **Outside link only,** on a computer with internet. Ages 13 and up |
| MultiJuicer, pwn.college | | Apache-2.0, BSD-2 | **No.** Built for bigger setups: MultiJuicer needs a Kubernetes cluster |

### Bandit: write our own, don't copy it

- OverTheWire's rules page says its challenge descriptions, files, system
  setup and course structure are its property, and that "redistribution or
  reuse without written permission is prohibited".
- So we copy no level text, no files and no level order. If parallax ever wants
  the real one on the closed network, the way is to write and ask them.
- Commands such as ls, cat, find and grep belong to nobody, so a game that
  teaches the same skills with our own story, levels and files is ours. Its
  README credits OverTheWire as the inspiration and links to it.
- Students with internet can still play the real Bandit.

**Name: Ferry Terminal**, after the Old Ferry Terminal in
[Kestrel Bay](../labs/kestrel-bay.md). Students sign in to a forgotten
terminal at the ferry terminal and dig up what happened on the last night
boat. Each level's answer is the password for the next one.

| Levels | Skill |
|---|---|
| 1 to 3 | Look around: ls, cd, cat, hidden files, awkward file names |
| 4 to 6 | Search: find by size and owner, grep, file types |
| 7 to 9 | Combine: pipes, sort, uniq, redirecting to a file |
| 10 to 12 | Permissions, archives, processes, a first script |

Every seat gets its own answers, so passing one along does not help. An
open-source classroom game
([Linux-Wargame](https://github.com/Aqxamid/Linux-Wargame), MIT) already works
this way for 10 to 15 students, which shows the idea holds up. We would learn
from it, not depend on it.

## Options considered

### Option A: links only

- Vela links to each tool's own admin page.
- Pros: almost no work, no new risk.
- Cons: Juice Shop has no admin page for resetting copies, and nothing is
  quick. Does not meet the request.

### Option B: give the dashboard control of Docker

- vela-01 drives Docker on ep-10 directly, or through a tool such as Portainer.
- Pros: can do anything.
- Cons: control of Docker is control of the whole machine. One stolen admin
  password would hand over ep-10. Goes against ADR 0006.

### Option C: a small helper with a fixed command list (recommended)

- A helper, **vela-instances**, runs on each machine that hosts challenge
  tools. It accepts only: list, start, stop, reset and load a challenge file,
  and only for the tools on its own list.
- The same commands work by hand on that machine, so a class can go on if the
  dashboard is down.
- Pros: a stolen password can reset a practice store, not take over a machine.
- Cons: every new tool needs a small adapter written and reviewed.

## Decision

**Option C**, with these parts:

1. **One panel per tool,** in an admin-only **Challenges** view. A panel shows
   only when a machine on the network runs that tool. Each has the same three
   parts: is it up, who is where, and what you can do.
2. **Where things run.** Juice Shop copies, DVWA and Ferry Terminal on ep-10.
   CTFd on vela-01, away from the machine students attack. The school guard
   already lets school workstations reach both machines.
3. **One challenge format.** A challenge is one small text file that names its
   tool, story, points, hints and course standards. The editor writes it, and
   Vela passes it to CTFd or Ferry Terminal. Files can be shared in the repo.
   **Flags and answers never are**: they stay in the private instructor pack,
   like today's range keys.
4. **Scores flow by themselves.** Juice Shop and Ferry Terminal tell Vela about
   a solve, and Vela records it in CTFd. Tested by hand: Juice Shop's
   announcement, and recording a solve in CTFd. Not yet joined together.
5. **Seat names, not student names** (student-01), as in ADR 0007.
6. **A reset saves first.** Vela stores the team's Juice Shop progress before a
   restart, so a wrong click can be undone. Resetting a whole class asks again.
7. **Fixed versions.** Setup downloads the newest Juice Shop today. Version 20
   changed challenges and settings, so an update in the middle of a unit could
   break a lab. Pin the version and update on purpose.

### Safety rules

- **No buttons over plain http.** Students learn to capture traffic on this
  same network, so an admin password sent over http could be read. Until
  vela-01 has https, the buttons work only in a browser on vela-01 itself.
  Everywhere else the panels are view only.
- The helper accepts orders only from vela-01, over an encrypted connection
  with a key per machine, and logs every order.
- Ferry Terminal gives students a real command line, so it runs with no
  privileges, with memory and process limits, and **no way to open a connection
  to anything else**. It holds no attack tools. This needs its own isolation
  test, like the RED sandbox.
- The RED sandbox is not on the helper's list. Its panel stays read only.

## Consequences

- **Easier:** a clean store for one team in seconds, one place to see who is
  stuck, and one editor for every challenge.
- **Harder:** the helper, the https setup and Ferry Terminal are ours to look
  after.
- **Capacity.** One idle Juice Shop used 90 to 150 MB in the test, and
  MultiJuicer's makers allow 300 MB each. Ten teams need about 3 GB, which fits
  ep-10 (16 GB). CTFd used about 115 MB with one user; its makers recommend
  2 GB for real use. **Not for a Pi sensor:** a Capitolium build on a Pi would
  show the panels without running CTFd.

### Build order

**Steps 1 and 2 built 2026-12-26** ([vela-instances](../range-tools.md#vela-instances-a-juice-shop-for-every-team)),
tested with real Juice Shop copies in the cloud, not on ep-10 yet. Differences
from the design: the helper asks each store for its progress every 20 seconds
instead of waiting for Juice Shop to announce it.

**Step 3 built 2026-12-26** ([ADR 0009](0009-https.md)): https, and Reset, Undo,
Start and Stop buttons. ep-10 asks vela-01 for orders, so nothing listens on
ep-10.

**Step 4 built 2026-12-28** ([ADR 0010](0010-ctfd.md)): CTFd, its panel and the
challenge editor.

**Step 5 changed by parallax 2026-12-28:** the terminal game is Null Society's,
not the Ferry Terminal. Its first chapter is **The Open Door**, with 32 levels,
and finishing it opens CTFd. "Ferry Terminal" above means this game.

**Step 5 built 2026-12-28** ([vela-trials](../range-tools.md#vela-trials-the-open-door-null-societys-game)):
one container per seat, with **no network at all**. Sign-ins reach it through a
file on ep-10, so there is nothing to block and no route to forget. Every seat
has its own passwords. Its isolation test (`sudo vela-trials check`) passed in
the cloud and must pass on ep-10 before a class uses it. The game pack holds the
answers, so it stays on the instructor site.

| Step | What you get | Needs |
|---|---|---|
| 1 | A Juice Shop per team on ep-10, with one command to reset any of them | Nothing new |
| 2 | Juice Shop and DVWA panels, view only: up or down, and each team's progress | Step 1 |
| 3 | https on vela-01, then the buttons work from any admin's browser | Its own decision record |
| 4 | CTFd, the scoreboard and the challenge editor | Step 3 |
| 5 | Ferry Terminal, first 12 levels, with its isolation test | Step 1; its panel's buttons need step 3 |

Steps 1 and 2 come first because Juice Shop is the tool classes will use first.
How to teach with it is separate work and gets its own guides.

## Hard-rule check

- [x] LIVE monitors only authorized networks: unchanged.
- [ ] RED tooling cannot reach outside the sandbox: unchanged by this record.
      Ferry Terminal adds student command lines, so its isolation test must
      pass on ep-10 first.
- [x] No LIVE data ends up in the repo: seat names only, flags stay private.
- [ ] Fits within Pi 5 resource limits: runs on ep-10 and vela-01 mini PCs, not
      on a Pi. Measured in a cloud test, not on our gear.

## Sources

- Juice Shop: [hosting a CTF](https://help.owasp-juice.shop/part1/ctf.html),
  [version 20 changes](https://owasp.org/blog/2026/05/13/juice-shop-v20.html),
  [license](https://github.com/juice-shop/juice-shop/blob/master/LICENSE)
- MultiJuicer: [requirements and memory](https://github.com/juice-shop/multi-juicer/)
- CTFd: [installation](https://docs.ctfd.io/docs/deployment/installation),
  [source and license](https://github.com/CTFd/CTFd)
- DVWA: [source and license](https://github.com/digininja/DVWA)
- OverTheWire: [rules](https://overthewire.org/rules/),
  [website repository](https://github.com/OverTheWireOrg/OverTheWire-website)
- picoCTF: [terms](https://picoctf.com/terms.html)
