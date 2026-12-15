# Lab 18: Shelter Wi-Fi

> **Archived 2026-12-15: review material.** Now part of [Project 6: Harden the network](../project-06-harden-the-network.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> The misbehaving guest needs a lab Wi-Fi adapter on sen-RT1 *(guard
> change to build)*.

After a storm, a school gym becomes the **Eastside emergency shelter**
(made up). Families need Wi-Fi over one small, slow satellite link, and
volunteers need a separate network for the shelter's records. Students
configure the access point securely, keep its signal inside the gym, and
place **detective controls** that catch the one guest who starts
attacking other devices. Allow three class periods (about 150 minutes).

Leans on College Board Scenario 3B, Configuring a Secure Wireless
Network.

| | |
|---|---|
| Unit | 3 · Securing Networks |
| Mode | LIVE on the closed lab network |
| Teams | Groups of three or four; one group at a time configures ap-01 |
| Devices | ap-01, rsw-01, vela-01, sen-N1 (on ap-01's mirrored port), ep-02 (a family's tablet), ep-03 (a volunteer laptop), ep-01 (the shelter records computer), sen-RT1 (the misbehaving guest), analyst seats |

> **Authorization, isolation, consent.** Only ap-01 and its lab SSIDs are
> configured, at low power, switched off at the end of class. Only lab
> devices join. Never join from your own phone. The attacking guest is
> sen-RT1, aimed only at the lab addresses below.

## Briefing

What you already know. Answer in two or three lines each before you start; there are no wrong answers.

- What makes a Wi-Fi network "secure" in your opinion?
- Should everyone on a public Wi-Fi network be able to see each other's devices?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them in view while you work.

1. Which wireless settings protect a shared network, and what does each one stop?
2. Which detective controls catch a misbehaving user, and what do they cost?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../../station-builds.md), before the lab starts. A
**supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../../classroom-use.md)).

| Item | Ready when |
|---|---|
| Station | Every listed device ends its check in **READY**; Vela in **LIVE** mode |
| ap-01 | Baseline saved as **baseline-lab18**; WebFig reachable from ops-01 with the made-up group account |
| Satellite stand-in | rsw-01 limits the guest network to 5 Mbps total (a simple queue), standing in for the shelter's link |
| Endpoints | ep-02 and ep-03 have Wi-Fi on for this lab (sudo nmcli radio wifi on) |
| Red team | sen-RT1 has a lab USB Wi-Fi adapter for this lab and range play **noisy-guest** (a ping sweep and SSH guessing against the shelter network) |
| Paperwork | LIVE sign-off and lab agreements on file |

## What students learn

- **Wireless security settings**: strong encryption (WPA3; WPA2 only
  where old devices need it; never WEP, WPS or original WPA), a strong
  passphrase, client isolation for guests, separate networks for guests
  and staff.
- **Signal leakage**: lower transmit power and good placement keep the
  network inside the building.
- **Detective controls**: a sensor on the access point's uplink, alerts
  on attacks between clients, and watching who uses the most of a small
  link.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 3.2.A, 3.2.B, 3.5.A,
3.5.C, 3.5.D, 3.5.E; Network+ 4.3; Security+ 4.1, 4.4.

## Part A: Design (30 minutes)

1. **Write the shelter's two networks:**

   | Network | Who uses it | SSID | Security | Client isolation | Reaches |
   |---|---|---|---|---|---|
   | Families | | | | | |
   | Volunteers | | | | | |

2. **Write the wireless policy** for the shelter in five lines (who gets
   the volunteer passphrase, how often it changes, what guests may not
   do, who to tell about problems, when Wi-Fi is off).

## Part B: Configure ap-01 (45 minutes)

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

## Part C: The noisy guest (45 minutes)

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

## Part D: Report (30 minutes)

13. Write the shelter's one-page report: the wireless configuration
    (every setting and why), the detective controls and where they sit,
    the impact of each on the families and volunteers, and the risk that
    remains.

## Evidence of learning

- The network design, the policy, and every setting you changed.
- The signal readings per power step.
- The incident answer with evidence, the detection-method comparison,
  and the report.

## Debrief

What you learned. Answer each mission question with evidence from this lab, then the last question.

1. **Mission question 1.** Which wireless settings protect a shared network, and what does each one stop? Cite the evidence that proves your answer.
2. **Mission question 2.** Which detective controls catch a misbehaving user, and what do they cost? Cite the evidence that proves your answer.
3. In Lab 4 you spotted an evil twin from the user's side. Now that you configured the access point, what would you tell the shelter's volunteers to check so families don't join a twin?

## Reset

Run noisy-guest --stop, restore **baseline-lab18** on ap-01, remove the
queue on rsw-01, and switch Wi-Fi off on ep-02 and ep-03:

```
sudo nmcli radio wifi off
```

## Notes for parallax (draft only)

- sen-RT1's guard allows traffic out only on its one lab port. A lab Wi-Fi
  adapter needs a guard change (second lab interface, still 10.44.0.0/16
  only). Until then, the noisy guest can be the wired sen-RT1 on a port
  bridged into the families' VLAN.
- Exact WiFi field names should be checked on the cAP ax's RouterOS
  version during the dry run.
