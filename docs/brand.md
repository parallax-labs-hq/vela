# Vela brand guide

Shared palette with the Parallax Labs / AI Education brand. Gender-neutral.

How the palette leans by track (Networking, Cybersecurity) and how much edge a
design carries by grade band:
[pathway themes](https://github.com/parallax-labs-hq/.github/blob/main/brand/pathway-themes.md).
Vela sits at the top of that dial (level 3).

## Palette

| Name | Hex | Use |
|---|---|---|
| Cyan | `#22d3ee` | Gradient start, BLUE team |
| Purple | `#a78bfa` | Gradient middle, PURPLE team |
| Magenta | `#f472d0` | Gradient end, RED team |
| Night | `#0f1020` | Dark background, the default dashboard canvas |

**The gradient always runs cyan → purple → magenta.** Never reversed, never
reordered.

```css
--vela-cyan:    #22d3ee;
--vela-purple:  #a78bfa;
--vela-magenta: #f472d0;
--vela-night:   #0f1020;
--vela-gradient: linear-gradient(90deg, #22d3ee, #a78bfa, #f472d0);
```

## Team colors

Teams follow the gradient. PURPLE sits in the middle because purple team is
the blend of BLUE and RED.

| Team | Color | Icon | Label |
|---|---|---|---|
| BLUE | Cyan `#22d3ee` | Shield | `BLUE` |
| PURPLE | Purple `#a78bfa` | Loop arrows | `PURPLE` |
| RED | Magenta `#f472d0` | Target | `RED` |

**Never color alone.** Every team indicator is icon + label + color, for
colorblind safety. A team color must never be the only thing that tells two
things apart.

## Severity scale

Severity uses its **own warm scale**, separate from team colors, so "critical"
never reads as the RED team.

| Level | Color family | Notes |
|---|---|---|
| Info / Low | Slate | Calm, low contrast |
| Medium | Amber | |
| High | Orange | |
| Critical | Coral red | Distinct from RED-team magenta |

Exact hex values are an open question (to be chosen and contrast-checked
against Night `#0f1020` in Phase 1). Severity also always carries a text label
and/or icon, never color alone.

## Mode treatments

TEST and LIVE must be distinguishable at a glance, from across the room.

| Mode | Frame | Indicator |
|---|---|---|
| TEST | **Dashed** 2px rule under the top bar | Persistent banner: `TEST · SANDBOX` |
| LIVE | **Solid** 2px rule under the top bar | **Pulsing dot** next to `LIVE` |
| ANIMUS | **Dotted** 2px rule under the top bar, purple (magenta is RED team) | Banner `ANIMUS · THIS MACHINE` with a **ring** glyph (picked 2026-12-14, ADR 0005; parallax can veto) |

No frame around the workspace: screen space goes to the modules (parallax,
2026-12-11). The mode treatment must not rely on color alone (dashed vs solid and the
banner text carry the meaning). Respect `prefers-reduced-motion`: the LIVE dot
stops pulsing but stays visible.

## Typography

| Role | Font |
|---|---|
| Headings | Space Grotesk |
| Body | Atkinson Hyperlegible |
| Code, logs, packets | JetBrains Mono |

All three are open-licensed (SIL Open Font License). Self-host them on Pi
stations, since classrooms may be offline.

## Fold (expandable note)

One component for every Parallax surface (guides, website, Vela docs and,
later, the Vela UI): a note that shows **one line** until it is clicked.
Use it for side notes a reader may skip ("What's real in this lab",
"Choosing the hardware"), never for steps the reader must follow.

Write it in Markdown so it also works on GitHub:

```markdown
<details>
<summary><b>Choosing names.</b> One-line gist of the note.</summary>

The full note, in normal Markdown (lists, links, code all work).

</details>
```

- Keep the blank line after `</summary>` and before `</details>`, or GitHub
  shows the Markdown as plain text.
- `<details open>` starts it opened.
- The bold part is the title; the rest of the summary is the gist (one
  short sentence).
- Treatment: solid 3 px left rail, no glow. Two or more folds in a row form
  a group with an "Open all" button; their rails alternate **cyan, purple,
  magenta** in brand order, and on wide screens closed folds sit two across.
- A plain callout (blockquote, purple rail) stays the choice for a single
  note that every reader should see.
- Implementation: `details.fold` in the website's `site/assets/site.css`;
  the guides reader turns Markdown `<details>` into it.

## Naming in public

- Write "Parallax Labs · an independent project".
- Several unrelated companies use "Parallax Labs" or "Parallax" (including
  Parallax Inc. in education robotics, and Sanctum Security's "Parallax" cyber
  range). Never imitate their branding and always use a qualifier.
- No DC / Green Lantern references or imagery.
