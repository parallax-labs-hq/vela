"""Every PowerShell script must be plain ASCII.

Windows PowerShell 5.1 reads a .ps1 saved as UTF-8 without a byte-order
mark as Windows-1252, so one non-ASCII character (a block, a curly quote,
an arrow) can turn into a quote mark and break the whole script. adm-setup.ps1
failed to start on a real admin console this way (2026-12-22). Write such
characters as [char] codes or \\uXXXX regex escapes instead."""
import os
import subprocess
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def ps1_files():
    out = subprocess.run(["git", "ls-files", "*.ps1"], cwd=ROOT, capture_output=True, text=True)
    if out.returncode == 0 and out.stdout.strip():
        return out.stdout.split()
    found = []
    for d, _, files in os.walk(ROOT):
        if ".git" in d:
            continue
        found += [os.path.relpath(os.path.join(d, f), ROOT) for f in files if f.endswith(".ps1")]
    return found


class Ps1Ascii(unittest.TestCase):
    def test_every_ps1_is_ascii(self):
        files = ps1_files()
        self.assertTrue(files, "no .ps1 files found")
        bad = []
        for rel in files:
            with open(os.path.join(ROOT, rel), "rb") as fh:
                for n, line in enumerate(fh, 1):
                    if any(b > 0x7F for b in line):
                        bad.append(f"{rel}:{n}: {line.decode('utf-8', 'replace').strip()[:80]}")
        self.assertEqual(bad, [], "non-ASCII characters in PowerShell scripts:\n" + "\n".join(bad))


if __name__ == "__main__":
    unittest.main()


class AdmScriptVersions(unittest.TestCase):
    """adm-check warns when the adm-setup beside it is another version, so the
    three adm scripts must always carry the same $VelaVersion."""

    def test_adm_versions_match(self):
        import re
        versions = {}
        for name in ("adm-setup.ps1", "adm-check.ps1", "adm-usb-check.ps1"):
            with open(os.path.join(ROOT, "scripts", name), encoding="ascii") as fh:
                m = re.search(r'^\$VelaVersion = "([^"]+)"', fh.read(), re.M)
            self.assertIsNotNone(m, name + " has no $VelaVersion line")
            versions[name] = m.group(1)
        self.assertEqual(len(set(versions.values())), 1, versions)
