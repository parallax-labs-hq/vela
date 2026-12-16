# 0002. Detego pipeline: Suricata, Vector, a small SQLite store

- **Status:** Accepted (parallax, 2026-12-16, on the review board; built and tested in TEST mode 2026-12-11)
- **Date:** 2026-12-11
- **Phase:** 1
- **Decided by:** parallax
- **Drafted with:** Claude (Anthropic), AI assistant

> **Names (note added 2026-12-14):** `vigil-01` below is the retired name
> for the first network sensor, now `sen-N1` (SPEC section 5). The decision
> itself is unchanged.

## Context

Phase 1 needs one station (`vigil-01`) to turn packets into events that
Revelo can show, and to forward those events to `arx` when a class server is
present (SPEC Q5, Q6, Q7, Q15). Constraints:

- Raspberry Pi 5 8 GB shared with the sandbox, the UI and later Zeek
  (ADR 0001 pass bar: 1.5 GB RAM free, drops under 1%, no throttling).
- Must work **offline** (USB bundle) and on a phone hotspot.
- Must be explainable to Networking and Cybersecurity students: every hop is
  a file or an HTTP request they can look at.
- Hard rules: TEST must be safe on any network; LIVE only on the lab network.

## Options considered

### Shipper: Vector vs Fluent Bit (SPEC Q5)
- **Vector 0.54** (chosen): one static binary, a real transform language (VRL)
  with built-in unit tests (`vector test`), so the eve.json → Vela mapping is
  tested in the repo. About 20 MB RAM idle in our test.
- **Fluent Bit**: smaller (about 5–10 MB), but mapping logic lives in Lua
  scripts with no built-in tests. Good fallback if Vector's RAM ever matters.

### Store: SQLite service vs OpenSearch/Elastic vs Loki
- **vela-store** (chosen): about 450 lines of Python standard library. SQLite
  in WAL mode, 72-hour retention, Server-Sent Events to the browser, batched
  forwarding to `arx`. About 20 MB RAM. Students can open the database with
  any SQLite viewer.
- **OpenSearch / Elastic**: the real SOC tools, but 1–2 GB RAM minimum. That
  breaks the station budget. They belong on `arx` later (Instruo, "SIEM
  search" in tools-inventory.md).
- **Loki**: light, but its query model is logs, not events with fields.

### Dashboard (SPEC Q6)
- **Revelo as plain HTML/CSS/JS served by vela-store** (chosen). No build step,
  works from a USB stick, matches the SOC wall look. Grafana stays an option
  for `arx` metrics later.

### Zeek in Phase 1?
- **Moved to Phase 2.** Suricata alone delivers the Phase 1 goal. Zeek adds
  roughly 300–600 MB RAM and a second log format; adding it after the
  benchmarks tell us the headroom is safer. ADR 0001 tests 3 and 4 wait for it.

## Decision

Station pipeline:

```
packets or synthetic pcaps
   → vela-sensor (Suricata 8.0, ET Open + Vela teaching rules) → eve.json
   → vela-shipper (Vector, VRL remap to Vela events)           → HTTP ndjson
   → vela-store (SQLite + SSE + forward)                        → Revelo in the browser
                                                                → arx (same vela-store, role server)
```

- **Schema:** ECS as the base plus `vela.*` fields, version `0.1.0`
  ([event-schema.md](../event-schema.md)). Answers SPEC Q7 (to confirm).
- **Severity:** Suricata priority 1 → HIGH (3), 2 → MED (2), 3+ → LOW (1);
  rule metadata `signature_severity Critical` or `vela_level critical`
  → CRIT (4).
- **TEST sources:** `files` (Suricata reads synthetic pcaps from a folder, no
  interface; the default and the only mode for school buildings) and `veth`
  (an addressless virtual cable inside the Pi, for benchmarks).
- **LIVE guards in the sensor:** needs `VELA_LIVE_ACK=lab-network-only`;
  refuses the uplink, any `vela-test*` link, and any interface holding the
  default route unless `VELA_LAB_GATEWAY=yes` (wired to the lab router).
- **Station/server:** the same `vela-store` image runs both roles.

## Pi cost (measured on x86 in TEST, to confirm on the Pi)

| Container | RAM limit | RAM seen | CPU seen | Disk |
|---|---|---|---|---|
| vela-sensor (Suricata) | 2 GB | 55 MB with teaching rules; expect 400–700 MB with ET Open | 12% of one core during replay | image 590 MB; logs rotated daily, 3 kept, 500 MB cap each |
| vela-shipper (Vector) | 256 MB | 18 MB | under 1% | image 344 MB |
| vela-store | 256 MB | 20 MB | under 1% | image 176 MB; about 6 MB per 1,500 events |
| vela-replay (TEST only) | 256 MB | 90 MB | short bursts | image 199 MB |

Thermal cost: driven by Suricata; benchmark 7 measures it.

## Consequences

- Easier: each hop is inspectable (`eve.json`, `/api/events`, the SQLite
  file); everything runs offline from one bundle; the UI needs no build.
- Harder: vela-store is ours to maintain; it is not a search engine (heavy
  search belongs on `arx` later).
- Follow-up: run the benchmarks on a real Pi and fill in the table above;
  Zeek in Phase 2; severity hex values (Q8); `arx` search tool choice.

## Hard-rule check

- [x] LIVE monitors only the lab network parallax controls (sensor guards;
      runbook forbids LIVE on district networks and hotspots).
- [x] RED tooling cannot reach outside the sandbox (no RED tooling in Phase 1;
      the TEST veth link has no address and no bridge).
- [x] No LIVE data ends up in the repo (synthetic pcaps are generated at run
      time; logs and the database live under /var, outside the repo).
- [x] Fits within Pi 5 resource limits (estimate above; benchmarks confirm).
