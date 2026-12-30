# Range builds

How an organization builds and grows a Vela range, in order. These are
**setup guides for administrators**: building the range is never a
student's job. **Labs** are reserved for students, who start on a range
that is already running ([Student labs](student-labs.md)).

Every build starts by **provisioning** each device once for its role
(section 3), then assembling the devices into a range. Each expansion
adds **one new capability** to the range before it, reuses everything
already bought, and keeps every box to **one job**. The first three builds
and the first three expansions are set by parallax (2026-12-12, renamed
2026-12-14); the rest are proposals.

> **Status.** Gear and prices come from [reference-lab.md](reference-lab.md).
> Deploying on an established production network instead? See
> [Vela on an existing network](existing-network.md).

## 1. Principles

- **One job per box.** vela-01 is the server, sen-N1 the sensor, ep-01 the
  endpoint, adm-01 the admin console, rsw-01 the router-and-switch.
  Routing, switching and wireless are **roles** one box can combine (most
  routers switch; Layer 3 switches route). Builds split them into rtr-01,
  sw-01 and ap-01 only when the range needs it.
- **Terms.** A **range** is Vela's three layers working together on one network: **Detego** (the sensors that watch), **Revelo** (the views vela-01 serves) and **Instruo** (the tools vela-01 provides). The Vela server, vela-01, sits at its center (in an Arx build, the citadel). A **sensor** sees only traffic that reaches its own switch
  port, so sensors go on **mirror (SPAN) ports**, one per monitoring point,
  never one per endpoint. The **admin console** is never watched.
- **Two kinds of admin machine** (parallax, 2026-12-14; names proposed).
  **adm-01** is the **range admin console**: the administrator's
  control console that builds, checks and runs the range (range
  control, or the "white team" in a competition). It sits on the
  management zone, is never watched and is never part of an exercise.
  An **ops workstation** (ops-01, ops-02 ...) is a computer that does
  admin work *inside* a lab or a team: a team's console for managing its
  own endpoints, or a machine students use as a system administrator. It
  is a lab device like an endpoint, so it can be watched, attacked and
  scored. In a one-network range only adm-01 is needed.
- **Data flow in every range:** endpoint does something → sensor sees it →
  vela-01 stores and analyzes it → admin console views it.
- **Hard rules hold in every range.** Every range is a closed network the
  organization controls (hard rule 1); RED tooling stays in the sandbox
  (hard rule 2).
- **Parts lists are tables.** Each setup guide opens with a **Devices** table
  (Device, Role, Hardware, Qty, Notes) and a **Connections** table (Link,
  From, Type, To, Connected at). Every device's link is listed with its
  type: **Ethernet** (from port to port) or **Wi-Fi** (which SSID on which
  access point). The Ethernet cable count comes from this table, not from
  the device count, since some devices connect over Wi-Fi. Computers are listed as whole units: a
  **Pi 2GB/4GB/8GB kit** or a **PC**, each a complete working computer
  ([Pi kits and PCs](pi-kit.md)). Guides count **only Ethernet cables**, never
  power, video or other cables, because network connections are what Vela
  monitors.
- **Role names, not models.** Guides call devices by role name (rsw-01,
  sen-N1) in steps and prose. The model appears once, in the Devices table,
  plus a short "Choosing the hardware" note: what we use in our lab and the
  requirements any substitute must meet. Vendor-specific steps say so.
- **Optional lab prefix.** Any teacher can put a short prefix (1 to 8
  letters and digits) in front of every role name, for example
  smith-ep-01 or smith-vela-01. The setup and check scripts read the role
  after the prefix, and the prefix changes only the name: smith-ep-01 keeps
  ep-01's address. The auto-install USB builder asks for it once and fills
  it into every hostname (parallax, 2026-12-20).
- **px is the demo prefix.** px- is the one prefix that also moves the
  address: it adds 100 (px-ep-01 is .161), so Parallax Labs' demo devices
  can share a network with a class's own devices without colliding
  (px-vela-01, px-sen-N1).
  Guides mention px- once, in the "Device names" note at the top; every
  step, table and address after it uses the plain name (parallax, 2026-12-30).
- **Hostnames are role names; asset names are optional** (parallax,
  2026-12-14). A device's hostname is always its role name, px-prefixed
  for Parallax Labs' own devices. A personal or sticker name is an asset
  name only, kept with --asset / -AssetName (see the px Hack in each
  provisioning guide).
- **Domain names.** When an installer asks for a domain (the Debian
  installer on vela-01 does), use **home.arpa** (reserved for home and lab
  networks, RFC 8375), or a subdomain of a domain your organization owns.
- **Same address in every lab.** Each device role keeps one fixed lab
  address in every lab, set on the device itself, so moving from one lab
  to the next never means re-addressing gear that is already built
  (parallax, 2026-12-13). The table is in section 2. The router that is
  the gateway is always .1. When a later lab splits the network into
  zones (VLANs), each zone gets its own range but a device keeps the same
  last number. Ranges use 10.44.0.0/16, never a router's default range
  (section 2).
- **Build once, reuse all year** (parallax, 2026-12-14). Each device is
  built once for its role (flash, name, address, software) and then works
  in every lab without reflashing, so a teacher never rebuilds a set of
  Pis halfway through the year. Hardware is sized for the heaviest lab
  the role will see, not the first one: endpoints are **Pi 4GB kits**
  because later labs run heavier services on them. Every guide that
  builds a role builds it the same way (same OS, user, hostname and lab
  address), says what it leaves installed, and leaves the device ready
  for the next lab (for example, the Animus guide stops Animus at the
  end). The **provisioning guides** (section 3) do the building, with a
  setup script and a check script for each role; every other guide starts
  from provisioned devices and never repeats those steps.
- **Guides look back, never ahead.** A guide or student lab may cite an
  earlier one but never mentions later ones (parallax, 2026-12-12). The
  progression lives here and in [Student labs](student-labs.md), not in
  the guides.
- **Labs are for students** (parallax, 2026-12-14). Everything an
  administrator does to build, provision or set up the range is a
  guide with a task title and no lab number. A student's first lab is
  never getting the range working.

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
makes any device still on a default address stand out. rsw-01's
provisioning script does this first.

| Address | Role | Devices |
|---|---|---|
| .1 | Gateway: the router for the lab network | rsw-01, or rtr-01 once the router and switch are split |
| .2 | Switch | sw-01 |
| .3, .4 | Access points | ap-01, ap-02 |
| .5 to .9 | Spare for network gear (for example a firewall) | |
| .10 | **The Vela server**, whichever build | vela-01, in a Capitolium build or an Arx build |
| .11 to .19 | More servers, one job each | srv-01 = .11, lab services (lab DNS; parallax 2026-12-16: its own box in big labs, may share vela-01 in small ones) |
| .21 to .39 | Network sensors: .20 + the sensor number | sen-N1 = .21, sen-N2 = .22 ... sen-N12 = .32 |
| .41, .42 | Scanners | sen-S1, sen-S2 |
| .45, .46 | Honeypots | sen-H1, sen-H2 |
| .48, .49 | RED tooling (sandbox only, hard rule 2) | sen-RT1, sen-RT2 |
| .51 to .59 | Admin consoles: .50 + the console number | adm-01 = .51 |
| .61 to .89 | Endpoints: .60 + the endpoint number | ep-01 = .61, ep-02 = .62 |
| .91 to .99 | Ops workstations: .90 + the workstation number | ops-01 = .91 ([Provision ops-01](setup/provision-ops-01.md)) |
| .100 to .199 | **Prefixed demo devices**: 100 + the role's address | px-vela-01 = .110, px-sen-N1 = .121 |
| .200 to .254 | DHCP pool: guests and anything not in this table | |

Rules that go with it:

- **One Vela server per network, always vela-01.** The server is vela-01 at
  .10 in every build (parallax, 2026-12-14): a Capitolium build runs the
  whole stack on it, an Arx build runs it as a dedicated server fed by
  separate sensors. Arx is the build's name, not a hostname.
- **Prefixed devices add 100.** Demo or model devices that carry a lab
  prefix (see section 1) take 100 plus their role's address, so they never
  collide with the lab's own devices.
- **Gateway left empty.** In a closed lab no device gets a gateway or DNS
  server: nothing on the lab network is meant to reach the internet.
- **Zones keep the last number.** When a lab splits the network into
  zones (VLANs), each zone takes its own 10.44.Z.0/24 (Z is the zone number) and every device
  keeps its last number (the Vela server is still .10).
- **A second site.** A lab that joins two sites puts the branch on
  **10.44.10.0/24** behind rtr-02 (10.44.10.1), and the links between the
  sites on **10.44.254.0/30** (link A: rsw-01 .1, rtr-02 .2) and
  **10.44.254.4/30** (link B: rsw-01 .5, rtr-02 .6)
  ([Provision rtr-02](setup/provision-rtr-02.md)).

## 3. Provision each device once

Each role has one provisioning guide. It sets the device up for every
build and every lab: name, lab address, software and a check that ends in
READY.

| Role | Device | Guide | Scripts |
|---|---|---|---|
| Admin console | adm-01 (Windows 11) | [Provision adm-01](setup/provision-adm-01.md) | adm-setup.ps1, adm-check.ps1 |
| Endpoint | ep-01 (Pi 4GB kit) | [Provision ep-01](setup/provision-ep-01.md) | vela-setup.sh, vela-check.sh |
| Network sensor | sen-N1 (Pi 4GB kit) | [Provision sen-N1](setup/provision-sen-n1.md) | vela-setup.sh, vela-check.sh |
| Router and switch | rsw-01 (MikroTik RB5009) | [Provision rsw-01](setup/provision-rsw-01.md) | rsw-setup.rsc, rsw-check.rsc |
| Vela server, Capitolium build | vela-01 (Pi 4GB kit or mini PC) | Built inside the [Capitolium range](setup/capitolium-range.md) guide, steps 1 to 9 (vela-setup --name vela-01 --build capitolium) | vela-setup.sh, vela-check.sh |
| Vela server, Arx build | vela-01 (mini PC, Debian 13) | [Provision vela-01 (Arx build)](setup/provision-vela-01.md) | vela-setup.sh, vela-check.sh |
| Red-team workstation | sen-RT1 (mini PC, Debian 13 with Xfce) | [Provision sen-RT1](setup/provision-sen-rt1.md) | vela-setup.sh, vela-check.sh (red-team guard: traffic out to the lab network only) |
| Practice target | ep-10 (mini PC, Debian 13, no desktop) | [Provision ep-10](setup/provision-ep-10.md) | vela-setup.sh --targets --store gg|worstbuy|leftcoast, vela-check.sh (Juice Shop as the G&G Shop, WorstBuy or Left Coast Boardshop, and DVWA, lab port only) |
| Access point | ap-01 (MikroTik cAP ax) | [Provision ap-01](setup/provision-ap-01.md) | ap-setup.rsc, ap-check.rsc |
| Second switch | sw-01 (MikroTik hEX S; on rsw-01 ether8) | [Provision sw-01](setup/provision-sw-01.md) | sw-setup.rsc, sw-check.rsc |
| Branch router | rtr-02 (MikroTik hEX S; branch 10.44.10.0/24, links 10.44.254.0/30 and .4/30) | [Provision rtr-02](setup/provision-rtr-02.md) | rtr-setup.rsc, rtr-check.rsc |
| Ops workstation (team seat) | ops-01 (mini PC, Debian 13 with Xfce) | [Provision ops-01](setup/provision-ops-01.md) | vela-setup.sh, vela-check.sh (WinBox, Brave, Wireshark, network tools) |
| Router (split) | rtr-01 | *(to come with the Decouple and segment expansion)* | RouterOS scripts |

## 4. Builds and expansions

### Range builds

| Build | What it is | Devices | Guide |
|---|---|---|---|
| **Capitolium range** | Fastest start: one box runs the whole stack (a Capitolium build) in TEST mode | vela-01, adm-01 | [Build a Capitolium range](setup/capitolium-range.md) |
| **Reference range** | One job per box, LIVE on a closed lab network | ep-01, rsw-01, sen-N1, vela-01, adm-01 | [Build the reference range](setup/reference-range.md) |
| **Animus endpoint** | One computer watching itself, no network capture | ep-01, adm-01 | [Set up Animus on an endpoint](setup/animus-endpoint.md) |
| **Classroom Wi-Fi** *(draft)* | Student workstations join a lab Wi-Fi that reaches only Vela | + ap-01, sensor capture adapter | [Add classroom Wi-Fi to a range](setup/classroom-wifi.md) |

Expansions build on the reference range's gear.

### Expansions

| Expansion | New capability | Adds | Network gear |
|---|---|---|---|
| **Mirror port** | The sensor sees traffic between endpoints | ep-02 + rsw-01's mirror port (set by rsw-01's provisioning) | rsw-01 (RB5009UPr+S+IN) |
| **Wireless** | Wireless clients, and what a wired sensor can't see | ap-01 + a wireless endpoint | + ap-01 (cAP ax) |
| **Decouple and segment** | Router and switch as separate boxes; zones and firewall rules | rtr-01 (hEX S) + sw-01 (CRS326); VLANs for endpoints, servers, admin, guest/IoT | rtr-01 + sw-01 |
| Discovery *(proposed)* | Mapping a network you didn't build | sen-S1 (scanner/discovery); an unlabeled "mystery" layout | any |
| Deception *(proposed)* | Catching an intruder with bait | sen-H1 (honeypot) | any |
| RED vs BLUE *(proposed)* | Attack in the sandbox, detect, then tune (PURPLE) | sen-RT1 (RED tooling, sandbox only) | any |
| Two sites *(proposed)* | WAN links, site-to-site VPN, multi-site monitoring | a branch with its own router and sensor | second rtr-01-class router |
| Classroom scale *(proposed)* | Many teams, one Vela server (vela-01) | sen-N2 ... sen-N12, team views | 24-port sw-01 |
| Two-team range *(proposed)* | Two teams on opposing sides of one range, like a cyber defense competition: each team defends its own zone, range control watches both | Team zones, ep-01 to ep-10, ops workstations per team, one sensor per team, team views and a scoreboard on vela-01 | rtr-01 + sw-01 (VLANs) |

## 5. Builds in detail

### Capitolium range

A **Capitolium build** is the whole Vela stack on one box (a Pi or a mini
PC; called the Minerva build until parallax renamed it 2026-12-22). One Pi 5 (vela-01) runs sensor,
event store and dashboard together, in TEST mode, viewed from adm-01's
browser over a single lab cable. No network gear. Honest about being Vela
squeezed into one box.

### Reference range

```
ep-01 --+
sen-N1 -+-- [rsw-01] --- vela-01
adm-01 -+
```

An **Arx build**: a dedicated server (vela-01) collecting from a sensor on its
own box (name approved by parallax 2026-12-12). One endpoint, one sensor,
the server and the admin console on a closed router-and-switch. Proves the
whole pipeline, and shows the first limit: the sensor sees only traffic
sent to it.

### Animus endpoint

ep-01 (10.44.0.61) runs Vela in ANIMUS mode: the osquery host sensor plus
the "This machine" view, no network capture (SPEC section 3, ADR 0005).
adm-01 investigates over one lab cable. A practice script plants harmless,
labeled changes (account, scheduled job, service with a local-only port)
and removes them. No Docker.

### Mirror port

Adds ep-02 (port 6 in the reference layout, or any free port). The
question: can sen-N1 see ep-01 talking to ep-02? Not by default: the switch
sends that traffic only between their two ports. **Hardware port
mirroring** fixes it: the RB5009's switch chip (Marvell 88E6393X) copies a
port's traffic to the sensor's capture port, the industry-standard SPAN
method, per MikroTik's
[switch chip features](https://manual.mikrotik.com/docs/bridging-and-switching/switch-chip-features).
rsw-01's provisioning already mirrors ether6 to ether7 and keeps ether7
out of the bridge; sen-N1 captures on a USB Ethernet adapter there, so its
own port stays free for sending events to vela-01 (SPEC Q25).

### Wireless

Adds ap-01, a dedicated access point (MikroTik
[cAP ax](https://mikrotik.com/product/cap_ax); the hAP ax³ also works but
is itself a router-with-Wi-Fi), and a lab-owned wireless endpoint.
Wireless traffic reaches the wired sensor only where the access point
hands it to the switch; the access point's own logs add the rest. The
[classroom Wi-Fi](setup/classroom-wifi.md) build uses the same gear.

### Decouple and segment

Splits rsw-01's two jobs into two boxes: **rtr-01**, a MikroTik
[hEX S](https://mikrotik.com/product/hex_s), routes; **sw-01**, a MikroTik
[CRS326-24G-2S+IN](https://mikrotik.com/product/crs326_24g_2s_in)
(RouterOS, VLANs, hardware port mirroring, 24 ports to grow into
classroom scale), switches and mirrors. Then VLANs for endpoints, servers,
admin and guest/IoT, with firewall rules between them on rtr-01. Analysts
spot traffic that crosses zones and catch rule mistakes. The RB5009 can
stay as a second site's router.

### Proposed expansions

- **Discovery:** sen-S1 maps the lab (switch neighbor tables, a scoped
  scan). Run it on an unlabeled layout the admin builds: analysts start
  with an empty map. Rehearsal for [external networks](external-networks.md).
- **Deception:** sen-H1 runs a honeypot that looks like a real service;
  anything touching it is suspicious by definition.
- **RED vs BLUE:** sen-RT1 attacks targets inside the sandbox only
  (hard rule 2); BLUE detects, then PURPLE tunes rules for what was missed.
- **Two sites:** a branch (router, switch, sensor) linked to the main
  site by a cable acting as the WAN, optionally a VPN; branch sensors report
  to vela-01.
- **Classroom scale:** one sensor per team on a 24-port switch, team
  views on vela-01, the reference lab in
  [reference-lab.md](reference-lab.md).
- **Two-team range** (asked by parallax, 2026-12-14; design only, not
  built). Two teams work the same range at the same time, on opposing
  sides:

  | Zone | Network | Who and what |
  |---|---|---|
  | 0, management | 10.44.0.0/24 | adm-01 (range control: builds, starts, stops and scores the exercise), vela-01 (.10), the sensors' own ports. No team reaches it |
  | 1, Team A | 10.44.1.0/24 | ep-01 to ep-05 (10.44.1.61 to .65), Team A's ops workstations (ops-01, ops-02 at .91, .92) |
  | 2, Team B | 10.44.2.0/24 | ep-06 to ep-10 (10.44.2.66 to .70), Team B's ops workstations (ops-03, ops-04 at .93, .94) |

  Every device keeps its last number in its zone (section 2). rtr-01
  routes between the team zones only as the exercise's rules allow;
  sw-01 (CRS326) carries one VLAN per zone and mirrors each team's
  ports to its own sensor (sen-N1 for Team A, sen-N2 for Team B). One
  vela-01 stores both, with a team view per team (each team sees only its
  own zone) and a wall scoreboard for range control.

  Open before it is built: the exercise format (both teams defend, or one
  attacks; any attacking tooling stays inside the closed range, hard rule
  2, and needs the RED sandbox ADR); student roles and sign-in for team
  views; scoring; whether each team also gets its own analyst console or
  uses its ops workstations; gear (CRS326, hEX S, ten endpoints).

## 6. Pi memory per role

ADR 0001 sets sensors at **Pi 5 8 GB**. The sen-N1 benchmark on a 4 GB Pi
decides whether 4 GB stays the sensor standard (SPEC Q21).

| Pi 5 | Role, pending benchmarks |
|---|---|
| 8 GB | Any sensor (reference) |
| 4 GB | Sensor with a lighter tool set (to confirm), the Capitolium build |
| 4 GB | Endpoint (ep-NN), the reference (build once, reuse all year) |
| 2 GB | Not a lab role: too small for a sensor, and short of memory for the heavier services later labs run on endpoints |

## 7. Open items

- Build and expansion names (SPEC Q20).
- Mirror port: confirm the sensor's second capture port on real gear (SPEC Q25).
- A sensor-only build with no local dashboard (SPEC Q26).
- RouterOS scripts for rtr-01, sw-01 and ap-01 (SPEC Q13; rsw-01 done).
