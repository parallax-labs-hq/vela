# Network map (copy)

This is the copy of the Network map app that Vela shows in its Map view and
Network map panel. `VERSION` says which one. **Don't change it here:** the app
lives in its own repository, vela-network-map, and this folder is replaced by

```
bash scripts/update-map.sh ../vela-network-map
```

A copy is kept here so Vela works offline and installs as one download.

On a Vela server the map reads passive discovery (`api/assets`). Devices are
real; **links are guesses**, because Vela does not read switch ports yet
([external networks](../../docs/external-networks.md), section 3.2).

**Pi cost:** about 90 KB of static files, and one `api/assets` read every 15
seconds while the map is open. Drawing happens in the viewer's browser.
