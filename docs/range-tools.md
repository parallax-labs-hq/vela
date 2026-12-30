# Range tools: vela-zone, vela-fault, rsw-fault and range plays

The range tools set up a lab the same way every class and put the range
back afterwards. An administrator runs them; students run the commands a
student lab tells them to and nothing else. Every tool stays inside the hard
rules: nothing leaves the closed lab network, and the red-team guard on
sen-RT still lets that workstation reach only `10.44.0.0/16`.

> **Device names.** Every Vela device is named for its role, such as ep-10, and
> this guide uses only those names. Running a second set of devices on the same
> network as a class? Put **px-** in front of the name and add 100 to the
> address: px-ep-10 is 10.44.0.170. Do the same wherever this guide shows a
> name or an address.

> **First run.** These tools are written but have **not yet run on lab gear**
> (2026-12-15). Where a result differs from what a guide says, report it so
> the guide is corrected; do not work around it.

The commands are installed by `vela-setup` for the roles that use them:

| Command | On | What it does |
|---|---|---|
| `vela-hardware` | every provisioned device | Checks the device's own drives, memory, temperature, space and network ports, once a day and at every start, and shows a warning in Vela |
| `vela-instances` | ep-10 (the practice target) | Runs a Juice Shop for every team: start, stop, reset and undo, and shows each team's progress in Vela |
| `vela-trials` | ep-10 | Runs The Open Door, Null Society's command-line game, with a sealed copy for every student |
| `vela-https` | vela-01 | Encrypts the dashboard, shows its certificate's fingerprint, and pairs ep-10 so Vela's buttons work: [trust the certificate](setup/provision-vela-01.md#trust-the-certificate) |
| `vela-ctfd` | vela-01 | Turns on CTFd, the scoreboard, and gives its address. Accounts, teams, scores and challenges are then run from Vela |
| `vela-helper` | vela-01 | Installs the AI triage helper: a small model that suggests what alerts mean, for students to check (cyb-p01) |
| `vela-watch` | endpoints with Animus | Raises an alert when a file is read, changed or deleted (cyb-p12, cyb-p15). Guide: [watch a file](setup/animus-endpoint.md#optional-watch-a-file) |
| `vela-zone` | every provisioned device | Moves the device into a lab zone (a VLAN subnet) and back to zone 0 |
| `vela-fault` | endpoints (ep-01 … ep-29) | Plants and clears named, harmless faults for troubleshooting labs |
| `vela-play` | endpoints and sen-RT | Runs range plays: setup steps on an endpoint, scope-checked red-team steps on sen-RT |
| `rsw-fault.rsc` | rsw-01, sw-01, ap-01 | A RouterOS script that plants and clears router and access-point faults |
| `rsw-lab.rsc` | rsw-01, sw-01, ap-01 | A RouterOS script that builds a lab's profile on top of provisioning (guest VLAN, zones, branch links, IPv6) and resets it |
| `school-guard.rsc` | rsw-01, ap-01 | A RouterOS script that limits school workstations on the lab Wi-Fi to vela-01 and the practice target, and keeps sen-RT1 and everything else away from them. On or off: [classroom Wi-Fi, step 9](setup/classroom-wifi.md#step-9-turn-on-the-school-guard) |
| `snmp-read.rsc` | rsw-01, sw-01, ap-01 | A RouterOS script that lets vela-01, and nothing else, read the switch's port tables for the Network Map (read-only SNMPv3). On or off: [real cables on the Network Map](setup/network-map-cables.md) |
| `vela-wiring` | vela-01 | Reads those port tables every minute, so the Network Map shows the real cables: on, off, status, show. Same guide |
| `vela-ready` | vela-01 | Checks the whole lab before class: missing devices, wrong or duplicate addresses, stray routers, internet leaks, slow links, blind sensors. LIVE mode, on the confirmed lab network only. Guide: [is the lab ready?](setup/lab-ready-check.md) |
| `lab-read.rsc` | rsw-01, sw-01, ap-01 | A RouterOS script that adds and removes the read-only "lab-read" sign-in for students |
| `vela-media` | ep-02 with `--media` | The Campaign 5 media server practice: is sharing on, and put it back after class |
| `vela-sandbox` | sen-N1, Capitolium | The RED sandbox: test the seal, start, run a mission, stop |
| `vela-hunt` | ep-02 | Builds and removes the Campaign 10 command-line scavenger hunt (the analyst account, folders and clues) |
| `vela-race` | endpoints and the ops seat | The key-length race: brute-forces toy keys and factors tiny RSA moduli, with timings (cyb-p12) |
| `vela-mail` | vela-01 | A local-only practice inbox for the phishing lab (cyb-p02); the unit `vela-mail`, web inbox on port 8025 |
| `vela-door` | the endpoint with the sensor kit (ep-03) | A door-contact and motion sensor service that sends events to vela-01 (cyb-p04); the unit `vela-door` |

---

## vela-hardware: catch hardware trouble early

Every Linux device checks itself once a day and at every start. Trouble shows
in Vela as **HARDWARE** at the top of the screen, and in the **Hardware check**
panel (Admin view) with what to do about it. The device keeps the report and
sends it when the lab network is back.

    sudo vela-hardware           check now, and update Vela
    sudo vela-hardware fixed     after a repair: forget the old errors, check again
    sudo vela-hardware --look    check now, change and send nothing

| It checks | It warns about |
|---|---|
| Drives | The drive's own health report, a read test, errors in the system log, a drive that dropped out or is gone, a loose slot, a second drive that is not in use |
| Memory | Less memory than before, errors the computer reported |
| Temperature | Processor at 85 °C or more (Raspberry Pi 75 °C), NVMe drives at 70 °C, SATA drives at 60 °C |
| Space | Less than 5% or 4 GB free on a Vela disk |
| Network ports | A lab port that is gone, a slow link, damaged packets, a plug that keeps dropping |
| Power | A power supply that is too weak (Raspberry Pi) |

**What leaves the device:** the lines you see, sent to vela-01 over the lab
network only. No serial numbers and no addresses. **What it cannot see:**
MikroTik gear and the Windows admin console, and a part that fails without
any sign. It does not replace a backup.

It never writes to the drives it tests. Pi 5 cost (estimate): about 5 seconds
of light work a day. The timer also looks once an hour whether a report still
has to be delivered.

The auto-install USB runs a shorter check before it erases a disk, and
watches the drive during the install
([what the drive checks first](setup/auto-install-usb.md#what-the-drive-checks-first)).

> Tested on virtual machines with made-up faults (2026-12-25). Not yet run on
> real drives, a Raspberry Pi or real network ports.

---

## vela-instances: a Juice Shop for every team

ep-10 runs one **class store** and, when you want them, a store for each team.
Teams can't change each other's stores by accident, and you can clean one
without touching the rest.

> **First run.** Tested with real Juice Shop copies in the cloud (2026-12-26).
> Not yet run on ep-10.

### Give every team a store

On ep-10, with your number of teams in place of 4:

| Option | Fill in | What it does |
|---|---|---|
| **teams** | 4 | How many team stores run: 1 to 12. 0 removes them all |

```
sudo vela-instances teams 4
```

**You should see:** one line for each store, with **up** next to it.

| Store | Address |
|---|---|
| Class store | http://10.44.0.70:3000 |
| Team 1 | http://10.44.0.70:3001 |
| Team 2 | http://10.44.0.70:3002 |
| ... | One number higher for each team, up to Team 12 at 3012 |

Each team's store shows its team number in its name, such as "WorstBuy, Team 2".

### Reset a store

| Option | Fill in | What it does |
|---|---|---|
| **reset** | team-2 | Which store to clean: store (the class store), team-1 to team-12, or teams for every team store (it asks first) |

```
sudo vela-instances reset team-2
```

**You should see:** "team-2 is clean" within a few seconds. Students can leave
the store open in their browsers; they only need to reload the page.

**Reset the wrong one?** The progress was saved first. Put it back:

```
sudo vela-instances undo team-2
```

### Reset from Vela, with buttons

Admins can reset, undo, start and stop stores from Vela's **Challenges** view.
Set it up once.

1. **vela-01:** if nobody signs in to Vela yet, add yourself, with your own name
   in place of admin1. From then on everyone needs a sign-in
   ([student sign-ins](setup/provision-vela-01.md#optional-ask-for-a-sign-in-on-the-dashboard)):

```
sudo vela-accounts add admin1 --level admin
```

2. **vela-01:** get a code for ep-10:

```
sudo vela-https pair ep-10
```

   **You should see:** a line that starts with sudo vela-instances pair.

3. **ep-10:** type that line within 10 minutes. It looks like this:

```
sudo vela-instances pair XXXX-XXXX-XXXX-XXXX-XXXX-XXXX
```

   **You should see:** "ep-10 takes orders from Vela's Challenges view".

4. **Your browser:** open Vela, sign in and select **Challenges**:

```
https://10.44.0.10:8443
```

   **You should see:** **Reset** and **Stop** under each store. A browser warning
   first? [Trust vela-01's certificate](setup/provision-vela-01.md#trust-the-certificate).

To stop taking orders, on ep-10:

```
sudo vela-instances unpair
```

### The other commands

See every store, its state and how many challenges are solved:

```
sudo vela-instances
```

Turn one store off:

```
sudo vela-instances stop team-2
```

Turn it back on, with its progress:

```
sudo vela-instances start team-2
```

See who reset what, and when:

```
sudo vela-instances log
```

### Good to know

- **Progress lasts** from one class to the next, even if ep-10 is turned off. Only a reset clears it.
- **In Vela,** admins get a **Challenges** view with a Juice Shop panel and a DVWA panel. Students don't see it.
- **One team per computer.** A browser keeps one sign-in for all of ep-10's stores, so two teams should not share a computer without signing out.
- **Nothing locks a store.** A team that types another team's address can open that store.
- **"94" is the number of challenges that can work here.** Juice Shop has 118: 18 are switched off for safety, and 6 need an AI model or the internet.
- **DVWA** can be started and stopped (use the name dvwa). To clean it, open DVWA, go to **Setup / Reset DB** and select **Create / Reset Database**.
- **The Juice Shop version is fixed** (20.5.0), so challenges don't change in the middle of a unit.
- **Memory:** 95 to 130 MB per store when idle in the test, and never more than 512 MB for a team store. Made for ep-10, not for a Raspberry Pi.
- **To change a store's look,** edit its folder in [deploy/targets/look](../deploy/targets/look) (colors and pictures) or its settings file next to it (products and prices), then update ep-10.

---

## vela-trials: The Open Door, Null Society's game

The Open Door teaches the Linux command line with 32 short puzzles, called locks.
Each lock hides the password for the next. Students start at lock 32 and count
down to zero, and finishing opens [CTFd](#vela-ctfd-scores-teams-and-your-own-challenges)
for them. Every student gets a **seat**: their own sealed copy, with their own passwords.

| Where | What |
|---|---|
| [The lab version's page](https://parallax-labs.org/the-open-door-lab/) | The story, the sign-in line, and hints for every lock |
| [Student page](labs/apcyb/the-open-door.md) | Briefing, lock log, Debrief and scoring |
| [Instructor answer key](https://instructor.parallax-labs.org/the-open-door/) | The game pack to download, and every solution (needs a sign-in) |

> **First run.** All 32 locks were played from start to finish on 52 seats at once
> in the cloud (2026-12-28). Not yet run on ep-10.

### Put the game on ep-10

1. **ep-10:** connect the update network. Get the newest Vela:

```
sudo vela-setup --update
```

   **You should see:** "Image ready: vela-trials:1 (the terminal game)".

2. **ep-10:** disconnect the update network.
3. **adm-01:** open the [instructor answer key](https://instructor.parallax-labs.org/the-open-door/)
   and select **Download the game pack**. Then copy it to ep-10:

```
scp Downloads/the-open-door.tar.gz labadmin@10.44.0.70:
```

4. **ep-10:** install it:

```
sudo vela-trials install the-open-door.tar.gz
```

   **You should see:** "The Open Door is installed: 32 locks".

5. **ep-10:** make the seats. Use one line or both:

| Option | Fill in | What it does |
|---|---|---|
| **students** | 24 | A seat for each student: 1 to 40. 0 removes them all |
| **teams** | 4 | Seats that a team shares: 1 to 12. 0 removes them all |

```
sudo vela-trials students 24
```

   **You should see:** one line for each seat, with **up** next to it.

6. **ep-10:** test the seal. Do this before the first class and after every update:

```
sudo vela-trials check
```

   **You should see:** "The seal holds." **If any line says FAIL,** don't use the
   game. Turn the seats off with "sudo vela-trials students 0" and send the FAIL
   lines to the project chat.

### Students sign in

Students open the game's page on ep-10 and
pick their seat. The page writes their sign-in line:

```
http://10.44.0.70:2200
```

| Seat | Port | Sign-in line |
|---|---|---|
| student-01 to student-40 | 2221 to 2260 | ssh lock32@10.44.0.70 -p 2221 |
| team-1 to team-12 | 2201 to 2212 | ssh lock32@10.44.0.70 -p 2201 |

The password for lock 32 is **nothing**. Give each student the same number in the
game and in CTFd, so student-07 here is student-07 there.

### During class

| Command on ep-10 | What it does |
|---|---|
| sudo vela-trials | Every seat, and how many locks are open |
| sudo vela-trials repair student-07 | Puts every file back. Passwords and progress stay. Use it when a seat acts broken |
| sudo vela-trials keys student-07 | That seat's passwords, to move a stuck student along |
| sudo vela-trials reset student-07 | Starts over with new passwords. **teams**, **students** or **all** resets a group (it asks first) |
| sudo vela-trials undo student-07 | Takes the last reset back |
| sudo vela-trials stop student-07 | Turns one seat off. **start** turns it on again |
| sudo vela-trials log | Who was reset, and when |

Vela's **Null Society** panel shows the same progress and has the Reset button
([set the buttons up](#reset-from-vela-with-buttons)).

### Good to know

- **A lock counts as open** when its password is used to sign in to the next lock.
  Finding the password isn't enough.
- **Alone or in teams.** Students keep their own seats either way. CTFd adds up what
  a team's members open, and counts each lock once.
- **The seal.** A seat has no network at all, a disk nobody can write to, and limits
  on memory and programs. One student can hang their own seat, but nobody else's.
- **Memory:** about 27 MB for an idle seat. 52 seats used about 2 GB in the test.
- **After a restart** the seats come back by themselves, with progress kept.
- **Not in the backup yet:** a rebuilt ep-10 starts with a new game. Scores in CTFd are safe.
- **More chapters** can be added later. CTFd stays open for students who already finished.

---

## vela-ctfd: scores, teams and your own challenges

CTFd is the website where students see their challenges and scores. It runs on
vela-01 and looks like Null Society's own site. You run it from Vela's
**Challenges** view: make accounts, form teams, and write challenges.

> **First run.** Tested with a real CTFd and a real browser in the cloud
> (2026-12-28). Not yet run on vela-01.

### Turn it on

**Before you start:** do [Reset from Vela, with buttons](#reset-from-vela-with-buttons)
first. CTFd needs https, an admin sign-in and a paired ep-10.

1. **vela-01:** connect the update network. Get the newest Vela:

```
sudo vela-setup --update
```

2. **ep-10:** connect the update network. Get the newest Vela there too:

```
sudo vela-setup --update
```

3. **vela-01:** turn CTFd on. The first time, it downloads about 180 MB:

```
sudo vela-ctfd on
```

   **You should see:** "OK    CTFd is on: https://10.44.0.10:8444".

4. **vela-01:** disconnect the update network.
5. **Your browser:** open Vela, sign in as an admin and select **Challenges**.

   **You should see:** the panels **CTFd** and **Challenge editor**. Not there?
   Select **Reset layout** at the bottom left.

### Make the accounts

1. In the **CTFd** panel, set the number and the kind:

| Box | Fill in | What it does |
|---|---|---|
| The number | 24 | How many accounts: up to 40 students, or up to 12 teams |
| **students** | Pick this for most classes | student-01, student-02 and so on. Each student signs in alone |
| **team sign-ins** | Pick this to share | team-1, team-2 and so on. One sign-in for the whole team |

2. Select **Make accounts**.
3. Select **Print cards**, or **Copy**. **Vela shows the passwords only once.**
4. Cut the cards and hand them out. Keep your own list of who has which number.
   Never type a student's name into Vela or CTFd.

**Lost a card?** Open the student's line and select **New password**.

### Alone or in teams

Everyone starts alone. To form teams, set **Teams of** and select **Put students
in teams**. To move one student, open their line and pick a team, or **Plays
alone**.

- **A team's score** is the sum of what its members solved. Each challenge counts
  once, even if two members solve it.
- **Students who change teams** take what they solved with them.

### Who may sign in

Students can sign in to CTFd after they finish Null Society's terminal game,
[The Open Door](#vela-trials-the-open-door-null-societys-game). That happens by itself, within a minute. You can also open the door:

| Button | What it does |
|---|---|
| **Let in** | Lets one student in. Use it for someone who is stuck |
| **Lock** | Locks one student out |
| **Let everyone in** | No game needed. Use it for a class that skips the game |
| **Only those who finish** | Ends **Let everyone in**. Whoever finished, or was let in alone, stays in |
| **Lock everyone out** | Everyone has to finish the game again. Use it for a new class |

Students open this address and accept the browser warning the way
[you did for Vela](setup/provision-vela-01.md#trust-the-certificate):

```
https://10.44.0.10:8444
```

### Add challenges

**The quick way:** in the **Challenge editor**, select **Add the starter set**. It
adds eight challenges for the WorstBuy practice store, ready to use. They start
hidden: open each one and select **Show to students**.

**Null Society's Green Friday:** the first set for Platform Zero, 13 exhibits worth
235 points, with their pictures, evidence files and answers.

1. On your own computer, download the challenge file from the
   [Platform Zero page](https://instructor.parallax-labs.org/platform-zero/) on the instructor site. It holds
   the answers, so keep it off student devices.
2. In the **Challenge editor**, select **Load a file** and pick it.
3. Everything starts hidden. Next to **Green Friday**, select **Show all**.
4. Do students also play at home? Show all of **Home codes** too. Students type the codes they
   earned at home. They're worth no points here. They show you what each student did.

Students can play the same set at home, at
[platform-zero.parallax-labs.org](https://platform-zero.parallax-labs.org).

**Write your own:** select **New challenge**, fill it in and select **Save**. Then
select **Show to students**.

| Box | Fill in | What it is |
|---|---|---|
| **Title** | Which layer broke? | The name students see |
| **Tool** | Question | Question, Juice Shop, DVWA or Null Society |
| **Points** | 10 | What it is worth |
| **Built-in challenge** | Score Board | Only for the other tools: which of their challenges this is |
| **Group** | Week 1 | The heading students see it under |
| **Story** | The link light is off. Which layer do you check first? | The task |
| **Hints** | One per line | Free for students to open |
| **Answers** | One per line | Any of them counts. Only for Question and DVWA |
| **Course standards** | apcyb:5.6 | Only you see these |

**Who checks the answer?**

| Tool | How it is solved |
|---|---|
| Question | The student types the answer in CTFd |
| Juice Shop | By itself, within a minute, when the student's store or team's store shows it solved |
| DVWA | The student types an answer, because DVWA can't tell |
| Null Society | By itself. Vela adds the game's levels on its own |

Juice Shop points go to the team with the same name as the store: what team 2
solves in Team 2's store scores for team-2. The class store scores for nobody.
**Students who play alone have no store of their own,** so form teams for Juice
Shop challenges.

**Share a set:** **Save all to a file** leaves the answers out, so the file is safe
to share. **Load a file** adds the challenges you don't have yet, hidden.

### Start over

| Button | What it does |
|---|---|
| **Reset scores** (in a team's line) | Clears that team |
| **Reset every score** | Clears everyone |
| **Undo last reset** | Puts the scores back |
| **Freeze scoreboard** | Students keep seeing the scores as they are now. Good for the last ten minutes |

A challenge that was solved before the reset scores again only when it is solved
again, so reset the team's store or game seat too.

### The other commands

| Command on vela-01 | What it does |
|---|---|
| sudo vela-ctfd | Is it on, and where |
| sudo vela-ctfd off | Turns it off. Everything is kept |
| sudo vela-ctfd admin | The sign-in for CTFd's own admin pages. You rarely need them |

### Good to know

- **Backups** of vela-01 include CTFd ([backup](setup/backup-restore-vela-01.md)).
- **Points need a paired ep-10.** Otherwise anyone on the network could send made-up solves.
- **Memory:** CTFd used about 115 MB in the test, and never gets more than 1 GB. Made for vela-01, not for a Raspberry Pi.
- **CTFd's version is fixed** (3.8.9).

---

## vela-helper: the AI triage helper

A small AI model on vela-01 reads new alerts and suggests what they are. Students
check every call. At least one is wrong on purpose. It runs without internet, and
no alert leaves the lab. Why it works this way: [ADR 0011](decisions/0011-ai-triage-helper.md).

### Install it once

vela-01 needs the update network, 8 GB of memory and 2.5 GB of free space. On
vela-01, run:

```
sudo vela-helper on
```

**You should see:** **OK The AI helper is ready, and switched off.** The download
is about 1.7 GB.

### Use it in class

1. Sign in to Vela as an admin and open **Admin**.
2. In the **Action toolkit**, under **Classroom controls**, switch on **AI triage
   helper**. It reads only alerts that arrive from now on.
3. Students open the **AI helper** view. They write their proof, then press
   **Agree**, **Disagree** or **Can't tell**.

Each group of alerts takes about 10 to 20 seconds. Your admin view shows which
call is wrong, so don't project it.

To start a round with an empty alert queue, press **Clear it** in the same place.
Nothing is deleted, and **Bring back** undoes it.

### The other commands

| Command on vela-01 | What it does |
|---|---|
| sudo vela-helper | Is it installed, and does it answer |
| sudo vela-helper off | Stops it and frees 3 GB of memory. The download is kept |
| sudo vela-helper remove | Also deletes the download |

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
| `adapter-off` | link | Turns the lab network adapter off and back on by itself after a set time (`--seconds`, default `60`): the link drops, then returns |

Options for `plant`:

| Option | Fill in | What it does |
|---|---|---|
| `--as` | `10.44.0.61` | `duplicate-address`: the address to copy (required for that fault) |
| `--gateway` | `10.44.1.254` | `wrong-gateway`: the wrong router address (default `.254` in the device's own network) |
| `--profile` | `vela-lab` | Address faults: the NetworkManager profile (default the wired lab port) |
| `--seconds` | `60` | `adapter-off`: how long the adapter stays off before it comes back by itself (default `60`) |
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
| `pool-shrink` | rsw-01 | Shrinks a DHCP pool (`velaFaultPool`, default `vela-zone1-pool`) so it runs out of addresses |
| `rule-up` | rsw-01, sw-01 | Moves a firewall filter rule to the top (`velaFaultRule`, default `drop`) so it takes effect before the rules below it |
| `poe-cycle` | rsw-01 | Power-cycles PoE on one port (`velaFaultPort`, default `ether6`) on a timer (`velaFaultInterval`, default `4m`), so a powered device keeps dropping and returning |
| `ap-channel` | ap-01 | Forces the Wi-Fi to a fixed channel (`velaFaultChannel`, default `5180`) to show interference and roaming effects |

What changed is printed on your terminal and **not** recorded on the device:
in a troubleshooting lab students have full access, so a note on the box would
give the fault away. The undo line is printed with each fault; restoring the
device's saved settings undoes everything at once.

---

## rsw-lab: build a lab's profile on the router

A RouterOS script for rsw-01, sw-01 and ap-01 that adds the extra
configuration one lab needs on top of the device's provisioning, and a reset
that removes it. Everything it creates is tagged with a comment
(`vela-lab <profile>`), so the reset removes exactly what the profile added
and nothing else. Upload
[`scripts/routeros/rsw-lab.rsc`](../scripts/routeros/rsw-lab.rsc) once in
WinBox (Files). The script reads the device's own identity, so the same
profile line is imported on each device and each one builds only its own
part.

Build a profile:

    :global velaLab "net-3-5"; :global velaLabAction "build"
    /import file-name=rsw-lab.rsc

Reset it:

    :global velaLab "net-3-5"; :global velaLabAction "reset"
    /import file-name=rsw-lab.rsc

The guest profile also takes a Wi-Fi key for the guest SSID:

    :global velaLab "net-2-6"; :global velaLabAction "build"; :global velaGuestKey "<guest Wi-Fi key>"
    /import file-name=rsw-lab.rsc

| Profile | Lab | What it builds |
|---|---|---|
| `net-2-6` | net-p06 | Guest network: VLAN 40, subnet `10.44.4.0/24` with DHCP `.200`–`.254` and gateway `10.44.4.1`, the lobby guest port on rsw-01 `ether4`, SSID `vela-guest` on ap-01, and the mirror over `ether4` |
| `net-3-5` | net-p08, net-p09 | Zones: the Segment and subnet reference design on rsw-01 and sw-01 (VLANs 10 and 20, subnets `10.44.1.0/24` and `10.44.2.0/24`), a zone 1 DHCP pool, the trunk on `ether8`, and the mirror on the trunk |
| `net-4-4` | net-p11 | Branch links: rsw-01 `ether6` (link A, `10.44.254.1/30`) and `ether4` (link B, `10.44.254.5/30`) taken out of the bridge and given link addresses; the mirror stays on `ether6` |
| `net-4-6` | net-p11 | Lab IPv6: documentation network `2001:db8:44::/64` on rsw-01 with router advertisements on |

| Variable | Fill in | What it does |
|---|---|---|
| `velaLab` | `net-3-5` | Which profile to build or reset (required) |
| `velaLabAction` | `build` | `build` or `reset` (required) |
| `velaGuestKey` | `<guest Wi-Fi key>` | `net-2-6`: the guest SSID password |

---

## lab-read: a read-only sign-in for students

A RouterOS script for rsw-01, sw-01 and ap-01 that adds a read-only user
named `lab-read` (in a `lab-read` group with read, test, WinBox and SSH
access), so students can look at the device without being able to change it.
Upload [`scripts/routeros/lab-read.rsc`](../scripts/routeros/lab-read.rsc)
once in WinBox (Files). The password comes from a variable and is forgotten
after the import.

Add the user:

    :global velaLabReadAction "add"; :global velaLabReadKey "<password, 8+ chars>"
    /import file-name=lab-read.rsc

Remove the user:

    :global velaLabReadAction "remove"
    /import file-name=lab-read.rsc

| Variable | Fill in | What it does |
|---|---|---|
| `velaLabReadAction` | `add` | `add` or `remove` (required) |
| `velaLabReadKey` | `<password, 8+ chars>` | The read-only user's password (required to add) |

---

## vela-hunt: the Campaign 10 scavenger hunt

Runs on ep-02. Builds a practice account named `analyst` with a chain of
clue files and a piece of evidence to collect over SFTP, for the
command-line hunt in Campaign 10. The password is random and printed once:
write it on the board for the phase, then wipe it.

    sudo vela-hunt build      # build the hunt and print the password
    sudo vela-hunt status     # show whether the hunt is in place
    sudo vela-hunt remove     # remove the account, its home and /srv/hunt

Remove the hunt after the campaign. The range card for Campaign 10 carries
the same builder as a paste-in fallback for a station where the tool is not
installed.

---

## Add-ons for ep-02: ClamAV and file sharing

Two AP Networking campaigns need extra software on ep-02. Add it on the update
network. vela-setup remembers the choice and keeps it on later runs.

| Option | Fill in | What it does |
|---|---|---|
| **--clamav** | nothing | For Campaign 3: installs the ClamAV antimalware scanner and its definitions. Each later vela-setup on the update network updates them |
| **--media** | nothing | For Campaign 5: installs file sharing (Samba), switched **off**, and sample pictures, music and movies in /srv/media |

```
sudo vela-setup --clamav --media
```

**You should see** "ClamAV definitions up to date" and "File sharing (Samba)
installed and off; sample media in /srv/media".

After a Campaign 5 class, one command switches sharing off, removes the class's
share and puts the sample files back unsorted:

```
sudo vela-media reset
```

- A scan takes up to a minute on a Pi and about 1 GB of memory, so scan one file
  or folder, not the whole device. Nothing scans in the background.
- File sharing answers on the lab port only, and never starts by itself.
- The sample files are made on the device, not downloaded, and are in the
  public domain (CC0). They take about 85 MB.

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
every burst. If rsw-01 or vela-01 answers (10.44.0.1 or 10.44.0.10), it stops: the tank must be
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
| gameday | endpoint | net-p09 |
| arp-path | sen-RT | cyb-p05 |
| auto-campaign | sen-RT | cyb-p01 |
| fake-cert | sen-RT | cyb-p13 |
| flood | sen-RT | cyb-p05, net-p08 |
| guess-ssh | sen-RT | cyb-p02, cyb-p10, cyb-p11, net-p03, net-p12 |
| net-event | sen-RT | net-p12 |
| net-incident | sen-RT | net-p12 |
| noisy-guest | sen-RT | cyb-p06 |
| port-scan | sen-RT | cyb-p09, net-p03, net-p12 |
| quiet-three | sen-RT | cyb-p11 |
| rogue-dhcp | sen-RT | cyb-p05 |
| scan-versions | sen-RT | cyb-p09 |

Each campaign guide's "Range setup" section and the instructor packet give
the exact lines.

The `gameday` play (the Game Day kit: a match server, scoreboard and stream
ingest on ep-10, and player, stream and crowd clients on the other
endpoints) ships in this repo. The `net-event` and `net-incident` plays are
project-specific and ship in the instructor pack, installed with
`sudo vela-play install`.

## vela-sandbox: the RED sandbox (ADR 0006)

The RED sandbox is different from the range plays above. Plays run on the
closed lab network; the sandbox is a **sealed Docker network inside the Vela
box**, with a practice target and the five starting tools (Nmap, Hydra,
sqlmap, ffuf, curl). It runs in TEST mode only and has no route out: hard
rule 2 is kept by the network and a firewall fence, not by any switch on
screen.

> **First run.** The sandbox has only run on lab copies, not on lab gear
> (2026-12-29). The isolation test below must pass on a Pi 5 and a mini PC,
> for the online and the offline install, before any student uses it (ADR 0006).

`vela-setup` installs it on sensors (sen-N1) and on a Capitolium build: the
fence at every start, and the sandbox itself **off and locked**. It stays
locked until the isolation test passes on that device. An update of Docker or
of the sandbox locks it again.

**1.** Run the isolation test (about a minute). It starts the sandbox, tries to
break out, and stops it again:

```
sudo vela-sandbox isolation
```

**You should see** "0 failed, 0 skipped" and "Passed: the sandbox is unlocked
on this device."

**2.** Start the sandbox, see the missions, and run one:

```
sudo vela-sandbox on
vela-sandbox missions
sudo vela-sandbox mission scan-ports
```

**3.** Stop it after class. A restart of the device also leaves it off:

```
sudo vela-sandbox off
```

| Command | What it does |
|---|---|
| sudo vela-sandbox check | Checks the seal and says whether the test has passed here; changes nothing |
| sudo vela-sandbox status | What is running |
| vela-sandbox log | The last missions |
| sudo vela-sandbox install | Loads the fence again, if a check says it is missing |

While the sandbox runs, a watchdog checks the seal every few seconds and stops
everything if it breaks. The sandbox never starts in LIVE mode.

| Part of the seal | How it is kept |
|---|---|
| Nothing routes out | the sandbox network is internal (no gateway) |
| Nothing routes in | the bridge `vela-sbx0` has no address on the host |
| Nothing crosses in or out | the fence (`sandbox/fence/vela-fence.nft`) drops every packet between the sandbox and the rest of the machine, both directions |
| The tools cannot make raw packets | each container runs as a normal user with no Linux capabilities and a read-only disk |
| No free command line | missions are a fixed list (`sandbox/missions.json`); `vela-sandbox` runs only a listed command against a listed target, and logs every run |

The missions and the panel that shows them are in
[docs/panels/missions-panel.md](panels/missions-panel.md). The design, the
tests and what is still to prove on real gear are in
[ADR 0006](decisions/0006-red-sandbox.md).
