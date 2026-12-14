# 0003. Learning layer: Parallax mark icon, standards on every panel

- **Status:** Accepted (merged to main 2026-12-14; names veto-able in docs/names-to-confirm.md)
- **Date:** 2026-12-13
- **Phase:** 2 (BLUE core), groundwork for 6 (Classroom)
- **Decided by:** parallax
- **Drafted with:** Claude (Anthropic), AI assistant

## Context

parallax asked for an extra icon at the top of the Vela screens that opens a
wider left panel for teaching, and for every panel to show the learning
standards it supports (AP Essential Knowledge, CompTIA Network+ objectives,
Cisco CCNA objectives), so any panel can be tied to a standard in a lesson
plan or syllabus. The icon is the Parallax Labs mark (three nodes joined by two segments, as
in the parallax-labs.org banner), chosen by parallax 2026-12-13 after the
first draft's Proto robot proved hard to see at button size.

Constraints:
- Desktop first and ultrawide friendly: the pane must use extra width, not
  sit in a narrow column.
- The page never scrolls (Revelo rule); the pane and popup scroll inside themselves.
- Industry voice, plain vocabulary, no reference to future labs.
- Content must be data, so a lab can remap standards or add a framework
  without code changes (same principle as scenarios as data files).
- Standards change: Cisco has published CCNA v2.0 exam topics while v1.1 is
  the current exam. Versions must be explicit.

## Design (revised 2026-12-13 after parallax's review)

Vela looks and works like an industry SOC, in full Parallax color (parallax,
2026-12-14: "a SOC should be allowed to have color"). The icon is always in
brand color, never grayed out.
Nothing teaching-related shows until someone clicks the **Parallax mark** (the icon), which
acts like a "cheat button": it sits on things the way a minimize button does.

### Words (consistency, no Latin)
| Word | Means | Status |
|---|---|---|
| View | The whole screen: a layout of panels (Wall, Network, Analyst, Admin) | in use |
| Panel | One dashboard box showing one tool's visual (alert queue, threat map...). Replaces "module" on screen | approved by parallax 2026-12-13 |
| Pane | The learning content inside a full-screen panel | proposed |
| Learning popup | The analysis or practice window the icon opens | proposed |

The code folder ui/modules/ keeps its name for now; only on-screen words changed.

### Where the icon appears and what it does
| Where | Click it | Result |
|---|---|---|
| Every panel's title bar, beside the ⤢ and ✕ buttons | Panel at normal size | **Learning popup.** Alert queue: the selected alert walked through six triage steps with its own data (rule, addresses, port and service, ATT&CK link, context, your call + case note, Copy my notes). Other panels: a practice sheet of that panel's questions with answer boxes and Copy my answers. Both end with the standards practiced. |
| Same button | Panel full screen (⤢) | **Learning pane** opens on the left of the panel (about 30% of its width, two columns on an ultrawide). Click again to close. Expanding a panel never opens the pane by itself, and leaving full screen closes it. |
| Top bar, next to VELA (LEARN OFF / ON) | Toggle | **Tooltips** across the screen: hover a panel title, severity tag, IP address, mode banner, view tab or scenario step to see a plain definition and its standards codes. Also shows a **Standards map** button in the rail (which standards each panel covers). |

### Docs first (parallax, 2026-12-14)
Real SOC analysts learn by digging through manuals and documentation. Vela
leans into that instead of hiding it.
- **Vela's documentation is the full reference.** Every panel has a page in
  docs/panels/ (what it is, manuals and references, learning targets, its
  own walkthrough, key terms, questions, instructor notes). The icon is the
  shortcut: it shows what a student needs about the panel and links to the
  matching docs page and section ("Vela docs ↗" on every pane section, "Full
  Vela docs page" at the top, "Full reference" in every popup).
- **Manuals and references** come second in every pane, before the
  standards: the tool's own manual (Suricata, Zeek, Wireshark, Nmap,
  RouterOS, Raspberry Pi), standards (RFCs, NIST SP 800-61 Rev. 3, MITRE
  ATT&CK, ECS, IANA ports) and Vela's runbooks. Official sources only.
- **Look it up, then check.** In the alert analysis popup each step starts
  with a manual link (for example the IANA registry for the alert's port);
  what Vela recorded is folded under "Check against what Vela recorded".
- Today docs/panels/ and ui/learn/content.js hold the same text and must be
  kept in step. Follow-up: build content.js from the docs pages so the docs
  stay the single source.

### Admin switch: hide the icons (parallax, 2026-12-14)
"Learning icons" in the Admin view's Action toolkit, under a new
"Classroom settings" group. Off hides every icon, closes any open pane,
popup or tooltips, and is logged in the toolkit's audit line, for example
during an assessment. In the demo anyone on the Admin view can flip it;
Phase 6 makes it an Admin/Teacher role permission so students cannot.

### What is in the pane for EVERY panel (fixed fields, fixed order)
| # | Section | Notes |
|---|---|---|
| 1 | **What this tool is** | One plain-language paragraph, plus the TEST or LIVE data source (filled in automatically). |
| 2 | **Learning targets** | Grouped by framework, each a code + short title, linked to the official source. Framework filter chips at the top (AP NET, AP CYBER, NET+, CCNA) so an AP Networking class can hide AP Cybersecurity. |
| 3 | **This panel's own section** | See the next table (walkthrough or reference). |
| 4 | **Key terms** | Four or five terms with one-line definitions. |
| 5 | **Questions to ask** | Analyst questions; doubles as check-for-understanding. |
| 6 | **Instructor notes** | Teacher role only: misconceptions, pairings, discussion prompts. A demo switch for now; becomes a role permission in Phase 6. |

### What is in each panel only (one section of its own)
| Panel | Its own section |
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

### Data
- `ui/learn/standards.js`: frameworks (name, version, official link) and
  items (code and short title). Codes: AP at topic (4.5) or learning
  objective (3.1.A) level; Network+ N10-009 objectives; CCNA 200-301 v1.1.
- `ui/learn/content.js`: one entry per panel with the fields above.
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

### Option A: always-open teaching panel at the left of the screen (first draft)
- Replaced by parallax's direction: Vela must look like a real SOC first.

### Option B: opt-in layer behind the Parallax mark as a "cheat button" (revised draft)
- SOC look by default; teaching appears only where the icon is clicked.
- Works at any panel size; full screen gets the richest view.

## Decision

Option B. parallax approved the merge on 2026-12-14; names follow the pick-and-veto rule.

## Names to confirm
| Name | Where | Alternatives |
|---|---|---|
| "Pane" for the learning content in a full-screen panel | Docs, tooltips | "side panel" |
| "Learning popup" | Docs | "analysis window" |
| Top bar label: "LEARN" with ON/OFF | Top bar | "TIPS", icon only |
| Kicker "LEARN" on the pane and popup | Pane, popup | |
| Section names: What this tool is, Learning targets, Key terms, Questions to ask, Instructor notes | Pane | |
| Popup headings: "Alert analysis", "<panel>: practice", buttons "Copy my notes" / "Copy my answers" | Popup | |
| "Standards map" | Rail button | "Coverage map" |
| `ui/learn.js`, `ui/learn/standards.js`, `ui/learn/content.js`, `ui/assets/parallax-mark.svg` | Files | |
| Framework short labels: AP NET, AP CYBER, NET+, CCNA | Chips | |
| `docs/panels/` with one page per panel, `<panel id>.md`, plus README.md index | Vela docs | `docs/analyst-guide/` |
| "Manuals and references", "Full Vela docs page", "Vela docs ↗", "Check against what Vela recorded" | Pane, popup | |
| "Learning icons" switch and "Classroom settings" group | Admin view, Action toolkit | "Learning shortcuts" |

## Consequences

- Later phase (parallax, 2026-12-14): GUI themes, so other teachers and
  schools can brand their own Vela. Not built now; colors already come
  from CSS variables in ui/styles.css, which a theme would override.

- Every new panel must ship its teaching entry (targets, what, terms,
  questions, own section, notes), or its icon is not shown.
- Phase 6 turns the instructor switch into the Teacher role and can add a
  lesson strip (current assignment) to the pane.
- The teaching content needs a review by parallax before classroom use.

## Hard-rule check

- [x] LIVE monitors only the lab network parallax controls, or an external
      network with written permission: unchanged, UI only.
- [x] RED tooling cannot reach outside the sandbox: unchanged.
- [x] No LIVE data ends up in the repo: content is static teaching text.
- [x] Fits within Pi 5 resource limits: about 30 KB of static files; runs in the viewer's browser.
