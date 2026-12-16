# Vela reference lab

The equipment list another teacher can buy and follow to rebuild a Vela lab.
It applies [ADR 0001](decisions/0001-hardware-topology.md) (hybrid topology)
and the end-state [tools inventory](tools-inventory.md).

> **Status: draft, Phase 0B.** Prices are list prices seen in December 2026
> (sources at the end). Check before buying; memory and chip shortages have
> moved prices several times this year.

## 1. Three ways to build it

| Tier | What you get | Approx. cost |
|---|---|---|
| **Starter** | One sensor kit, works alone. A teacher demo, a club, or a single lab team | ~$300 |
| **Classroom (reference)** | Six sensor kits, a class server, a MikroTik class network | ~$2,250 + a spare PC |
| **Classroom (budget)** | Same layout, cheaper MikroTik gear, fewer ports to grow into | ~$2,000 + a spare PC |

Start with the Starter tier. Every later tier reuses the same sensor kit.

Other network layouts (home network, segmented, HQ + branch, wireless
campus, mystery network) are proposed in [range-builds.md](range-builds.md).

## 2. Sensor kit (all tiers)

| Part | Spec | Approx. |
|---|---|---|
| Raspberry Pi 5 | 8 GB | $175 |
| Raspberry Pi Active Cooler | required (the Pi 5 throttles at 80–85 °C) | $5 |
| Raspberry Pi 27 W USB-C power supply | official | $12 |
| Raspberry Pi M.2 HAT+ and a 256 GB NVMe SSD | boot and logs | $45–60 |
| microSD 32 GB | recovery only | $10 |
| USB Wi-Fi adapter | in-kernel Linux driver (MediaTek mt7921au or mt7612u) | $25–35 |
| Case | fits the HAT+ and the cooler | $15 |
| **Sensor kit total** | | **≈ $290–315** |

## 3. Class network (MikroTik)

MikroTik is the reference because it's affordable, every model runs the same
RouterOS, and AP Networking students can learn on it. Roles:

| Role | Reference model | List | Budget model | List | Why |
|---|---|---|---|---|---|
| Router and firewall | **RB5009UG+S+IN** | $219 | **hEX S** | $69–79 | Routes lab VLANs, firewall, NAT to the one uplink, DHCP |
| Switch | **CRS326-24G-2S+IN** (RouterOS) | $199 | **CSS610-8G-2S+IN** (SwOS) | $119 | VLANs and a hardware mirror port; 24 ports leave room for 12+ sensor kits |
| Lab Wi-Fi (optional) | **cAP ax** | ~$120 (check) | none: each Pi hosts its own AP | $0 | For more devices than a Pi's ~6 clients; then LIVE capture uses the mirror port |
| **Network total** | | **≈ $420–540** | | **≈ $190–200** | |

The budget switch runs SwOS, which is simpler than RouterOS and has 8 ports
(fills up at about six sensor kits plus the server).

### Example port plan (reference switch)

| Ports | Connects |
|---|---|
| 1–12 | Network sensors `sen-N1` to `sen-N12` (eth0) |
| 13 | Class server `vela-01`, lab NIC |
| 14 | Class server, second NIC (mirror target, later) |
| 23 | Teacher device (management VLAN) |
| 24 | Router `rtr-01` (this switch is `sw-01`) |

VLAN numbers, names and addressing are decided in Phase 1 and shipped as
scripts; examples in docs use documentation addresses only.

## 4. Class server

A spare desktop or a used business PC.

| Part | Minimum | Recommended |
|---|---|---|
| CPU | 4 cores / 8 threads, x86-64 with VT-x/AMD-V | 8 cores / 16 threads |
| RAM | 16 GB | 32 GB (board takes 64 GB) |
| Storage | 500 GB SSD | 1 TB NVMe + 2 TB HDD |
| Network | 1 gigabit NIC | 2 gigabit NICs (add a PCIe Intel NIC, ~$30) |

If you have no spare PC, a used business tower that meets "recommended"
typically costs a few hundred dollars (check local prices).

## 5. Classroom totals (six sensor kits)

| Item | Reference | Budget |
|---|---|---|
| 6 sensor kits | ~$1,750–1,900 | ~$1,750–1,900 |
| MikroTik network | ~$420–540 | ~$190–200 |
| Class server | spare PC | spare PC |
| Cables, power strip | ~$50 | ~$50 |
| **Total** | **≈ $2,250–2,500** | **≈ $2,000–2,150** |

## 6. What's portable and what isn't

| Portable (follow as written) | Swap allowed (same job, different brand) | Not portable (check locally) |
|---|---|---|
| Sensor kit build and software | Any managed switch with **VLANs and port mirroring** | **School IT approval** for a lab Wi-Fi network and an uplink. Many districts ban unapproved access points |
| Class server spec (any x86-64 PC that meets it) | Any router that does VLANs, firewall and NAT | **Admin sign-off** for LIVE monitoring (docs/classroom-use.md) |
| Sandbox isolation (lives on the sensor kit, no network gear involved) | Any Wi-Fi 6 AP that supports VLAN-tagged SSIDs | The uplink itself: some schools give a separate line, some don't |
| | | MikroTik provisioning scripts (RouterOS only; other brands configure by hand) |

**Safety does not depend on the network gear.** The sandbox (RED tools) never
leaves the sensor kit, so a swapped switch or router can't weaken hard rule 2.

## Sources

- MikroTik router list prices (RB5009, hEX, hEX S):
  [mikrotikguide.com](https://mikrotikguide.com/posts/mikrotik-router-buying-guide-hex-vs-rb5009-vs-ccr/),
  [mikrotik.com products](https://mikrotik.com/products?s%5B0%5D=r)
- MikroTik switch list prices (CRS326, CSS610):
  [mikrotik.com switches](https://mikrotik.com/products/group/switches)
- Pi 5 prices, Dec 2026:
  [Hardware Busters](https://hwbusters.com/news/raspberry-pi-5-16gb-price-jumps-to-385-and-the-extra-8gb-now-costs-more-than-a-whole-8gb-board/)
- Pi 5 Wi-Fi AP client limit (~6):
  [Stratosphere Slips docs](https://stratospherelinuxips.readthedocs.io/en/develop/immune/research_rpi_limitations_and_define_acceptable_performance_benchmarks.html)
