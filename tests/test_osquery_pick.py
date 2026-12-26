"""scripts/vela-animus.sh must download osquery itself, never osquery-dbgsym.

Each osquery release also has an osquery-dbgsym package (debugging extras)
that needs osquery to be installed already. Picking it stopped the setup of a
real endpoint (2026-12-26)."""
import json
import os
import re
import subprocess
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BASE = "https://github.com/osquery/osquery/releases/download/5.24.1/"
NAMES = [f"osquery{kind}_5.24.1-1.linux_{arch}.deb" for kind in ("-dbgsym", "") for arch in ("amd64", "arm64")]

# Stands in for curl: answers the two lists, and logs the .deb it is asked for.
CURL = r"""
curl() {
  case "$*" in
    *api.github.com*) [[ "$GITHUB" == up ]] && cat "$T/release.json" || return 22 ;;
    *'?prefix='*) cat "$T/archive.xml" ;;
    *) echo "${@: -1}" > "$T/asked" ;;
  esac
}
"""


def pick(arch, github):
    with open(os.path.join(ROOT, "scripts", "vela-animus.sh")) as f:
        func = re.search(r"^install_osquery\(\) \{\n.*?^\}\n", f.read(), re.M | re.S).group(0)
    with tempfile.TemporaryDirectory(prefix="vela-osquery-") as t:
        with open(os.path.join(t, "release.json"), "w") as f:
            json.dump({"assets": [{"name": n, "browser_download_url": BASE + n} for n in NAMES]}, f)
        with open(os.path.join(t, "archive.xml"), "w") as f:
            f.write("".join(f"<Key>deb/{n}</Key>" for n in NAMES))
        script = CURL + func + r"""
        say() { :; }; die() { echo "$*" >&2; exit 2; }
        dpkg() { echo "$ARCH"; }; apt-get() { :; }; systemctl() { :; }
        command() { return 1; }; osqueryi() { :; }
        install_osquery
        """
        subprocess.run(["bash", "-euo", "pipefail", "-c", script], check=True,
                       env={**os.environ, "T": t, "ARCH": arch, "GITHUB": github})
        with open(os.path.join(t, "asked")) as f:
            return f.read().strip()


class OsqueryPick(unittest.TestCase):
    def test_github_release(self):
        for arch in ("amd64", "arm64"):
            self.assertEqual(pick(arch, "up"), f"{BASE}osquery_5.24.1-1.linux_{arch}.deb")

    def test_package_archive_when_github_refuses(self):
        for arch in ("amd64", "arm64"):
            self.assertEqual(pick(arch, "down"),
                             f"https://osquery-packages.s3.amazonaws.com/deb/osquery_5.24.1-1.linux_{arch}.deb")


if __name__ == "__main__":
    unittest.main()
