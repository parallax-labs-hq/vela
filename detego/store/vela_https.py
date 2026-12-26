#!/usr/bin/env python3
"""
vela-https: the Vela dashboard over an encrypted connection. Python standard library and openssl.

  sudo vela-https                 is it on, where to open it, and the certificate's fingerprint
  sudo vela-https on | off        turn it on (makes a certificate the first time) or off
  sudo vela-https new             a new certificate, if someone may have copied the old key
  sudo vela-https pair ep-10      a code that lets ep-10 take orders from the Challenges view
  sudo vela-https unpair ep-10    stop that

The certificate is this server's own: a closed lab has no public authority to
sign one. It names this server only and cannot sign others, so trusting it
trusts nothing else. The key never leaves this server (it is in the backup).
vela-store reads both files itself, so nothing needs a restart. Design:
docs/decisions/0009-https.md
"""
import argparse
import base64
import hashlib
import os
import re
import socket
import sqlite3
import ssl
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import vela_accounts  # noqa: E402

TLS_DIR = os.environ.get("VELA_TLS_DIR") or "/etc/vela/tls"
CERT, KEY, OFF = (os.path.join(TLS_DIR, n) for n in ("vela.crt", "vela.key", "off"))
PORT = 8443
YEARS = 10


def recorded(key):
    try:
        with open("/etc/vela/lab-role") as f:
            for line in f:
                if line.startswith(key + "="):
                    return line.split("=", 1)[1].strip()
    except OSError:
        pass
    return ""


def me():
    """(name, lab address) of this server."""
    name = os.environ.get("VELA_HTTPS_NAME") or recorded("NAME") or socket.gethostname()
    address = os.environ.get("VELA_HTTPS_ADDRESS") or recorded("ADDRESS")
    if not re.fullmatch(r"[A-Za-z0-9-]{1,63}", name) or not re.fullmatch(r"\d{1,3}(\.\d{1,3}){3}", address):
        raise ValueError("this server's name and lab address are not recorded. Run: sudo vela-setup")
    return name, address


def domain():
    r = subprocess.run(["dnsdomainname"], capture_output=True, text=True, check=False) if os.path.exists("/usr/bin/dnsdomainname") or os.path.exists("/bin/dnsdomainname") else None
    d = r.stdout.strip() if r else ""
    return d if re.fullmatch(r"[A-Za-z0-9.-]+", d) and d != "localdomain" else "home.arpa"


def fingerprint():
    """The certificate's SHA-256 as bytes, or None when there is no certificate."""
    try:
        with open(CERT) as f:
            return hashlib.sha256(ssl.PEM_cert_to_DER_cert(f.read())).digest()
    except (OSError, ValueError):
        return None


def show_print(digest):
    return ":".join("%02X" % b for b in digest)


def is_on():
    return bool(fingerprint()) and os.path.exists(KEY) and not os.path.exists(OFF)


def fits(name, address):
    """Does the certificate still name this server? A restored backup or a new address can change that."""
    r = subprocess.run(["openssl", "x509", "-in", CERT, "-noout", "-ext", "subjectAltName"], capture_output=True, text=True, check=False)
    return r.returncode == 0 and ("DNS:%s," % name) in r.stdout + "," and ("IP Address:%s" % address) in re.split(r",\s*|\n", r.stdout.strip().replace("\n    ", "\n"))


def make(name, address):
    os.makedirs(TLS_DIR, mode=0o755, exist_ok=True)
    names = "DNS:%s,DNS:%s.%s,DNS:localhost,IP:%s,IP:127.0.0.1" % (name, name, domain(), address)
    cmd = ["openssl", "req", "-x509", "-newkey", "ec", "-pkeyopt", "ec_paramgen_curve:prime256v1", "-nodes",
           "-keyout", KEY + ".new", "-out", CERT + ".new", "-subj", "/O=Vela (this lab only)/CN=" + name,
           "-addext", "subjectAltName=" + names, "-addext", "basicConstraints=critical,CA:FALSE",
           "-addext", "keyUsage=critical,digitalSignature", "-addext", "extendedKeyUsage=serverAuth"]
    # A closed lab has no time server, so another computer's clock may be behind
    # this one. Start the certificate in the past where openssl can (3.4 and up).
    old = os.umask(0o077)
    try:
        for when in (["-not_before", "20260101000000Z", "-not_after", "20360101000000Z"], ["-days", str(365 * YEARS)]):
            r = subprocess.run(cmd + when, capture_output=True, text=True, check=False)
            if r.returncode == 0:
                break
        else:
            raise ValueError("openssl could not make a certificate: %s" % (r.stderr.strip().splitlines() or ["no reason given"])[-1])
    finally:
        os.umask(old)
    os.chmod(CERT + ".new", 0o644)
    os.replace(KEY + ".new", KEY)
    os.replace(CERT + ".new", CERT)


def code_for(secret):
    """What to type on ep-10: 60 bits that prove this server's certificate, then the one-time secret."""
    c = base64.b32encode(fingerprint()).decode()[:12] + secret
    return "-".join(c[i:i + 4] for i in range(0, len(c), 4))


def status():
    name, address = me()
    if not is_on():
        print("Https is OFF. Turn it on: sudo vela-https on")
        return
    print("Https is ON:  https://%s:%d" % (address, PORT))
    print("Certificate for %s. Its SHA-256 fingerprint:\n  %s" % (name, show_print(fingerprint())))
    if not fits(name, address):
        print("NOTE  This certificate was made for another name or address. Make a new one: sudo vela-https new")
    paired = accounts().machines()
    if paired:
        print("Takes orders from the Challenges view: %s" % ", ".join(paired))


def accounts():
    a = vela_accounts.Accounts(vela_accounts._data_dir())
    if not os.path.isdir(os.path.dirname(a.path)):
        raise ValueError("no Vela store at %s (is the data drive in?)" % os.path.dirname(a.path))
    return a


def main(argv=None):
    ap = argparse.ArgumentParser(prog="vela-https", description="The Vela dashboard over an encrypted connection.")
    sub = ap.add_subparsers(dest="cmd")
    sub.add_parser("on", help="turn https on")
    sub.add_parser("off", help="turn https off")
    sub.add_parser("new", help="make a new certificate")
    p = sub.add_parser("pair", help="a code that lets a device take orders"); p.add_argument("device")
    p = sub.add_parser("unpair", help="stop a device taking orders"); p.add_argument("device")
    a = ap.parse_args(argv)
    try:
        if not a.cmd:
            status()
        elif a.cmd in ("on", "new"):
            name, address = me()
            had, was_on = fingerprint(), is_on()
            if a.cmd == "new" or not had or not os.path.exists(KEY) or not fits(name, address):
                make(name, address)
                if had:
                    print("New certificate. Computers that trusted the old one must trust this one, and ep-10 must be paired again.")
                    accounts().forget_machines()
            if os.path.exists(OFF):
                os.remove(OFF)
            if not was_on:
                accounts().sign_out_all()
            status()
        elif a.cmd == "off":
            os.makedirs(TLS_DIR, mode=0o755, exist_ok=True)
            with open(OFF, "w"):
                pass
            print("Https is off. The dashboard answers on http only, and the Challenges view has no buttons.")
        elif a.cmd == "pair":
            if not is_on():
                raise ValueError("turn https on first: sudo vela-https on")
            device = a.device.strip()
            secret = accounts().start_pairing(device)
            print("On %s, type this within 10 minutes. It works once:\n\n  sudo vela-instances pair %s\n" % (device, code_for(secret)))
        else:
            print("%s no longer takes orders from Vela." % a.device if accounts().unpair(a.device.strip()) else "%s was not paired." % a.device)
        return 0
    except ValueError as ex:
        sys.exit("vela-https: %s" % ex)
    except PermissionError:
        sys.exit("vela-https: run it with sudo")
    except (OSError, sqlite3.Error) as ex:
        sys.exit("vela-https: %s" % ex)


if __name__ == "__main__":
    main()
