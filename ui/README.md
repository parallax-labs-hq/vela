# Vela UI (Revelo)

The Revelo layer: Vela's screens. Two ways to run it:

- **Demo:** double-click `index.html`. It runs on **simulated data**
  (`feeds/simulated-feed.js`), so it works before any Raspberry Pi is plugged in.
- **Connected:** `vela-store` serves this folder at `http://<sensor or vela-01>:8040`.
  The page then loads `api/config.js`, and `feeds/live-feed.js` swaps the
  simulated feed for real events (Server-Sent Events from `api/stream`). The
  top bar shows `SEN-N1 · SENSOR` or `ARX · CLASS WALL` and the TEST or LIVE
  banner of the events it receives.

The demo has no LIVE data, only documentation addresses (RFC 5737) and fictional companies (`leftcoastboardshop.example`, `worstbuy.example`).

## Open it

Double-click `index.html`. No install, no server, works offline.
Connected mode: see [docs/runbooks/phase-1-bring-up.md](../docs/runbooks/phase-1-bring-up.md).

## What's in it

| View | Shows |
|---|---|
| Tour | Slides that explain Vela to an admin |
| Wall | Threat map, scenario steps, event rate, alert queue |
| Network | Class network map, sensor health, top talkers, event stream |
| Map | The Network Map app: every device found, in a layout you can drag ([map/](map/README.md)) |
| Analyst | Alert queue, ATT&CK techniques, top talkers |
| Admin | Instruo toolkit switches, sensor health |

- Panels dock like a design tool: drag a header to move, drag gaps to resize,
  ⤢ to expand, ✕ to remove, "+ Add panel" to add, "+ New view" for your own.
- The page never scrolls; panels scroll inside.
- Learning layer (design draft): Vela looks like an industry SOC until you
  click the Parallax mark. On a panel's title bar it opens a learning popup
  (alert triage walkthrough or practice questions); on a full-screen panel it
  opens a learning pane on the left. In the top bar it turns on tooltips tied
  to AP, Network+ and CCNA standards. See docs/decisions/0003-teaching-panel.md.
- Second monitor: open another window and pick a view. Windows share one feed
  and mirror layout changes.
- "✎ Rename things": every view, panel and device name is a default a lab can
  rename. Only Vela, the three layer names and the mode names are fixed.

## Files

| File | Role |
|---|---|
| `index.html`, `styles.css` | Page and styles (brand palette from docs/brand.md) |
| `app.js` | Views, panels, panel library, rename dialog |
| `dock.js` | Docking layout (split tree, drag, resize, expand) |
| `names.js` | Renamable default names |
| `tour.js` | Tour slides |
| `feeds/simulated-feed.js` | Fake events in the Vela event shape (ECS + `vela.*`) |
| `panels/*.js` | One file per panel |
| `panels/world-dots.js` | World land dot grid from Natural Earth (public domain) |

| `learn.js` | Learning layer (design draft): the Parallax mark on each panel and in the top bar |
| `learn/standards.js` | Standards catalog: AP Networking, AP Cybersecurity, Network+ N10-009, CCNA 200-301 v1.1 |
| `learn/content.js` | Teaching content per panel (every-panel fields + one section of its own) |
| `assets/parallax-mark.svg` | The Parallax Labs mark (three nodes, two segments), same as the parallax-labs.org banner |
| `feeds/live-feed.js` | Real events from vela-store, same shapes, so panels don't change |

**Pi cost:** a few MB of static files served by vela-store; the work happens
in the viewer's browser.
