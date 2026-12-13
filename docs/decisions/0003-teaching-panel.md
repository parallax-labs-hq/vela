# 0003. Teaching panel: standards on every module

- **Status:** Proposed
- **Date:** 2026-12-13
- **Phase:** 2 (BLUE core), groundwork for 6 (Classroom)
- **Decided by:** parallax
- **Drafted with:** Claude (Anthropic), AI assistant

## Context

parallax asked for an extra icon at the top of the Vela screens that opens a
wider left panel for teaching, and for every module to show the learning
standards it supports (AP Essential Knowledge, CompTIA Network+ objectives,
Cisco CCNA objectives), so any module can be tied to a standard in a lesson
plan or syllabus. The icon is the Proto cutout from AI Education (the grades
9–12 robot), which links the two Parallax Labs projects.

Constraints:
- Desktop first and ultrawide friendly: the panel must use extra width, not
  sit in a narrow column.
- The page never scrolls (Revelo rule); the panel scrolls inside itself.
- Industry voice, plain vocabulary, no reference to future labs.
- Content must be data, so a lab can remap standards or add a framework
  without code changes (same principle as scenarios as data files).
- Standards change: Cisco has published CCNA v2.0 exam topics while v1.1 is
  the current exam. Versions must be explicit.

## Design

### Opening it
- A pill button right of the VELA wordmark: Proto icon plus a short label.
- Pressing it opens the panel at the far left. The module rail shrinks to
  icons only, so the workspace keeps most of its width.
- The panel follows the **module in focus**: click any module (or its rail
  icon) and the panel switches to it. The focused module gets a cyan outline.
- Width: 27% of the screen by default (380 to 900 px), drag the edge to
  resize, double-click the edge to reset. When the panel is wider than
  760 px (ultrawide), sections flow into two columns.
- Open or closed, width, frameworks shown and the instructor switch are
  remembered per browser. Hidden on the Tour view.

### What is in EVERY module (fixed fields, fixed order)
| # | Section | Notes |
|---|---|---|
| 1 | **Learning targets** | Grouped by framework, each a code + short title, linked to the official source. Framework filter chips at the top (AP NET, AP CYBER, NET+, CCNA) so an AP Networking class can hide AP Cybersecurity. |
| 2 | **What it shows** | One plain-language paragraph. |
| 3 | **Data source** | TEST or LIVE chip and which feed, filled in automatically from the live feed (never written by hand). |
| 4 | **Key terms** | Four or five terms with one-line definitions. |
| 5 | **Questions to ask** | Analyst questions; doubles as check-for-understanding. |
| 6 | **Instructor notes** | Teacher role only: misconceptions, pairings, discussion prompts. A demo switch for now; becomes a role permission in Phase 6. |

### What is in each module only (one section of its own)
| Module | Its own section |
|---|---|
| Alert queue | Triage in five steps |
| Network map | Reading the role codes (RTR, SW, RSW, AP, SEN, EP, ADM) |
| Threat map | Why the map can mislead (proxies, cloud hosting, lookup tables) |
| Event rate | Reading the chart (baseline, waves, spikes) |
| Top talkers | Ports you will see in the lab |
| Event stream | Anatomy of an event (key fields) |
| ATT&CK techniques | Tactics in order (MITRE ATT&CK is a reference, not a course standard, so it lives here, not in Learning targets) |
| Scenario steps | Incident response cycle |
| Station health | Health signals |
| Toolkit | Before you switch a tool on (authorized-use checks) |

### All modules view
A second tab shows a matrix: modules down the side, frameworks across, codes
in the cells. Teachers use it to pick modules for a lesson and to spot
standards no module covers yet.

### Data
- `ui/learn/standards.js`: frameworks (name, version, official link) and
  items (code and short title). Codes: AP at topic (4.5) or learning
  objective (3.1.A) level; Network+ N10-009 objectives; CCNA 200-301 v1.1.
- `ui/learn/content.js`: one entry per module with the fields above.
- Adding CCNA v2.0 later = add a framework entry and remap; old lessons keep
  their links.

### Standards used in the draft
- AP Networking and AP Cybersecurity: College Board course frameworks
  (apcentral.collegeboard.org). Draft maps to topic level; exact Essential
  Knowledge codes (for example 3.5.A.2) need a pass against the full Course
  and Exam Description before printing them in a syllabus.
- CompTIA Network+ N10-009: official exam objectives.
- Cisco CCNA 200-301 v1.1: official exam topics.

## Options considered

### Option A: panel replaces the module rail (chosen for the draft)
- Pros: one left column, nothing overlaps the workspace, uses ultrawide width.
- Cons: the workspace loses about a quarter of its width while open.

### Option B: overlay drawer over the workspace
- Pros: workspace layout untouched.
- Cons: hides modules the panel is explaining; poor on a class wall.

### Option C: standards inside each module's header
- Pros: always visible.
- Cons: crowds every module; no room for terms, questions or notes.

## Decision

Pending parallax: Option A, and the names below.

## Names to confirm
| Name | Where | Alternatives |
|---|---|---|
| Panel name: "Teaching panel" | Panel heading, button tooltip, docs | "Briefing panel", "Learning panel" |
| Button label: "LEARN" | Top bar pill next to Proto | "BRIEF", no label (icon only) |
| `ui/learn.js`, `ui/learn/standards.js`, `ui/learn/content.js` | Files | rename with the panel name |
| `ui/assets/proto-icon.png` | Proto cutout, 128 px | |
| Framework short labels: AP NET, AP CYBER, NET+, CCNA | Chips | |
| Section names: Learning targets, What it shows, Key terms, Questions to ask, Instructor notes | Every module | |
| Branch `drafts/teaching-panel` | Git | |

## Consequences

- Every new module must ship its teaching entry (targets, what, terms,
  questions, own section, notes), or the panel says it has none yet.
- Phase 6 turns the instructor switch into the Teacher role and can add a
  lesson strip (current assignment) to the panel foot.
- The panel needs a content review by parallax before classroom use.

## Hard-rule check

- [x] LIVE monitors only the lab network parallax controls, or an external
      network with written permission: unchanged, UI only.
- [x] RED tooling cannot reach outside the sandbox: unchanged.
- [x] No LIVE data ends up in the repo: content is static teaching text.
- [x] Fits within Pi 5 resource limits: about 30 KB of static files; runs in the viewer's browser.
