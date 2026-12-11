# CLAUDE.md

Instructions for Claude (and any other contributor, human or AI) working in
`parallax-labs-vela/vela`. Read this before changing anything.

## 1. How we collaborate

- **milo decides** pedagogy, policy and naming. **Claude drafts**, researches,
  and keeps docs consistent with each other.
- **Ask before changing any recorded decision** (SPEC.md, docs/decisions/).
- **Never improvise names.** Propose names and wait for approval. This covers
  files, folders, containers, env vars, scenarios, stations and fields.
- **Small, reviewable changes.** One topic per commit.
- **Respect the Pi.** Every technical proposal states its CPU, RAM, storage
  and thermal cost on a Raspberry Pi 5.
- **Explain git.** milo is newer to git. Whenever a step involves git, give the
  exact commands and a one-line explanation of each (see section 5).
- Use they/them for milo unless told otherwise.

## 2. Hard rules (non-negotiable)

1. **LIVE mode monitors only the lab network Parallax Labs controls**, never
   the district or school network.
2. **RED tooling can never reach anything outside the sandbox.** The sandbox
   network has no route to the lab AP, the uplink or the school network,
   enforced by architecture, not a UI setting.
3. **No LIVE data in any repo:** no pcaps, logs, IP/MAC addresses, hostnames
   from real networks, or student names. See section 4.
4. The README states Vela is for **authorized educational networks only** and
   users must have permission to monitor.
5. Classroom use needs **admin sign-off for LIVE monitoring** and a **student
   acceptable-use agreement** (RED only inside the sandbox). Documentation, not
   code: [docs/classroom-use.md](docs/classroom-use.md).

If a request conflicts with a hard rule, stop and say so. Do not find a
workaround.

## 3. Naming conventions

| Where | Convention | Example |
|---|---|---|
| GitHub | `parallax-labs-vela/<repo>` | `parallax-labs-vela/vela` |
| Website | `<product>.parallax-labs.org` | `vela.parallax-labs.org` |
| Containers | `vela-<component>` | `vela-sensor`, `vela-ui` |
| Env vars | `VELA_UPPER_SNAKE` | `VELA_MODE=LIVE` |
| Modes / teams | uppercase keywords | TEST, LIVE, RED, BLUE, PURPLE |
| Scenarios | `NNN-kebab-name.yaml` | `001-snapgram-port-scan.yaml` |
| Decision records | `docs/decisions/NNNN-title.md` | `0001-hardware-topology.md` |
| Handoffs | `handoffs/phase-<id>.md` | `handoffs/phase-0b.md` |
| Event fields (Vela-specific) | `vela.snake_case` | `vela.mode` |
| Files and folders | lowercase kebab-case | `classroom-use.md` |

Exceptions by convention: `README.md`, `SPEC.md`, `CLAUDE.md`, `LICENSE`.

## 4. Data rules (hard rule 3 in practice)

**Never commit:**

- Packet captures from any real network (`.pcap`, `.pcapng`, ...)
- Logs or sensor output (Suricata `eve.json`, Zeek logs, `*.log`)
- Real IP addresses, MAC addresses, hostnames or SSIDs
- Student names, usernames, rosters or grades
- `.env` files, keys, certificates, passwords or Wi-Fi credentials

**How it is enforced:**

- `.gitignore` blocks these file types. Read its header before editing it.
  **Do not weaken `.gitignore` without milo's approval.**
- The only allowed captures are **synthetic** ones generated in the sandbox,
  stored in `scenarios/pcaps/synthetic/`, and reviewed before commit.
- In docs and examples, use documentation-only addresses:
  IPv4 `192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24` (RFC 5737),
  IPv6 `2001:db8::/32` (RFC 3849), and domains under `.example` (RFC 2606),
  e.g. `snapgram.example`, `worstbuy.example`.
- Example MAC addresses use the documentation range `00:00:5E:00:53:xx`
  (RFC 7042).
- Before every commit, check `git status` and `git diff --staged` for anything
  that looks like real data.

If real data is ever committed, **stop and tell milo.** Deleting it in a new
commit does not remove it from history; it needs a history rewrite and
possibly rotating credentials.

## 5. Git guidance (explain every command)

milo works on Windows across several machines. Commands below work in
**Git Bash** (installed with Git for Windows) and mostly in PowerShell too.

### One-time setup on each machine (this repo only)

```bash
git config user.name "p4r4114x"            # name on your commits, this repo only
git config user.email "367645209+p4r4114x@users.noreply.github.com"  # GitHub's private noreply address
git config --get user.email                # check it took
```

Leaving out `--global` keeps school repos on their own identity.

### Everyday loop

```bash
git pull                          # get the latest from GitHub before you start
git status                        # see what changed
git diff                          # see the exact line changes
git add <file>                    # stage a file for the next commit
git diff --staged                 # review exactly what will be committed
git commit -m "docs: add brand guide"   # save a snapshot with a message
git push                          # upload your commits to GitHub
```

### Undo safely

```bash
git restore <file>           # throw away uncommitted edits to a file
git restore --staged <file>  # un-stage a file (keeps your edits)
git log --oneline -10        # see the last 10 commits
```

Never use `git push --force` on `main` without asking first.

## 6. Commit rules

- **Phase 0A: commit straight to `main`.** Pull requests start later (proposed:
  Phase 1, once there is code).
- One topic per commit. Docs and code changes for the same topic can share a
  commit.
- Message format (proposed): `<area>: <imperative summary>` in 72 characters
  or less. Areas: `docs`, `spec`, `adr`, `brand`, `handoff`, `repo`, and later
  component names such as `sensor` or `ui`.
- Commits made with Claude end with:
  `Co-Authored-By: Claude <noreply@anthropic.com>`
- Before committing: data-rule check (section 4).

## 7. Phase and handoff workflow

- **One chat per phase.** Each phase has a handoff prompt in `handoffs/`.
- At the end of each phase:
  1. Answer the open questions that block the next phase.
  2. Update SPEC.md (open questions table, roadmap) and any ADRs.
  3. Write `handoffs/phase-<next>.md`: the starting prompt for the next chat.
  4. Commit and push.
- Decisions with lasting impact get an ADR from
  `docs/decisions/0000-template.md`, numbered in order.

## 8. Brand rules (summary)

See [docs/brand.md](docs/brand.md). Gradient always cyan → purple → magenta.
Never color alone. Severity has its own warm scale. TEST dashed + banner,
LIVE solid + pulsing dot. No DC / Green Lantern references.
