#!/usr/bin/env python3
"""
vela-accounts: who may sign in to the Vela dashboard. Python standard library only.

  sudo vela-accounts add NAME [--level viewer|analyst|admin]   new sign-in (asks for a password)
  sudo vela-accounts seats 30 [--level viewer]                 student-01 ... student-30, passwords printed once
  sudo vela-accounts list                                      every sign-in and its level
  sudo vela-accounts password NAME                             new password; signs NAME out everywhere
  sudo vela-accounts level NAME viewer|analyst|admin           change what NAME may do
  sudo vela-accounts remove NAME                               delete a sign-in
  sudo vela-accounts off | on                                  stop or start asking for a sign-in (accounts are kept)

Levels: viewer looks at everything and changes nothing; analyst also triages
alerts, works cases and keeps captures; admin also gets the Admin view and the
instructor notes.

Sign-in is off until the first admin is added, so updating Vela never locks
anyone out. This command works on the server itself, with sudo, even when Vela
is stopped or every password is lost.

vela-store imports this file to check sign-ins. Accounts live in their own
small database (accounts.sqlite3, readable by root only) next to Vela's store,
so vela-backup includes them. Passwords are kept only as scrypt hashes.
Pi 5 cost: one scrypt hash (16 MB of memory for a moment) per sign-in, one at a time.
"""
import argparse
import getpass
import hashlib
import hmac
import os
import re
import secrets
import sqlite3
import sys
import threading
import time
from contextlib import contextmanager

LEVELS = ("viewer", "analyst", "admin")
FILE = "accounts.sqlite3"
NAME_RE = re.compile(r"[a-z0-9][a-z0-9._-]{0,31}")
MACHINE_RE = re.compile(r"[A-Za-z0-9][A-Za-z0-9-]{0,39}")
MIN_PASSWORD = 8
SESSION_HOURS = 12
PAIR_MINUTES = 10
MAX_TRIES, TRY_WINDOW = 5, 60          # wrong passwords per name and address, then wait (seconds)
SCHEMA = """
CREATE TABLE IF NOT EXISTS accounts(name TEXT PRIMARY KEY, level TEXT NOT NULL, hash TEXT NOT NULL, created REAL);
CREATE TABLE IF NOT EXISTS sessions(token TEXT PRIMARY KEY, name TEXT NOT NULL, expires REAL NOT NULL);
CREATE TABLE IF NOT EXISTS settings(key TEXT PRIMARY KEY, value TEXT);
CREATE TABLE IF NOT EXISTS machines(name TEXT PRIMARY KEY, key TEXT NOT NULL, paired REAL);
CREATE TABLE IF NOT EXISTS pairing(name TEXT PRIMARY KEY, secret TEXT NOT NULL, expires REAL NOT NULL, tries INTEGER NOT NULL);
"""
_HASH_LOCK = threading.Lock()          # one scrypt at a time: 30 students signing in together stay within the memory limit


def hash_password(password, salt=None):
    salt = salt or secrets.token_bytes(16)
    with _HASH_LOCK:
        h = hashlib.scrypt(password.encode(), salt=salt, n=2 ** 14, r=8, p=1)
    return "scrypt$%s$%s" % (salt.hex(), h.hex())


def check_password(password, stored):
    salt = bytes.fromhex(stored.split("$")[1])
    return hmac.compare_digest(hash_password(password, salt), stored)


def at_least(level, needed):
    return level in LEVELS and LEVELS.index(level) >= LEVELS.index(needed)


class TooManyTries(Exception):
    pass


class Accounts:
    def __init__(self, data_dir):
        self.path = os.path.join(data_dir, FILE)
        self._dummy = None
        self._tries, self._tries_lock = {}, threading.Lock()

    @contextmanager
    def _db(self, create=False):
        if create and not os.path.exists(self.path):
            os.close(os.open(self.path, os.O_CREAT | os.O_WRONLY, 0o600))
        db = sqlite3.connect("file:%s?mode=rw" % self.path.replace("%", "%25").replace("?", "%3f").replace("#", "%23"), uri=True, timeout=5)
        try:
            if create:
                db.executescript(SCHEMA)
            with db:
                yield db
        finally:
            db.close()

    # ---- used by vela-store ----
    def sign_in_on(self):
        """False only when there is no accounts file or an admin turned sign-in off.
        A damaged file raises sqlite3.Error: the caller must refuse, not open up."""
        if not os.path.exists(self.path):
            return False
        with self._db() as db:
            r = db.execute("SELECT value FROM settings WHERE key='sign_in'").fetchone()
        return bool(r and r[0] == "on")

    def sign_in(self, name, password, address=""):
        """A new session token, or None. Raises TooManyTries after repeated wrong passwords."""
        name = name.strip().lower()
        key, now = (name, address), time.time()
        with self._tries_lock:
            self._tries = {k: [t for t in v if now - t < TRY_WINDOW] for k, v in self._tries.items() if now - v[-1] < TRY_WINDOW}
            if len(self._tries.get(key, ())) >= MAX_TRIES:
                raise TooManyTries()
            self._tries.setdefault(key, []).append(now)      # counted first, so parallel guesses can't slip past
        with self._db() as db:
            r = db.execute("SELECT hash FROM accounts WHERE name=?", (name,)).fetchone()
        if not r and self._dummy is None:
            self._dummy = hash_password(secrets.token_hex(8))
        good = check_password(password, r[0] if r else self._dummy)   # same work for an unknown name
        if not (r and good):
            return None
        with self._tries_lock:
            self._tries.pop(key, None)
        token = secrets.token_urlsafe(32)
        with self._db() as db:
            db.execute("DELETE FROM sessions WHERE expires < ?", (now,))
            # The password may have been changed while the hash was being checked.
            if not db.execute("SELECT 1 FROM accounts WHERE name=? AND hash=?", (name, r[0])).fetchone():
                return None
            db.execute("INSERT INTO sessions VALUES(?,?,?)", (self._digest(token), name, now + SESSION_HOURS * 3600))
        return token

    @staticmethod
    def _digest(token):
        return hashlib.sha256(token.encode()).hexdigest()

    def session(self, token):
        """{"name", "level"} for a valid token, else None. A viewer's screen (the class
        wall) stays signed in while it is open; analysts and admins sign in again
        after SESSION_HOURS."""
        if not token:
            return None
        now, digest = time.time(), self._digest(token)
        with self._db() as db:
            r = db.execute("SELECT a.name, a.level, s.expires FROM sessions s JOIN accounts a ON a.name = s.name "
                           "WHERE s.token=? AND s.expires > ?", (digest, now)).fetchone()
            if not r:
                return None
            if r[1] == "viewer" and r[2] - now < (SESSION_HOURS - 1) * 3600:
                db.execute("UPDATE sessions SET expires=? WHERE token=?", (now + SESSION_HOURS * 3600, digest))
        return {"name": r[0], "level": r[1]}

    def sign_out(self, token):
        with self._db() as db:
            db.execute("DELETE FROM sessions WHERE token=?", (self._digest(token),))

    # ---- machines that take orders (ADR 0009): paired with a one-time code, then a key of their own ----
    def _machines_db(self):
        """Do the tables for machines exist? An accounts file from before them, or none at all, means nothing is paired."""
        if not os.path.exists(self.path):
            return False
        with self._db() as db:
            return bool(db.execute("SELECT 1 FROM sqlite_master WHERE name='machines'").fetchone())

    def start_pairing(self, name):
        if not MACHINE_RE.fullmatch(name):
            raise ValueError("give the device's role name, for example ep-10")
        secret = "".join(secrets.choice("ABCDEFGHIJKLMNOPQRSTUVWXYZ234567") for _ in range(12))
        with self._db(create=True) as db:
            db.execute("INSERT OR REPLACE INTO pairing VALUES(?,?,?,0)", (name, self._digest(secret), time.time() + PAIR_MINUTES * 60))
        return secret

    def finish_pairing(self, name, secret):
        """The machine's new key, or None. A code works once, for ten minutes and five tries."""
        if not self._machines_db():
            return None
        with self._db() as db:
            db.execute("BEGIN IMMEDIATE")
            r = db.execute("SELECT secret, expires, tries FROM pairing WHERE name=?", (name,)).fetchone()
            if not r or r[1] < time.time() or r[2] >= MAX_TRIES:
                return None
            if not hmac.compare_digest(r[0], self._digest(secret)):
                db.execute("UPDATE pairing SET tries=tries+1 WHERE name=?", (name,))
                return None
            key = secrets.token_urlsafe(32)
            db.execute("DELETE FROM pairing WHERE name=?", (name,))
            db.execute("INSERT OR REPLACE INTO machines VALUES(?,?,?)", (name, self._digest(key), time.time()))
        return key

    def machine(self, name, key):
        """Is this the key that machine was given?"""
        if not name or not key or not self._machines_db():
            return False
        with self._db() as db:
            r = db.execute("SELECT key FROM machines WHERE name=?", (name,)).fetchone()
        return bool(r) and hmac.compare_digest(r[0], self._digest(key))

    def machines(self):
        if not self._machines_db():
            return []
        with self._db() as db:
            return [r[0] for r in db.execute("SELECT name FROM machines ORDER BY name")]

    def unpair(self, name):
        if not self._machines_db():
            return False
        with self._db() as db:
            db.execute("DELETE FROM pairing WHERE name=?", (name,))
            return db.execute("DELETE FROM machines WHERE name=?", (name,)).rowcount > 0

    def sign_out_all(self):
        """Used when https is turned on: sign-ins made over plain http may have been seen."""
        if os.path.exists(self.path):
            with self._db() as db:
                db.execute("DELETE FROM sessions")

    def forget_machines(self):
        for name in self.machines():
            self.unpair(name)

    # ---- used by the command ----
    def list(self):
        if not os.path.exists(self.path):
            return []
        with self._db() as db:
            return db.execute("SELECT name, level, created FROM accounts ORDER BY level, name").fetchall()

    def add(self, name, level, password):
        """Returns True when this account turned sign-in on (the first admin)."""
        name = name.strip().lower()
        if not NAME_RE.fullmatch(name):
            raise ValueError("a name is 1 to 32 small letters, digits, dots, dashes or underscores")
        if level not in LEVELS:
            raise ValueError("level must be %s" % ", ".join(LEVELS))
        if len(password) < MIN_PASSWORD:
            raise ValueError("the password needs at least %d characters" % MIN_PASSWORD)
        have = self.list()
        if any(a[0] == name for a in have):
            raise ValueError("%s already exists (new password: sudo vela-accounts password %s)" % (name, name))
        first = not any(a[1] == "admin" for a in have)
        if first and level != "admin":
            raise ValueError("add an admin first, so someone can still manage Vela: sudo vela-accounts add NAME --level admin")
        hashed = hash_password(password)
        with self._db(create=True) as db:
            db.execute("INSERT INTO accounts VALUES(?,?,?,?)", (name, level, hashed, time.time()))
            if first:
                db.execute("INSERT OR REPLACE INTO settings VALUES('sign_in','on')")
        return first

    def _existing(self, name):
        name = name.strip().lower()
        for a in self.list():
            if a[0] == name:
                return a
        raise ValueError("no sign-in called %s (sudo vela-accounts list)" % name)

    def _keep_an_admin(self, account):
        if account[1] == "admin" and sum(1 for a in self.list() if a[1] == "admin") == 1:
            raise ValueError("%s is the only admin. Add another admin first, or stop asking for sign-ins: sudo vela-accounts off" % account[0])

    def set_password(self, name, password):
        a = self._existing(name)
        if len(password) < MIN_PASSWORD:
            raise ValueError("the password needs at least %d characters" % MIN_PASSWORD)
        hashed = hash_password(password)
        with self._db() as db:
            db.execute("UPDATE accounts SET hash=? WHERE name=?", (hashed, a[0]))
            db.execute("DELETE FROM sessions WHERE name=?", (a[0],))

    def set_level(self, name, level):
        a = self._existing(name)
        if level not in LEVELS:
            raise ValueError("level must be %s" % ", ".join(LEVELS))
        if level != "admin":
            self._keep_an_admin(a)
        with self._db() as db:
            db.execute("UPDATE accounts SET level=? WHERE name=?", (level, a[0]))
            db.execute("DELETE FROM sessions WHERE name=?", (a[0],))

    def remove(self, name):
        a = self._existing(name)
        self._keep_an_admin(a)
        with self._db() as db:
            db.execute("DELETE FROM accounts WHERE name=?", (a[0],))
            db.execute("DELETE FROM sessions WHERE name=?", (a[0],))

    def switch(self, on):
        if not any(a[1] == "admin" for a in self.list()):
            if on:
                raise ValueError("add an admin first: sudo vela-accounts add NAME --level admin")
            return
        with self._db() as db:
            db.execute("INSERT OR REPLACE INTO settings VALUES('sign_in',?)", ("on" if on else "off",))


# ---------------------------------------------------------------- the command
def _data_dir():
    """The store folder: VELA_DATA_DIR (tests), else VELA_DATA_ROOT from /etc/vela/vela.env."""
    if os.environ.get("VELA_DATA_DIR"):
        return os.environ["VELA_DATA_DIR"]
    root = "/var/lib/vela"
    with open("/etc/vela/vela.env") as f:
        for line in f:
            if line.startswith("VELA_DATA_ROOT=") and line.split("=", 1)[1].strip():
                root = line.split("=", 1)[1].strip()
    return os.path.join(root, "store")


def _ask_password(name):
    if not sys.stdin.isatty():
        return sys.stdin.readline().rstrip("\n")
    while True:
        p = getpass.getpass("Password for %s (nothing shows while you type): " % name)
        if len(p) < MIN_PASSWORD:
            print("At least %d characters. Try again." % MIN_PASSWORD)
        elif getpass.getpass("Type it again: ") != p:
            print("The two did not match. Try again.")
        else:
            return p


def _easy_password():
    """Ten characters without look-alikes (no 0/o, 1/l/i): about 48 bits, for handing out on paper."""
    c = "".join(secrets.choice("abcdefghjkmnpqrstuvwxyz23456789") for _ in range(10))
    return c[:5] + "-" + c[5:]


def main(argv=None):
    ap = argparse.ArgumentParser(prog="vela-accounts", description="Sign-ins for the Vela dashboard.",
                                 epilog="viewer: looks, changes nothing. analyst: also triage, cases, captures. admin: everything.")
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("add", help="add a sign-in"); p.add_argument("name"); p.add_argument("--level", choices=LEVELS, default="viewer")
    p = sub.add_parser("seats", help="add student-01, student-02 ... with ready-made passwords"); p.add_argument("count", type=int)
    p.add_argument("--level", choices=("viewer", "analyst"), default="viewer"); p.add_argument("--prefix", default="student")
    sub.add_parser("list", help="show every sign-in")
    p = sub.add_parser("password", help="set a new password"); p.add_argument("name")
    p = sub.add_parser("level", help="change a level"); p.add_argument("name"); p.add_argument("level", choices=LEVELS)
    p = sub.add_parser("remove", help="delete a sign-in"); p.add_argument("name")
    sub.add_parser("on", help="ask for a sign-in"); sub.add_parser("off", help="stop asking (accounts are kept)")
    a = ap.parse_args(argv)
    try:
        acc = Accounts(_data_dir())
        if not os.path.isdir(os.path.dirname(acc.path)):
            raise ValueError("no Vela store at %s (is the data drive in?)" % os.path.dirname(acc.path))
        if a.cmd == "add":
            name = a.name.strip().lower()
            if a.level != "admin" and not any(x[1] == "admin" for x in acc.list()):
                raise ValueError("add an admin first, so someone can still manage Vela: sudo vela-accounts add NAME --level admin")
            first = acc.add(name, a.level, _ask_password(name))
            print("Added %s (%s)." % (name, a.level))
            if first:
                print("Vela now asks everyone to sign in. Sensors keep reporting as before.\nTo go back: sudo vela-accounts off")
        elif a.cmd == "seats":
            if not 1 <= a.count <= 99:
                raise ValueError("seats takes a number from 1 to 99")
            have = {x[0] for x in acc.list()}
            new = [n for n in ("%s-%02d" % (a.prefix.lower(), i) for i in range(1, a.count + 1)) if n not in have]
            for i, n in enumerate(new):
                pw = _easy_password()
                acc.add(n, a.level, pw)
                if i == 0:
                    print("%-20s %s" % ("Sign-in", "Password"))
                print("%-20s %s" % (n, pw))
            print("\nAdded %d (%s). %d already existed and kept their passwords.\nThe passwords are shown only this once: print or copy them now." % (len(new), a.level, a.count - len(new)))
        elif a.cmd == "list":
            rows = acc.list()
            print("Sign-in is %s.%s" % ("ON" if acc.sign_in_on() else "OFF: anyone on the lab network can open the dashboard",
                                         "" if rows else " No accounts yet: sudo vela-accounts add NAME --level admin"))
            for n, lv, _ in rows:
                print("  %-34s %s" % (n, lv))
        elif a.cmd == "password":
            acc._existing(a.name)
            acc.set_password(a.name, _ask_password(a.name)); print("New password set. %s is signed out everywhere." % a.name.lower())
        elif a.cmd == "level":
            acc.set_level(a.name, a.level); print("%s is now %s." % (a.name.lower(), a.level))
        elif a.cmd == "remove":
            acc.remove(a.name); print("Removed %s." % a.name.lower())
        else:
            acc.switch(a.cmd == "on")
            print("Vela asks for a sign-in." if a.cmd == "on" else "Vela no longer asks for a sign-in: anyone on the lab network can open the dashboard.")
    except ValueError as ex:
        sys.exit("vela-accounts: %s" % ex)
    except PermissionError:
        sys.exit("vela-accounts: run it with sudo")
    except sqlite3.Error as ex:
        sys.exit("vela-accounts: the accounts file is damaged or not readable (%s).\nRun it with sudo. If it is damaged, put a backup back (sudo vela-restore), or start over: "
                 "sudo rm %s, then add the admin again." % (ex, acc.path))
    except (EOFError, KeyboardInterrupt):
        sys.exit("\nvela-accounts: stopped, nothing changed")


if __name__ == "__main__":
    main()
