#!/bin/bash
# get-vela.sh: install Vela with one line, from parallax-labs.org (needs internet).
#
#   curl -fsSL https://parallax-labs.org/get/get-vela.sh | sudo bash -s -- --role server --name arx --data /srv/vela
#
# Downloads the published Vela as a tarball (no git, no account), then runs
# scripts/vela-install.sh with the same options. Everything after "--" is
# passed to the installer; see that script for the options.
set -euo pipefail
URL="${VELA_GET:-https://parallax-labs.org/get}/vela.tgz"   # VELA_GET: for tests
[[ $EUID -eq 0 ]] || { echo "Run with sudo (… | sudo bash -s -- …)." >&2; exit 1; }
command -v curl >/dev/null || { echo "curl is missing: apt install -y curl" >&2; exit 1; }
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
echo "== Downloading Vela"
curl -fsSL "$URL" | tar -xz -C "$TMP" --strip-components=1
bash "$TMP/scripts/vela-install.sh" "$@"
