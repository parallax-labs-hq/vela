# Vela event schema v0.1.0

Every event Detego stores and Revelo shows is one JSON object. Field names
follow **ECS** (Elastic Common Schema) where ECS has a field, so skills carry
over to real SOC tools. Vela-only fields live under `vela.*`
(lowercase snake_case). Proposed in ADR 0002; parallax to confirm (SPEC Q7).

Example values use documentation addresses only (RFC 5737), never real ones.

## Always present

| Field | Type | Meaning |
|---|---|---|
| `@timestamp` | ISO 8601 UTC | When it happened (from the sensor) |
| `event.kind` | `alert`, `event`, `metric` | ECS: what sort of record |
| `event.dataset` | string | Where it came from: `suricata.alert`, `suricata.dns`, `vela.health`, ... |
| `vela.schema_version` | `0.1.0` | This document's version |
| `vela.mode` | `TEST`, `LIVE` or `ANIMUS` | Never mixed in one view without the banner saying so |
| `vela.sensor` | string | Sensor name (a default such as `sen-N1`; renamable) |
| `vela.source` | string | Producer: `suricata`, `scenario`, `vela-store` |

## Network events (from Suricata, mapped by vela-shipper)

| Field | Example |
|---|---|
| `source.ip`, `source.port` | `203.0.113.2`, `51544` |
| `destination.ip`, `destination.port` | `203.0.113.5`, `80` |
| `network.transport` | `tcp` |
| `network.protocol` | `http` |
| `observer.hostname`, `observer.type` | `sen-N1`, `ids` |
| `dns.question.name`, `dns.type` | `leftcoastboardshop.example`, `query` |
| `url.domain`, `url.path` | `leftcoastboardshop.example`, `/login` |
| `http.request.method`, `http.response.status_code` | `POST`, `200` |
| `user_agent.original` | `sqlmap/1.8` |
| `tls.client.server_name`, `tls.version` | `leftcoastboardshop.example`, `TLS 1.3` |
| `ssh.client` | `OpenSSH_9.6` (Vela extension of ECS) |

## Alerts (`event.kind: alert`)

| Field | Meaning |
|---|---|
| `event.severity` | 1 LOW, 2 MED, 3 HIGH, 4 CRIT (mapping in ADR 0002) |
| `rule.name`, `rule.id`, `rule.category` | Suricata signature, SID, class |
| `threat.framework` | `MITRE ATT&CK` when the rule has a technique |
| `threat.technique.id`, `threat.technique.name` | `T1046`, `Network Service Discovery` |

Vela teaching rules (`detego/sensor/rules/vela-local.rules`) use SIDs
1100001 and up and carry `mitre_technique_id` / `mitre_technique_name`
metadata so every alert can link to ATT&CK.

## Vela records

| `event.dataset` | Extra fields | Made by |
|---|---|---|
| `vela.health` | `vela.health.{cpu, ram_gb, ram_total_gb, temp_c, kernel_packets, kernel_drops}` | vela-store on each sensor, every 2 s, forwarded to vela-01 |
| `vela.scenario` | `vela.scenario_id`, `vela.story.{step, steps, label, text, hint, all[]}` | vela-replay (TEST only) |
| `suricata.stats` | `suricata.stats.capture.{kernel_packets, kernel_drops}` | Suricata, every 8 s; feeds the drop % |
| `vela.wiring` | `vela.wiring.{updated, links[], switches[], macs, aliases, moved[]}`; each link has `{a, a_port, a_label, b, b_port, kind, source, seen, vlan}` and `source` is `lldp`, `mac-table`, `behind`, `shared` or `guess` | vela-wiring on vela-01, every minute (LIVE only). Only the latest is kept; read it with `GET /api/wiring` |
| `vela.hardware` | `vela.hardware.{checked, result, items[]}`; each item has `{area, level, what, fix}` and `level` is `ok`, `warn` or `fail` | vela-hardware on every Linux device, once a day and at every start. Only the latest per device is kept, 30 days; read it with `GET /api/hardware` |
| `vela.instances` | `vela.instances.{store, now, instances[]}`; each has `{name, tool, port, state}` and a store that is up adds `{solved, usable, recent[], reset}`; `saved` is true when a reset can be undone; `state` is `up`, `starting` or `stopped`. A terminal game adds `{title, levels[{key, title, points}], seats[{name, done{key: time}}]}` | vela-instances on ep-10, every 20 s: over https to `/api/report` once it is paired, which is the only report that earns points in CTFd. Only the latest per device is kept, in memory; read it with `GET /api/instances` |

## Added on the phase-2 branch (proposed, schema 0.2.0)

| Field | Meaning |
|---|---|
| `vela.explain.{what, why, next[], source}` | Plain-language explanation on every alert (`source`: rule, technique, category or fallback) |
| `vela.triage.{state, disposition, analyst, note, updated}` | Triage, merged in by `GET /api/alerts` (stored separately, not in the event) |
| `vela.story.{run, expect, started}` | Scenario run id, the ATT&CK techniques a step should raise, step start time |
| `event.dataset` `zeek.conn`, `zeek.dns`, `zeek.http`, `zeek.ssl`, `zeek.ssh`, `zeek.notice` | Zeek records (optional sensor); `observer.type: nsm` |
| `zeek.uid`, `zeek.conn_state`, `zeek.history`, `zeek.ssh.auth_attempts` | Zeek-only details; ECS fields as for Suricata otherwise |
| `source.bytes`, `destination.bytes`, `event.duration` | ECS, from Zeek conn |
| `dns.response_code` | ECS, from Zeek dns |

Zeek notices become alerts: `rule.name` `ZEEK <Module>: <Notice>`, severity
MED (HIGH for SQL injection), with an ATT&CK technique where one fits.

## Alerts from saved detections

Made by vela-store (`detego/store/vela_detect.py`) when an event matches a saved search.

| Field | Meaning |
|---|---|
| `event.dataset`, `event.module` | `vela.detection`, `vela` |
| `rule.id`, `rule.category` | `1300000` plus the detection's number (`1300001` is the anomaly threshold); `Saved detection` or `Anomaly threshold` |
| `vela.detection.{id, query, per_minute}` | The search behind it, and its limit (0 = every match) |
| `source`, `destination`, `url`, `http` ... | Copied from the event that set it off |

## Practice records

Records a range play loads carry `vela.batch`, a tag such as `web-week`, and their own `@timestamp`.

| Request to vela-01 | What it does |
|---|---|
| POST `/api/ingest?bulk=1` | Takes up to 5,000 lines at once and stores all of them (normal events are limited to 200 a second) |
| POST `/api/ingest?remove=web-week` | Deletes the records with that tag, and the alerts they set off. Nothing else |

Web log lines use `event.dataset: web.access`, `source.ip`, `url.path` (with the query, as sent), `http.request.method`, `http.response.status_code`, `http.response.body.bytes` and `user_agent.original`.

## Animus host records (ADR 0005, proposed, schema 0.2.0)

Made by `detego/host/vela_host.py` on the watched machine, `vela.mode: ANIMUS`.

| Field | Meaning |
|---|---|
| `event.dataset` | `osquery.startup_items`, `osquery.services`, `osquery.scheduled_tasks`, `osquery.users`, `osquery.listening_ports`, `osquery.watched_files`; `vela.host_facts`, `vela.host_baseline`, `vela.host_error` |
| `event.module`, `event.category` | `osquery`, `["host"]` (ECS) |
| `event.action`, `event.type` | `added` + `["creation"]` (alert) or `removed` + `["deletion"]` (event). Watched files are always alerts: `read`, `changed`, `removed`, `added` |
| `host.name`, `observer.type` | The watched machine's Vela name (default `ep-01`), `host` |
| `rule.id`, `rule.name`, `rule.category` | `1200001` to `1200005`, `VELA ANIMUS new ...`, `Host change`; watched files `1200006` to `1200009`, `Watched file` |
| `osquery.question`, `osquery.row` | Which question and the row that appeared or disappeared |
| `message` | One line, e.g. `New startup item: ExampleSync C:\Program Files\Example\sync.exe HKLM Run` |
| `vela.host.{os, system, uptime, processes, disk, platform}` | Machine facts on `vela.host_facts` (kept in memory, not stored) |

## Rules for changing the schema

- Add fields freely in a minor version (`0.2.0`); renaming or removing one is a
  major change and needs an ADR.
- Prefer an ECS field over a new `vela.*` field.
- Never add a field that would carry student names or real addresses into the
  repo (examples and tests use documentation ranges).
