# CLAUDE.md

Instructions for Claude (and any other contributor, human or AI) working in
`parallax-labs-hq/vela`. Read this before changing anything.

> **Read the lab-wide rules first:**
> [parallax-labs-hq/.github/lab-rules.md](https://github.com/parallax-labs-hq/.github/blob/main/lab-rules.md)
> (accounts, naming, data, git, commits, attribution). This file adds
> Vela-specific rules. The hard rules and data rules are repeated here in full
> on purpose; where the two differ, the stricter rule wins.

## 1. How we collaborate

- **parallax decides** pedagogy, policy and naming. **Claude drafts**, researches,
  and keeps docs consistent with each other.
- **Ask before changing any recorded decision** (SPEC.md, docs/decisions/).
- **Names: Claude picks, parallax can veto** (parallax, 2026-12-13; replaces
  "never improvise names"). Claude picks a name and proceeds, and logs every
  new name in [docs/names-to-confirm.md](docs/names-to-confirm.md). This
  covers files, folders, containers, env vars, scenarios, devices, fields
  and words on screen. parallax may veto any row or redo all names in one pass.
- **Small, reviewable changes.** One topic per commit.
- **Respect the Pi.** Every technical proposal states its CPU, RAM, storage
  and thermal cost on a Raspberry Pi 5.
- **Explain git.** parallax is newer to git. Whenever a step involves git, give the
  exact commands and a one-line explanation of each (see section 5).
- Use they/them for parallax unless told otherwise.

## 2. Hard rules (non-negotiable)

1. **LIVE mode monitors only networks Vela is authorized to watch:** the lab
   network Parallax Labs controls, or an **external network whose owner has
   given written permission** that names the scope, dates and a contact, with
   that scope loaded in Vela's scope file. On an external network Vela is
   **read-only** (it never changes the owner's gear) and RED tooling never
   runs there unless the network carries the Volenti mark (rule 2). **Never the district or school network** without
   written permission from district IT. *(Amended by parallax 2026-12-12; see
   [docs/external-networks.md](docs/external-networks.md).)*
2. **RED tooling can never reach anything outside the sandbox**, with one
   exception: an external network that carries the **Volenti** mark (Latin "of the willing", from *volenti non fit iniuria*; approved by parallax 2026-12-12). The
   mark means the owner signed a **written penetration-test authorization**
   naming the targets, dates and times, allowed techniques and an emergency
   contact. Even then RED reaches **only the listed targets during the listed
   window**; everything else stays blocked. By default the sandbox network has
   no route to the lab AP, the uplink or the school network. This is enforced
   by architecture (network isolation, firewall default-deny, a per-target
   allowlist for marked networks), not by a UI setting. Never the district or
   school network without district IT's written pen-test authorization.
   *(Amended by parallax 2026-12-12.)*
3. **No LIVE data in any repo:** no pcaps, logs, IP/MAC addresses, hostnames
   from real networks, or student names. See section 4.
4. The README states Vela is for **authorized educational networks only** and
   users must have permission to monitor.
5. Classroom use needs **admin sign-off for LIVE monitoring** and a **student
   acceptable-use agreement** (RED only inside the sandbox or on a
   Volenti-marked network, under the teacher's supervision). Documentation, not
   code: [docs/classroom-use.md](docs/classroom-use.md).

If a request conflicts with a hard rule, stop and say so. Do not find a
workaround.

## 3. Naming conventions

The full table is in
[lab-rules.md section 4](https://github.com/parallax-labs-hq/.github/blob/main/lab-rules.md#4-naming-conventions).
Vela-specific applications:

| Where | Convention | Example |
|---|---|---|
| Containers | `vela-<component>` | `vela-sensor`, `vela-ui` |
| Env vars | `VELA_UPPER_SNAKE` | `VELA_MODE=LIVE` |
| Website | `vela.parallax-labs.org` | |
| Event fields (Vela-specific) | `vela.snake_case` | `vela.mode` |
| Scenarios | `scenarios/NNN-kebab-name.yaml` | `001-left-coast-port-scan.yaml` |

**Fixed vs default names.** Only "Vela", the three layer names (**Revelo**,
**Detego**, **Instruo**; see SPEC section 5) and the mode names (**TEST**,
**LIVE**, **ANIMUS**; see SPEC section 3) are fixed. Latin is for the brand
only; device defaults are plain role codes (rtr-01, sw-01, sen-N1 ...;
SPEC section 5). The Vela server is vela-01 in every build; Capitolium and Arx
are build names, not hostnames (parallax, 2026-12-14; Capitolium was Minerva
until 2026-12-22). Every other display
name (views, panels, devices) is a default a lab can
rename in the UI. New defaults follow the pick-and-veto rule (section 1).
On screen, one dashboard box is a **panel** (approved 2026-12-13; replaces
"module").

## 4. Data rules (hard rule 3 in practice)

**Never commit:**

- Packet captures from any real network (`.pcap`, `.pcapng`, ...)
- Logs or sensor output (Suricata `eve.json`, Zeek logs, `*.log`)
- Real IP addresses, MAC addresses, hostnames or SSIDs
- Student names, usernames, rosters or grades
- `.env` files, keys, certificates, passwords or Wi-Fi credentials

**How it is enforced:**

- `.gitignore` blocks these file types. Read its header before editing it.
  **Do not weaken `.gitignore` without parallax's approval.**
- The only allowed captures are **synthetic** ones generated in the sandbox,
  stored in `scenarios/pcaps/synthetic/`, and reviewed before commit.
- In docs and examples, use documentation-only addresses:
  IPv4 `192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24` (RFC 5737),
  IPv6 `2001:db8::/32` (RFC 3849), and domains under `.example` (RFC 2606),
  e.g. `leftcoastboardshop.example`, `worstbuy.example`.
  **Exception (parallax, 2026-12-12; range changed 2026-12-13):** a lab
  guide's own addressing plan for a closed lab may use the private block
  `10.44.0.0/16` (RFC 1918) that Parallax Labs reserves for its labs (see
  docs/range-builds.md section 2), and may name router factory ranges such as
  `192.168.88.0/24` when explaining why labs avoid them, so guides teach
  real practice. Addresses seen on any
  real network still never go in a repo.
- Example MAC addresses use the documentation range `00:00:5E:00:53:xx`
  (RFC 7042).
- Before every commit, check `git status` and `git diff --staged` for anything
  that looks like real data.

If real data is ever committed, **stop and tell parallax.** Deleting it in a new
commit does not remove it from history; it needs a history rewrite and
possibly rotating credentials.

## 5. Git guidance

parallax is newer to git: give the exact commands and a one-line explanation of
each. The cheat sheet and per-repo identity setup are in
[lab-rules.md section 7](https://github.com/parallax-labs-hq/.github/blob/main/lab-rules.md#7-git-and-commits).

## 6. Commit rules

Follow lab-rules.md section 7 (commit straight to `main` for now, `<area>:
<summary>` messages, `Co-Authored-By` trailer for Claude). Vela-specific:

- Commit areas: `docs`, `spec`, `adr`, `brand`, `handoff`, `repo`, and later
  component names such as `sensor` or `ui`.
- Before every commit: the data-rule check in section 4.

## 6a. Publishing Vela (devices never use GitHub)

This repo can be private. Lab devices, USB installers and the public guides use
copies on parallax-labs.org, never GitHub:

- **After every push to `main` that touches the guides or the shipped files**
  (`deploy detego instruo sandbox scenarios scripts ui LICENSE`), run
  `python scripts/publish-vela.py` in the website repo (this repo next to it),
  then commit and push that repo. Until then nobody gets the change.
- Those folders are **public**. Never put an answer key, a secret or an
  instructor-only file in them: those belong in instructor-resources.
- Scripts and guides download from `https://parallax-labs.org/get/`. Never
  write a GitHub address of ours in one, and never put a GitHub key on a device
  or a USB drive.
- Links in the panels' help go to `https://parallax-labs.org/guides/#...`.

## 7. Phase and handoff workflow

- **One project thread per phase or workstream.** Each phase has a handoff
  prompt in `handoffs/`. Current status and dates live in
  [docs/roadmap.md](docs/roadmap.md): update it whenever a phase or lab
  changes state.
- At the end of each phase:
  1. Answer the open questions that block the next phase.
  2. Update SPEC.md (open questions table, roadmap) and any ADRs.
  3. Write `handoffs/phase-<next>.md`: the starting prompt for the next chat.
  4. Commit and push.
- Decisions with lasting impact get an ADR from
  `docs/decisions/0000-template.md`, numbered in order.

## 8. Brand rules (summary)

See [docs/brand.md](docs/brand.md). Gradient always cyan → purple → magenta.
Never color alone. Severity has its own warm scale. TEST dashed rule + banner,
LIVE solid rule + pulsing dot. No DC / Green Lantern references.
