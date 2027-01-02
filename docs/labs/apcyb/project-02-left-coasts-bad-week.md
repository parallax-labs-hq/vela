# Project 2: Left Coast's bad week

![A crowd in hoodies fills a painted city square at night. A giant green screen shows the slashed zero of Null Society.](https://parallax-labs.org/brands/null-society/art/crowd-wide.webp)

> **Status: DRAFT for review (2026-12-15).** Not yet run on real gear.
> Built from the single-topic labs listed below, now archived as
> review material. Tools marked *(to build)* don't exist yet; see
> [Tools to build](README.md#tools-to-build).

**Left Coast Boardshop** is the online skate and snowboard company headquartered in [Kestrel Bay](../kestrel-bay.md), and a client of **Seawall Security**, the firm you work for. Its week goes badly. Monday **Null Society**'s phishing message, "You won a free board!", lands in Left Coast staff inboxes, and Mr. Gary Pendergast, a Kestrel Bay High teacher and loyal Left Coast customer who has never stood on a board, forwards it to the whole faculty "to be safe". Wednesday someone starts guessing passwords on a staff computer. Friday a second Wi-Fi network with Left Coast's name appears in Glitch & Grind, the gaming café downstairs. Your team runs Seawall's SOC for the whole week on the same range: find each attack in Vela, prove what it reached, and put the control in place that stops it next time.

| | |
|---|---|
| Unit | 1 |
| Days | 6 (about 300 minutes) |
| Mode | LIVE |
| Team | Red cell (1 to 2, runs the range plays), blue cell (3 to 4, the SOC), scribe |
| Devices | vela-01, sen-N1, ep-01, ep-02, ep-10, sen-RT1, ap-01, ap-02, analyst seats |
| Missions | A. Phish in the queue (2 days); B. Who's guessing? (2 days); C. Twin networks (2 days) |

> **Authorization, isolation, consent.** Every mission below states its
> own rules. They all come down to one: attacks run only from sen-RT1,
> only against the lab targets in the loaded scope
> (sudo vela-play scope cyb-p02), on the closed lab network,
> with a supervising adult in the room. Every person and record is made up.

## Briefing

What you already know. Answer in two or three lines each before you
start; there are no wrong answers.

- What makes you trust a message enough to click its link?
- Your phone sees two Wi-Fi networks with the same name. How would you choose?

## Mission questions

Your team must be able to answer these by the end of the campaign. Keep
them in view while you work: each mission adds evidence.

1. How do attackers trick people instead of breaking machines, and what evidence does each trick leave in Vela?
2. Which controls stop phishing, password guessing and a fake network, and how do you prove each one works?
3. What should every Left Coast Boardshop employee know by Monday, in one page?

## Range setup: before you start

The team's **range lead** (a rotating role) gets the range ready with the
[setup guides](../../range-builds.md) before each mission.
A **supervising adult** signs off LIVE mode and is in the room whenever
sen-RT1 runs ([classroom use](../../classroom-use.md)).

### For Mission A: Phish in the queue

| Item | Ready when |
|---|---|
| Range | vela-01, sen-N1, ep-01, ep-02 and ep-10 each end vela-check in **READY**; Vela is in **LIVE** mode on the lab network |
| Practice inbox | vela-mail on vela-01 shows the Mission A message set (12 made-up messages to staff at leftcoastboardshop.example) at http://10.44.0.10:8025 |
| Lure page | The made-up Left Coast Boardshop sign-in page answers at http://10.44.0.70:8081 and is listed as a lure in the message set |
| The click | During Part B, from ep-02, open the lure link once (the "staff member who clicked"); ep-01 opens only the real staff page. Students must not know which endpoint clicked |
| Paperwork | LIVE sign-off and every student's lab agreement on file ([classroom use](../../classroom-use.md)) |

### For Mission B: Who's guessing?

| Item | Ready when |
|---|---|
| Range | vela-01, sen-N1, sen-RT1 and ep-01 each end vela-check in **READY**; Vela in **LIVE** mode |
| Lab accounts on ep-01 | The made-up accounts for this mission exist: on ep-01, **sudo vela-play scope cyb-p02** then **sudo vela-play accounts --start** (from the instructor play pack; each pair gets one account name) |
| Profile page | The made-up "Meet the team" page for those accounts (names, pets, birthdays, teams), served by the accounts play at http://10.44.0.61:8091/team.html, is open on the analyst seats |
| Red team | You sit at sen-RT1. Range play **guess-ssh** is ready, aimed at ep-01 only |
| Paperwork | LIVE sign-off and lab agreements on file |

### For Mission C: Twin networks

| Item | Ready when |
|---|---|
| Range | vela-01, sen-N1, ep-02 and ep-10 each end vela-check in **READY**; Vela in **LIVE** mode |
| Real guest network | ap-01 adds a second SSID **LeftCoast-Guest**, WPA2/WPA3 with the passphrase on the "guest card", transmit power at its lowest |
| The twin | ap-02 (any spare access point, reset to factory first) broadcasts **LeftCoast-Guest** with **no password**, lowest power, on a different channel; its LAN port goes to a mirrored port on sw-01. It hands out no gateway and no DNS |
| ep-02 | Wi-Fi switched on for this mission only (sudo nmcli radio wifi on); keyboard and screen attached as the survey range |
| HTTPS site | WorstBuy's web store also answers on https://10.44.0.70:3443 with a lab certificate that ep-02 trusts |
| Paperwork | LIVE sign-off and lab agreements on file |

## What you learn

### Mission A: Phish in the queue

- Phishing works on **people**: urgency, authority, fear and curiosity
  push someone to act before they check.
- A message carries **evidence**: the real sender address, the reply-to,
  where a link really goes, and what it asks you to do.
- One reported message is a **lead**. The analyst's next question is who
  else got it and **who clicked**, and the network can answer that.

### Mission B: Who's guessing?

- An online password attack leaves a **pattern**: many failed sign-ins in
  a short time, at odd hours, from one place, against one account or
  many.
- Passwords built from **personal details** fall first, because
  attackers build word lists from what people post.
- **Long, random, unique** passphrases, a password manager and
  multi-factor authentication (MFA) defeat guessing.

### Mission C: Twin networks

- An **evil twin** copies a network's name. A survey shows the
  differences: the access point's hardware address (BSSID), channel,
  signal and security.
- On an open or untrusted network, anything sent **without encryption**
  can be read by whoever runs it. **HTTPS** keeps the content private
  even on an evil twin.
- Good habits: check the exact network name, prefer a known network or
  your phone's hotspot, and know what a VPN does and does not protect.

## Objectives this campaign meets

Kept in [labs.json](../labs.json): AP Cybersecurity 1.1.A, 1.1.B, 1.1.C, 1.2.A, 1.2.B, 1.2.C, 1.3.B, 1.3.C, 2.1.A, 3.2.B, 3.5.E, 4.4.D, skill 3.D; Security+ 2.2, 2.4, 4.6, 5.6.

## Mission A: Phish in the queue (2 days)

Left Coast Boardshop's help desk sends Seawall a pile of messages staff reported as
suspicious. Students work the **phishing queue** like a security
operations center (SOC) analyst: sort real from fake by the evidence in
each message, then use Vela to answer the question that matters most:
**did anyone take the bait?** Allow two class periods (about 100
minutes).

Leans on College Board Scenario 1A, Detecting Phishing Messages.

**Roles for this mission:** Pairs.

> **Authorization, isolation, consent.** Every message, name, link and
> account is made up for this mission. The lure page lives on ep-10 inside the
> closed lab network and keeps nothing anyone types. Never open, forward
> or test a real suspicious message from your own accounts: report it to
> the person who runs that account.

### Part A: Work the queue (40 minutes)

1. **Open the practice inbox.** In Brave, go to
   http://10.44.0.10:8025. You see the Left Coast help desk's "Reported"
   folder.
2. **Read one message like an analyst.** Open the first message and find
   four pieces of evidence, writing each in your log:

   | Evidence | Where to find it |
   |---|---|
   | Real sender address | The address after the display name, not the name itself |
   | Reply-to | The message's headers (the "Headers" tab) |
   | Where each link goes | Hover over the link and read the address at the bottom of the window. **Do not click** |
   | What it asks you to do, and how fast | The body: a deadline, a threat, a prize, a request for a code |

3. **Sort the queue.** For every message, decide **phish**,
   **legitimate** or **can't tell yet**, and name the tactic (urgency,
   authority, intimidation, curiosity, familiarity) with the line of text
   that shows it.
4. **Check the links without clicking.** Copy one suspicious link into
   the [CyberChef](http://10.44.0.10:8040/cyberchef/) "Defang URL"
   recipe, which makes it safe to paste into a report. Note the host and
   path it points to.

   **You should see:** a defanged address such as hxxp://10[.]44[.]0[.]70...

### Part B: Did anyone click? (40 minutes)

The range lead tells the class: "One lure address is confirmed. Find
out whether anyone on the network opened it."

5. **Open Vela.** Go to http://10.44.0.10:8040 and find the LIVE banner
   (solid line, pulsing dot): this is the real lab network.
6. **Search the event stream for the lure's address and port.** Open the
   Event stream panel and filter for the lure host from step 4.

   **You should see:** HTTP events to that address, each with the source
   address of the machine that opened it.
7. **Name the endpoint.** Match the source address to a device with the
   [lab address table](README.md#the-ap-cybersecurity-range). Write the
   time of the first visit.
8. **Check for a password.** Open the Alert queue. If someone typed into
   the lure, the alert **VELA Password sent over plain HTTP** shows the
   same source address. Read the alert's **What happened** and **Why it
   matters**.
9. **Open a case.** In the Cases panel, create a case named after the
   lure, add the HTTP events and any alert, and write a two-sentence
   summary: who clicked, when, and whether a password was sent.

### Part C: Respond and teach (20 minutes)

10. **Recommend the response.** For the endpoint that clicked, list the
    next three actions in order (for example: reset the account's
    password, check for other sign-ins, block the lure address at the
    router). Say which are **preventive**, **detective** or
    **corrective**.
11. **Write a staff guide.** Half a page for Left Coast staff: the three
    signs that caught the most phish in your queue, and what to do with
    a suspicious message (report it, never forward it to friends).

### Evidence from Mission A

- The sorted queue with a tactic and a quoted line for each phish.
- The case in Vela: lure address, endpoint, time, password yes or no.
- The response list and the staff guide.

Review material: the archived lab [Phish in the queue](archive/lab-02-phish-in-the-queue.md) has its own briefing and debrief questions for practice.

## Mission B: Who's guessing? (2 days)

Someone is trying to sign in to Left Coast Boardshop's staff server over and over.
Students watch a **password-guessing attack** happen live, read the
evidence it leaves on the network and on the server, and then find out
which of their own made-up passwords would have survived. Allow two class
periods (about 100 minutes).

Leans on College Board Scenario 1B, Detecting Unauthorized Logins.

**Roles for this mission:** Pairs.

> **Authorization, isolation, consent.** The only target is ep-01, and
> only the made-up accounts this mission creates on it. sen-RT1's guard keeps
> every attack on the lab network. Every password is made up: never type
> a password you use anywhere else, not even as an example. Guessing
> passwords on any system you don't own is a crime.

### Part A: Set a password (10 minutes)

1. **Read your account's profile** on the "Meet the team" page. Each pair
   is one made-up staff member.
2. **Choose a password the way a busy person would.** Write it on the
   slip the range lead hands out and fold it. Use only the profile's
   details or a common word, **nothing real**. The range lead sets it
   on ep-01 for your account.

### Part B: Watch the attack (30 minutes)

3. **Open Vela** at http://10.44.0.10:8040 and keep the Alert queue and
   Event rate panels in view.
4. **The red team starts.** The range lead runs range play
   **guess-ssh** on sen-RT1: it builds a word list from the "Meet the
   team" page and tries it against every lab account on ep-01's SSH
   service, slowly enough to watch.

   **You should see:** within a minute, the alert **VELA SSH login
   guessing: many connections to SSH**, with sen-RT1's address as the
   source and ep-01 as the destination, and the event rate climbing.
5. **Fill the evidence table** while it runs:

   | Question | Your answer | Proof (panel and line) |
   |---|---|---|
   | Which address is guessing? | | |
   | Which service and port? | | |
   | When did it start? | | |
   | How many tries per minute? | | |
   | Is it one account or many? | | |

6. **Look from the server's side.** The range lead projects ep-01's
   sign-in log (sudo journalctl -u ssh --since "10 min ago"). Find a
   failed line for your account and copy its time and source address.
   **You should see:** lines that read "Failed password for" with an
   account name and "from 10.44.0.48".
7. **The play ends** and prints which accounts it got into. Did yours
   fall? Write which detail from the profile gave it away.

### Part C: Beat it (40 minutes)

8. **Rate every password in the class** (from the play's summary) as
   weak, fair or strong, and say why for each weak one: personal detail,
   common word, short, or reused pattern.
9. **Make a passphrase.** Pick four random words (roll dice or use the
   word cards), add nothing personal, and write it on a new slip. The
   range lead sets it and runs guess-ssh again.

   **You should see:** the same alert in Vela (the attack is still
   visible), but no account falls.
10. **Estimate the math.** A word list of 10,000 words and a four-word
    passphrase: how many combinations? At the play's rate per minute,
    about how long would a full search take?
11. **Recommend three controls** for Left Coast's staff server (for
    example: lock an account after several failures, require MFA, allow
    SSH only from the admin network). For each, say which part of the
    evidence table it would have changed.

### Evidence from Mission B

- The evidence table with proof for every answer.
- The password ratings and the passphrase calculation.
- Three recommended controls tied to the evidence.

Review material: the archived lab [Who's guessing?](archive/lab-03-whos-guessing.md) has its own briefing and debrief questions for practice.

## Mission C: Twin networks (2 days)

Left Coast Boardshop staff work from cafés and airports. Today the lab has **two
Wi-Fi networks with the same name**: one is Left Coast's guest network, the
other is an **evil twin** someone set up nearby. Students survey the air
to tell them apart, then watch from the eavesdropper's seat what an open
network gives away, and what encryption hides. Allow two class periods
(about 100 minutes).

Leans on College Board Scenario 1C, Public Wi-Fi and verifying network
authenticity.

**Roles for this mission:** Groups of three: surveyor, user, eavesdropper.

> **Authorization, isolation, consent.** Both networks belong to the lab,
> run at low power and are switched off at the end of class. The twin is
> wired only to the closed lab network. Only ep-02 joins either network;
> **never join a lab network from your own phone or laptop**, and never
> set up a network named after a real business. Every account is made up.

### Part A: Survey the air (25 minutes)

1. **At ep-02, list the networks it can hear.** Sign in as **student**
   and type:

   ```
   nmcli -f SSID,BSSID,CHAN,SIGNAL,SECURITY dev wifi list
   ```

   **You should see:** two rows named LeftCoast-Guest.
2. **Compare the twins** in a table: BSSID, channel, signal, security.
   Which differences would a normal user never notice?
3. **Check against the guest card.** Left Coast's guest card lists the
   network name, that it uses a password, and the first half of the
   real access point's BSSID. Which network is real? Write the evidence.

### Part B: The eavesdropper's seat (35 minutes)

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

### Part C: Encryption on the same twin (25 minutes)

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

### Part D: The public Wi-Fi guide (15 minutes)

12. Write a half-page guide for Left Coast staff traveling for work: how to
    check a network's name, what never to do on untrusted Wi-Fi, when a
    VPN helps (it encrypts traffic to the company) and what it does not
    fix (a fake login page is still fake).

### Evidence from Mission C

- The survey table and the evidence that identifies the real network.
- The captured HTTP sign-in (your own made-up account) and the HTTPS
  comparison table.
- The staff guide.

Review material: the archived lab [Twin networks](archive/lab-04-twin-networks.md) has its own briefing and debrief questions for practice.

## Evidence of learning

Scored with the [campaign rubric](README.md#how-campaigns-are-scored).

Everything listed under each mission's evidence, plus the campaign's
deliverable:

- A week-in-review incident report with one finding per attack (evidence, impact, control) and a one-page staff awareness sheet.

## Debrief

What you learned. Answer each mission question with evidence from this
campaign (name the mission it came from), then the last question.

1. **Mission question 1.** How do attackers trick people instead of breaking machines, and what evidence does each trick leave in Vela? Cite the evidence that proves your answer.
2. **Mission question 2.** Which controls stop phishing, password guessing and a fake network, and how do you prove each one works? Cite the evidence that proves your answer.
3. **Mission question 3.** What should every Left Coast Boardshop employee know by Monday, in one page? Cite the evidence that proves your answer.
4. Look back: in Campaign 1 you profiled adversaries by motive and skill. Which profile fits each of this week's attacks, and what evidence decides it?

## Reset

### After Mission A

Empty the inbox's "Handled" folder, clear the lure page's visit log and
restart vela-mail to reload the message set.

### After Mission B

Run **sudo vela-play accounts --remove** on ep-01 to delete the lab
accounts and stop the team page, and shred the password slips.

### After Mission C

Power off ap-02. On ap-01, remove the LeftCoast-Guest SSID. On ep-02,
switch Wi-Fi off again:

```
sudo nmcli radio wifi off
```

## Notes for parallax (draft only)

- Merged 2026-12-15 from Labs 2, 3, 4 (now in [archive](archive/)) into one campaign (parallax chose 16 campaigns).

### From Mission A

- Tools to build: vela-mail is **built** (2026-12-22, draft): a local inbox on vela-01,
  web on port 8025, Mailpit if installed else a built-in inbox. The lure
  page on ep-10 is **built** (2026-12-29, draft) as range play `lure-page`.
  See [Tools to build](README.md#tools-to-build).
- Port 8025 is served by vela-mail; 8081 is served by `lure-page --start`
  on ep-10 (it logs visits and stores nothing typed).
- The 12-message set (8 phish, 4 legitimate) and its answer key go on
  the instructor site.

### From Mission B

- Range plays guess-ssh and accounts: **built** (2026-12-15). guess-ssh
  wraps CeWL (word list from the profile page) and Hydra against ep-01 SSH
  only, with a fixed rate; accounts creates and removes the made-up
  accounts and serves the team page from the pack (2026-12-20). The
  range lead's line: sudo vela-play guess-ssh --start --target 10.44.0.61
  --users data/users-cyb-p02.txt --from-page http://10.44.0.61:8091/team.html
  (the pack's data/ folder is /var/lib/vela/plays/data).
- Expected results per account go on the instructor site.
- Check that the VELA SSH login guessing rule fires at the play's rate.

### From Mission C

- ap-02 can be any spare consumer router reset to factory, low power, no
  internet port in use. A provisioning note for "a twin AP" may be worth
  a short guide.
- HTTPS on ep-10 is **built** (2026-12-22, draft): range play https-door puts a TLS
  front on ep-10 using the team's lab cert; for this mission use --port 3443.
- ep-02 needs a **student** account (made-up, no sudo except nmcli via a
  sudoers rule); add it to the ep provisioning if you like this mission.
