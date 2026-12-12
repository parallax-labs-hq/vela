# Vela on a network that already exists

A guide for teachers whose school, club or partner already has a working
network (switches in wiring closets, many Wi-Fi access points, a firewall, an
IT team) and who want Vela to watch it, instead of building a separate lab
from scratch.

> **Status: plan.** Today's Vela (Phase 1) watches only a lab network it
> built itself. The features below (mapping, reading other gear's logs,
> scope checks) arrive in a later phase; the full design is in
> [external-networks.md](external-networks.md). This guide explains what you
> will need and who to talk to, so you can start the conversation with IT
> now.

## 1. The short answer

- **One computer is enough to start:** the class server, called arx by
  default (a spare PC with two network ports, see
  [reference-lab.md](reference-lab.md) section 4).
- **arx learns about the network three ways:** it maps it, it receives logs
  from the network's own gear, and it watches a copy of the traffic.
- **Raspberry Pis are optional add-ons,** not a requirement.
- **Nothing happens without written permission** from whoever owns the
  network.

## 2. Permission comes first

| You want to... | You need, in writing |
|---|---|
| Watch any network you don't own | The owner's permission naming the network, the dates and a contact person. Vela keeps that list in its scope file and refuses to touch anything outside it |
| Watch a school or district network | Permission from **district IT**. A principal alone is usually not enough. Never plug Vela into a school network without it |
| Watch it in class with students | Also an administrator's sign-off and the student agreement ([classroom-use.md](classroom-use.md)) |
| Run any attack tools on it | A signed **penetration-test authorization**: exact targets, dates and hours, allowed techniques, emergency contact. Vela calls a network with this the **Volenti** mark. Without it, attack tools stay in the sandbox |

Vela is **read-only** on someone else's network: it never changes a setting
on their switches, access points or firewall. Their IT team makes any change
(like turning on a mirror port), not Vela.

## 3. Why plugging into a wall jack isn't enough

A modern switch sends each port only the traffic meant for it, plus a little
broadcast chatter. Plug arx into an ordinary wall jack and it sees its own
traffic and almost nothing else. To see the network, Vela has to be **given**
the information, in the three ways below.

## 4. Three ways Vela learns about the network

### 4.1 Map it (what exists and how it's wired)

- **Ask the switches.** Switches keep tables of their neighbors (LLDP or
  CDP) and of which device is on which port. IT gives Vela a **read-only**
  SNMP login (SNMPv3 preferred) and Vela reads those tables to draw the real
  wiring: core switch, closet switches, access points, servers.
- **Ask the Wi-Fi controller.** Most schools manage their APs from one
  controller (Cisco, Aruba, Meraki, UniFi, MikroTik CAPsMAN and others). A
  read-only API key lists every AP and how many clients each has.
- **Scan, only if allowed.** A careful, slow Nmap scan of the approved
  addresses finds which devices are up and what they run. Many IT teams say
  no to scanning; the first two methods still work without it.

### 4.2 Hear from their gear (logs and flows)

IT points their equipment at arx. Nothing new to buy.

| Feed | Comes from | Tells you |
|---|---|---|
| Syslog | Switches, APs, firewall, servers | Logins, setting changes, ports going up or down, blocked connections |
| SNMP | Switches, APs, battery backups | Health, how busy each link is, errors |
| NetFlow, IPFIX or sFlow | Firewall, router, core switch | Who talked to whom and how much, without the content |
| DHCP and DNS logs | Their DHCP and DNS servers | Which device had which address, and what it looked up |

### 4.3 Watch the traffic (a copy of the packets)

- IT sets up a **mirror port** (also called a SPAN port) on a switch: the
  switch copies traffic from busy ports or links to one port you plug into.
  Some networks use a **network tap** instead, a small box that does the
  same thing in hardware.
- arx's **second network port** plugs into that mirror port. Its first port
  stays on a normal connection for management.
- Start at the **busiest choke point**, usually where the network meets the
  internet (the core switch or the firewall's inside link).

## 5. Where sensors go: one per mirror point, never one per machine

```
            internet
               |
           [firewall] ---- syslog, flows ----------------+
               |                                         |
         [core switch] == mirror port ==> arx port 2     |
          /         \                     arx port 1 <---+ (management, logs)
  [closet A switch]  [closet B switch] == mirror ==> Pi sensor (optional)
     |   |   |          |   |   |
   APs, PCs, printers   APs, PCs, printers
```

- A sensor watches **a link**, not a computer. One sensor on the core
  mirror sees everything that crosses the core.
- Traffic that stays inside one closet switch (two PCs in the same room
  talking to each other) never reaches the core. If that matters, add a
  sensor on that closet switch's mirror port. That's where a Pi fits.
- **You never put a sensor next to every machine.** For inside-the-machine
  detail, see section 6.
- **Wireless:** traffic between a laptop and its AP is in the air. Vela sees
  it where the AP hands it to the switch, plus the controller's logs.
- **Pi limits:** a Raspberry Pi 5 has one 1-gigabit port and handles a quiet
  closet link well. A busy core link needs arx or another x86 PC as the
  sensor. The Phase 1 benchmarks will give the real numbers.

## 6. Inside the machines (optional, software only)

Network sensors can't see which program on a laptop opened a connection. For
that, a small **host agent** runs on the computer itself: osquery, the Wazuh
agent, or Sysmon on Windows. It's software, not hardware, and it's the same
idea as Vela's planned Animus mode.

- Install agents only on machines the owner approved, usually a few servers
  or lab PCs, never staff or student personal devices without consent.
- An agent uses roughly 50–150 MB of memory on the machine it watches.

## 7. Where Raspberry Pis fit (optional)

| Use | Why |
|---|---|
| Extra sensors in wiring closets | Cheap and small; good for links up to a few hundred megabits |
| Student stations | Each Pi is a full mini-SOC with its own TEST sandbox ([reference-lab.md](reference-lab.md)) |
| Not needed | To start. arx alone covers mapping, logs and the core mirror |

## 8. What to ask IT (checklist)

- [ ] Written permission: scope (which networks), dates, contact person
- [ ] A switch port for arx's management connection
- [ ] A mirror (SPAN) port on the core switch, or a tap, for arx's second port
- [ ] Read-only SNMP access (SNMPv3) to switches and APs
- [ ] A read-only API key for the Wi-Fi controller
- [ ] Syslog from switches, APs and the firewall sent to arx
- [ ] NetFlow, IPFIX or sFlow from the firewall or core switch sent to arx
- [ ] Whether a slow, scoped Nmap scan is allowed, and when
- [ ] How long data may be kept, and who gets the report
- [ ] For any attack exercise: a separate signed pen-test authorization (the Volenti mark)

## 9. Order to set it up

1. Get the written permission (section 2) and agree on the scope.
2. Build arx ([phase-1-bring-up.md](runbooks/phase-1-bring-up.md) covers
   the install).
3. Connect arx's management port; load the scope file.
4. Turn on the map: SNMP and controller access, then a scan if allowed.
5. Have IT point syslog and flows at arx.
6. Have IT set up the mirror port; connect arx's second port.
7. Optional: Pi sensors in closets, host agents on approved machines.
8. Watch, triage and write up findings in Vela's views and cases.

## 10. What Vela will never do on someone else's network

- Change a setting on their equipment.
- Run attack tools without the Volenti mark, or outside the listed targets
  and window.
- Keep data past the agreed dates, or put any of it in a repo, a slide or a
  screenshot.

## Official links

- Nmap: https://nmap.org/download
- Netdisco (switch and neighbor mapping): https://netdisco.org/
- LibreNMS (SNMP monitoring and mapping): https://docs.librenms.org/Installation/Install-LibreNMS/
- GoFlow2 (NetFlow, IPFIX and sFlow collector): https://github.com/netsampler/goflow2
- Vector syslog input: https://vector.dev/docs/reference/configuration/sources/syslog/
- osquery: https://osquery.io/downloads
- Wazuh agent: https://documentation.wazuh.com/current/installation-guide/index.html
- Sysmon: https://learn.microsoft.com/en-us/sysinternals/downloads/sysmon
- MikroTik documentation (CAPsMAN, port mirroring): https://help.mikrotik.com/docs/
