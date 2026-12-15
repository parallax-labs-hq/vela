# Range plays

Range plays are the named, pre-scoped steps a lab runs the same way every
class, driven by the command `vela-play` (installed by `vela-setup`; source in
`scripts/vela-play.sh`). The admin guide is
[docs/range-tools.md](../../docs/range-tools.md).

## What is in this folder (public)

- `plays/*.play` — **setup plays** only: they create made-up accounts and
  practice services on an endpoint. No attack, and nothing here sends traffic
  at another device except the benign `office-traffic` generator, which checks
  its own destination against the lab range first.
- `scopes/*.txt` — the per-project target lists (`cyb-p05`, `net-p06`, …). Every
  address is in the lab range `10.44.0.0/16`. `vela-play scope <lab>` loads one
  on sen-RT1; red-team plays refuse to run without one.

## What is **not** here (instructor side)

parallax decided (2026-12-15): the range pack is **public, keys private**. The
red-team plays (scan, guess, on-path, and so on) may be public; only the
**keys** — made-up passwords, answer notes, scoring keys — stay in the private
instructor `data/`. The attack plays are not in this folder **yet**: pending
confirmation from the AP Networking labs thread on exactly what counts as a
key. For now the pack is installed with:

    sudo vela-play install vela-plays-<course>.tar.gz

A pack is a `.tar.gz` with the same layout as this folder (`plays/`, `scopes/`,
`data/`); installing it fills `/var/lib/vela/plays`, which `vela-play` checks
before the copies here. Once the "key" boundary is confirmed, the attack plays
move into `plays/` here and only `data/` stays private.

## Guardrails (enforced in `vela-play`, every run)

A red-team play will not send a packet unless **all** of these hold:

1. it runs on sen-RT1 / sen-RT2 (role `redteam`);
2. the red-team guard (`vela-rt-guard`) is on;
3. a lab scope is loaded and the play belongs to that lab;
4. every target is listed in the scope;
5. every target is inside `10.44.0.0/16` — never an outside network, whatever
   a scope file says (hard rule 2); and
6. every target routes out of the lab port.

Any failed check stops the play with a `STOP:` line. Every run is written to
`/var/log/vela/plays.log` and the system journal.

## .play file format

A `.play` file is a header of `# key: value` comment lines, then a `!` on its
own line, then bash that `vela-play` sources. Keys: `summary`, `runs-on`
(`redteam` or `endpoint`), `labs` (space-separated lab ids). Define
`play_start`, `play_stop`, `play_status`, `play_run`, or any `play_<action>`;
a play calls `target <addr>` (or `target_net <cidr>`) for every address it
touches, so the guardrails above apply to each one.

Status: written 2026-12-15, not yet run on lab gear.
