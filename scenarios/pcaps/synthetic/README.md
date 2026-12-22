# Synthetic captures

Packet captures built in the sandbox for labs to read in Wireshark. They are
**synthetic**: every address, name and byte is made up for teaching, so they
are safe to commit (hard rule 3, `CLAUDE.md` section 4). No capture here comes
from a real network.

| File | Built by | Used by |
|---|---|---|
| `apnet-p10-ftp.pcap` | [`../../make-ftp-capture.py`](../../make-ftp-capture.py) | AP Networking Campaign 10 (Read the wire), Phase 2: a plain-FTP login and file transfer, so students see the username, password and file contents in clear text |

Rebuild any of them by running its generator (pure standard library, no
packages):

    python3 scenarios/make-ftp-capture.py
