# Project 1: Team launch

> **Status: DRAFT for review (2026-12-15).** Items marked **(to build)**
> do not exist yet. Open questions are at the end.
> Range control's cards, setup steps and resets: [range pack](range-pack/project-01-team-launch.md).

**Day one at Tidewire.** Nadia Ferro, founder of **Tidewire Technical
Services**, a small IT shop in [Kestrel Bay](../kestrel-bay.md), hands you a badge and a coffee from
across the street: "Our biggest client is **Glitch & Grind**, the gaming
café. They will call. A lot." You've just been hired onto Tidewire's
junior crew. Before anyone touches a router, the team agrees how it
works, how it treats the data it will see, and how it uses AI. Then you
tour the network you'll run all year and prove you can sign in to it.

**Team:** 5 to 8, working as two crews (A and B) of 2 to 4. **Days:** 2 (see the day plan). **Range control:** the instructor, or a crew the instructor names ([how crews work](README.md#crews-and-range-control)).

## Briefing

Before you start, answer on your own (a sentence or two each). You'll come back to these in the debrief.

1. A network technician can often see other people's files, messages and passwords. What should stop them from looking?
2. What makes a team you've been on work well, and what made one go badly?

## Mission questions

Your team must be able to answer these by the end. Keep them in front of you while you work.

1. What kinds of data must a network professional protect, and what rules does the team follow with it, including with AI?
2. Who on the team does what, and how do decisions get made?
3. What is on the lab network, and how do you get to it safely?

## Phases and day plan

| Day | What happens |
|---|---|
| 1 | Part 0. Learn it; Part 1. The team charter |
| 2 | Part 2. The bench tour; Part 3. Sign in and sign off |

## Objectives this campaign meets

| Framework | Objectives |
|---|---|
| AP Networking | Course launch: professional norms, data laws, collaboration |
| AI Education | NET-4 (the data rule) |

## The work

### Devices

| Device | Job in this phase | Address |
|---|---|---|
| ops-01 | **Your seat**: the team's workstation for the year | 10.44.0.91 |
| vela-01 | The monitoring server (the Vela dashboard) | 10.44.0.10 |
| rsw-01, sw-01, ap-01 | The router, the second switch, the access point | 10.44.0.1, .2, .3 |
| ep-01 to ep-04, ep-10 | The endpoints and the practice store | 10.44.0.61 to .64, .70 |
| sen-N1 | The network sensor | 10.44.0.21 |
| sen-RT1 | The red-team box: **instructor only**, all year | 10.44.0.48 |
| adm-01 | Range control's console; never part of a lab | 10.44.0.51 |

### Range control: before you start

| Item | Ready when |
|---|---|
| Range | The [AP Networking bench](../../student-labs.md#the-ap-networking-bench) is built, cabled and checked, in TEST mode |
| Accounts | Each student has a sign-in on ops-01 and a read-only Vela account |
| Forms | The [classroom use](../../classroom-use.md) acceptable-use agreement for each student |
| Labels | Every device labeled with its role name |

### What you learn

- Network professionals have **elevated access**, so they follow
  professional norms and data laws.
- The kinds of **regulated data**: personal information (including
  biometrics), health information, student education records, financial
  records and payment card data.
- The lab's **safety rules** and the **network-data rule for AI**:
  nothing real (addresses, names, passwords, captures) goes into an AI
  tool.
- **Team norms and roles** that last the year.

### Steps

#### Part 0. Learn it

Open Unit 1 on the [AP Networking course site](https://ap-networking.parallax-labs.org/unit-1/). Then:

- **Split the ideas.** Each crew member takes one idea, reads up on it,
  and teaches it to the team in three minutes:
  - why access to systems comes with duties (professional norms)
  - the kinds of regulated data, with one real-world example each
  - the lab's safety rules ([classroom use](../../classroom-use.md))
  - the course's rules for AI (on the course site)
- **Practice together:** sort the twelve data cards in the [range pack](range-pack/project-01-team-launch.md) into "regulated" and "not regulated", and name the kind.

#### Part 1. The team charter

1. **Roles.** Write the roles the team will rotate every lab: log
   keeper, evidence keeper, keyboard, checker. Add any the team wants.
   Write who starts in each role and how they rotate.
2. **Norms.** Agree on five team norms: how you decide, how you
   disagree, what happens when someone is absent, how work is shared,
   how you ask for help.
3. **The data rule.** Write, in your own words, what the team never
   puts into an AI tool or a public place, and what it does instead
   (placeholders).
4. **Sign it.** Everyone signs the charter. It goes at the front of the
   team log.

#### Part 2. The bench tour

5. **Walk the bench** with the diagram from the
   [AP Networking bench](../../student-labs.md#the-ap-networking-bench).
   For each device, find its label, its cable, and the port it plugs
   into. Write one line on what it's for.
6. **The two boxes you never touch.** Find adm-01 and sen-RT1. Write why
   each one is off limits to students.
7. **Draw it from memory.** Each crew draws the bench without looking,
   then compares with the real diagram and fixes the mistakes.

#### Part 3. Sign in and sign off

8. **Sign in** to ops-01 with your own account.
9. **Open Vela** in Brave at http://10.44.0.10:8040. Find the mode banner
   (TEST or LIVE) and say what each mode means.
10. **Hand in** your signed acceptable-use agreement to range control.
    Until every agreement is in, the bench stays in TEST mode.

### Evidence of learning

- The team charter, signed.
- The bench drawing, with corrections.
- Each student's signed acceptable-use agreement.

Review version of this phase: [Team launch](archive/lab-1-0-team-launch.md).

## How you'll be scored

Your team's products are scored with these rubrics. Read them before you start; your teacher uses the same ones.

### The team charter

| | Beginning | Developing | Proficient | Advanced |
|---|---|---|---|---|
| Roles | Names only | Roles with jobs, no rotation | Four roles, jobs, start and rotation | Plus a plan for absent members or larger crews |
| Norms | Fewer than three, vague | Five norms, some vague | Five norms covering decide, disagree, absence, sharing, help | Each norm says what happens when it's broken |
| Data rule | "Be careful" | Says what not to share | What never leaves, and placeholders instead | Plus a check step and what to do on seeing personal data |
| Bench | Drawing missing parts | Most devices, some wrong ports | Every device and port right after correction | Notes the sensor blind spot or the off-limits reasons on the drawing |

## Safety

- Nobody moves a cable or changes a setting in this campaign.
- sen-RT1 and adm-01 stay untouched, all year.

## Debrief

Answer on your own, with your evidence. Then reread your briefing answers.

1. Name three kinds of regulated data, and what the team does with each when it sees it on the network.
2. Which role will you find hardest, and what norm will help?
3. Without looking, which device is the router, which is the sensor, and which one runs the dashboard?
4. Soon you'll be the help desk for a slow computer. What will you need from the user before you touch it?
5. Reread your briefing answers. What would you now correct or add, and what changed your mind?

## Tools this campaign needs

| Tool | What it does | Status |
|---|---|---|
| Range pack | One card per lab: setup, faults, reset; data cards for this lab | drafted 2026-12-18: [range pack](range-pack/project-01-team-launch.md) |
| [Provision ops-01](../../setup/provision-ops-01.md) | The team seat | built 2026-12-15 (not yet run on gear) |

## Open questions for parallax

1. **Accounts.** One ops-01 sign-in per student, or one per crew?
