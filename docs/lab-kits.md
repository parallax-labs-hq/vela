# Vela labs: a numbered progression

Reference deployments an organization builds in order. **Lab 0** is the
install series: three ways to reach "Hello, Vela!". From Lab 1 on, each lab
adds **one new idea** to the one before, reuses everything already bought,
and keeps every box to **one job**. Labs 0A to 3 are set by parallax
(2026-12-12); Labs 4 and up are proposals.

> **Status.** Lab names (the earlier Latin kit names) are pending (SPEC
> Q20); labs are referred to by number. Gear and prices come from
> [reference-lab.md](reference-lab.md). Deploying on an established
> production network instead? See the
> [Vela on an existing network](existing-network.md) admin guide.
> Putting students on the lab from their own school workstations? See the
> [Classroom Wi-Fi lab](classroom-wifi-lab.md) (draft, ADR 0004).

## 1. Principles

- **One job per box.** arx is the server, sen-N1 the sensor, ep-01 the
  endpoint, adm-01 the admin console, rsw-01 the router-and-switch.
  Routing, switching and wireless are **roles** one box can combine (most
  routers switch; Layer 3 switches route). Labs split them into rtr-01,
  sw-01 and ap-01 only when the lab needs it.
- **Terms.** A **station** is Vela's three layers working together on one network: **Detego** (the sensors that watch), **Revelo** (the views arx serves) and **Instruo** (the tools arx provides). arx is the citadel at its center. A **sensor** sees only traffic that reaches its own switch
  port, so sensors go on **mirror (SPAN) ports**, one per monitoring point,
  never one per endpoint. The **admin console** is never watched.
- **Data flow in every lab:** endpoint does something → sensor sees it →
  arx stores and analyzes it → admin console views it.
- **Hard rules hold in every lab.** Every lab is a closed network the
  organization controls (hard rule 1); RED tooling stays in the sandbox
  (hard rule 2).
- **Parts lists are tables.** Each lab guide opens with a **Devices** table
  (Device, Role, Hardware, Qty, Notes) and a **Connections** table (Link,
  From, Type, To, Connected at). Every device's link is listed with its
  type: **Ethernet** (from port to port) or **Wi-Fi** (which SSID on which
  access point). The Ethernet cable count comes from this table, not from
  the device count, since some devices connect over Wi-Fi. Computers are listed as whole units: a
  **Pi 2GB/4GB/8GB kit** or a **PC**, each a complete working computer
  ([Pi kits and PCs](pi-kit.md)). Labs count **only Ethernet cables**, never
  power, video or other cables, because network connections are what Vela
  monitors.
- **Role names, not models.** Guides call devices by role name (rsw-01,
  sen-N1) in steps and prose. The model appears once, in the Devices table,
  plus a short "Choosing the hardware" note: what we use in our lab and the
  requirements any substitute must meet. Vendor-specific steps say so.
- **Optional lab prefix.** Administrators who keep demo or model devices
  on the same network as student lab devices can add a short prefix to
  every role name so the two sets never collide. Parallax Labs uses px
  (px-vela-01, px-arx, px-sen-N1). Without a shared network, no prefix is
  needed.
- **Domain names.** When an installer asks for a domain (the Debian
  installer on arx does), use a subdomain of a domain your organization
  owns; Parallax Labs uses lab.parallax-labs.org. If you don't own one, use
  home.arpa, which is reserved for home and lab networks (RFC 8375).
- **Same address in every lab.** Each device role keeps one fixed lab
  address in every lab, set on the device itself, so moving from one lab
  to the next never means re-addressing gear that is already built
  (parallax, 2026-12-13). The table is in section 2. The router that is
  the gateway is always .1. When a later lab splits the network into
  zones (VLANs), each zone gets its own range but a device keeps the same
  last number. Labs use 10.44.0.0/16, never a router's default range
  (section 2).
- **Build once, reuse all year** (parallax, 2026-12-14). Each device is
  built once for its role (flash, name, address, software) and then works
  in every lab without reflashing, so a teacher never rebuilds a set of
  Pis halfway through the year. Hardware is sized for the heaviest lab
  the role will see, not the first one: endpoints are **Pi 4GB kits**
  because later labs run heavier services on them. Every guide that
  builds a role builds it the same way (same OS, user, hostname and lab
  address), says what it leaves installed, and leaves the device ready
  for the next lab (for example, Lab 0C stops Animus at the end). A guide
  that needs a device another guide already built tells you which steps
  to skip.
- **Guides look back, never ahead.** A lab guide may cite an earlier lab
  but never mentions later labs (parallax, 2026-12-12). The progression
  lives here, not in the guides.

## 2. Lab addresses

Parallax Labs reserves the private block **10.44.0.0/16** (RFC 1918,
10.44.0.0 to 10.44.255.255) for its labs (parallax, 2026-12-13). Every
lab on one flat network uses **10.44.0.0/24**. Fixed addresses are two
digits (.1 to .99) and are set on each device; the router's DHCP pool is
**.200 to .254**, so it never hands out a fixed address to someone else.

**Why not the router's default range?** Home and small-office routers
ship with a default range: MikroTik's is 192.168.88.0/24, and others use
192.168.0.x or 192.168.1.x. Students, teachers and schools will have the
same gear at home, so a lab left on a default range collides with the
network a laptop is also joined to. Moving a new router off its default
range on day one is standard practice: it avoids those collisions and
makes any device still on a default address stand out. Lab 0B's router
setup does this first.

| Address | Role | Devices |
|---|---|---|
| .1 | Gateway: the router for the lab network | rsw-01 (Lab 0B to 2), rtr-01 (Lab 3 on) |
| .2 | Switch | sw-01 |
| .3, .4 | Access points | ap-01, ap-02 |
| .5 to .9 | Spare for network gear (for example a firewall) | |
| .10 | **The Vela server**, whichever build | arx (Arx build), vela-01 (Minerva build) |
| .11 to .19 | Spare for more servers | |
| .21 to .39 | Network sensors: .20 + the sensor number | sen-N1 = .21, sen-N2 = .22 ... sen-N12 = .32 |
| .41, .42 | Scanners | sen-S1, sen-S2 |
| .45, .46 | Honeypots | sen-H1, sen-H2 |
| .48, .49 | RED tooling (sandbox only, hard rule 2) | sen-RT1, sen-RT2 |
| .51 to .59 | Admin consoles: .50 + the console number | adm-01 = .51 |
| .61 to .89 | Endpoints: .60 + the endpoint number | ep-01 = .61, ep-02 = .62 |
| .90 to .99 | Spare | |
| .100 to .199 | **Prefixed demo devices**: 100 + the role's address | px-arx or px-vela-01 = .110, px-sen-N1 = .121 |
| .200 to .254 | DHCP pool: guests and anything not in this table | |

Rules that go with it:

- **One Vela server per network.** arx and vela-01 share .10 because a
  station has one center: a lab uses one build or the other.
- **Prefixed devices add 100.** Demo or model devices that carry a lab
  prefix (see section 1) take 100 plus their role's address, so they never
  collide with the lab's own devices.
- **Gateway left empty.** In a closed lab no device gets a gateway or DNS
  server: nothing on the lab network is meant to reach the internet.
- **Zones keep the last number.** When a lab splits the network into
  zones (VLANs), each zone takes its own 10.44.Z.0/24 (Z is the zone number) and every device
  keeps its last number (the Vela server is still .10).

## 3. The progression

### Lab 0: Hello, Vela! (three ways to install)

| Lab | Setup | Devices | Guide |
|---|---|---|---|
| **0A. Minerva build** | Fastest start: one Pi runs the whole stack (a Minerva build) in TEST mode | vela-01, adm-01 | [Lab 0A](lab-kits/lab-0a.md) |
| **0B. Reference station** | One job per box, LIVE on a closed lab network | ep-01, rsw-01, sen-N1, arx, adm-01 | [Lab 0B](lab-kits/lab-0b.md) |
| **0C. Animus** | One computer watching itself, no network capture: a suspect Pi investigated from the admin console | ep-01, adm-01 | [Lab 0C](lab-kits/lab-0c.md) |

Labs 1 and up build on Lab 0B's gear.

### Labs 1 and up

| Lab | New idea | Adds | Network gear |
|---|---|---|---|
| **1. Between endpoints** | Seeing traffic that doesn't touch the sensor | ep-02 + rsw-01's mirror port | rsw-01 (RB5009UPr+S+IN) |
| **2. Wireless** | Wireless clients and what a wired sensor can't see | ap-01 + a wireless endpoint | + ap-01 (cAP ax) |
| **3. Decouple + segment** | Router and switch as separate boxes; zones and firewall rules | rtr-01 (hEX S) + sw-01 (CRS326); VLANs for endpoints, servers, admin, guest/IoT | rtr-01 + sw-01 |
| 4. Discovery *(proposed)* | Mapping a network you didn't build | sen-S1 (scanner/discovery); an unlabeled "mystery" layout | any |
| 5. Deception *(proposed)* | Catching an intruder with bait | sen-H1 (honeypot) | any |
| 6. RED vs BLUE *(proposed)* | Attack in the sandbox, detect, then tune (PURPLE) | sen-RT1 (RED tooling, sandbox only) | any |
| 7. Two sites *(proposed)* | WAN links, site-to-site VPN, multi-site monitoring | a branch with its own router and sensor | second rtr-01-class router |
| 8. Classroom scale *(proposed)* | Many teams, one arx | sen-N2 ... sen-N12, team views | 24-port sw-01 |

## 4. Labs in detail

### Lab 0A. Minerva build

A **Minerva build** is the whole Vela stack on one box (a Pi or a mini
PC; name approved by parallax 2026-12-12). In Lab 0A one Pi 5 (vela-01) runs sensor, event store and dashboard together, in
TEST mode, viewed from adm-01's browser over a single lab cable. No network
gear. Honest about being Vela squeezed into one box.

### Lab 0B. Reference station

```
ep-01 --+
sen-N1 -+-- [rsw-01] --- arx
adm-01 -+
```

An **Arx build**: a dedicated server (arx) collecting from a sensor on its
own box (name approved by parallax 2026-12-12). One endpoint, one sensor, the server and the admin console on a closed
router-and-switch. Proves the whole pipeline. Teaches the first limit: the
sensor sees only traffic sent to it.

### Lab 0C. Animus

A Pi 4GB kit plays a suspect endpoint, ep-01 (10.44.0.61), running Vela
in ANIMUS mode: the osquery host sensor plus the "This machine" view, no
network capture (SPEC section 3, ADR 0005). adm-01 investigates over one
lab cable. A practice script plants harmless, labeled changes (account,
scheduled job, service with a local-only port) and removes them. No
Docker. First real run pending.

### Lab 1. Between endpoints

Adds ep-02 (port 6). The question: can sen-N1 see ep-01 talking to ep-02?
Not by default: the switch sends that traffic only between their two
ports. Lab 1 turns on rsw-01's **hardware port mirroring**: the RB5009's
switch chip (Marvell 88E6393X) supports it, per MikroTik's
[switch chip features table](https://manual.mikrotik.com/docs/bridging-and-switching/switch-chip-features).
The switch copies an endpoint's port to the sensor's port, the
industry-standard SPAN method. The RouterOS setting has this shape:

```
/interface/ethernet/switch set switch1 mirror-source=ether4 mirror-target=ether6
```

Open for the Lab 1 guide (SPEC Q25): whether sen-N1 takes the mirror on a
second port (a USB Ethernet adapter) so its normal port stays free for
sending events to arx, which is the usual sensor layout.

### Lab 2. Wireless

Adds ap-01, a dedicated access point (MikroTik
[cAP ax](https://mikrotik.com/product/cap_ax); the hAP ax³ also works but
is itself a router-with-Wi-Fi), and a lab-owned wireless endpoint.
Teaches that wireless traffic reaches the wired sensor only where the
access point hands it to the switch, and what the access point's own logs
add.

### Lab 3. Decouple and segment

Splits rsw-01's two jobs into two boxes: **rtr-01**, a MikroTik
[hEX S](https://mikrotik.com/product/hex_s), routes; **sw-01**, a MikroTik
[CRS326-24G-2S+IN](https://mikrotik.com/product/crs326_24g_2s_in)
(RouterOS, VLANs, hardware port mirroring, 24 ports to grow into Lab 8),
switches and mirrors. Then VLANs for endpoints, servers, admin and
guest/IoT, with firewall rules between them on rtr-01. Analysts spot
traffic that crosses zones and catch rule mistakes. The RB5009 can stay as
a second site's router in Lab 7.

### Labs 4 to 8 (proposed)

- **4. Discovery:** sen-S1 maps the lab (switch neighbor tables, a scoped
  scan). Run it on an unlabeled layout the admin builds: analysts start
  with an empty map. Rehearsal for [external networks](external-networks.md).
- **5. Deception:** sen-H1 runs a honeypot that looks like a real service;
  anything touching it is suspicious by definition.
- **6. RED vs BLUE:** sen-RT1 attacks targets inside the sandbox only
  (hard rule 2); BLUE detects, then PURPLE tunes rules for what was missed.
- **7. Two sites:** a branch (router, switch, sensor) linked to the main
  site by a cable acting as the WAN, optionally a VPN; branch sensors report
  to arx.
- **8. Classroom scale:** one sensor per team on a 24-port switch, team
  views on arx, the reference lab in
  [reference-lab.md](reference-lab.md).

## 5. Pi memory per role

ADR 0001 sets sensors at **Pi 5 8 GB**. The sen-N1 benchmark on a 4 GB Pi
(planned 2026-12-12) decides whether labs may list 4 GB (SPEC Q21).

| Pi 5 | Role, pending benchmarks |
|---|---|
| 8 GB | Any sensor (reference) |
| 4 GB | Sensor with a lighter tool set (to confirm) |
| 4 GB | Endpoint (ep-NN), the reference (build once, reuse all year) |
| 2 GB | Not a lab role: too small for a sensor, and short of memory for the heavier services later labs run on endpoints. Fine for a one-off Lab 0 demo |

## 6. Open items

- Lab names (SPEC Q20).
- Lab 1: whether the sensor takes the mirror on a second port (SPEC Q25).
- A sensor-only build with no local dashboard (SPEC Q26).
- RouterOS scripts for each lab (SPEC Q13).
