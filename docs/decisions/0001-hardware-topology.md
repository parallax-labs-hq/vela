# 0001. Station hardware and network topology

- **Status:** Accepted (2026-12-11; benchmarks still to run)
- **Date:** 2026-12-11
- **Phase:** 0B
- **Decided by:** parallax
- **Drafted with:** Claude (Anthropic), AI assistant

## Context

Vela needs a station design that fits the **end state** in
[docs/tools-inventory.md](../tools-inventory.md), not just Phase 1, and that
keeps the hard rules true by architecture.

What we know (sources at the end):

- **Pi 5 compute.** Suricata 8 is tested on ARM64 and is the version to use
  (Suricata 7 reaches end of life in July 2026). Zeek-based analysis on a Pi 5
  regularly used ~3 of 4 cores and up to ~2.8 GB RAM on malware pcaps. The
  Pi 5 throttles at 80–85 °C, so active cooling is required. No published
  benchmark covers Suricata + Zeek together on a Pi 5, so we must run our own
  (see "Benchmarks to run").
- **Pi 5 prices (Dec 2026).** Memory shortages raised prices four times in
  2026: about **$110 (4 GB), $175 (8 GB), $385 (16 GB)**. A 16 GB Pi costs more
  than twice an 8 GB Pi, so moving heavy work off the station saves real money.
- **Station budget.** The core station tools (sensors, shipper, light store,
  dashboard, sandbox) need roughly 4–6 GB RAM. CPU, not RAM, is the tighter
  limit.
- **Heavy end-state tools** (Wazuh SIEM, full CVE mirror, Caldera, MISP,
  Arkime, CTFd, class aggregation) need 4–16 GB each and do not fit on a
  station. parallax has spare desktop PCs that can be a class server.
- **Storage.** microSD wears out under constant log writes; NVMe on the Pi 5's
  PCIe slot is faster and far more durable.
- **Lab size.** Wi-Fi AP mode on the Pi's onboard radio is reported reliable
  for only about six clients, which fits one lab team per station.

## Options considered

### Option A: self-contained Pi

Every Pi runs sensors, pipeline, storage, dashboard and sandbox. No server.

- Pros: simplest; each station works anywhere, offline, alone.
- Cons: end-state tools do not fit; no class-wide view or grading; pushes
  every station toward a 16 GB Pi ($385 each); every station stores its own
  CVE and intel data.

### Option B: Pi sensors + class server

Pis capture and run the sandbox; the server stores events and serves the
only dashboard.

- Pros: cheapest stations (4–8 GB); one place for search, grading and
  heavy tools.
- Cons: a station is useless without the server and network; a server outage
  stops the whole class; a lone Pi can't be used for a demo or at home.

### Option C: hybrid (recommended)

Each Pi is a complete **small** SOC (sensors, shipper, light event store,
dashboard, sandbox). A class server, **when present**, collects events from
every station and runs the heavy tools.

- Pros: stations work alone (demos, offline, one-off lessons); the class
  gets aggregation, grading and heavy tools; 8 GB Pis are enough; the end
  state fits.
- Cons: two deployment shapes to test (station alone, station + server);
  the station's event store must be light enough for the Pi and forward
  cleanly to the server.

## Decision

**Option C, hybrid.** 8 GB Raspberry Pi 5 stations, each a
complete small SOC, plus one class server built from a spare desktop that
aggregates events and hosts every tool marked "server" in the inventory.

## Station design

### Hardware per station

| Part | Spec | Approx. price (Dec 2026, check before buying) |
|---|---|---|
| Raspberry Pi 5 | **8 GB** (4 GB too tight; 16 GB not needed with a server) | $175 |
| Active Cooler | Official Pi 5 Active Cooler (required, throttling) | ~$5 |
| Power supply | Official 27 W USB-C | ~$12 |
| Storage | NVMe SSD 256 GB via M.2 HAT+ (boot + logs) | ~$45–60 total |
| Boot fallback | 32 GB microSD (recovery only) | ~$10 |
| USB Wi-Fi uplink | Adapter with an in-kernel Linux driver (MediaTek mt7921au or mt7612u class) | ~$25–35 |
| Case | Fits the M.2 HAT+ and the cooler | ~$15 |
| **Total** | | **≈ $290–315 per station** |

### Resource budget (8 GB station, Phase 4 end state, estimates)

| Item | CPU | RAM |
|---|---|---|
| OS + Docker | — | ~0.5 GB |
| Suricata + Zeek | 2–3 cores under load | 1.5–2.5 GB |
| Shipper + light event store + dashboard | <1 core | 0.5–1 GB |
| Sandbox: attacker + two targets | bursty | ~1–1.5 GB |
| **Total** | **near 4 cores at peak** | **~3.5–5.5 GB of 8 GB** |

Metasploit (~1 GB) and Caldera run on the class server's own sandbox when the
station is tight. Storage: NVMe, logs rotated, retention set after the
log-volume benchmark.

### Network layout per station

```
                 lab clients (students' lab devices, <= ~6)
                        |  Wi-Fi
        +---------------+-------------------------------------------+
        | Pi 5 station   onboard radio = LAB AP  (LIVE capture here) |
        |                                                            |
        |  +-------------- sandbox (own namespace) ---------------+  |
        |  |  attacker <-> targets    no default route, no NAT    |  |
        |  +------------------------------------------------------+  |
        |                                                            |
        |  eth0 = class lab segment (to MikroTik, to class server)   |
        |  USB radio = uplink (updates only when standalone)         |
        +------------------------------------------------------------+
```

- **LIVE capture** happens only on the lab AP interface (hard rule 1). The
  uplink is never a capture interface.
- **Sandbox** is a separate network namespace with an internal Docker
  network: no default route, no NAT, no interface that leaves the station.
  nftables on the host drops any forward from the sandbox bridge as a second
  layer. Sensors read the sandbox bridge and tag those events `TEST`.
  (Hard rule 2 holds even if nftables is misconfigured, because no route
  exists.)
- **Sandbox events** leave the station only through the shipper running in
  the host namespace. The sandbox itself is never bridged to the server.
- **nftables rules** live on each station (one ruleset file in the repo,
  name to be proposed in Phase 1).

## Class server design

A spare desktop. Target build so parallax can match an existing PC:

| Part | Minimum | Recommended (room to grow) |
|---|---|---|
| CPU | 4 cores / 8 threads x86-64 with VT-x/AMD-V (e.g. Intel 8th gen i5, Ryzen 5 2600) | 8 cores / 16 threads (e.g. Ryzen 7 3700X, Intel 10th gen i7 or newer) |
| RAM | 16 GB | **32 GB**, board able to take 64 GB |
| Storage | 500 GB SSD | 1 TB NVMe (OS, indexes) + 2 TB HDD (archives, CVE mirror) |
| Network | 1 gigabit NIC | 2 gigabit NICs, Intel preferred (one class lab segment, one uplink/management) |
| OS | Debian 13 or Ubuntu 24.04 LTS, Docker | same |
| Power and noise | Fits the classroom | Quiet tower, UPS if possible |

Why these numbers: Wazuh's indexer alone recommends 16 GB and 8 cores; MISP
wants 4 GB+; Caldera, CTFd, the CVE mirror and class aggregation add ~4–6 GB.
16 GB runs the core server tools one or two at a time; 32 GB runs them all.
VT-x/AMD-V lets the server run full VMs later (for example x86 targets that
can't run on a Pi).

The server joins the class lab segment only. It never monitors the school
network (hard rule 1), and its own sandbox (Caldera, Metasploit) follows the
same no-route design as the stations.

## MikroTik gear (class network backbone)

parallax's direction: lean into MikroTik. Recommended role: **MikroTik runs
the whole class network**, and Claude writes RouterOS scripts to provision
and troubleshoot it.

| Job | How MikroTik does it |
|---|---|
| Class lab segment | Router/switch connects every station's eth0 and the class server, separate from the school network |
| Segmentation | VLANs (proposed: stations, server, management); names and IDs approved in Phase 1 |
| Isolation | RouterOS firewall: lab VLANs reach the uplink only through NAT; nothing from the uplink gets in; management VLAN only from the teacher device |
| Uplink | One firewalled uplink for the class (stations' USB radios become optional in class mode) |
| Mirror port | Mirror the lab VLANs to the server's second NIC for a class-wide sensor (later) |
| Wireless (option) | MikroTik APs (cAP/wAP class) could host the lab Wi-Fi for more clients than a Pi's ~6. Then LIVE capture moves to a mirror port. Default stays Pi-as-AP until benchmarks say otherwise |
| Teaching | AP Networking students configure and troubleshoot the same gear Vela runs on |

**Hard rule 2 does not depend on MikroTik.** The sandbox never leaves the
station (no route, no bridge), so a MikroTik misconfiguration cannot expose
RED tooling. MikroTik isolation is an extra layer for LIVE traffic only.

**Scripts (RouterOS `.rsc`), plan:**

- Provision: build the class network from zero (VLANs, DHCP, firewall,
  NAT, mirror) on a reset device.
- Check: read-only troubleshooting (interfaces, VLANs, DHCP leases count,
  firewall hits, mirror state) that prints a report students can read.
- Reset: return a device to the lab baseline.
- Scripts in the repo use **variables and documentation-range examples only**
  (RFC 5737). Real site values (addresses, SSIDs, passwords) live in a local
  file that `.gitignore` blocks (data rule).
- File and folder names to be approved by parallax before creation.

Standalone stations still work without MikroTik.

## Station naming

> **Update 2026-12-11:** parallax chose neither star option. Device names
> follow the Argo scheme recorded in SPEC.md section 5 (`castor`, `pollux`,
> `athena`, `aeolus`, `argus-NN`; later the same day stations became
> `vigil-NN`, the server `arx` and the AP `specula`). The options below are kept as history.

Proposed, for parallax to choose (hostnames lowercase, display uppercase):

1. **Bright stars**, as first suggested: VEGA, ALTAIR, DENEB, SIRIUS, RIGEL,
   CAPELLA, ARCTURUS, SPICA, ANTARES, POLARIS, PROCYON, REGULUS.
2. **Stars of the Vela constellation** (on-theme, fewer names): SUHAIL,
   MARKEB, REGOR, ALSEPHINA, plus Greek-letter names after that.

The class server name is also to be proposed and approved.

## Bill of materials per class (example: 6 stations)

| Item | Qty | Approx. |
|---|---|---|
| Station kit (above) | 6 | ~$1,750–1,900 |
| Class server | 1 | $0 (spare PC) + parts if needed (RAM, SSD, NIC) |
| MikroTik router/switch (+ optional APs) | 1 | already owned (models to confirm) |
| Ethernet cables, power strip | — | ~$50 |

## Benchmarks to run (parallax, on real hardware)

Record results in the table below; they confirm or change this ADR.

| # | Test | Measure | Result |
|---|---|---|---|
| 1 | Idle station, OS + Docker | RAM, temp | |
| 2 | Suricata 8 + ET Open, idle and under replayed traffic | CPU, RAM, drops (`capture.kernel_drops` in stats), temp | |
| 3 | Zeek alone, same traffic | CPU, RAM, temp | |
| 4 | Suricata + Zeek together | CPU, RAM, drops, temp after 30 min | |
| 5 | #4 + dashboard + sandbox running | RAM headroom | |
| 6 | One class period of LIVE-like traffic (synthetic) | log GB written | |
| 7 | Sustained 50 min with Active Cooler | max temp, any throttling (`vcgencmd get_throttled`) | |

Pass bar (proposed): no throttling, kernel drops under 1%, at least 1.5 GB
RAM free with everything running.

## Consequences

- Easier: stations stay cheap (8 GB) and work alone; heavy tools have a home;
  the class gets one view for grading.
- Harder: two deployment shapes to test; the event store must forward from
  station to server (SPEC Q6, Phase 1).
- Follow-up: run the benchmarks; choose the light station event store in
  Phase 1; propose names for the nftables ruleset file, server and stations;
  write the server's own sandbox design before Phase 4.

## Hard-rule check

- [x] LIVE monitors only the lab network parallax controls (capture on the
      station's lab AP only; server on the lab segment only).
- [x] RED tooling cannot reach outside the sandbox (no route by design;
      nftables as second layer).
- [x] No LIVE data ends up in the repo (benchmarks use synthetic traffic).
- [x] Fits within Pi 5 resource limits (heavy tools on the server; to be
      confirmed by benchmarks 4–7).

## Sources

- Suricata on ARM64 and Suricata 8 recommendation:
  [forum.suricata.io](https://forum.suricata.io/t/choosing-the-best-suricata-version-for-ai-driven-ids-on-rpi-5-16gb-ram/6242)
- Pi 5 CPU, RAM, thermal limits and AP client limit:
  [Stratosphere Slips docs](https://stratospherelinuxips.readthedocs.io/en/develop/immune/research_rpi_limitations_and_define_acceptable_performance_benchmarks.html)
- Pi 5 prices, Dec 2026:
  [Hardware Busters](https://hwbusters.com/news/raspberry-pi-5-16gb-price-jumps-to-385-and-the-extra-8gb-now-costs-more-than-a-whole-8gb-board/),
  [TechSpot](https://www.techspot.com/news/114465-raspberry-pi-5-16gb-now-costs-385-more.html),
  [Raspberry Pi](https://www.raspberrypi.com/news/price-rises-for-some-16gb-raspberry-pi-products/)
- Wazuh indexer requirements:
  [documentation.wazuh.com](https://documentation.wazuh.com/4.12/installation-guide/wazuh-indexer/index.html)
- microSD vs NVMe on Pi 5:
  [Jeff Geerling](https://www.jeffgeerling.com/blog/2024/microsd-cards-sbc-days-are-numbered/),
  [Tom's Hardware M.2 HAT+ review](https://www.tomshardware.com/raspberry-pi/raspberry-pi-m2-hat-review)
- MikroTik port mirroring:
  [MikroTik switch chip docs](https://help.mikrotik.com/docs/spaces/ROS/pages/30474317/Marvell%2Bswitch%2Bchip%2Bfeatures),
  [MikroTik forum](https://forum.mikrotik.com/t/rb5009-mirror-port/179662)
