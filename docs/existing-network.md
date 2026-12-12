# Admin Guide: Vela on an existing network

For Vela administrators deploying onto an established production network
(core and access switches, multiple wireless access points, a perimeter
firewall, an IT operations team) rather than a dedicated lab Vela built
itself.

> **Status: planned capability.** The current release (Phase 1) monitors
> only a lab network Vela provisioned. Discovery, third-party log intake and
> scope enforcement ship in a later phase; the technical design is in
> [external-networks.md](external-networks.md). Use this guide now to scope
> the engagement and prepare requests to the network owner.

## 1. Summary

- **Minimum deployment: one server.** The Vela server (default name arx), a
  workstation-class PC with two network interfaces
  ([reference-lab.md](reference-lab.md) section 4).
- **Three data sources:** discovery (asset inventory and topology),
  telemetry from the owner's infrastructure (logs and flows), and packet
  visibility through a mirror port or tap.
- **Raspberry Pi sensors are optional** and added only where coverage needs
  them.
- **No activity without written authorization** from the network owner.

## 2. Authorization and scope

Every engagement starts with documented authorization, exactly as in a
commercial security engagement.

| Activity | Required authorization (written) |
|---|---|
| Monitoring any network the organization does not own | Owner's authorization naming the in-scope networks, the engagement dates and a point of contact. The scope is loaded into Vela's scope file; Vela refuses any action outside it |
| Monitoring a school or district network | Authorization from **district IT** (the network owner). Building-level approval alone is not sufficient |
| Monitoring in a training program with participants | Additionally, administrator sign-off and the acceptable-use agreement ([classroom-use.md](classroom-use.md)) |
| Any offensive testing (RED tooling) | A signed **penetration-test authorization** (rules of engagement): exact targets, testing windows, permitted and prohibited techniques, emergency contact. Vela records this as the **Volenti** mark. Without it, RED tooling remains confined to the sandbox |

**Read-only posture.** Vela never modifies configuration on the owner's
infrastructure. Any change (for example, enabling a SPAN session) is
performed by the owner's network team under their own change management.

## 3. Why an access port is not sufficient

Switched networks forward unicast traffic only to the destination port. A
server connected to a standard access port sees its own traffic and
broadcast traffic, not the network's. Visibility must be provisioned
deliberately through the three methods below.

## 4. Data sources

### 4.1 Discovery: asset inventory and topology

- **Switch neighbor and forwarding tables.** With **read-only SNMP**
  credentials (SNMPv3 recommended), Vela reads LLDP/CDP neighbor data and
  MAC address tables to build the physical topology: core, distribution and
  access switches, access points and servers.
- **Wireless controller.** A **read-only API credential** for the WLAN
  controller (Cisco, Aruba, Meraki, UniFi, MikroTik CAPsMAN and others)
  enumerates access points and client counts.
- **Active scanning (only if authorized).** A rate-limited Nmap scan of
  in-scope address ranges identifies live hosts and exposed services. Many
  owners decline active scanning; the passive methods above still produce a
  usable inventory.

### 4.2 Infrastructure telemetry

The owner's network team configures their devices to export to the Vela
server. No additional hardware is required.

| Source | Exported by | Provides |
|---|---|---|
| Syslog | Switches, APs, firewall, servers | Authentication events, configuration changes, interface state, policy denies |
| SNMP | Switches, APs, UPS | Device health, interface utilization, error counters |
| NetFlow / IPFIX / sFlow | Firewall, router, core switch | Conversation metadata (who, when, how much) without payload |
| DHCP and DNS logs | DHCP and DNS servers | Address-to-device mapping, name resolution history |

### 4.3 Packet visibility

- The owner's network team configures a **SPAN (mirror) session** on a
  switch, copying selected ports or VLANs to a destination port, or installs
  a **network TAP**.
- The Vela server's **second interface** connects to the SPAN destination
  as a receive-only capture interface. The first interface carries
  management and telemetry.
- Prioritize the **highest-value choke point**, typically the core switch
  uplink or the firewall's inside interface.

## 5. Sensor placement: one per monitoring point, not per endpoint

```
            internet
               |
           [firewall] ---- syslog, flows ----------------+
               |                                         |
         [core switch] == SPAN ==> Vela server NIC 2     |
          /         \              Vela server NIC 1 <---+ (management, telemetry)
  [IDF A switch]  [IDF B switch] == SPAN ==> Pi sensor (optional)
     |   |   |       |   |   |
   APs, endpoints    APs, endpoints
```

- A sensor monitors **a link**, not a host. A sensor on the core SPAN sees
  all traffic that traverses the core.
- East-west traffic confined to one access switch (IDF/wiring closet) does
  not reach the core. Where that traffic is in scope, add a sensor on that
  switch's SPAN port; this is the role for a Raspberry Pi sensor.
- **Sensors are never deployed per endpoint.** Endpoint-level visibility
  comes from host agents (section 6).
- **Wireless:** client-to-AP traffic is visible only after the AP bridges
  it to the wired network, supplemented by controller logs.
- **Capacity:** a Raspberry Pi 5 has a single 1 GbE interface and suits
  low-to-moderate utilization access links. High-utilization core links
  require the Vela server or a dedicated x86 sensor. Phase 1 benchmarks will
  establish supported throughput.

## 6. Endpoint visibility (optional, software only)

Network sensors cannot attribute traffic to a process. Where endpoint
telemetry is in scope, deploy a **host agent**: osquery, the Wazuh agent, or
Sysmon on Windows. This is the same model as Vela's planned Animus mode.

- Deploy only to endpoints the owner has authorized, typically servers and
  managed lab systems. Personal devices require the user's consent.
- Footprint: approximately 50–150 MB RAM per endpoint.

## 7. Raspberry Pi sensors and stations (optional)

| Role | Rationale |
|---|---|
| Distributed sensors on IDF SPAN ports | Low cost, small footprint; appropriate for links up to a few hundred Mbps |
| Analyst workstations | Each Pi is a self-contained SOC station with an isolated TEST sandbox ([reference-lab.md](reference-lab.md)) |
| Not required | For initial deployment; the Vela server alone covers discovery, telemetry and the core SPAN |

## 8. Request checklist for the network owner

- [ ] Written authorization: in-scope networks, engagement dates, point of contact
- [ ] One access port for the Vela server's management interface
- [ ] A SPAN session on the core switch (or a TAP) for the capture interface
- [ ] Read-only SNMP credentials (SNMPv3) for switches and APs
- [ ] Read-only API credentials for the wireless controller
- [ ] Syslog export from switches, APs and the firewall to the Vela server
- [ ] NetFlow, IPFIX or sFlow export from the firewall or core switch
- [ ] Decision on active scanning: permitted ranges and maintenance window
- [ ] Data retention period and report recipients
- [ ] For offensive testing: a separate signed penetration-test authorization (Volenti)

## 9. Deployment sequence

1. Obtain written authorization and agree the scope (section 2).
2. Build the Vela server ([phase-1-bring-up.md](runbooks/phase-1-bring-up.md)
   covers installation).
3. Connect the management interface; load the scope file.
4. Enable discovery: SNMP and controller access, then scanning if authorized.
5. Owner enables syslog and flow export to the Vela server.
6. Owner configures the SPAN session; connect the capture interface.
7. Optional: Pi sensors on IDF SPAN ports, host agents on authorized endpoints.
8. Operate: monitor, triage and document findings in Vela's views and cases.

## 10. Operating constraints

- No configuration changes to the owner's infrastructure.
- No offensive activity without the Volenti mark, and never outside the
  listed targets and testing window.
- Data is retained only for the agreed period and never placed in a
  repository, presentation or screenshot.

## Official links

- Nmap: https://nmap.org/download
- Netdisco (switch and neighbor discovery): https://netdisco.org/
- LibreNMS (SNMP monitoring and mapping): https://docs.librenms.org/Installation/Install-LibreNMS/
- GoFlow2 (NetFlow, IPFIX and sFlow collector): https://github.com/netsampler/goflow2
- Vector syslog source: https://vector.dev/docs/reference/configuration/sources/syslog/
- osquery: https://osquery.io/downloads
- Wazuh agent: https://documentation.wazuh.com/current/installation-guide/index.html
- Sysmon: https://learn.microsoft.com/en-us/sysinternals/downloads/sysmon
- MikroTik documentation (CAPsMAN, port mirroring): https://help.mikrotik.com/docs/
