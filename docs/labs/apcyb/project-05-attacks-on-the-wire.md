# Project 5: Attacks on the wire

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Built from the single-topic labs listed below, now archived as
> review material. Tools marked *(to build)* don't exist yet; see
> [Tools to build](README.md#tools-to-build).

Left Coast Boardshop's office network at its Foundry headquarters in [Kestrel Bay](../kestrel-bay.md) trusts everything that talks on it. The shop has hired Seawall Security, the firm you work for, to show what that trust could cost. Over two weeks the red cell scans the network the way an attacker would, steps into the path with ARP poisoning, hands out wrong answers with a rogue DHCP and DNS server, and floods a switch in an isolated tank. The blue cell catches each attack in Vela and turns on the network control that stops it.

> **Device names.** Every Vela device is named for its role, such as ep-04, and
> this guide uses only those names. Running a second set of devices on the same
> network as a class? Put **px-** in front of the name and add 100 to the
> address: px-ep-04 is 10.44.0.164. In a zone the last number stays
> the same: 10.44.40.164.

| | |
|---|---|
| Unit | 3 |
| Days | 9 (about 450 minutes) |
| Mode | LIVE |
| Team | Red cell (2, runs every attack from sen-RT1), blue cell (3 to 4, Vela and the network gear), scribe; swap halfway |
| Devices | vela-01, sen-N1, sen-RT1, ep-10, ep-02, rsw-01, sw-01, ep-01, sw-02, ep-04, ep-05, srv-01, analyst seats |
| Missions | A. Scan before they do (2 days); B. On the path (2 days); C. Wrong answers (2 days); D. Flood tank (3 days) |

> **Authorization, isolation, consent.** Every mission below states its
> own rules. They all come down to one: attacks run only from sen-RT1,
> only against the lab targets in the loaded scope
> (sudo vela-play scope cyb-p05), on the closed lab network,
> with a supervising adult in the room. Every person and record is made up.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- When your laptop joins a network, how does it learn where to send traffic? Who does it trust to tell it?
- Why would an attacker look before they attack?

## Mission questions

Your team must be able to answer these by the end of the campaign. Keep
them in view while you work: each mission adds evidence.

1. How do scanning, ARP poisoning, rogue DHCP and DNS, and flooding each abuse something the network trusts?
2. What does each attack look like in Vela and on the network gear?
3. Which switch and router controls stop each attack, and what do they cost?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../range-builds.md) before each mission.
A **supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../classroom-use.md)).

### For Mission A: Scan before they do

| Item | Ready when |
|---|---|
| Range | Every listed device ends vela-check in **READY**; Vela in **LIVE** mode |
| Scope file | Loaded on sen-RT1 with sudo vela-play scope cyb-p05 (it lists 10.44.0.70, 10.44.0.62, 10.44.0.61 and the tank and lands in /etc/vela/scope.txt) |
| Records server stand-in | On ep-02, range play **clinic-server** starts a plain HTTP file listing of made-up "records" on port 8000 (no real data) |
| Scanner seat | sen-RT1 signed in as **parallax**; a terminal open in /srv/redteam/lab13 |
| Paperwork | LIVE sign-off and lab agreements on file |

### For Mission B: On the path

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Background traffic | Range play **office-traffic** on ep-01 fetches a made-up file from ep-02 over plain HTTP (port 8000) every 30 seconds, and signs in to it once a minute |
| Red team | Range play **arp-path** ready on sen-RT1, aimed at 10.44.0.61 and 10.44.0.62 only |
| Students on ep-01 | A **student** account on ep-01 that can read its ARP table (ip neigh needs no sudo) |
| Paperwork | LIVE sign-off and lab agreements on file |

### For Mission C: Wrong answers

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Lab DNS ([srv-01](../../setup/provision-srv-01.md), draft; switched on for this lab with [Hand out lab DNS for a lab](../../setup/provision-srv-01.md#hand-out-lab-dns-for-a-lab)) | srv-01 (10.44.0.11, the lab services server) answers lab names (leftcoastboardshop.example → 10.44.0.70) on port 53 for the lab network only, and rsw-01's DHCP hands it out as the DNS server. A small range can run the same service on vela-01 instead |
| ep-02 | Set to DHCP for this mission, so it asks for its settings: on ep-02, **sudo vela-fault plant dhcp-no-answer** (it switches the lab profile to automatic; rsw-01's DHCP still answers until the rogue one wins) |
| Red cell | Range play **rogue-dhcp** ready on sen-RT1: answers ep-02's DHCP requests faster than rsw-01, naming sen-RT1 as the DNS server, and answers leftcoastboardshop.example with sen-RT1's own address |
| Baseline | sw-01's configuration saved as **baseline-lab15** |

### For Mission D: Flood tank

| Item | Ready when |
|---|---|
| The tank *(to build)* | sw-02 (a small switch kept only for this tank, set up once at 10.44.40.2 with the steps below) with ep-04 (10.44.40.64) on port 1, ep-05 (10.44.40.65) on port 2 and sen-RT1 (10.44.40.48 for this mission) on port 3; port 5 mirrors ports 1 to 3 to sen-N1's capture port. **No other cable** to the main lab. ep-04, ep-05 and sen-RT1 each join the tank's network with **sudo vela-zone 40** |
| Red | Range play **flood** on sen-RT1: **mac** (random source MACs at a fixed, low rate for 20 seconds) and **smurf** (pings to the tank's broadcast address with ep-04's address as the source, 20 seconds) |
| Amplifier | ep-05 answers broadcast pings, which Debian ignores by default: on ep-05, **sysctl net.ipv4.icmp_echo_ignore_broadcasts** (write down the value, usually 1), then **sudo sysctl -w net.ipv4.icmp_echo_ignore_broadcasts=0**. Without this the smurf burst has nothing to amplify |
| Baseline | sw-02's configuration saved as **baseline-lab16** (last step below) |

#### Set up sw-02 once (SwOS web page)

We use a MikroTik CSS106-5G-1S (also sold as RB260GS). It runs SwOS, which
is set up from a web page, not from WinBox or a script. Any small managed
switch with a host table, port mirroring and port lock works.
SwOS manual: [CSS106 (RB260) series](https://help.mikrotik.com/docs/spaces/SWOS/pages/76414986/CSS106+RB260+series+Manual).

1. **Reach the switch.** Plug ep-04 into port 1. On ep-04, add a second
   address for this step only:

   ```
   sudo ip addr add 192.168.88.10/24 dev eth0
   ```

   Open http://192.168.88.1 in ep-04's browser. User name **admin**,
   password empty.
2. **System tab.** Set each field, then click **Apply All**:

   | Field | Value |
   |---|---|
   | Address Acquisition | static |
   | Static IP Address | 10.44.40.2 |
   | Identity | sw-02 |
   | Allow From | 10.44.40.0/24 |
   | Allow From Ports | all ports ticked |
   | Allow From VLAN | empty |
   | Watchdog | ticked |
   | Independent VLAN Lookup | not ticked |
   | IGMP Snooping | not ticked |
   | Mikrotik Discovery Protocol | ticked |

   Click **Change Password** and set the lab admin password the range
   admin keeps for network gear.
3. **Reconnect.** On ep-04, remove the extra address
   (sudo ip addr del 192.168.88.10/24 dev eth0) and open http://10.44.40.2.
4. **Link tab.** Set each port's **Name**, then **Apply All**:
   Port1 **ep-04**, Port2 **ep-05**, Port3 **sen-RT1**, Port4 **spare**,
   Port5 **to-sen-N1**.
5. **Forwarding tab.** Set these, then **Apply All**:

   | Field | Port1 | Port2 | Port3 | Port4 | Port5 |
   |---|---|---|---|---|---|
   | Port Lock | off | off | off | off | off |
   | Lock On First | off | off | off | off | off |
   | Mirror Ingress | on | on | on | off | off |
   | Mirror Egress | on | on | on | off | off |

   Set **Mirror To** (one setting for the whole switch) to **Port5**.

6. **Save the baseline.** System tab, **Save Backup**. Keep the
   downloaded file as **baseline-lab16** with the range admin's backups.

## What you learn

### Mission A: Scan before they do

- A **vulnerability scan** finds open ports, the services behind them and
  their versions; that is the same reconnaissance an attacker does, with
  permission.
- Raw findings become **risk**: how bad if exploited, how easy to
  exploit, and whether attackers already exploit it in the wild.
- Scans are **loud**: a monitored network sees them, which is why
  attackers slow down and defenders watch.

### Mission B: On the path

- **ARP** turns an IP address into a hardware (MAC) address on the local
  network, and it believes whatever answer arrives, which is why it can
  be poisoned.
- An on-path attacker sees, and can change, everything that is not
  **encrypted**.
- The evidence: **one MAC address claiming two IP addresses**, a flood of
  unrequested ARP replies, and a gateway or server whose MAC suddenly
  changed.

### Mission C: Wrong answers

- **DHCP** hands out address, gateway and DNS server; any device can
  answer, and the first answer usually wins.
- **DNS poisoning** gives a wrong address for a name, sending the victim
  to the attacker's server.
- **Evidence**: two DHCP servers offering, a DNS server that isn't the
  real one, a name resolving to an unexpected address.
- **DHCP snooping** lets DHCP offers in only from trusted switch ports.

### Mission D: Flood tank

- A switch learns **which MAC is on which port** in a table; when the
  table is full, it **floods** frames to every port, so others can read
  them.
- A **Smurf** attack sends pings to a broadcast address with a forged
  source, so every device replies to the victim; a **DDoS** uses many
  devices to overwhelm one.
- Evidence: a host table filling with addresses nobody owns, a surge of
  ICMP replies toward one address, an event-rate spike.
- Limits: **port security** (a maximum number of addresses per port),
  **storm control**, not answering pings to broadcast.

## Objectives this campaign meets

Kept in [labs.json](../labs.json): AP Cybersecurity 3.1, 3.1.A, 3.1.B, 3.1.C, 3.2.A, 3.3.B, 3.5.A, 3.5.E, skill 3.D; Security+ 2.3, 2.4, 2.5, 4.3, 4.4; Network+ 4.2, 4.3.

## Mission A: Scan before they do (2 days)

**Harbor Point Clinic** (a made-up clinic) runs a public web portal for
appointments and bills and an internal file server for patient records.
Before it buys new firewalls, it hires Seawall Security for an
**authorized vulnerability assessment**. Students scan the clinic's lab
stand-ins from sen-RT1, turn raw scan output into rated risks, and, in
the same period, sit on the other side and watch their classmates' scans
arrive in Vela. Allow two class periods (about 100 minutes).

Leans on College Board Scenario 3A, Protecting Patient Medical Data (the
assessment before the design).

**Roles for this mission:** Pairs; each pair takes one turn as **scanners** at sen-RT1 and one as **watchers** in Vela.

> **Authorization, isolation, consent.** The clinic's written scope for
> this mission is the scope file on sen-RT1: **10.44.0.70 and 10.44.0.62
> only**, today, during class. Scanning anything else, on any network,
> breaks the lab agreement and, outside a lab, the law. The clinic, its
> patients and its records are made up.

### Part A: Scope and plan (10 minutes)

1. **Read the scope.** On sen-RT1:

   ```
   cat /etc/vela/scope.txt
   ```

   Write the two addresses and what each stands for at the clinic.
2. **Plan three scans** and predict, before you run them, what each will
   show: which hosts are up, which ports are open, which versions run.

### Part B: Scan (scanners, 25 minutes)

Official manual: [Nmap reference guide](https://nmap.org/book/man.html).

3. **Which hosts are up?**

   ```
   nmap -sn -iL /etc/vela/scope.txt
   ```

4. **Which ports are open?**

   ```
   sudo nmap -sS --top-ports 1000 -iL /etc/vela/scope.txt -oN ports.txt
   ```

5. **What runs on them?**

   ```
   sudo nmap -sV -p PORTS -iL /etc/vela/scope.txt -oN versions.txt
   ```

   Replace PORTS with the open ports from step 4, separated by commas.

   **You should see:** a table per host of port, state, service and
   version.

### Part C: Watch (watchers, during the other pair's scans)

6. **Open Vela** at http://10.44.0.10:8040.
7. **Catch each scan.** For each of the scanners' three steps, record the
   alert and the time it arrived:

   **You should see:** **VELA Ping sweep** for step 3 and **VELA Port
   scan: many ports probed in a short time** for step 4; step 5 may raise
   fewer alerts. Note which step was quietest and why.
8. **Swap roles** and repeat Parts B and C.

### Part D: From findings to risk (40 minutes)

9. **List every finding:** host, port, service, version, and what the
   service exposes (for example, a web page that lists files to anyone,
   or a database port open to the network).
10. **Look up the versions.** In Vela, open the Lookups panel and search
    each product and version.

    **You should see:** matching CVE records (if any), whether CISA lists
    them as **known exploited**, and an EPSS score (how likely
    exploitation is in the next 30 days).
11. **Rate each finding:**

    | Finding | Impact if exploited (high, moderate, low) | How hard to exploit | Known exploited? | Overall risk | Recommended fix |
    |---|---|---|---|---|---|

12. **Write the assessment summary** for the clinic's manager (half a
    page): the top three risks, why patient data raises the stakes
    (health records are regulated data), and the fix for each.

### Evidence from Mission A

- ports.txt and versions.txt (lab output only; stays on sen-RT1's lab
  folder).
- The watchers' alert log with times.
- The rated findings table and the assessment summary.

Review material: the archived lab [Scan before they do](archive/lab-13-scan-before-they-do.md) has its own briefing and debrief questions for practice.

## Mission B: On the path (2 days)

A Left Coast Boardshop staff computer copies files from the office file server every
few minutes. Today a device on the same network **places itself between
them** by lying about addresses (ARP poisoning). Students find the lie in
the address tables and the capture, read what the attacker could see,
and then make the lie stop working. Allow two class periods (about 100
minutes).

Leans on College Board topics 3.1 (network attacks) and 3.5 (detecting
network attacks), with Left Coast's office as the setting.

**Roles for this mission:** Groups of three: red operator (turns at sen-RT1), endpoint analyst, network analyst.

> **Authorization, isolation, consent.** The attack runs only from
> sen-RT1 and only between ep-01 and ep-02, through range play arp-path,
> which refuses any other address. It is a person-in-the-middle attack:
> outside a lab it is illegal and it breaks networks. The "files" are
> made up.

### Part A: Normal (15 minutes)

1. **Record the truth.** On ep-01 (signed in as **student**):

   ```
   ip neigh show
   ```

   Write the MAC address listed for 10.44.0.62 (the file server). Then
   find each device's real MAC in Vela's Discovered hosts panel and
   confirm they match.
2. **Read normal traffic.** In Vela's Packet viewer, open a capture of
   ep-01 fetching the file. Write which packets are ARP and what they ask.

### Part B: The attack (25 minutes)

3. **The red operator starts arp-path** on sen-RT1:

   ```
   sudo vela-play arp-path --start
   ```

4. **The endpoint analyst checks again:**

   ```
   ip neigh show
   ```

   **You should see:** 10.44.0.62 now listed with a **different** MAC,
   the same MAC as 10.44.0.48 (sen-RT1).
5. **The network analyst checks the network's view.** In Vela, open the
   Alert queue and the Packet viewer.

   **You should see:** the alert **VELA ARP: one MAC claims two
   addresses** (from vela-arpwatch, built 2026-12-29, draft) and, in the capture, ARP replies nobody
   asked for, every second or two, from sen-RT1's MAC.
6. **What can the attacker read?** The red operator opens Wireshark on
   sen-RT1, filters on http, and reads one file request and the sign-in.
   The group writes exactly what was exposed.
7. **Stop the attack:**

   ```
   sudo vela-play arp-path --stop
   ```

   Run ip neigh show on ep-01 again and time how long until the real MAC
   returns.

### Part C: Make the lie stop working (45 minutes)

Pick **two** defenses, apply them, then run the attack again.

| Defense | Where | How you prove it works |
|---|---|---|
| A static ARP entry for the file server | ep-01 (the range lead applies the line you write) | ip neigh show keeps the real MAC during the attack |
| Encrypt the file transfer (SSH copy instead of HTTP) | ep-01 and ep-02 | The red operator's capture shows only encrypted data |
| Port security: one known MAC per port | sw-01 (the range lead applies the settings you write) | sen-RT1's port drops frames that claim another device's MAC |
| An alert on MAC changes | Vela (already on from step 5) | Detects, does not prevent: note the time from start to alert |

8. **Write each change exactly** before it is applied (the command or the
   setting and its value).
9. **Attack again** and record what changed in the endpoint's table, the
   capture and the alerts.
10. **Rate the defenses:** which prevents, which detects, which limits the
    damage, and what each costs to run on 200 office computers.

### Evidence from Mission B

- The before, during and after ARP tables with the MACs that changed.
- The alert and the capture lines that prove the attack.
- The defense table: change, proof, rating.

Review material: the archived lab [On the path](archive/lab-14-on-the-path.md) has its own briefing and debrief questions for practice.

## Mission C: Wrong answers (2 days)

Every device that joins a network asks two questions it rarely checks:
"what are my settings?" (DHCP) and "where is this name?" (DNS). Today a
device on Left Coast Boardshop's office network starts **answering those questions
with lies**. The team catches the rogue DHCP server and the forged DNS
answers in the evidence, sees where a victim's traffic went, and then
switches on the switch feature that only lets the real server answer.
Allow two class periods (about 100 minutes).

Leans on College Board topics 3.1 (network attacks, DNS poisoning) and
3.5 (detecting network attacks).

**Roles for this mission:** Red cell (1 to 2 at sen-RT1), blue cell (the rest).

> **Authorization, isolation, consent.** The rogue server runs only from
> sen-RT1 through range play rogue-dhcp, on the lab network, and answers
> only ep-02. A rogue DHCP or DNS server on any real network breaks it
> for everyone and is illegal: never try it outside the lab.

### Part A: Normal (15 minutes)

1. **Renew ep-02's settings** and record them:

   ```
   sudo nmcli con down vela-lab; sudo nmcli con up vela-lab
   nmcli dev show eth0 | grep -E 'IP4.ADDRESS|IP4.DNS'
   getent hosts leftcoastboardshop.example
   ```

   **You should see:** an address from rsw-01's pool, srv-01
   (10.44.0.11) as DNS, and leftcoastboardshop.example at 10.44.0.70.

### Part B: The lie (30 minutes)

2. **The red cell starts rogue-dhcp** on sen-RT1:

   ```
   sudo vela-play rogue-dhcp --start
   ```

3. **Renew ep-02 again** with the same three lines. What changed?
4. **Open the store** from ep-02's browser at http://leftcoastboardshop.example:3000 (the store name you looked up in Part A).
   Where did it go? The red cell shows the request arriving on sen-RT1.
5. **Find the evidence in Vela** at http://10.44.0.10:8040: in the Event
   stream, filter for DHCP and DNS.

   **You should see:** DHCP offers from two different servers for the
   same request, and a DNS answer for leftcoastboardshop.example that came
   from 10.44.0.48.
6. **Fill the evidence table**: the real server and the rogue, their
   MACs and switch ports, the time of each offer, and the forged answer.

### Part C: Stop it (40 minutes)

Official manual: [MikroTik DHCP snooping](https://help.mikrotik.com/docs/display/ROS/Bridging+and+Switching).

7. **Plan the fix**: which sw-01 ports are trusted for DHCP (only the
   uplink to rsw-01), and what happens to offers from every other port.
8. **Turn on DHCP snooping** on sw-01's bridge and mark only the uplink
   port **trusted**. Write every setting first.
9. **Attack again** (red cell restarts rogue-dhcp) and renew ep-02.

   **You should see:** only rsw-01's offer reaches ep-02, and the right
   DNS server.
10. **Rate other defenses** in a sentence each: fixed addresses and DNS
    on important devices, DNSSEC for real domains, HTTPS with
    certificates, alerting on any new DHCP server.

### Evidence from Mission C

- The before, during and after settings on ep-02.
- The evidence table and the Vela events.
- The snooping settings and the retest.

Review material: the archived lab [Wrong answers](archive/lab-15-wrong-answers.md) has its own briefing and debrief questions for practice.

## Mission D: Flood tank (3 days)

Some attacks don't sneak; they **flood**. Fill a switch's address table
and it starts sending everyone's traffic everywhere. Send a burst of pings
to a broadcast address and every device answers the victim at once. The
team builds a small, **separate flood tank** (a spare switch and two
endpoints, cabled to nothing else), watches each flood happen in
controlled, rate-limited bursts, and sets the limits that stop them.
Allow three class periods (about 150 minutes).

Leans on College Board topics 3.1 (network attacks: MAC flooding, Smurf
and DDoS) and 3.5 (detecting them).

**Roles for this mission:** Builders, red operator (1), analysts.

> **Authorization, isolation, consent.** Floods run **only** inside the
> tank, which has no cable to the main lab network except sen-N1's
> capture port (receive only). Every flood is short and rate-limited by
> range play flood. Flooding any real network is a denial-of-service
> attack: illegal and harmful.

### Part A: Build and baseline (40 minutes)

1. **Build the tank** from the setup table and check: ep-04 can ping
   ep-05, and nothing in the tank can reach 10.44.0.10.
2. **Record normal.** In ep-04's browser, open sw-02 at http://10.44.40.2
   and go to the **Hosts** tab. Count the entries in the host table (Port,
   MAC and VLAN ID columns). In Vela at http://10.44.0.10:8040, note
   the event rate from sen-N1.

### Part B: MAC flood (40 minutes)

3. **The red operator runs** the short burst:

   ```
   sudo vela-play flood mac
   ```

4. **Watch the table.** Refresh sw-02's **Hosts** tab during the burst.

   **You should see:** the host table fill with hundreds of addresses
   nobody owns, and the event rate in Vela jump. (The table holds 2,048
   addresses; unused ones drop out after about 5 minutes.)
5. **Test the leak.** During a second burst, ep-05 runs a capture:

   ```
   sudo tcpdump -i eth0 -c 20 host 10.44.40.64
   ```

   Does ep-05 see ep-04's traffic it shouldn't? Write what you saw.
6. **Lock the ports.** SwOS has no "maximum addresses per port"
   setting; it has **Port Lock**, which stops a port learning new
   addresses. First restore **baseline-lab16** (System tab, **Choose
   File**, then **Restore Backup**) so the flood's fake addresses are gone,
   and have ep-04, ep-05 and sen-RT1 each ping 10.44.40.2 once so every
   port learns its real device. Then on the **Forwarding** tab tick
   **Port Lock** and **Lock On First** for Port1, Port2 and Port3 and click
   **Apply All**. Write the setting, run the burst again, and record the
   result.

### Part C: Broadcast ping flood (40 minutes)

7. **The red operator runs** the second burst:

   ```
   sudo vela-play flood smurf
   ```

8. **Find the victim.** In Vela's Event rate and Top talkers, and in
   ep-04's own view (sudo tcpdump -i eth0 icmp -c 20), work out who is
   being flooded and from where.

   **You should see:** many ICMP echo replies to 10.44.40.64 from the
   other tank devices.
9. **Stop the amplifier.** On ep-05, stop answering broadcast pings:

   ```
   sudo sysctl -w net.ipv4.icmp_echo_ignore_broadcasts=1
   ```

   Run the burst again and compare.

### Part D: Report (30 minutes)

10. **Write the incident notes** for both floods: evidence, impact on the
    victim and on everyone else, the limit you set and the result.
11. **Weigh the cost** of each limit: what breaks if port security is too
    strict, and what a real DDoS from the internet needs instead (an
    upstream provider's help).

### Evidence from Mission D

- The before and during host-table counts and the capture.
- The Smurf evidence and the effect of the fix.
- The incident notes with costs.

Review material: the archived lab [Flood tank](archive/lab-16-flood-tank.md) has its own briefing and debrief questions for practice.

## Evidence of learning

Scored with the [campaign rubric](README.md#how-campaigns-are-scored).

Everything listed under each mission's evidence, plus the campaign's
deliverable:

- A network attack field guide: one page per attack with the evidence, the control you configured and the before-and-after proof.

## Debrief

What you learned. Answer each mission question with evidence from this
campaign (name the mission it came from), then the last question.

1. **Mission question 1.** How do scanning, ARP poisoning, rogue DHCP and DNS, and flooding each abuse something the network trusts? Cite the evidence that proves your answer.
2. **Mission question 2.** What does each attack look like in Vela and on the network gear? Cite the evidence that proves your answer.
3. **Mission question 3.** Which switch and router controls stop each attack, and what do they cost? Cite the evidence that proves your answer.
4. Think ahead: every fix this campaign was a setting on a device. What would stop the next administrator from turning one off without anyone noticing?

## Reset

### After Mission A

Run range play **clinic-server --stop** on ep-02. Delete
/srv/redteam/lab13 on sen-RT1 after grading.

### After Mission B

Run arp-path --stop and office-traffic --stop. Remove any static ARP
entry from ep-01 and the port-security settings from sw-01, or restore
sw-01's saved baseline.

### After Mission C

Stop the play, restore sw-01 and give ep-02 its fixed address back:

```
sudo vela-play rogue-dhcp --stop
```

Restore **baseline-lab15** on sw-01, then on ep-02 run
**sudo vela-fault clear dhcp-no-answer** and **sudo vela-check**.

### After Mission D

Restore **baseline-lab16** on sw-02 (System tab, **Choose File**, **Restore Backup**; this also clears Port Lock), put ep-05's sysctl back to the value
you wrote down (sudo sysctl -w net.ipv4.icmp_echo_ignore_broadcasts=1 if it was 1), take the tank apart, and put ep-04, ep-05 and sen-RT1 back on the main lab
network with **sudo vela-zone 0** on each.

## Notes for parallax (draft only)

- Merged 2026-12-15 from Labs 13, 14, 15, 16 (now in [archive](archive/)) into one campaign (parallax chose 16 campaigns).

### From Mission A

- Range play clinic-server: **built** (vela-play, 2026-12-15) starts and stops the records
  stand-in on ep-02 (HTTP listing on 8000).
- The Lookups panel needs its offline CVE, KEV and EPSS data loaded on
  vela-01; versions on ep-10 may not match real CVEs, so the play can
  run deliberately old, harmless service versions for richer lookups.
- Scope file: scripts/range/scopes/cyb-p05.txt, loaded with sudo vela-play scope cyb-p05.

### From Mission B

- Range plays arp-path and office-traffic: **built** (2026-12-15). arp-path wraps
  arpspoof (dsniff) or bettercap, pinned to the two addresses, with
  forwarding on so the office traffic keeps flowing.
- The ARP rule is **built** (2026-12-29, draft): a small stdlib Vela check
  (detego/sensor/vela_arpwatch.py) that raises an
  alert when one MAC answers for two lab addresses.
- RouterOS port security on sw-01 (CRS326): bridge port settings or
  switch rules that pin a MAC per port; confirm the exact method on the
  real switch.

### From Mission C

- Lab DNS on srv-01: **built (draft, 2026-12-16)**, dnsmasq serving only
  lab names on the lab port ([Provision srv-01](../../setup/provision-srv-01.md)).
  rsw-01's DHCP hands it out for this lab with one line (and back), and a
  small range runs it on vela-01 with vela-setup --lab-dns (both built,
  draft, 2026-12-16). Pi cost: about 10 MB of RAM, idle CPU.
- Range play rogue-dhcp: **built** (2026-12-15). ep-02 goes to DHCP with vela-fault's dhcp-no-answer fault (built), so no dhcp-client play is needed.
- RouterOS bridge DHCP snooping exists on CRS3xx; confirm field names on
  the real sw-01.

### From Mission D

- sw-02 is a CSS106-5G-1S on SwOS (parallax buying, 2026-12-16), so its setup and the mission steps are SwOS web-page steps (Hosts tab, Forwarding tab mirroring and Port Lock), not WinBox or an .rsc script (2026-12-17). SwOS has no per-port address limit; Port Lock with Lock On First stands in for it. Confirm the field names on the real switch's SwOS version.
- New role use: sw-02 (a small MikroTik used only as the tank switch, not the branch router rtr-02), and
  ep-04/ep-05 (two Pis). Zone 10.44.40.0/24 for the tank. Logged for
  veto.
- Range play flood: **built** 2026-12-19 (flood mac, flood smurf): fixed-rate bursts with
  a 20-second limit, a 25-second hard stop and a main-lab probe, tank addresses only.
- Debian's default already ignores broadcast pings, so the Mission D
  setup flips it to 0 on ep-05 by hand (Amplifier row) and the reset puts
  it back.
