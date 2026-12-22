# Range pack: Project 10, Read the wire

> **Status: DRAFT for review (2026-12-18).** Cards for
> [Project 10: Read the wire](../project-10-read-the-wire.md). Answer notes
> are in the instructor packet.

## Phase 1 range card: read the wire

**Before class:** bench in **LIVE** mode, Wireshark on ops-01 with the
team's account in the wireshark group, the store reset
(sudo docker restart vela-juice-shop on ep-10), a read-only RouterOS user
on rsw-01 for the team.

### Fault cards for Part 3

Range control plants the first three, one at a time, on ep-02. In the swap,
each crew picks three for the other crew and range control plants them.
Front of the card: the user's words. Back: plant and reset.

| Fault | The user says | Plant | Reset |
|---|---|---|---|
| Pulled cable | "The server's gone. Nothing reaches it." | Unplug ep-02's cable at sw-01 ether3 | Plug it back in |
| Port switched off | "The server's gone, but its cable is plugged in and looks fine." | rsw-fault port-off on sw-01, velaFaultPort "ether3" | The same line with velaFaultAction "clear" |
| Wrong mask | "I can reach the server from some computers and not from others." | sudo vela-fault plant wrong-mask --auto-clear 60 on ep-02 | sudo vela-fault clear all |
| Duplicate address | "The server answers sometimes, and sometimes something else answers." | sudo vela-fault plant duplicate-address --as 10.44.0.63 --auto-clear 60 on ep-02 | sudo vela-fault clear all |
| Slow link | "The server answers, but copying a file takes forever." | sudo vela-fault plant slow-link on ep-02 | sudo vela-fault clear slow-link |
| Remote sign-in stopped | "I can ping the server but I can't sign in to it any more." | On ep-02's own screen: sudo systemctl stop ssh | sudo systemctl start ssh |

**Reset:** clear every fault, re-seat cables, sudo vela-check on ep-02.

## Phase 2 range card: command line operator

**Before class**

- Bench in **TEST** mode.
- Build the scavenger hunt on ep-02 with the vela-hunt tool: run
  sudo vela-hunt build. It creates the practice account **analyst** with a
  random password and prints it: write it on the board for this phase, then
  wipe it. Remove it after the campaign with sudo vela-hunt remove. (If the
  tool is not installed yet, the script below does the same thing.)
- The synthetic FTP capture on ops-01, from Vela's synthetic captures
  (scenarios/pcaps/synthetic/apnet-p10-ftp.pcap).
- Print the five prompts.

### Five prompts (Part 0)

Who is logged in, on which machine, in which folder?

```
1.  analyst@ep-02:~$
2.  analyst@ep-02:/var/log$
3.  root@vela-01:/etc/vela#
4.  C:\Users\student>
5.  nadia@ops-01:~/reports/2027$
```

### The hunt layout

Every clue is a text file. Each names the next folder and a fact the crew
writes down. Students move with cd, list with ls (and ls -a), read with
cat, and need cd .., cd ~ and cd / at least once.

| Clue | Where | What it says |
|---|---|---|
| 1 | /home/analyst/.clue-1 (hidden) | The next clue is two folders down, in cases/2027. Afterward, come back up one level at a time with cd .. and say where you are. Fact: the case number is GG-0412 |
| 2 | ~/cases/2027/clue-2.txt | The next clue is outside your home, under /srv/hunt/archive. Start from the top (cd /). Fact: the store went quiet at 14:05 |
| 3 | /srv/hunt/archive/clue-3.txt | Three shift folders are here. The next clue is in the one changed most recently: list them newest first with an ls option you haven't used (find it in man ls) |
| 4 | /srv/hunt/archive/night-shift/clue-4.txt (day-shift and swing-shift are older decoys) | Go home (cd ~) and look in evidence/. Collect the file named in the last clue with sftp |
| 5 | ~/evidence/clue-5.txt | Collect evidence-GG-0412.txt with get, then put your hunt-report.txt into ~/reports |

### Hunt builder (paste on ep-02 as an administrator)

```
sudo bash -c '
set -e
id analyst >/dev/null 2>&1 || adduser --disabled-password --gecos "" analyst
PW=$(tr -dc "a-z" </dev/urandom | head -c 5)-$(tr -dc "a-z" </dev/urandom | head -c 5)-$((RANDOM % 90 + 10))
echo "analyst:$PW" | chpasswd
H=/home/analyst
mkdir -p $H/cases/2027 $H/evidence $H/reports /srv/hunt/archive/day-shift /srv/hunt/archive/swing-shift /srv/hunt/archive/night-shift
echo "Nothing here. Wrong shift." > /srv/hunt/archive/day-shift/note.txt
echo "Nothing here. Wrong shift." > /srv/hunt/archive/swing-shift/note.txt
echo "The next clue is two folders down, in cases/2027. Afterward, come back up one level at a time with cd .. and say where you are. Fact: the case number is GG-0412" > $H/.clue-1
echo "The next clue is outside your home, under /srv/hunt/archive. Start from the top (cd /). Fact: the store went quiet at 14:05" > $H/cases/2027/clue-2.txt
echo "Three shift folders are here. The next clue is in the one changed most recently. List them newest first with an ls option you have not used yet: find it in man ls." > /srv/hunt/archive/clue-3.txt
echo "Go home (cd ~) and look in evidence/. Collect the file named in the last clue with sftp." > /srv/hunt/archive/night-shift/clue-4.txt
echo "Collect evidence-GG-0412.txt with get, then put your hunt-report.txt into ~/reports." > $H/evidence/clue-5.txt
printf "Case GG-0412 (made up). 14:05 the G&G Shop stopped answering. 14:15 it came back.\n" > $H/evidence/evidence-GG-0412.txt
chown -R analyst:analyst $H
touch -d "3 days ago" /srv/hunt/archive/day-shift
touch -d "2 days ago" /srv/hunt/archive/swing-shift
chmod -R a+rX /srv/hunt
echo "analyst password for this phase: $PW"
'
```

**Reset:**

```
sudo deluser --remove-home analyst
sudo rm -rf /srv/hunt
```
