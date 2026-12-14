# Handoff: Animus (ANIMUS mode and the Animus endpoint guide)

Starting prompt for the next thread that works on Animus. Status as of
2026-12-14. Current dates and states live in [docs/roadmap.md](../docs/roadmap.md).

## What Animus is

Vela's third fixed mode (SPEC section 3): one computer watched from the
inside, never a network. Host sensor **osquery only** (parallax, SPEC Q16,
[ADR 0005](../docs/decisions/0005-animus-host-sensor.md)).

## What is built (all on main)

| Part | Where |
|---|---|
| ANIMUS mode in the store (host and Vela records only; 127.0.0.1 unless `VELA_STORE_BIND`) | `detego/store/vela_store.py` |
| Network sensors and replay refuse ANIMUS | `detego/sensor/vela_guard.py`, `vela-sensor.sh`, `detego/replay/replay.py` |
| Host sensor: five osquery questions every 60 s, baseline, new row = alert, removed row = event | `detego/host/vela_host.py` |
| Explanations for rules 1200001 to 1200005 | `detego/store/explain.json` |
| "This machine" panel, ANIMUS views and banner, host report link | `ui/modules/this-machine.js`, `ui/app.js`, `ui/styles.css` |
| Host actions: Check now, host report (Markdown) | `/api/host/check`, `/api/host/report` |
| Linux runner and installer role | `scripts/vela-animus.sh`, `get-vela.sh --role animus` |
| Windows runner (no services; 127.0.0.1 only) | `scripts/vela-animus.ps1` |
| Practice changes for the Animus endpoint | `scripts/animus-practice.sh` (`vela-practice plant/clean`) |
| Animus endpoint guide: suspect Pi ep-01 (10.44.0.61) investigated from adm-01 | `docs/setup/animus-endpoint.md`, site #animus-endpoint |
| Tests (made-up rows only; osquery never called) | `tests/test_host.py`, `tests/test_guard.py` |

## Not yet verified

- **Never run against real osquery.** The build environment could not
  download it. The first Animus endpoint run checks: the osquery .deb asset name
  on GitHub releases (regex in `vela-animus.sh`), table and column names
  (`startup_items`, `file` for systemd units, `crontab`, `users`,
  `listening_ports`), and how many alerts a quiet Pi raises on its own.
- Windows runner untested on Windows (parsed with PowerShell 7 only).

## Open questions for parallax

1. Is `vela-practice` (harmless local changes on the watched machine)
   acceptable under "Animus: RED never"? Flagged in ADR 0005, item 7.
2. Consent form wording for a participant's own machine (SPEC Q16, second half).
3. Names in [names-to-confirm.md](../docs/names-to-confirm.md), "Picked 2026-12-14: Animus host sensor".

## Next steps (proposed)

- Fix whatever the first Pi run of the Animus endpoint finds; then accept the collector
  design in ADR 0005.
- Forward Animus machines to vela-01 so a class wall can show several suspect
  endpoints (the store already accepts ANIMUS records on a server).
- More practice sets for vela-practice (for example an SSH authorized key,
  a shell profile line), each with an explanation and a clean step.
