#!/usr/bin/env python3
"""Raspberry Pi Imager repository helper for the Parallax Vela Pi image.

  os-list.py find OFFICIAL.json          print BASE_URL, BASE_SHA (shell lines)
                                          for Raspberry Pi OS Lite (64-bit)
  os-list.py make OFFICIAL.json IMG.xz IMG URL OUT.json
                                          write a repository file that lists only
                                          the Parallax Vela image

The repository keeps the official file's "imager" block (device list) and
copies init_format, devices and capabilities from the official Lite (64-bit)
entry, so Imager's customisation (hostname, user, Wi-Fi, ssh) works the same
on the Vela image as on Raspberry Pi OS Lite.
"""
import hashlib, json, os, sys, datetime


def lite64(osl):
    found = []
    def walk(items):
        for o in items:
            if "subitems" in o:
                walk(o["subitems"])
            elif (o.get("name", "").strip().startswith("Raspberry Pi OS Lite")
                  and "64-bit" in o.get("name", "") and o.get("url", "").endswith(".img.xz")):
                found.append(o)
    walk(osl["os_list"])
    if not found:
        sys.exit("os-list.py: no 'Raspberry Pi OS Lite (64-bit)' entry in the official list")
    return found[0]


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def main():
    cmd = sys.argv[1]
    official = json.load(open(sys.argv[2]))
    base = lite64(official)
    if cmd == "find":
        print("BASE_URL=%s" % base["url"])
        # The official list does not always carry a hash of the download;
        # it always carries one of the unpacked image, checked after xz -d.
        print("BASE_SHA=%s" % base.get("image_download_sha256", ""))
        print("BASE_EXTRACT_SHA=%s" % base.get("extract_sha256", ""))
        sys.stderr.write("os-list.py: base entry keys: %s\n" % ", ".join(sorted(base)))
        print("BASE_NAME='%s'" % base["name"].replace("'", ""))
        print("BASE_DATE=%s" % base.get("release_date", ""))
        return
    if cmd == "make":
        xz, img, url, out = sys.argv[3:7]
        entry = {
            "name": "Parallax Vela (Raspberry Pi OS Lite 64-bit)",
            "description": "Raspberry Pi OS Lite with Vela, osquery and Docker ready offline. "
                           "Set the hostname to the role (ep-01, sen-N1, vela-01; px- for demo devices) "
                           "and the device sets itself up at first boot.",
            "icon": base.get("icon", ""),
            "url": url,
            "extract_size": os.path.getsize(img),
            "extract_sha256": sha256(img),
            "image_download_size": os.path.getsize(xz),
            "image_download_sha256": sha256(xz),
            "release_date": datetime.date.today().isoformat(),
        }
        for k in ("init_format", "devices", "capabilities", "architecture"):
            if k in base:
                entry[k] = base[k]
        repo = {"imager": official.get("imager", {}), "os_list": [entry]}
        json.dump(repo, open(out, "w"), indent=2)
        print("Wrote %s (init_format %s)" % (out, entry.get("init_format", "none")))
        return
    sys.exit("usage: os-list.py find|make ...")


if __name__ == "__main__":
    main()
