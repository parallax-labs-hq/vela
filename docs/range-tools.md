# Range tools: vela-zone, vela-fault, rsw-fault and range plays

The range tools set up a lab the same way every class and put the range
back afterwards. An administrator runs them; students run the commands a
student lab tells them to and nothing else. Every tool stays inside the hard
rules: nothing leaves the closed lab network, and the red-team guard on
sen-RT still lets that workstation reach only `10.44.0.0/16`.

> **First run.** These tools are written but have **not yet run on lab gear**
> (2026-12-15). Where a result differs from what a guide says, report it so
> the guide is corrected; do not work around it.

The commands are installed by `vela-setup` for the roles that use them:

| Command | On | What it does |
|---|---|---|
| `vela-zone` | every provisioned device | Moves the device into a lab zone (a VLAN subnet) and back to zone 0 |
| `vela-fault` | endpoints (ep-01 … ep-29) | Plants and clears named, harmless faults for troubleshooting labs |
| `vela-play` | endpoints and sen-RT | Runs range plays: setup steps on an endpoint, scope-checked red-team steps on sen-RT |
| `rsw-fault.rsc` | rsw-01, sw-01, ap-01 | A RouterOS script that plants and clears router and access-point faults |
| `vela-race` | endpoints and the ops seat | The key-length race: brute-forces toy keys and factors tiny RSA moduli, with timings (cyb-p12) |
| `vela-mail` | vela-01 | A local-only practice inbox for the phishing lab (cyb-p02); the unit `vela-mail`, web inbox on port 8025 |
| `vela-door` | the endpoint with the sensor kit (ep-03) | A door-contact and motion sensor service that sends events to vela-01 (cyb-p04); the unit `vela-door` |

---

## vela-zone: move a device into a lab zone

A device keeps its **last number** in every zone
([range builds](range-builds.md) section 2): ep-01 is `10.44.0.61` at home
(zone 0) and `10.44.4.61` in zone 4. Zone *Z* is the subnet `10.44.Z.0/24`,
gateway `10.44.Z.1` by default. `vela-zone` sets this device's address and
gateway; building the matching VLAN on rsw-01 or sw-01 is the lab's own job.

    sudo vela-zone 4            move into zone 4 (10.44.4.<its number>, gateway 10.44.4.1)
    sudo vela-zone 0            back home (zone 0 address, no gateway)
    vela-zone                   show the zone it is in now

Options:

| Option | Fill in | What it does |
|---|---|---|
| `--gateway` | `10.44.30.5` | The zone's router, when it is not `.1`. Must be in the same zone |
| `--profile` | `vela-lab` | The NetworkManager profile to change. A Wi-Fi endpoint names its Wi-Fi profile; the wired lab port is the default |
| `--dry-run` | on or off | Print what would change and change nothing |

`vela-zone` only ever sets an address in `10.44.0.0/16`, and zone 0 never gets
a gateway. `vela-check` reads the move: while a device is in a zone it reports
the zone address and gateway as the expected ones, and reminds you to run
`sudo vela-zone 0` after the lab.

---

## vela-fault: plant and clear endpoint faults

For troubleshooting labs. Each planted thing is labelled `vela-lab` so it is
never mistaken for a real problem, and `clear` puts exactly it back. Which
faults each team gets is in the instructor packet.

    vela-fault list                           every fault and what students see
    sudo vela-fault plant busy-cpu slow-link  plant one or more
    sudo vela-fault plant exposed             Lab 2's "exposed" services
    sudo vela-fault status                    what is planted now
    sudo vela-fault clear slow-link           clear one
    sudo vela-fault clear all                 clear everything this tool planted
    sudo vela-fault reset-firewall            remove the host firewall table students made

| Fault | Layer | What students see |
|---|---|---|
| `busy-cpu` | device | One process near 100 % CPU; load average climbs |
| `memory-hog` | device | Available memory low; swapping; everything sluggish |
| `full-disk` | device | Root disk 95 %+ full; a large file in `/var/log` |
| `slow-link` | link | Lab port forced to 10 Mb/s; ping normal, transfers ~100× slower |
| `exposed` | service | Three labelled practice services on TCP 8000, 2323 and 5000 |
| `wrong-mask` | address | A `/28` mask: reaches some lab devices but not others |
| `duplicate-address` | address | This device copies another's address (`--as`) |
| `dhcp-no-answer` | address | Switched to DHCP; with no server answering, a `169.254` address (labs also use it just to put an endpoint on DHCP) |
| `wrong-gateway` | address | Gateway set to `.254` in its own network, which nothing answers: its own network works, other networks fail |

Options for `plant`:

| Option | Fill in | What it does |
|---|---|---|
| `--as` | `10.44.0.61` | `duplicate-address`: the address to copy (required for that fault) |
| `--gateway` | `10.44.1.254` | `wrong-gateway`: the wrong router address (default `.254` in the device's own network) |
| `--profile` | `vela-lab` | Address faults: the NetworkManager profile (default the wired lab port) |
| `--auto-clear` | `90` | Clear everything by itself after this many minutes (a safety net before an address fault that will cut your ssh) |

Option for `reset-firewall`:

| Option | Fill in | What it does |
|---|---|---|
| `--table` | `lab_host` | The nftables table the students created. Tables named `vela_…` are Vela's own and are never removed |

Address faults take effect three seconds after the command returns, so your
ssh session sees the result printed before the connection changes. Only one
address fault at a time per device.

---

## rsw-fault: router and access-point faults

A RouterOS script for rsw-01, sw-01 and ap-01. Upload
[`scripts/routeros/rsw-fault.rsc`](../scripts/routeros/rsw-fault.rsc) once in
WinBox (Files). Then in New Terminal, choose the fault and import:

    :global velaFault "port-off"; :global velaFaultPort "ether4"
    /import file-name=rsw-fault.rsc

Clear it with the same line plus the action:

    :global velaFault "port-off"; :global velaFaultPort "ether4"; :global velaFaultAction "clear"
    /import file-name=rsw-fault.rsc

List the faults:

    :global velaFault "list"
    /import file-name=rsw-fault.rsc

| Fault | Device | What it changes |
|---|---|---|
| `port-off` | rsw-01, sw-01 | Switches one Ethernet port off (`velaFaultPort`, default `ether4`). Never `ether1` (internet, stays empty) or `ether2` (adm-01, range control) |
| `dhcp-off` | rsw-01 | Switches the lab DHCP server off (pairs with `vela-fault dhcp-no-answer` on an endpoint) |
| `wifi-off` | ap-01 | Switches the Wi-Fi interface `wifi1` off |

What changed is printed on your terminal and **not** recorded on the device:
in a troubleshooting lab students have full access, so a note on the box would
give the fault away. The undo line is printed with each fault; restoring the
device's saved settings undoes everything at once.

---

## Range plays (vela-play)

A range play is a named, pre-scoped set of steps a lab runs the same way every
class. There are two kinds:

- **setup plays** run on an endpoint: they create made-up accounts and
  practice services (`accounts`, `clinic-server`, `drop-server`,
  `office-traffic`). No attack.
- **red-team plays** run on sen-RT1 / sen-RT2: the scan, guess, on-path and
  campaign steps a detection lab needs.

    vela-play list                    the plays installed on this device
    sudo vela-play scope cyb-p05       load a lab's scope on sen-RT; on an
                                      endpoint it only names the lab, so
                                      setup plays find that lab's files
    vela-play scope                   show the loaded scope
    sudo vela-play scope off          unload it
    sudo vela-play <name> --start     run a play (each play lists its actions)
    vela-play <name> --help           what a play does, its labs and actions
    sudo vela-play install FILE       add the instructor play pack
    vela-play log                     the last runs on this device

### The scope, and what runs before a packet is sent

A **scope** is the lab's target list, `/etc/vela/scope.txt`, one address or
network per line, all inside `10.44.0.0/16`. Load it on sen-RT1 with
`sudo vela-play scope <lab>`. A red-team play refuses to run unless **all** of
these hold, and stops with a `STOP:` line otherwise:

1. it is running on sen-RT1 / sen-RT2;
2. the red-team guard (`vela-rt-guard`) is on;
3. a scope is loaded and the play belongs to that lab;
4. every target it would touch is in the scope;
5. every target is inside `10.44.0.0/16` — never an outside network, whatever
   a scope file says (hard rule 2: not even a Volenti-marked network is ever a
   play target); and
6. every target routes out of the lab port.

Every run is written to `/var/log/vela/plays.log` and the system journal, so
the red-team steps are the same, logged, and bounded every class.

The `flood` play (MAC flood and Smurf bursts for cyb-p05, MAC flood for
net-p08) adds its own fence: 20-second bursts at a fixed low rate, a hard stop
at 25 seconds, and an "is the main lab here?" probe on the lab port before
every burst. If rsw-01 or vela-01 answers (10.44.0.1 or 10.44.0.10; 10.44.0.101 or 10.44.0.110 on a px demo cart), it stops: the tank must be
cabled to nothing else.

### Installing the plays

The setup plays, the **red-team plays** (`guess-ssh`, `port-scan`,
`scan-versions`, `arp-path`, `rogue-dhcp`, `noisy-guest`, `auto-campaign`,
`flood`) and
the scope files all ship with Vela. parallax decided (2026-12-15) the range
pack is **public; only keys stay private** — made-up passwords, answer notes
and scoring keys live in the private instructor `data/` and are never committed
here. An instructor **pack** adds that `data/` (and any project-specific
plays); install it with:

    sudo vela-play install vela-plays.tar.gz

The pack is a `.tar.gz` with `plays/`, `scopes/` and `data/`; installing it
fills `/var/lib/vela/plays`, which `vela-play` reads before the built-in
plays, and every play (built-in or not) reads its key files from the pack's
`data/` folder. Instructors download it from the instructor site's **Range
play pack** page (sign-in only). Install it on sen-RT1 and on each endpoint a
setup play runs on. The format of a `.play` file is in
[scripts/range/README.md](../scripts/range/README.md).

### Which play each lab uses

From each play's `# labs:` line (2026-12-20). Red-team plays refuse to run
under any other lab's scope; setup plays list their labs for reference.

| Play | Runs on | Labs |
|---|---|---|
| accounts | endpoint | cyb-p02, cyb-p10, cyb-p11 |
| clinic-server | endpoint | cyb-p05, cyb-p06, cyb-p07 |
| drop-server | endpoint | cyb-p13 |
| file-server | endpoint | cyb-p15 |
| https-door | endpoint | cyb-p02, cyb-p13 |
| legacy-app | endpoint | cyb-p09 |
| lost-laptop | endpoint | cyb-p12 |
| office-traffic | endpoint | cyb-p05, cyb-p07, cyb-p08, cyb-p11 |
| research-lab34 | endpoint | cyb-p12 |
| soft-host | endpoint | cyb-p09 |
| store-reset | endpoint | cyb-p14 |
| tractor | endpoint | cyb-p08, cyb-p11 |
| arp-path | sen-RT | cyb-p05 |
| auto-campaign | sen-RT | cyb-p01 |
| fake-cert | sen-RT | cyb-p13 |
| flood | sen-RT | cyb-p05, net-p08 |
| guess-ssh | sen-RT | cyb-p02, cyb-p10, cyb-p11, net-p03, net-p12 |
| noisy-guest | sen-RT | cyb-p06 |
| port-scan | sen-RT | cyb-p09, net-p03, net-p12 |
| quiet-three | sen-RT | cyb-p11 |
| rogue-dhcp | sen-RT | cyb-p05 |
| scan-versions | sen-RT | cyb-p09 |

Each campaign guide's "Range setup" section and the instructor packet give
the exact lines.
