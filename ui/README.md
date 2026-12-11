# Vela UI (Revelo) — TEST-mode demo

The Revelo layer: Vela's screens. This first version runs entirely on
**simulated data** (`feeds/simulated-feed.js`), so it works before any
Raspberry Pi is plugged in. No LIVE data, only documentation addresses
(RFC 5737) and fictional companies (`snapgram.example`, `worstbuy.example`).

## Open it

Double-click `index.html`. No install, no server, works offline.
Or serve the folder from athena with any static web server.

## What's in it

| View | Shows |
|---|---|
| Tour | Slides that explain Vela to an admin |
| Wall | Threat map, scenario steps, event rate, alert queue |
| Network | Class network map, station health, top talkers, event stream |
| Analyst | Alert queue, ATT&CK techniques, top talkers |
| Admin | Instruo toolkit switches, station health |

- Modules dock like a design tool: drag a header to move, drag gaps to resize,
  ⤢ to expand, ✕ to remove, "+ Add module" to add, "+ New view" for your own.
- The page never scrolls; modules scroll inside.
- Second monitor: open another window and pick a view. Windows share one feed
  and mirror layout changes.
- "✎ Rename things": every view, module and device name is a default a lab can
  rename. Only Vela and the three layer names are fixed.

## Files

| File | Role |
|---|---|
| `index.html`, `styles.css` | Page and styles (brand palette from docs/brand.md) |
| `app.js` | Views, panels, module library, rename dialog |
| `dock.js` | Docking layout (split tree, drag, resize, expand) |
| `names.js` | Renamable default names |
| `tour.js` | Tour slides |
| `feeds/simulated-feed.js` | Fake events in the Vela event shape (ECS + `vela.*`) |
| `modules/*.js` | One file per module |
| `modules/world-dots.js` | World land dot grid from Natural Earth (public domain) |

A later `feeds/live-feed.js` will read real events from Detego with the same
shapes, so modules don't change.

**Pi cost:** none on the station today (it's a static page in the browser).
Serving it from a station later is a few MB of static files.
