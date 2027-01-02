# Project 6: Harden the network

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Built from the single-topic labs listed below, now archived as
> review material. Tools marked *(to build)* don't exist yet; see
> [Tools to build](README.md#tools-to-build).

Ms. Zara Quill, a Kestrel Bay High engineering teacher, is the most opinionated customer of **Left Coast Boardshop**, the online skate and snowboard company in [Kestrel Bay](../kestrel-bay.md). She has sent in a password policy that needs 32 characters, changed daily. Nobody can log in. Fixing settings once isn't enough; the shop needs rules people will actually follow, so it called Seawall Security, the firm you work for. Your team writes Left Coast's network device policies and audits the lab gear against them, then applies the policy to the hardest parts of the network: a guest Wi-Fi network that has to welcome strangers safely, and a VPN for an employee who works from Glitch & Grind, the gaming café.

| | |
|---|---|
| Unit | 3 |
| Days | 7 (about 350 minutes) |
| Mode | LIVE |
| Team | Policy writers (2), Wi-Fi crew (2), VPN crew (2), red checker (1); everyone audits |
| Devices | rsw-01, sw-01, ap-01, ops-01, sen-RT1, vela-01, sen-N1, ep-02, ep-03, ep-01, analyst seats |
| Missions | A. Write the policy (2 days); B. Shelter Wi-Fi (3 days); C. Remote door (2 days) |

> **Authorization, isolation, consent.** Every mission below states its
> own rules. They all come down to one: attacks run only from sen-RT1,
> only against the lab targets in the loaded scope
> (sudo vela-play scope cyb-p06), on the closed lab network,
> with a supervising adult in the room. Every person and record is made up.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- What's the difference between a rule and a setting?
- When you use public Wi-Fi, who else could be on that network with you?

## Mission questions

Your team must be able to answer these by the end of the campaign. Keep
them in view while you work: each mission adds evidence.

1. What should a network security policy require, and how do you prove the gear follows it?
2. How do you secure wireless and remote access, the two places where the network meets the outside?
3. What does a VPN protect, and what doesn't it protect?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../range-builds.md) before each mission.
A **supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../classroom-use.md)).

### For Mission A: Write the policy

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Baselines | rsw-01, sw-01 and ap-01 configurations saved as **baseline-lab17** |
| Access | A made-up read-only account on each device for the auditors, and the team's admin account for fixes |

### For Mission B: Shelter Wi-Fi

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| ap-01 | Baseline saved as **baseline-lab18**; WebFig reachable from ops-01 with the made-up group account |
| Satellite stand-in | rsw-01 limits the guest network to 5 Mbps total (a simple queue), standing in for the shelter's link |
| Endpoints | ep-02 and ep-03 have Wi-Fi on for this mission (sudo nmcli radio wifi on) |
| Red team | sen-RT1 has a lab USB Wi-Fi adapter for this mission and range play **noisy-guest** (a ping sweep and SSH guessing against the shelter network) |
| Paperwork | LIVE sign-off and lab agreements on file |

### For Mission C: Remote door

| Item | Ready when |
|---|---|
| Range | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| Café zone | After the baseline below is saved, add the café network on rsw-01 (its Terminal): **/ip address add address=10.44.50.1/24 interface=bridge comment=vela-lab-cafe** and **/ip firewall filter add chain=forward src-address=10.44.50.0/24 action=drop comment=vela-lab-cafe place-before=0**. Then **sudo vela-zone 50** on ep-03 puts it in the café (10.44.50.63, gateway 10.44.50.1): it reaches rsw-01's café address and nothing in the office. Restoring the baseline removes both lines |
| File server | Range play **clinic-server** on ep-02 serves a made-up file listing on port 8000 |
| Baseline | rsw-01's configuration saved as **baseline-lab19** |
| WireGuard on ep-03 | Installed (sudo apt install -y wireguard-tools) |

## What you learn

### Mission A: Write the policy

- **Managerial controls** for networks: router, switch, VPN and wireless
  policies.
- Typical lines: central or named admin accounts (no shared defaults),
  unneeded services disabled, management only from a management network,
  unused ports shut, port security, configuration backups, logging,
  firmware updates, strong wireless encryption.
- An **audit** compares policy to reality with evidence; every finding
  gets an owner and a fix.

### Mission B: Shelter Wi-Fi

- **Wireless security settings**: strong encryption (WPA3; WPA2 only
  where old devices need it; never WEP, WPS or original WPA), a strong
  passphrase, client isolation for guests, separate networks for guests
  and staff.
- **Signal leakage**: lower transmit power and good placement keep the
  network inside the building.
- **Detective controls**: a sensor on the access point's uplink, alerts
  on attacks between clients, and watching who uses the most of a small
  link.

### Mission C: Remote door

- A **VPN** wraps traffic in an encrypted tunnel to a trusted endpoint;
  each side proves who it is with keys.
- On the wire, the eavesdropper sees **two addresses, sizes and times**,
  not the content.
- A VPN does **not** fix a fake website, malware on the laptop, or weak
  passwords on the server; a **VPN policy** sets who may connect, from
  what device, and to which systems.

## Objectives this campaign meets

Kept in [labs.json](../labs.json): AP Cybersecurity 1.3.C, 2.1.F, 3.1.B, 3.1.C, 3.2.A, 3.2.B, 3.5.A, 3.5.C, 3.5.D, 3.5.E, 5.4.A; Security+ 3.2, 4.1, 4.4, 4.5, 5.4; Network+ 4.3.

## Mission A: Write the policy (2 days)

A network is only as good as the rules its administrators follow.
Left Coast Boardshop has no written policy for its routers, switches, VPN and
Wi-Fi. The team **writes the policies**, then **audits the lab's own
gear** against them line by line, fixes every gap it finds, and proves
each fix. Allow two class periods (about 100 minutes).

Leans on College Board topic 3.2 (protecting networks: managerial
controls).

**Roles for this mission:** Policy writers (2 to 3), auditors (2 to 3), red checker (1).

> **Authorization, isolation, consent.** Read-only audit first; changes
> only after the team agrees and saves a baseline. The red checker scans
> only rsw-01, sw-01 and ap-01 from sen-RT1. Keep the management rule
> that lets ops-01 and adm-01 in.

### Part A: Write the policies (35 minutes)

1. **Write four short policies** (router, switch, wireless, VPN), five to
   eight lines each, every line testable. Example: "Only the WinBox,
   SSH and web services are enabled, and only from 10.44.0.0/24."
2. **For each line, write how you would check it** (a command, a screen,
   a scan).

### Part B: Audit (35 minutes)

3. **Read each device** with the read-only account (WinBox or WebFig →
   New Terminal), for example:

   ```
   /ip service print
   /user print
   /interface print
   /system package update print
   ```

4. **The red checker scans the gear** from sen-RT1:

   ```
   sudo nmap -sS -sV 10.44.0.1 10.44.0.2 10.44.0.3
   ```

5. **Fill the audit table:**

   | Policy line | Device | Compliant? | Evidence | Fix | Owner |
   |---|---|---|---|---|---|

### Part C: Fix and prove (30 minutes)

6. **Fix every gap** the team agrees on (for example, disable unused
   services with /ip service disable, set allowed addresses, shut unused
   ports, remove a default account). Write each command first.
7. **Prove it.** The red checker scans again; auditors re-read the
   settings.

   **You should see:** only the services your policy allows answer, and
   only from the management network.
8. **Write the exceptions**: any line you couldn't meet, why, and the risk
   you accept.

### Evidence from Mission A

- The four policies with their checks.
- The audit table with evidence, and the before and after scans.
- The exceptions list.

Review material: the archived lab [Write the policy](archive/lab-17-write-the-policy.md) has its own briefing and debrief questions for practice.

## Mission B: Shelter Wi-Fi (3 days)

After a storm, the Drydock High gym becomes the **Eastside Community Shelter**
(made up). Families need Wi-Fi over one small, slow satellite link, and
volunteers need a separate network for the shelter's records. Students
configure the access point securely, keep its signal inside the gym, and
place **detective controls** that catch the one guest who starts
attacking other devices. Allow three class periods (about 150 minutes).

Leans on College Board Scenario 3B, Configuring a Secure Wireless
Network.

**Roles for this mission:** Groups of three or four; one group at a time configures ap-01.

> **Authorization, isolation, consent.** Only ap-01 and its lab SSIDs are
> configured, at low power, switched off at the end of class. Only lab
> devices join. Never join from your own phone. The attacking guest is
> sen-RT1, aimed only at the lab addresses below.

### Part A: Design (30 minutes)

1. **Write the shelter's two networks:**

   | Network | Who uses it | SSID | Security | Client isolation | Reaches |
   |---|---|---|---|---|---|
   | Families | | | | | |
   | Volunteers | | | | | |

2. **Write the wireless policy** for the shelter in five lines (who gets
   the volunteer passphrase, how often it changes, what guests may not
   do, who to tell about problems, when Wi-Fi is off).

### Part B: Configure ap-01 (45 minutes)

Official manual: [MikroTik WiFi](https://help.mikrotik.com/docs/display/ROS/WiFi).

3. **Sign in to ap-01** in WebFig (http://10.44.0.3) from ops-01.
4. **Set each network's values** from your design: SSID, security
   (authentication types **WPA3 PSK**; add **WPA2 PSK** only if your
   design needs old devices), passphrase (at least 16 characters, made
   up), **client isolation** on for families (in RouterOS: client to
   client forwarding **off**), WPS **off**.
5. **Turn the power down.** Set the transmit power to the lowest value
   your design allows.
6. **Test the edges.** Carry ep-02 (or use the survey from ep-02 at its
   farthest spot in the room) and record the signal:

   ```
   nmcli -f SSID,SIGNAL,SECURITY dev wifi list
   ```

   Lower the power one step at a time until the doorway reading is weak
   but the room is still usable. Write each step.
7. **Join the families' network** from ep-02 and the volunteers' network
   from ep-03. Check that ep-02 cannot ping ep-03 or another family
   device:

   ```
   ping -c 3 10.44.0.63
   ```

   **You should see:** no replies (client isolation and separate
   networks).

### Part C: The noisy guest (45 minutes)

8. **Open Vela** at http://10.44.0.10:8040 with the Alert queue, Top
   talkers and Event rate in view.
9. **The guest starts.** The red operator joins the families' network
   from sen-RT1 and starts range play **noisy-guest**.

   **You should see:** a ping sweep alert and SSH guessing alerts with
   the guest's address as the source, and the guest near the top of Top
   talkers.
10. **Answer the volunteer coordinator:** which device, since when,
    doing what, and did it reach anything on the volunteers' network?
    Cite the evidence.
11. **Choose a detection method.** For the shelter, compare signature
    detection (the alerts you just saw), anomaly detection (a device
    suddenly using far more of the link than usual) and both together.
    Weigh speed, cost, false positives and false negatives for a shelter
    run by volunteers.
12. **Respond.** Write the action you would take (for example: block the
    guest's MAC on ap-01) and the range lead applies it. Confirm in
    Vela that the alerts stop.

### Part D: Report (30 minutes)

13. Write the shelter's one-page report: the wireless configuration
    (every setting and why), the detective controls and where they sit,
    the impact of each on the families and volunteers, and the risk that
    remains.

### Evidence from Mission B

- The network design, the policy, and every setting you changed.
- The signal readings per power step.
- The incident answer with evidence, the detection-method comparison,
  and the report.

Review material: the archived lab [Shelter Wi-Fi](archive/lab-18-shelter-wifi.md) has its own briefing and debrief questions for practice.

## Mission C: Remote door (2 days)

A Left Coast Boardshop web developer works from Glitch & Grind, the gaming café, and needs the office file server.
The team builds a **VPN** (a WireGuard tunnel) from the engineer's laptop
to the office router, proves on the wire that an eavesdropper on the
café network sees only encrypted packets, and then tests what the VPN
does **not** protect. Allow two class periods (about 100 minutes).

Leans on College Board topics 3.2 (VPN policy) and 1.3 (protecting data
on public networks).

**Roles for this mission:** Office side (rsw-01), remote side (ep-03), eavesdroppers (Vela).

> **Authorization, isolation, consent.** The "café" is a lab zone. Keys
> are made for this mission and deleted at the end. Never put a lab key on a
> personal device.

### Part A: Before the tunnel (15 minutes)

1. **Show the problem.** The office side temporarily allows ep-03 to
   reach ep-02 port 8000 directly. From ep-03:

   ```
   curl http://10.44.0.62:8000/
   ```

2. **Eavesdrop.** In Vela at http://10.44.0.10:8040, open the Packet
   viewer for ep-03's traffic. Write what you can read. Then remove the
   temporary allow rule.

### Part B: Build the tunnel (50 minutes)

Official manuals: [WireGuard quick start](https://www.wireguard.com/quickstart/)
and [RouterOS WireGuard](https://help.mikrotik.com/docs/display/ROS/WireGuard).

3. **Make ep-03's keys:**

   ```
   wg genkey | tee laptop.key | wg pubkey > laptop.pub
   ```

4. **Office side.** On rsw-01 add a WireGuard interface listening on the
   café address, a tunnel address (10.44.60.1/24), and one peer: the
   laptop's public key, allowed address 10.44.60.63/32. Allow UDP to the
   listen port from the café zone, and forward from the tunnel only to
   ep-02 port 8000.
5. **Remote side.** On ep-03 write /etc/wireguard/wg0.conf with the
   laptop's private key, address 10.44.60.63/24, and rsw-01 as the peer
   (its public key, endpoint 10.44.50.1 and the listen port, allowed IPs
   10.44.0.62/32). Bring it up:

   ```
   sudo wg-quick up wg0
   sudo wg show
   ```

6. **Use it:**

   ```
   curl http://10.44.0.62:8000/
   ```

### Part C: Prove it, and find the limits (35 minutes)

7. **Eavesdrop again** in the Packet viewer.

   **You should see:** only UDP packets between 10.44.50.63 and
   10.44.50.1, with unreadable content.
8. **Test the limits** and write what the VPN did or didn't do for each:
   ep-03 opens a made-up fake sign-in page on the café zone (from the
   range play); the file server is still reachable with a weak password;
   the VPN goes down and the laptop retries in the open.
9. **Write Left Coast's VPN policy** (five lines): who gets access, which
   devices, which systems, key handling, and what to do if a laptop is
   lost.

### Evidence from Mission C

- The before and after captures.
- Every setting on both sides (without private keys).
- The limits test and the VPN policy.

Review material: the archived lab [Remote door](archive/lab-19-remote-door.md) has its own briefing and debrief questions for practice.

## Evidence of learning

Scored with the [campaign rubric](README.md#how-campaigns-are-scored).

Everything listed under each mission's evidence, plus the campaign's
deliverable:

- Left Coast Boardshop's network policy set, the audit report with every gap fixed, and the Wi-Fi and VPN configurations with test evidence.

## Debrief

What you learned. Answer each mission question with evidence from this
campaign (name the mission it came from), then the last question.

1. **Mission question 1.** What should a network security policy require, and how do you prove the gear follows it? Cite the evidence that proves your answer.
2. **Mission question 2.** How do you secure wireless and remote access, the two places where the network meets the outside? Cite the evidence that proves your answer.
3. **Mission question 3.** What does a VPN protect, and what doesn't it protect? Cite the evidence that proves your answer.
4. Look back: in Campaign 5 the red cell attacked from inside the network. Which of today's controls would have stopped or slowed one of those attacks?

## Reset

### After Mission A

Keep the improved configuration if the team agrees (save it as the new
baseline), or restore **baseline-lab17** on each device. Remove the
read-only accounts.

### After Mission B

Run noisy-guest --stop, restore **baseline-lab18** on ap-01, remove the
queue on rsw-01, and switch Wi-Fi off on ep-02 and ep-03:

```
sudo nmcli radio wifi off
```

### After Mission C

On ep-03, take the tunnel down and delete the keys:

```
sudo wg-quick down wg0
sudo rm /etc/wireguard/wg0.conf
rm laptop.key laptop.pub
```

Restore **baseline-lab19** on rsw-01 and run range plays
**clinic-server --stop**, then **sudo vela-zone 0** on ep-03.

## Notes for parallax (draft only)

- Merged 2026-12-15 from Labs 17, 18, 19 (now in [archive](archive/)) into one campaign (parallax chose 16 campaigns).

### From Mission A

- The written policies become part of the team's documents and feed the
  Scenario 3 campaign and the capstone.

### From Mission B

- sen-RT1's guard allows traffic out only on its one lab port. A lab Wi-Fi
  adapter needs a guard change (second lab interface, still 10.44.0.0/16
  only). Until then, the noisy guest can be the wired sen-RT1 on a port
  bridged into the families' VLAN.
- Exact WiFi field names should be checked on the cAP ax's RouterOS
  version during the dry run.

### From Mission C

- New zones 10.44.50.0/24 (café) and 10.44.60.0/24 (tunnel); logged for
  veto. rsw-01 RouterOS v7 includes WireGuard.
- Part B steps 4 and 5 list values, not full commands, on purpose: the
  team works them out from the official manuals. A worked answer goes on
  the instructor site.
