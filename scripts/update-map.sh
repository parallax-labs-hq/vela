#!/usr/bin/env bash
# Copy a version of the Network Map app into Vela (ui/map/), so Vela can show it offline.
# The app is changed in the vela-network-map repository, never here.
#   bash scripts/update-map.sh ../vela-network-map
set -euo pipefail
src="${1:?Give the path of your vela-network-map folder, for example ../vela-network-map}/app"
here="$(cd "$(dirname "$0")/.." && pwd)/ui/map"
[ -f "$src/VERSION" ] && [ -f "$src/index.html" ] || { echo "No Network Map app in $src"; exit 1; }
[ -f "$here/index.html" ] || { echo "No ui/map folder in this vela copy"; exit 1; }
# Everything except this folder's README comes from the app.
find "$here" -mindepth 1 -maxdepth 1 ! -name README.md -exec rm -r {} +
cp -r "$src/." "$here/"
echo "Vela now has Network Map $(cat "$here/VERSION"). Next: check the Map view, then commit ui/map."
