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
| `vela.mode` | `TEST` or `LIVE` | Never mixed in one view without the banner saying so |
| `vela.station` | string | Station name (a default such as `vigil-01`; renamable) |
| `vela.source` | string | Producer: `suricata`, `scenario`, `vela-store` |

## Network events (from Suricata, mapped by vela-shipper)

| Field | Example |
|---|---|
| `source.ip`, `source.port` | `203.0.113.2`, `51544` |
| `destination.ip`, `destination.port` | `203.0.113.5`, `80` |
| `network.transport` | `tcp` |
| `network.protocol` | `http` |
| `observer.hostname`, `observer.type` | `vigil-01`, `ids` |
| `dns.question.name`, `dns.type` | `snapgram.example`, `query` |
| `url.domain`, `url.path` | `snapgram.example`, `/login` |
| `http.request.method`, `http.response.status_code` | `POST`, `200` |
| `user_agent.original` | `sqlmap/1.8` |
| `tls.client.server_name`, `tls.version` | `snapgram.example`, `TLS 1.3` |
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
| `vela.health` | `vela.health.{cpu, ram_gb, ram_total_gb, temp_c, kernel_packets, kernel_drops}` | vela-store on each station, every 2 s, forwarded to arx |
| `vela.scenario` | `vela.scenario_id`, `vela.story.{step, steps, label, text, hint, all[]}` | vela-replay (TEST only) |
| `suricata.stats` | `suricata.stats.capture.{kernel_packets, kernel_drops}` | Suricata, every 8 s; feeds the drop % |

## Rules for changing the schema

- Add fields freely in a minor version (`0.2.0`); renaming or removing one is a
  major change and needs an ADR.
- Prefer an ECS field over a new `vela.*` field.
- Never add a field that would carry student names or real addresses into the
  repo (examples and tests use documentation ranges).
