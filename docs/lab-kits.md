# Vela lab kits (proposed)

Pre-built reference deployments an organization can select and follow: each
kit is one network layout, with the bill of materials, the wiring and the
skills it exercises. Written 2026-12-12 at
parallax's request ("various pre-made labs for other teachers to follow with
a few network configurations and network topologies").

> **Status: proposal.** Kit names are Latin **proposals** waiting for
> parallax (listed in [names-to-confirm.md](names-to-confirm.md)); the
> plain-English label next to each name is what it is, not a name. Gear and
> prices come from [reference-lab.md](reference-lab.md), which stays the
> buying list. Open questions: SPEC section 10, Q20 and Q21.

Deploying Vela on an established production network instead of a
dedicated lab? See the [Admin Guide: Vela on an existing network](existing-network.md).

## 1. How kits work

- **Roles, not boxes.** Routing, switching and wireless are jobs one box
  can combine (most routers switch; Layer 3 switches route). Statio is wired
  only: **janus** (one box doing both jobs; Janus has two faces) does routing
  and switching, the "home router" stripped of one
  leg (Wi-Fi off). When a kit needs more ports or a mirror port, the jobs
  split into castor (router) and pollux (switch); the access point role (specula) returns in
  later kits (Campus).
- **Terms.** In Statio the single station is both sensor and endpoint. A **station** is the whole Vela setup at a site (arx
  plus its vigils). A **vigil** is one tool on that workbench; a network
  sensor vigil (vigil-N1, vigil-N2 ...) captures traffic and runs Detego and Revelo. An **endpoint** is a machine being
  watched (a PC, phone, printer, server). A sensor sees only traffic that
  reaches its own switch port, so in multi-device kits sensors sit on
  **mirror (SPAN) ports**, one per monitoring point, never one per endpoint.

- **Same station everywhere.** Every kit uses the same network sensor vigil build
  (reference-lab.md section 2). Kits differ only in the network around it.
- **Kits stack.** An organization starts small and scales: Statio → Turma → Castra,
  then adds segments, sites or APs. Nothing bought for a smaller kit is
  wasted.
- **Hard rules hold in every kit.** The sandbox stays on each station, so no
  layout can let RED tools out (hard rule 2). Every kit is a network Parallax
  Labs (or the adopting organization) controls, so hard rule 1 holds.
- **Each kit ships later as files** (proposed, SPEC Q20): a one-page guide, a
  wiring diagram, RouterOS scripts where MikroTik is used (SPEC Q13), and a
  matching Revelo inventory so the network map draws the right picture on
  day one.

## 2. The kits at a glance

| Kit (proposed name) | Plain label | Stations | Server | Network gear | Teaches | Builds on |
|---|---|---|---|---|---|---|
| **Statio** | Solo station | 1 + one endpoint | none | none (direct cable) or one small router | SOC basics, one sensor | Starter tier |
| **Turma** | Team bench | 2–4 | optional | 1 small switch | Shared alerts, comparing stations | Statio |
| **Castra** | Classroom | 6–12 | arx | castor + pollux (+ specula) | Full SOC, central aggregation | Reference / budget tiers |
| **Domus** | Home network | 1–2 | optional | 1 consumer Wi-Fi router, flat | What a home/SOHO network looks like, IoT noise | Statio |
| **Insula** | Segmented network | 4–12 | arx | castor + pollux, many VLANs | VLANs, segmentation, firewall rules between zones | Castra |
| **Via** | HQ + branch | 2 per site | arx at HQ | 2 routers, link or VPN between | WAN links, site-to-site VPN, multi-site monitoring | Castra |
| **Campus** | Wireless campus | 4–12 | arx | castor + pollux + 3–4 APs | Many APs, roaming, controller logs | Castra |
| **Incognita** | Mystery network | any | arx | any of the above, unlabeled | Discovery and mapping (rehearsal for external networks) | any |

## 3. Each kit

Diagrams use plain-English roles; device names are the lab's renameable
defaults. Addresses, when kits ship, use documentation ranges only.

### Statio: solo station

Full build guide: [Admin Guide: Statio](lab-kits/statio.md).

```
phone hotspot (install only) ~~ Wi-Fi ~~ [vigil-N1] ==== cable or small router ==== [one endpoint]
                                          sandbox (inside the Pi)
```

One Pi does everything: sensor, store and Revelo, watching one endpoint on
a wired lab link (the Pi's own access point comes later). Good for
a proof of concept, a single analyst team, a competition table. Cost: one station (~$300).

### Turma: team bench

```
            [small switch]
     /        |        |        \
 vigil-N1  vigil-N2  vigil-N3  (arx, optional)
```

2–4 stations on one unmanaged or small managed switch, each with its own
AP and sandbox. Analysts compare what each station sees. Add arx to see all
stations in one Revelo view. Cost: stations + a ~$30–120 switch.

### Castra: classroom (the reference lab)

```
uplink -- [castor router] -- [pollux switch] -- vigil-N1 ... vigil-N12
                                   |-- arx (lab NIC + mirror NIC)
                                   |-- specula AP (optional)
                                   |-- admin workstation (management VLAN)
```

Exactly reference-lab.md: hybrid topology from ADR 0001. Every other kit
except Statio, Turma and Domus starts from here.

### Domus: home network

```
"ISP" (castor or uplink) -- [consumer Wi-Fi router] -- laptops, phones, smart plug, game console (lab-owned)
                                    |
                                 vigil-N1 (on a mirror port, or as the router's only wired client)
```

A flat, one-subnet network like most homes. Analysts see what a typical home
network leaks: smart-device chatter, DNS, updates. Cheap consumer routers
rarely have a mirror port, so the station either sits inline (two NICs) or
uses a small managed switch with mirroring between the router and the
devices. Only lab-owned devices join (no personal devices in LIVE without the
consent rules in classroom-use.md).

### Insula: segmented network

```
uplink -- [castor] == trunk == [pollux]
                                 |-- VLAN staff      (lab PCs)
                                 |-- VLAN analysts   (vigil stations)
                                 |-- VLAN servers    (arx, a target web server)
                                 |-- VLAN guest/IoT  (specula SSID)
                                 |-- mirror port --> arx 2nd NIC
```

The same gear as Castra, configured like a small business or school: zones,
and firewall rules between them on castor. Analysts see which traffic
crosses zones and catch rule mistakes. VLAN names and numbers come with the
RouterOS scripts (SPEC Q13).

### Via: HQ + branch

```
[HQ: castor + pollux + arx + 2 vigils]  ==== WAN link / WireGuard VPN ====  [Branch: small router + switch + 2 vigils]
```

Two small sites, like Snapgram HQ and a WorstBuy store. The link between
them is a cable on the bench (pretend WAN), optionally with a VPN tunnel.
Branch stations forward to arx at HQ. Teaches multi-site monitoring and is
the closest kit to "Vela watches a bigger network". Extra gear: a second
budget router (hEX S class) and switch, ~$190–200.

### Campus: wireless campus

```
uplink -- [castor] -- [pollux, PoE] -- AP 1, AP 2, AP 3 (CAPsMAN controller on castor)
                            |-- arx (controller logs, syslog, mirror)
                            |-- vigil stations
```

Several MikroTik APs managed from one controller, like a school building.
Analysts watch clients roam between APs, read controller and AP logs, and
spot a rogue AP. LIVE capture uses the mirror port (Pi-as-AP is off in this
kit). Extra gear: 3–4 cAP ax class APs (~$120 each, check) and PoE.

### Incognita: mystery network

The administrator builds any kit above, plus a few extra lab-owned devices, and
leaves it **unlabeled**: no diagram, no inventory, renamed hosts. Analysts
start with an empty Revelo map and must discover and map the network
(listening, switch neighbor tables, a scoped Nmap scan) before they can
defend it. All gear is lab-owned, so this works under today's hard rules. It
is the in-lab rehearsal for [external networks](external-networks.md).

## 4. Station memory per kit

ADR 0001 sets stations at **Pi 5 8 GB**. Many organizations already own 4 GB or
2 GB Pi 5s (parallax has 4 × 4 GB and 2 × 2 GB). The vigil-N1 benchmark on a
4 GB Pi (planned 2026-12-12) decides whether kits may list a 4 GB station,
for example as a Statio or Turma station with fewer tools switched on. Until
then every kit lists 8 GB (SPEC Q21).

| Pi 5 | Proposed role, pending benchmarks |
|---|---|
| 8 GB | Any station (reference) |
| 4 GB | Station with a lighter tool set, or a sensor-only node in Via / Campus (to confirm) |
| 2 GB | Not a station; possibly a simple helper (a target device, a lab-owned "IoT" client in Domus) |

## 5. What's next

1. parallax confirms or renames the kit names and picks which kits matter
   first (SPEC Q20).
2. Statio and Castra are already covered by reference-lab.md and the Phase 1
   runbook; the others get guides once the RouterOS scripts exist (Q13).
3. Incognita needs the discovery features from external-networks.md section
   3.2, which makes it the natural first step of that phase.
