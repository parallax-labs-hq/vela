# Range pack: Project 5, Office upgrade

> **Status: DRAFT for review (2026-12-18).** Cards for
> [Project 5: Office upgrade](../project-05-office-upgrade.md). Answer notes
> (placement choices, the design's mistakes) are in the instructor packet.

## Phase 1 range card: upgrade the Wi-Fi

**Before class**

- Bench in **LIVE** mode, ep-04 joined to vela-lab, iperf3 server on
  ep-10.
- Write school IT's approved channels and transmit power for ap-01 on the
  board. Students change ap-01 only within that list.
- Save ap-01's and rsw-01's provisioned settings if they aren't saved.
- Print the room map: a floor plan of the room with 5 or 6 numbered test
  spots, including one far corner and one behind something metal.
- A charged USB-C power bank for ep-04.
- Print the placement cards (Part 3), one set per crew.

### Placement cards (Part 3)

For each card, choose the endpoint and the connection (UTP, STP, coax,
fiber or Wi-Fi), with one reason from distance, speed, interference,
installation or cost.

| # | Card |
|---|---|
| 1 | **The register** at the front counter. It takes card payments all day and must never drop. The counter is 6 m from the network closet. |
| 2 | **A camera across the parking lot**, on a pole 140 m from the building. It sends video all day. |
| 3 | **The receipt printer** in the kitchen, right next to the espresso grinder and the dishwasher motor. |
| 4 | **A desk phone** in the upstairs office for calls with suppliers. |
| 5 | **The thermostat** on the wall by the stairs. It sends a reading every few minutes. |
| 6 | **The laptop cart**: eight laptops that staff carry to tables for tournament sign-ups. |

**Reset:** restore ap-01 and rsw-01 from their saved settings, run
rsw-check on both.

## Phase 2 range card: addresses for everyone

**Before class:** bench in **TEST** mode. Put ep-03 on DHCP:
sudo vela-fault plant dhcp-no-answer --auto-clear 120, with rsw-01's DHCP
server on, so ep-03 gets a lease. The crew may change ep-03's address
settings for this lab only.

**Reset:** sudo vela-fault clear all on ep-03, then sudo vela-check.

## Phase 3 range card: the media server

**Before class**

- Bench in **TEST** mode.
- On ep-02: file sharing (Samba) installed and **off**, and the sample
  media in /srv/media: [add it once](../../../range-tools.md#add-ons-for-ep-02-clamav-and-file-sharing).
  The sample files start unsorted, with untidy names.
- An approved AI tool for crew A, or print the AI design below for the
  no-AI path.
- Print the family brief.

### The family brief (Part 1)

> **The Marlow family** runs a small cake business from home and wants a
> home network that works for the business and for movie night.
>
> - **The house:** two stories. Downstairs: kitchen, living room with the
>   TV, the home office at the back. Upstairs: three bedrooms. The
>   internet comes in at the living room, where the provider's modem and a
>   basic Wi-Fi router sit behind the TV.
> - **The people:** two parents (one works from the home office all day on
>   video calls and the order website), a teenager who games online in an
>   upstairs bedroom, and a ten-year-old with a tablet.
> - **The devices:** two laptops, a desktop in the office, a printer for
>   order labels, a smart TV, a game console, three phones, a tablet, a
>   doorbell camera.
> - **What they want:** video calls that don't freeze, gaming without lag
>   upstairs, Wi-Fi that reaches the garden where they photograph cakes,
>   and one place to keep family movies, music and photos that the TV and
>   every laptop can reach.
> - **The limits:** a budget of **$400** for new equipment, rented house
>   (no drilling through walls, no cable in the walls), and nobody in the
>   family wants to "manage" anything after setup.

### The printed AI design (Part 1, no-AI path)

Print as is. It's what a general AI tool produced from a short prompt. The
crew finds the problems; don't mark them.

```
Prompt: Design a home network for a family of four that runs a small
business from home. Two-story house, home office, TV room, $400 budget.

AI answer:

Recommended design for the family home network

1. Core: install an enterprise-grade 48-port managed switch with
   10 Gb uplinks in the living room as the network core.
2. Wireless: replace the router with a mesh Wi-Fi system (one main unit
   by the modem, one satellite upstairs on the landing). Enable WPA3.
3. Segmentation: create five VLANs (Business, Family, Guests, IoT,
   Media) with a firewall rule matrix between them, and a RADIUS server
   for Wi-Fi sign-in on the business VLAN.
4. Addressing: use 10.44.50.0/24 for the business VLAN and
   10.44.50.128/24 for the family VLAN. Give the media server the
   address 10.44.50.255 so it's easy to remember.
5. Office: run Cat 6 from the living room to the home office through the
   walls for the desktop and printer.
6. Media server: run the media server on the parents' work laptop so no
   extra hardware is needed; share the movie folder with read and write
   access for everyone so the kids can add files.
7. Gaming: connect the console over Wi-Fi from the upstairs bedroom; the
   mesh satellite will give it the lowest latency possible.
8. Budget: switch ($1,100), mesh system ($260), cable and wall plates
   ($60). Total: within budget.
```

### Share settings (Part 3)

The crew logs each change. On ep-02:

1. Put the media in a folder the family would understand, for example
   /srv/media/Movies, /srv/media/Music, /srv/media/Photos.
2. Add one **read-only** share at the end of /etc/samba/smb.conf
   (sudo nano /etc/samba/smb.conf):

```
[media]
   comment = Family media
   path = /srv/media
   read only = yes
   guest ok = yes
   browseable = yes
```

3. Check the file and start the service:

```
testparm -s
sudo systemctl enable --now smbd
```

4. From ep-01 or ep-04, list the share and copy a file (the add-on puts
   smbclient on the endpoints):

```
smbclient -N -L //ep-02.local
smbclient -N //ep-02.local/media -c "cd Music; ls; get <file name>"
```

   If ep-02.local doesn't resolve, use its address, 10.44.0.62.

**Reset:** on ep-02, this switches sharing off, removes the share and puts the
sample files back:

```
sudo vela-media reset
sudo vela-check
```
