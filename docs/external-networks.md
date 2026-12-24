# Monitoring an external network (proposed, later phase)

> **Status: proposal, not a decision.** Written 2026-12-12 at parallax's
> request ("Vela needs to be able to analyze the new network and ALL its
> parts, numerous APs, switches, etc., beyond what we are designing").
> Nothing here changes Phase 1. Every new name below is a **proposal** listed
> in [names-to-confirm.md](names-to-confirm.md). Open questions are SPEC
> section 10, Q18 to Q23 (Q17, the hard rule change, is answered).

> **For administrators:** the deployment guide is the
> [Vela on an existing network](existing-network.md) admin guide (what to
> request from the network owner, where sensors go, what you need).

## 1. The idea

Today Vela watches a **closed lab it built itself**: rtr-01, sw-01, vela-01,
ap-01 and the sensors. Vela already knows every device because the
lab's own docs and scripts created them.

An **external network** is one Vela did not build: a partner organization's lab, a
client's office network, a small business that engages the team, or a large network
with many APs, switches, firewalls and servers. Vela starts knowing nothing
about it, so the work goes in this order:

1. **Authorize and scope** (before anything touches the network)
2. **Discover and map** (what exists and how it connects)
3. **See the traffic** (what it is doing)
4. **Collect logs and flows** from the owner's own gear
5. **Monitor** with the same Revelo views, alerts and cases as LIVE

## 2. Hard rule 1 (amended 2026-12-12)

parallax amended SPEC hard rule 1 on 2026-12-12 to allow this phase:

> LIVE mode monitors only networks Vela is authorized to watch: the lab
> network Parallax Labs controls, or an external network whose owner has
> given written permission that names the scope, dates and a contact, with
> that scope loaded in Vela's scope file. On an external network Vela is
> read-only (it never changes the owner's gear) and RED tooling never runs
> there unless the network carries the Volenti mark. Never the district or
> school network without written permission from district IT.

Hard rule 2 was amended the same day: **RED runs on an external network only
if it carries the Volenti mark** (section 3.6). Nothing from an external
network ever enters a repo (rule 3).
Until the scope file and its checks are built, the Phase 1 sensor still
refuses anything but the lab network, which is the safe default.

## 3. Step by step

### 3.1 Authorize and scope (Phase 1 builds nothing here; docs first)

- **Signed authorization** from the network owner: who, which network, which
  dates and hours, what Vela may do (passive only, or active scanning too),
  who to call if something breaks. A template goes in
  [classroom-use.md](classroom-use.md) next to the admin sign-off.
- **Scope file** on vela-01: the subnets, VLANs and devices Vela may touch, and
  the time window. **Vela refuses any discovery or polling outside the scope
  file** (enforced in code, like the sandbox is enforced by architecture).
  The scope file holds real addresses, so it lives only on vela-01 and never in a
  repo.
- **Read-only.** Vela never changes a setting on the owner's gear. It reads
  (SNMP read-only or SNMPv3 read user, API read keys) and listens.

### 3.2 Discover and map

Passive first, active only if the authorization allows it.

| Method | What it finds | Active? | Tool (assemble, don't build) |
|---|---|---|---|
| Listen on a mirror port | Hosts by ARP, DHCP, mDNS, LLDP/CDP broadcasts | No | Zeek, Suricata (already planned) |
| Switch neighbor tables | Which switch and AP connects to which port (the real wiring) | Read-only polling | SNMP: LLDP-MIB, CDP, bridge/MAC tables. Netdisco or LibreNMS do this crawl |
| AP controller | Every AP, its clients and SSIDs | Read-only API | Controller APIs (MikroTik CAPsMAN, UniFi, Aruba, Meraki, Cisco), one adapter each |
| Host scan | Which hosts are up, open ports, services, OS guess | **Yes** (rate-limited, in scope only) | Nmap |

> **Built for the lab, 2026-12-24:** the switch neighbor tables row, for
> MikroTik switches ([guide](setup/network-map-cables.md)). `vela-wiring`
> refuses any switch outside `10.44.0.0/16`. External networks wait for the
> scope file.

The result is an **inventory** (every device, its type, vendor, ports) and a
**map** (how they connect). Revelo's network map panel already draws
devices and links; it has to accept any number of devices from the inventory
instead of the fixed lab layout (see section 5).

### 3.3 See the traffic

Scanning shows what exists, not what it does. Traffic needs a copy of the
packets:

- **Mirror (SPAN) port** on the owner's core or uplink switch, set up by
  their IT (Vela does not configure it), or a **network tap** they approve.
- A **sensor** on that port: a sensor Pi, or vela-01's second NIC for busier links.
- **Pi 5 limit:** one 1 Gb port, and Suricata on a Pi tops out well below
  that (benchmarks in ADR 0001 will give the real number). A busy core link
  needs vela-01 or a dedicated x86 sensor; a quiet branch or lab link can use a
  Pi. Pick the busiest choke point first (usually the internet edge).
- **Wireless traffic** between an AP and its clients is not on the wire.
  Vela sees it only where the AP hands it to the switch, plus the
  controller's logs.

### 3.4 Logs and flows from their gear

The owner points their devices at vela-01:

| Feed | From | Gives |
|---|---|---|
| Syslog | Switches, APs, firewalls, servers | Logins, config changes, port up/down, blocks |
| SNMP polling and traps | Switches, APs, UPS | Health, interface load, errors |
| NetFlow / IPFIX / sFlow | Routers, firewalls, core switches | Who talked to whom, how much, without full packets |
| DHCP and DNS logs | Their DHCP/DNS servers | Which device had which address, what it looked up |

Each feed is an adapter that emits Vela schema events (SPEC section 5,
principle 2), so Revelo does not change.

### 3.5 Monitor

Same alert queue, cases and ATT&CK mapping as LIVE. Every event is tagged
with its mode and with the site it came from (proposed field, SPEC Q19).

### 3.6 Pen testing (RED on a marked network)

parallax, 2026-12-12: "attack tools can only be ran on networks that are
marked appropriately ... it would mean have obtained the correct permissions
to do a pen test and launch attacks."

- **Two levels of permission.** Plain written permission lets Vela watch
  (read-only). The **Volenti** mark (Latin "of the willing", SPEC Q22) also lets
  RED tools run. A network gets the mark only when the owner signs a written
  **penetration-test authorization** (often called rules of engagement):
  exact targets, dates and hours, allowed and forbidden techniques (for
  example no denial of service), and an emergency stop contact.
- **Enforced by architecture.** The sandbox stays the default. For a marked
  network, RED gets one extra path out: a firewall allowlist holding only the
  listed targets, open only during the listed window, closed automatically
  at the end. Anything not on the list stays blocked (hard rule 2).
- **Visible.** Revelo shows the mark on every view while RED can reach a
  marked network (design later, with its own banner treatment).
- **Logged.** Every RED action against a marked network is recorded for the
  owner's report. Results go to the owner and stay out of every repo.
- **Pi cost.** Same as RED in the sandbox: the attacker container uses about
  0.3–0.5 GB RAM in bursts (tools-inventory.md); the allowlist is a few
  nftables rules.
- Open: who may run RED on a marked network (administrator only, or analysts under
  supervision) and the authorization template (SPEC Q23).

## 4. Data handling (stricter than the lab)

- The data belongs to the network owner and can include staff and student
  activity. It stays on vela-01, is kept only for the agreed dates, and is
  deleted at the end. The owner's privacy policy applies on top of ours.
- Never in a repo, a screenshot for the website, or a lesson handout
  (hard rule 3). Docs and examples keep using documentation addresses.

## 5. What to build now so this is possible later

Phase 1 stays a closed lab. These small choices keep the door open:

- **Device inventory as data,** not hard-coded. The lab's own devices
  (rtr-01, sw-01, vela-01, ap-01, sen-N1 ...) become the first entries in an
  inventory; an external site is just a bigger inventory.
- **Network map panel** draws whatever the inventory holds, any number of
  APs and switches, grouped by site.
- **Schema:** use ECS host, observer and network fields for devices, and
  plan one Vela field for the site (SPEC Q19).
- **Adapters, not features:** syslog, SNMP, flow and controller inputs are
  separate adapters on vela-01 (Vector already reads syslog; flows need a
  collector such as GoFlow2, to evaluate).

## 6. Resource cost (Respect the Pi)

| Piece | Runs on | Cost (planning estimate) |
|---|---|---|
| Scope check, inventory, map | vela-01 | Small (part of vela-store) |
| Netdisco or LibreNMS (SNMP crawl) | vela-01 | ~1–2 GB RAM, a database; not on a Pi |
| Nmap scans | vela-01 (or a Pi) | Bursty CPU, light RAM; rate-limited by design |
| Syslog and flow collector | vela-01 | Under 0.5 GB RAM at small-network volume |
| Mirror-port sensor | sensor Pi (quiet links) or vela-01 / x86 sensor (busy links) | Same as LIVE Suricata on a Pi; limited by the 1 Gb port and CPU |

## 7. Practise it first in the lab

The **Incognita** lab kit (proposed, [range-builds.md](range-builds.md)) is a lab
network built by the administrator and left unlabeled, so analysts run the
discover-and-map steps on gear Parallax Labs controls. That works under
today's hard rules and is the safe rehearsal for this phase.

## Official links

- Nmap: https://nmap.org/
- Netdisco: https://netdisco.org/
- LibreNMS: https://www.librenms.org/
- GoFlow2 (flow collector): https://github.com/netsampler/goflow2
- Vector syslog source: https://vector.dev/docs/reference/configuration/sources/syslog/
- MikroTik documentation (search there for CAPsMAN and port mirroring): https://help.mikrotik.com/docs/
