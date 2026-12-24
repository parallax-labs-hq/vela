# Network map (prototype)

A map of the network that arranges itself after discovery, then lets you drag
devices into a logical or physical layout. It is a separate app with its own
releases (parallax, 2026-12-16). It lives here until parallax picks its own
repository; nothing in this folder depends on the rest of the UI.

## Open it

- **On its own:** double-click `index.html`. No install, works offline, sample data.
- **In Vela:** the **Map** view, or add the "Network map" panel to any view.
- **Served by vela-store:** the same page at `/map/` reads Vela's own discovery
  (`api/assets` and the device list in `api/config.js`). The badge says VELA DATA
  instead of SAMPLE DATA.

## What is real and what is sample

| Part | On a Vela server today |
|---|---|
| Devices, addresses, services, alerts | Real, from passive discovery. Nothing is scanned |
| Device type | From Vela's device list, otherwise a guess from traffic (server or endpoint). You can change it |
| Links | **Guesses.** Vela does not read switch ports yet, so every device is drawn on the first switch or router until you confirm or remove the link |
| Ports, MAC addresses, VLANs, Wi-Fi clients | Sample only. They need the read-only SNMP/LLDP adapter in [external-networks.md](../../docs/external-networks.md) section 3.2 |
| Rooms and racks | You place devices. Discovery can't learn this |
| Test packet | Follows the wiring on the map. It sends nothing on the network and does not know firewall rules |

Addresses outside the local ranges are folded into one Internet device. IPv6 is
not drawn yet. Layouts are saved in the browser that made them; use "Layout
file" to copy one to another computer.

## Change an icon

Every device type is one file in `icons/`, named by type (`router.svg`,
`switch.svg`, ...). Replace the file and keep the name. Square, drawn for a dark
background, readable at 30 pixels. The current ones are placeholders.

## Files

| File | Role |
|---|---|
| `index.html`, `map.css` | Page and styles (brand palette from docs/brand.md) |
| `map-core.js` | No drawing: reads Vela's data, automatic layout, path finding |
| `map.js` | Drawing, dragging, views, details panel, saving |
| `sample-data.js` | The made-up network (RFC 5737 addresses) |
| `icons/` | One placeholder icon per device type |

**Pi cost:** about 90 KB of static files served by vela-store, and one
`api/assets` read every 15 seconds while the map is open. Layout and drawing
happen in the viewer's browser.
