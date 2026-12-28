# Lab 4: Twin networks

> **Archived 2026-12-15: review material.** Now part of [Campaign 2: Left Coast's bad week](../project-02-left-coasts-bad-week.md). Use this page to review one topic on its own; teams run the project.

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Part C needs HTTPS on ep-10 *(to build)*.

Left Coast Boardshop staff work from cafés and airports. Today the lab has **two
Wi-Fi networks with the same name**: one is Left Coast's guest network, the
other is an **evil twin** someone set up nearby. Students survey the air
to tell them apart, then watch from the eavesdropper's seat what an open
network gives away, and what encryption hides. Allow two class periods
(about 100 minutes).

Leans on College Board Scenario 1C, Public Wi-Fi and verifying network
authenticity.

| | |
|---|---|
| Unit | 1 · Introduction to Security |
| Mode | LIVE on the closed lab network |
| Teams | Groups of three: surveyor, user, eavesdropper |
| Devices | ap-01, ap-02 (the twin), vela-01, sen-N1, ep-02 (survey and user machine), ep-10, analyst seats |

> **Authorization, isolation, consent.** Both networks belong to the lab,
> run at low power and are switched off at the end of class. The twin is
> wired only to the closed lab network. Only ep-02 joins either network;
> **never join a lab network from your own phone or laptop**, and never
> set up a network named after a real business. Every account is made up.

## Briefing

What you already know. Answer in two or three lines each before you start; there are no wrong answers.

- How do you decide which Wi-Fi network to join in a café?
- What does the padlock in a browser's address bar mean to you?

## Mission questions

Your team must be able to answer these by the end of the lab. Keep them in view while you work.

1. How can you tell a real network from an evil twin that copies its name?
2. What can whoever runs a Wi-Fi network read, with and without encryption?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../../range-builds.md), before the lab starts. A
**supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../../classroom-use.md)).

| Item | Ready when |
|---|---|
| Range | vela-01, sen-N1, ep-02 and ep-10 each end vela-check in **READY**; Vela in **LIVE** mode |
| Real guest network | ap-01 adds a second SSID **LeftCoast-Guest**, WPA2/WPA3 with the passphrase on the "guest card", transmit power at its lowest |
| The twin | ap-02 (any spare access point, reset to factory first) broadcasts **LeftCoast-Guest** with **no password**, lowest power, on a different channel; its LAN port goes to a mirrored port on sw-01. It hands out no gateway and no DNS |
| ep-02 | Wi-Fi switched on for this lab only (sudo nmcli radio wifi on); keyboard and screen attached as the survey range |
| HTTPS site *(to build)* | The Parallax Supply Co. store also answers on https://10.44.0.70:3443 with a lab certificate that ep-02 trusts |
| Paperwork | LIVE sign-off and lab agreements on file |

## What students learn

- An **evil twin** copies a network's name. A survey shows the
  differences: the access point's hardware address (BSSID), channel,
  signal and security.
- On an open or untrusted network, anything sent **without encryption**
  can be read by whoever runs it. **HTTPS** keeps the content private
  even on an evil twin.
- Good habits: check the exact network name, prefer a known network or
  your phone's hotspot, and know what a VPN does and does not protect.

## Objectives this lab meets

Kept in [labs.json](../../labs.json): AP Cybersecurity 1.3.B, 1.3.C, 3.2.B,
3.5.E; Security+ 2.2, 2.4.

## Part A: Survey the air (25 minutes)

1. **At ep-02, list the networks it can hear.** Sign in as **student**
   and type:

   ```
   nmcli -f SSID,BSSID,CHAN,SIGNAL,SECURITY dev wifi list
   ```

   **You should see:** two rows named LeftCoast-Guest.
2. **Compare the twins** in a table: BSSID, channel, signal, security.
   Which differences would a normal user never notice?
3. **Check against the guest card.** Left Coast Boardshop's guest card lists the
   network name, that it uses a password, and the first half of the
   real access point's BSSID. Which network is real? Write the evidence.

## Part B: The eavesdropper's seat (35 minutes)

4. **The user joins the twin.** At ep-02:

   ```
   sudo nmcli dev wifi connect LeftCoast-Guest bssid TWIN-BSSID
   ```

   Replace TWIN-BSSID with the twin's BSSID from step 2.
5. **The user signs in to DVWA over plain HTTP.** In the browser on
   ep-02, open http://10.44.0.70/ and sign in with the made-up account on
   your team card.
6. **The eavesdropper reads it.** On an analyst seat, open Vela at
   http://10.44.0.10:8040, open the Packet viewer, and pick the newest
   capture from sen-N1 for ep-02's Wi-Fi address.

   **You should see:** the HTTP request with the username and password in
   readable text, and the alert **VELA Password sent over plain HTTP**.
7. **Write what else leaked:** which site, which page, the browser, and
   any cookie.

## Part C: Encryption on the same twin (25 minutes)

8. **The user signs in to the HTTPS store.** Still on the twin, open
   https://10.44.0.70:3443 and sign in with the store account on your
   team card.
9. **The eavesdropper looks again.** Open the newest capture.

   **You should see:** a TLS handshake and "Application Data" records,
   but no username, password or page content.
10. **Fill the comparison table:**

    | What the eavesdropper can see | HTTP | HTTPS |
    |---|---|---|
    | Which server you contacted | | |
    | Which page you opened | | |
    | Your password | | |
    | When and how much you sent | | |

11. **Disconnect and forget the twin:**

    ```
    sudo nmcli con delete LeftCoast-Guest
    ```

## Part D: The public Wi-Fi guide (15 minutes)

12. Write a half-page guide for Left Coast Boardshop staff traveling for work: how to
    check a network's name, what never to do on untrusted Wi-Fi, when a
    VPN helps (it encrypts traffic to the company) and what it does not
    fix (a fake login page is still fake).

## Evidence of learning

- The survey table and the evidence that identifies the real network.
- The captured HTTP sign-in (your own made-up account) and the HTTPS
  comparison table.
- The staff guide.

## Debrief

What you learned. Answer each mission question with evidence from this lab, then the last question.

1. **Mission question 1.** How can you tell a real network from an evil twin that copies its name? Cite the evidence that proves your answer.
2. **Mission question 2.** What can whoever runs a Wi-Fi network read, with and without encryption? Cite the evidence that proves your answer.
3. In Lab 2 a lure page collected a password over plain HTTP. How do today's results change your advice to staff about both lures and public Wi-Fi?

## Reset

Power off ap-02. On ap-01, remove the LeftCoast-Guest SSID. On ep-02,
switch Wi-Fi off again:

```
sudo nmcli radio wifi off
```

## Notes for parallax (draft only)

- ap-02 can be any spare consumer router reset to factory, low power, no
  internet port in use. A provisioning note for "a twin AP" may be worth
  a short guide.
- HTTPS on ep-10 is *(to build)*: a small TLS front with a lab
  certificate authority whose root ep-02 trusts.
- ep-02 needs a **student** account (made-up, no sudo except nmcli via a
  sudoers rule); add it to the ep provisioning if you like this lab.
