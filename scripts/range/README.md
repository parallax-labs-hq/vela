# Range plays

Range plays are the named, pre-scoped steps a lab runs the same way every
class, driven by the command `vela-play` (installed by `vela-setup`; source in
`scripts/vela-play.sh`). The admin guide is
[docs/range-tools.md](../../docs/range-tools.md).

## What is in this folder (public)

- `plays/*.play` — **setup plays** (made-up accounts and practice services on
  an endpoint) and **red-team plays** (the scoped attack steps, see below).
- `scopes/*.txt` — the per-campaign target lists (`cyb-p05`, `net-p06`, …). Every
  address is in the lab range `10.44.0.0/16`. `vela-play scope <lab>` loads one
  on sen-RT1; red-team plays refuse to run without one.

## Public, keys private

parallax decided (2026-12-15): the range pack is **public, keys private** —
made-up passwords, answer notes and scoring keys are the only things kept back,
in the private instructor `data/`. The red-team plays live here with the setup
plays:

- `guess-ssh` — SSH password guessing at one scoped host (hydra; word list
  built with cewl or given)
- `port-scan`, `scan-versions` — nmap discovery / port / version scans of the
  scope
- `arp-path` — on-path between two scoped hosts (bettercap/arpspoof)
- `rogue-dhcp` — a rogue DHCP/DNS server on the lab segment (dnsmasq)
- `noisy-guest`, `auto-campaign` — scripted noise for the detection lessons
- `flood` — a 20-second MAC flood (`flood mac`) or Smurf burst (`flood smurf`)
  in an isolated tank, at a fixed low rate (the one denial-of-service-style play)

An instructor **pack** still adds the per-campaign `data/` (made-up accounts,
passwords, answer notes) and may add campaign-specific plays. Install it with:

    sudo vela-play install vela-plays-<course>.tar.gz

A pack is a `.tar.gz` with the same layout as this folder (`plays/`, `scopes/`,
`data/`); installing it fills `/var/lib/vela/plays`, which `vela-play` checks
before the copies here. Only `data/` (the keys) stays private.

`flood` is the one denial-of-service-style play, so it is bounded more tightly
than the rest (parallax, 2026-12-19): each burst is fixed at 20 seconds and a
low rate (100 made-up MACs or 10 pings a second), is killed at 25 seconds even
if the session drops, and refuses to start if the main lab (10.44.0.1 or
10.44.0.10) answers on the lab port, so it only runs in a tank cabled to
nothing else. Smurf runs for cyb-p05 only.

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
