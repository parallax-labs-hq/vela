#!/bin/bash
# get-vela.sh: install Vela with one line, straight from GitHub (needs internet).
#
#   curl -fsSL https://raw.githubusercontent.com/parallax-labs-hq/vela/main/scripts/get-vela.sh | sudo bash -s -- --role server --name arx --data /srv/vela
#
# Downloads the current main branch as a tarball (no git needed), then runs
# scripts/vela-install.sh with the same options. Everything after "--" is
# passed to the installer; see that script for the options.
set -euo pipefail
REF="${VELA_REF:-main}"
URL="https://codeload.github.com/parallax-labs-hq/vela/tar.gz/refs/heads/$REF"
[[ $EUID -eq 0 ]] || { echo "Run with sudo (… | sudo bash -s -- …)." >&2; exit 1; }
command -v curl >/dev/null || { echo "curl is missing: apt install -y curl" >&2; exit 1; }
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
echo "== Downloading Vela ($REF)"
curl -fsSL "$URL" | tar -xz -C "$TMP" --strip-components=1
bash "$TMP/scripts/vela-install.sh" "$@"
