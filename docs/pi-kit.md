# Pi kits and PCs

Vela lab guides list computers the way an IT department does: by the whole
working unit. A **Pi kit** or a **PC** is a complete computer with
everything it needs to run. Labs never count power supplies, screens or
video cables. They count only **Ethernet cables**, because the network
connections are what Vela monitors and what each lab teaches.

## Pi kits

A Pi kit is named by its memory: **Pi 2GB kit**, **Pi 4GB kit**, **Pi 8GB
kit**. Each one contains:

| Item | Qty | Notes |
|---|---|---|
| Raspberry Pi 5 board (2, 4 or 8 GB) | 1 | [Raspberry Pi 5](https://www.raspberrypi.com/products/raspberry-pi-5/) |
| Power supply | 1 | Official 27 W USB-C. [Product page](https://www.raspberrypi.com/products/27w-power-supply/) |
| Active Cooler | 1 | Official cooler for Pi 5; Vela keeps the CPU busy. [Product page](https://www.raspberrypi.com/products/active-cooler/) |
| microSD card | 1 | 32 GB or larger, A2 class |
| Case | 1 | Optional. Any Pi 5 case with room for the Active Cooler |
| Micro-HDMI to HDMI cable | 1 | Optional. Only for working on the Pi with a screen and keyboard |
| USB keyboard and a screen | 1 | Optional, as above. The guides work over ssh instead |

**Which kit for which role**

| Role | Kit |
|---|---|
| Sensor (sen-N1 and other sen- devices) | Pi 8GB kit is the reference; Pi 4GB kit for single-sensor labs (being benchmarked, SPEC Q21) |
| Capitolium build (vela-01) | Pi 4GB kit or larger |
| Endpoint (ep-01 and other ep- devices) | Pi 4GB kit (sized so one build works in every lab) |

**Assembling a kit**

1. Fit the Active Cooler to the board (follow the leaflet in its box).
2. Fit the case, if you use one.
3. Put the flashed microSD card in the slot under the board.
4. Plug in the power supply last. The Pi starts as soon as it has power.

## PC

A **PC** is a complete working computer: the computer itself, its power,
a screen, keyboard and mouse (or a laptop), with a wired Ethernet port or a
USB Ethernet adapter. Each lab names what the PC runs (for example Windows
for adm-01, Debian for vela-01); everything else about it is the same as any
office computer.

The Parallax Labs standard browser on every PC is **Brave**
(https://brave.com/download/); any current browser works in the labs.

To set up a Windows 11 laptop as adm-01, follow
[Provision adm-01: a Windows 11 admin console](setup/provision-adm-01.md).

> **px Hack: Bring a DisplayPort-to-HDMI cable.** Business mini PCs, the
> usual retired office machines, often have only DisplayPort video
> outputs, while most classroom screens and TVs take HDMI. A plain
> (passive) DisplayPort-to-HDMI cable works on nearly all of them; if the
> screen stays black, try an active adapter. Keep one in the lab kit.

## Official links

- Raspberry Pi 5: https://www.raspberrypi.com/products/raspberry-pi-5/
- 27W USB-C power supply: https://www.raspberrypi.com/products/27w-power-supply/
- Active Cooler: https://www.raspberrypi.com/products/active-cooler/
- Raspberry Pi Imager: https://www.raspberrypi.com/software/
