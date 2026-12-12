# Pi kit

Every Vela lab guide lists Raspberry Pis as a **Pi kit**: everything one Pi
needs to run, **except Ethernet cables**. Cables are listed separately in
each guide's cabling table, because cabling is the part of a lab that
teaches the network.

## What one Pi kit contains

| Item | Qty | Notes |
|---|---|---|
| Raspberry Pi 5 board | 1 | Memory size depends on the role (table below). [Raspberry Pi 5](https://www.raspberrypi.com/products/raspberry-pi-5/) |
| Power supply | 1 | Official 27 W USB-C. [Product page](https://www.raspberrypi.com/products/27w-power-supply/) |
| Active Cooler | 1 | Official cooler for Pi 5; Vela keeps the CPU busy. [Product page](https://www.raspberrypi.com/products/active-cooler/) |
| microSD card | 1 | 32 GB or larger, A2 class |
| Case | 1 | Optional. Any Pi 5 case with room for the Active Cooler |

## Memory size by role

| Role | Pi 5 memory |
|---|---|
| Sensor (sen-N1 and other sen- devices) | 8 GB is the reference; 4 GB works for single-sensor labs (being benchmarked, SPEC Q21) |
| Standalone Vela (vela-01) | 4 GB or larger |
| Endpoint (ep-01 and other ep- devices) | 2 GB or larger |

## Assembling a kit

1. Fit the Active Cooler to the board (follow the leaflet in its box).
2. Fit the case, if you use one.
3. Put the flashed microSD card in the slot under the board.
4. Plug in the power supply last. The Pi starts as soon as it has power.

## Official links

- Raspberry Pi 5: https://www.raspberrypi.com/products/raspberry-pi-5/
- 27W USB-C power supply: https://www.raspberrypi.com/products/27w-power-supply/
- Active Cooler: https://www.raspberrypi.com/products/active-cooler/
- Raspberry Pi Imager: https://www.raspberrypi.com/software/
