# Project 8: Know your devices

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Built from the single-topic labs listed below, now archived as
> review material. Tools marked *(to build)* don't exist yet; see
> [Tools to build](README.md#tools-to-build).

Left Coast Boardshop, the online skate and snowboard company in [Kestrel Bay](../kestrel-bay.md), just found a **Glowly** smart camera on its network that nobody bought, and called Seawall Security, the firm you work for. You can't protect a device you don't know you have. Your team builds the range's device inventory from scratch and finds the device nobody listed, then learns what threatens each kind of device: harmless malware stand-ins that behave like the real thing, and a connected tractor controller from **Prairie Line Equipment**, a made-up farm-equipment maker that ships through the Port of Kestrel Bay, that shipped with every weakness IoT is known for.

| | |
|---|---|
| Unit | 4 |
| Days | 8 (about 400 minutes) |
| Mode | LIVE |
| Team | Inventory crew (2), malware zookeepers (2), IoT assessors (2), red cell (1 to 2) |
| Devices | vela-01, sen-N1, ops-01, ep-01, ep-02, ep-03, ep-10, ap-01, sen-RT1, analyst seats |
| Missions | A. Device inventory (2 days); B. Malware zoo (3 days); C. The connected tractor (3 days) |

> **Authorization, isolation, consent.** Every mission below states its
> own rules. They all come down to one: attacks run only from sen-RT1,
> only against the lab targets in the loaded scope
> (sudo vela-play scope cyb-p08), on the closed lab network,
> with a supervising adult in the room. Every person and record is made up.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- How many devices in your home connect to the internet? Would everyone at home give the same count?
- "My computer has a virus." Is "virus" always the right word?

## Mission questions

Your team must be able to answer these by the end of the campaign. Keep
them in view while you work: each mission adds evidence.

1. What kinds of devices does an organization have, how do you find them all, and how do you rate each one's risk?
2. How do the main kinds of malware spread, hide and cause harm, and what does anti-malware catch?
3. Why are IoT devices so often the weakest point, and how do you harden one?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../range-builds.md) before each mission.
A **supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../classroom-use.md)).

### For Mission A: Device inventory

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Records | Range play **asset-sheet** puts the range's official asset list on the team share. It is out of date on purpose: one device is missing and one is listed that is gone |
| Stray device | Range play **stray --start** brings up one unlisted device on the lab network (a made-up camera on ep-03). The range lead does not say which one |
| Normal traffic | Range play **office-traffic** running on ep-01 |

### For Mission B: Malware zoo

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| ClamAV | Installed on ep-01 and ep-02 with signatures updated over the update network before class (sudo apt install clamav clamav-daemon, then sudo freshclam), then the update path closed |
| Specimens | Range play **zoo** on sen-RT1 ready with six specimens: worm, trojan, ransomware (rename only), spyware (copies a made-up file list), logic bomb (waits for a set minute) and the antivirus test file |

### For Mission C: The connected tractor

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Controller simulator | Range play **tractor --reset** on ep-03 starts the controller as shipped: a web panel on port 80 with a default sign-in, Telnet on 23 with the same default, plain-text telemetry to ep-01 every 5 seconds on UDP 5005, and a "remote stop" command with no sign-in |
| Engineer access | Each group's engineer signs in to ep-03 as **engineer** (sudo allowed for this mission) from ops-01 |
| Paperwork | LIVE sign-off and lab agreements on file |

## What you learn

### Mission A: Device inventory

- **Device types**: workstations, servers, network gear, mobile devices,
  and **IoT** (cameras, sensors, controllers) that often ship with weak
  defaults and no updates.
- **Discovery**: passive (watch the traffic) finds what talks; active (a
  scoped scan) finds what answers; records find what should be there.
  None of them alone finds everything.
- **Risk rating**: likelihood (how exposed and how weak) times impact
  (how critical, what data). Document it in an inventory so the next
  person doesn't start over.

### Mission B: Malware zoo

- **Malware types** by behavior: **virus** (needs a host file and a
  user), **worm** (spreads on its own), **trojan** (looks useful),
  **ransomware** (locks data for payment), **spyware** and **keyloggers**
  (steal quietly), **rootkits** (hide), **logic bombs** (wait for a
  trigger), **botnets** (many machines under one controller).
- **Anti-malware** matches **signatures** (known files), watches
  **behavior**, and quarantines; it is only as good as its last update.
- **Scheduled and on-access scans** trade CPU and battery for coverage.

### Mission C: The connected tractor

- **IoT and embedded devices** often ship with default passwords, old
  services such as Telnet and unencrypted messages, and they are hard to
  patch once sold.
- Risk depends on the device's **criticality**: a tractor that can be
  stopped or steered remotely is a safety problem, not only a data one.
- **Hardening**: change defaults, close unneeded ports and services,
  encrypt or authenticate commands, add a host firewall, plan for
  updates.

## Objectives this campaign meets

Kept in [labs.json](../labs.json): AP Cybersecurity 4.1, 4.1.A, 4.1.B, 4.1.C, 4.1.D, 4.3.A, 4.3.B, 4.3.C, 4.3.D, 4.4.B; Security+ 2.3, 2.4, 4.1, 4.3.

## Mission A: Device inventory (2 days)

You can't protect a device you don't know you have. The team builds the
range's asset inventory from scratch: what Vela sees passively, what a
scoped discovery scan finds, and what the range's own records say. Then
the team classifies every device by type, rates each one's risk by how
critical it is and what data it holds, and hunts for the device that is
on the network but on nobody's list. Allow two class periods (about 100
minutes).

Leans on College Board topic 4.1 (devices, their vulnerabilities and
their risk).

**Roles for this mission:** Passive watchers (2), scanners (2), records clerk, risk raters (the whole team in Part C).

> **Authorization, isolation, consent.** The discovery scan runs only from
> ops-01 and only against 10.44.0.0/24, the lab network this team owns.
> Never scan any other network: a scan of a network you don't own can be
> a crime, even if it changes nothing.

### Part A: Three ways to look (40 minutes)

1. **Passive.** In Vela at http://10.44.0.10:8040, open **Discovered
   hosts**. Copy every address, MAC vendor and first-seen time into the
   team inventory sheet. Leave the panel open: new devices appear as they
   talk.
2. **Active.** On ops-01, run a discovery scan of the lab network only,
   then a service scan of what it found:

   ```
   sudo nmap -sn 10.44.0.0/24 -oN ~/discovery.txt
   sudo nmap -sV --top-ports 100 -iL <(grep -oE '10\.44\.0\.[0-9]+' ~/discovery.txt) -oN ~/services.txt
   ```

   Official manual: [Nmap host discovery](https://nmap.org/book/man-host-discovery.html).
3. **Records.** Open the asset list from the team share. Mark each row
   **seen passive**, **seen active**, **both** or **not seen**.

### Part B: Find the stray (20 minutes)

4. **Compare the three lists.** Which device is on the network but not
   in the records? Which is in the records but not on the network?
5. **Identify the stray.** Use its open ports, its MAC vendor and what it
   talks to in **Top talkers**. Write what you think it is and who you
   would ask about it in a real organization.

### Part C: Rate the risk (40 minutes)

6. **Classify** every device: workstation, server, network device, IoT
   or other.
7. **Rate each one** on two 1-to-3 scales and multiply:

   | Device | Type | Criticality (1 to 3) | Data it holds (1 to 3) | Exposure (open services, defaults, updates) | Risk score | Owner |
   |---|---|---|---|---|---|---|
   | | | | | | | |

8. **Pick the top three** and write one sentence each on the first thing
   you would fix.

### Evidence from Mission A

- The team inventory: every device, how it was found, type and owner.
- The stray device, identified with evidence.
- The risk table and the top three.

Review material: the archived lab [Device inventory](archive/lab-23-device-inventory.md) has its own briefing and debrief questions for practice.

## Mission B: Malware zoo (3 days)

The zoo has no real animals in it. Each "specimen" is a harmless stand-in
that **behaves** like a kind of malware on the lab network: one copies
itself to the next machine, one hides inside a useful-looking tool, one
"locks" a folder of made-up files with a reversible rename. The team
classifies each specimen by what it does, then sets up anti-malware on an
endpoint, schedules scans, and finds out what signature-based antivirus
catches and what it misses. Allow three class periods (about 150
minutes).

Leans on College Board topics 4.1 (malware types) and 4.3 (anti-malware
protections).

**Roles for this mission:** Zookeepers (2, watch and classify), defenders (2, set up anti-malware), red cell (1 to 2, releases specimens), scribe.

> **Authorization, isolation, consent.** Specimens are harmless scripts
> released only by range plays from sen-RT1 to ep-01 and ep-02. They
> never leave the lab network and every one has an undo. The antivirus
> test file is a plain line of text that every antivirus product agrees
> to flag; it does nothing. Never download or share real malware.

### Part A: Classify the zoo (50 minutes)

1. **The red cell releases** one specimen at a time with range play
   **zoo --release N** (N is 1 to 6, in a random order the range play
   picks). Wait five minutes between each.
2. **Zookeepers watch** ep-01 and ep-02 (new files, new processes, new
   connections in **Event stream** and **Top talkers**) and fill one card
   per specimen:

   | Specimen | What it did | How it spread (or didn't) | How it hid | Harm it would do | Type |
   |---|---|---|---|---|---|
   | | | | | | |

3. **Check your types** against the official definitions in
   [CISA's malware guidance](https://www.cisa.gov/topics/cyber-threats-and-advisories/malware-phishing-and-ransomware)
   and argue any you disagree on.

### Part B: Set up anti-malware (50 minutes)

4. **Scan by hand** on ep-02 and read the result:

   ```
   sudo clamscan -r --infected /home
   ```

5. **Schedule a scan** every 15 minutes for the lab (a real organization
   would run it nightly) and save results to a log:

   ```
   echo '*/15 * * * * root clamscan -r --infected --move=/var/quarantine /home >> /var/log/vela-scan.log 2>&1' | sudo tee /etc/cron.d/vela-scan
   sudo mkdir -p /var/quarantine
   ```

   Official manual: [ClamAV documentation](https://docs.clamav.net/).
6. **Watch the cost.** Run top during a scan and write the CPU and memory
   ClamAV uses on a Pi.

### Part C: What gets past? (50 minutes)

7. **The red cell releases all six again** on ep-02 only.
8. **Score the defenders:** which specimens did the scheduled scan catch,
   which did it miss, and how long did each one run before it was
   caught? Hint: signatures know files the world has seen before.
9. **Write the fix list:** for every miss, name a different control
   (updates, least privilege, backups, network detection, user training)
   that would stop or limit it.

### Evidence from Mission B

- Six specimen cards with types and reasons.
- The scan log and the caught-and-missed table with times.
- The fix list.

Review material: the archived lab [Malware zoo](archive/lab-24-malware-zoo.md) has its own briefing and debrief questions for practice.

## Mission C: The connected tractor (3 days)

**Prairie Line Equipment** (made up) is about to ship a tractor whose
controller talks to the farm office over the network: speed, location,
seeding rate, remote stop. Students are the security engineers asked to
sign off before launch. They **assess** a working stand-in of the
controller, show what an attacker could do with it, **harden** it, and
prove every fix with a rescan. Allow three class periods (about 150
minutes).

Leans on College Board Scenario 4A, Designing Secure Connected Farm
Equipment.

**Roles for this mission:** Groups of three: assessor (sen-RT1), engineer (ep-03 console), analyst (Vela).

> **Authorization, isolation, consent.** The controller is a simulator on
> ep-03; nothing drives a real machine. Scans and sign-in attempts go
> only to 10.44.0.63 from sen-RT1. Never test a real vehicle, farm
> machine or other connected device: in the real world that is illegal
> and can hurt people.

### Part A: Assess (45 minutes)

1. **What does it expose?** At sen-RT1:

   ```
   sudo nmap -sS -sV -p 1-10000 10.44.0.63
   sudo nmap -sU -p 5005 10.44.0.63
   ```

   **You should see:** ports 23 and 80 open, and UDP 5005.
2. **Read the telemetry.** The analyst opens Vela at
   http://10.44.0.10:8040, Packet viewer, newest capture from ep-03 to
   ep-01. Write what one telemetry message says.

   **You should see:** readable text with speed, location and seeding
   rate.
3. **Try the default.** The assessor looks up the default sign-in in the
   made-up Prairie Line manual (on the lab share) and tries it on the web
   panel at http://10.44.0.63 from sen-RT1's browser.
4. **Remote stop.** With the range lead watching, the assessor sends
   the stop command described in the manual from sen-RT1. The
   simulator's screen shows the tractor stopping.
5. **Watch from the defense.** The analyst records every alert and
   events for 10.44.0.63 during steps 1 to 4. Which steps did Vela see,
   and which looked like normal traffic?
6. **Rate the risks:**

   | Weakness | What an attacker could do | Device criticality | Risk (high, moderate, low) |
   |---|---|---|---|

### Part B: Harden (60 minutes)

The engineer makes the changes on ep-03; the group decides them first.

7. **Change the default password** in the controller's web panel to a
   made-up passphrase.
8. **Turn off Telnet** in the controller's settings page (or stop its
   service):

   ```
   sudo systemctl disable --now tractor-telnet
   ```

9. **Require a key for remote stop** (the controller's "command key"
   setting) and turn on **encrypted telemetry** (the "TLS telemetry"
   setting).
10. **Add a host firewall** that allows only what the farm office needs.
    Write the rule table first (port, protocol, from where, allow or
    drop), then apply it with nftables. The first lines:

    ```
    sudo nft add table inet farm
    sudo nft add chain inet farm input '{ type filter hook input priority 0; policy drop; }'
    sudo nft add rule inet farm input ct state established,related accept
    ```

    Add one accept rule per line in your table, for example only the
    farm office at 10.44.0.61 to the web panel.
11. **Plan updates.** Write how Prairie Line should deliver fixes to
    tractors already in fields (signed updates, how farmers learn of
    them, what happens to a tractor that never updates).

### Part C: Prove it (35 minutes)

12. **Rescan** from sen-RT1 with the same commands as step 1, and retry
    steps 3 and 4.

    **You should see:** port 23 closed, port 80 filtered for sen-RT1,
    the default sign-in refused, and remote stop rejected.
13. **Read the telemetry again** in the Packet viewer.

    **You should see:** a TLS handshake and unreadable data.
14. **Fill the before-and-after table** for every weakness: the fix, the
    test, the result, the evidence.

### Evidence from Mission C

- The assessment table with evidence.
- Every hardening change, written exactly.
- The before-and-after table and the update plan.
- A one-page memo to the Prairie Line manager: ship or don't ship, and
  why.

Review material: the archived lab [The connected tractor](archive/lab-25-connected-tractor.md) has its own briefing and debrief questions for practice.

## Evidence of learning

Scored with the [campaign rubric](README.md#how-campaigns-are-scored).

Everything listed under each mission's evidence, plus the campaign's
deliverable:

- The device inventory with risk ratings, the malware zoo cards and caught-and-missed table, and the tractor controller's assessment and hardening report.

## Debrief

What you learned. Answer each mission question with evidence from this
campaign (name the mission it came from), then the last question.

1. **Mission question 1.** What kinds of devices does an organization have, how do you find them all, and how do you rate each one's risk? Cite the evidence that proves your answer.
2. **Mission question 2.** How do the main kinds of malware spread, hide and cause harm, and what does anti-malware catch? Cite the evidence that proves your answer.
3. **Mission question 3.** Why are IoT devices so often the weakest point, and how do you harden one? Cite the evidence that proves your answer.
4. Look back: in Campaign 3 you built a risk register for the whole range. Which device-level risk from this campaign belongs in it, and where does it rank?

## Reset

### After Mission A

Run **stray --stop** and **office-traffic --stop**. Keep the inventory on
the team share: later labs use it.

### After Mission B

Run **zoo --undo** on sen-RT1 (removes every specimen and restores the
renamed files), then remove the schedule:

```
sudo rm /etc/cron.d/vela-scan
sudo rm -rf /var/quarantine
```

### After Mission C

Flush the host firewall and reset the controller to its shipped state:

```
sudo nft delete table inet farm
sudo vela-play tractor --reset
```

## Notes for parallax (draft only)

- Merged 2026-12-15 from Labs 23, 24, 25 (now in [archive](archive/)) into one campaign (parallax chose 16 campaigns).

### From Mission A

- Range play asset-sheet is **built** (2026-12-29, draft): it serves the
  official (out-of-date) asset sheet on the team share (:8090). Range play
  stray is **built** (2026-12-29, draft): a macvlan second address on ep-03
  (10.44.0.67, MAC 00:00:5E:00:53:67 from the documentation range) serving a
  made-up camera sign-in page. The sub-interface needs the lab port.
- ops-01 has no provisioning guide yet; any analyst seat on the lab
  network with Nmap works for now.
- The inventory sheet is a natural starting point for the course's Unit 4
  scenario campaign.

### From Mission B

- Range play zoo is **built** (2026-12-29, draft): specimens are shell
  scripts that only act inside one lab folder (~/zoo-lab in the SSH
  account's home) and only on ep-01/ep-02; the "ransomware" renames files
  with a reversible suffix, never encrypts. The test file comes from the
  official EICAR site at release time and is never committed to a repo.
- ClamAV on a Pi 4 GB: clamscan loads its signatures each run (about 1
  GB RAM, a minute or more of CPU); the clamd daemon keeps them in
  memory. Fine for ep-01/ep-02 sized as Pi 4 GB kits.
- Signatures need the update network before class; the lab itself never
  uses it.

### From Mission C

- IoT controller simulator **built** (2026-12-22, draft): a small Python service on ep-03
  with a web panel, a Telnet front, UDP telemetry, a stop command, and
  settings for password, command key and TLS telemetry, all reset by one
  command. No real control protocol needed.
- The made-up Prairie Line manual and expected scan results go on the
  instructor site.
- Prairie Line Equipment is a new made-up name; logged for your veto.
