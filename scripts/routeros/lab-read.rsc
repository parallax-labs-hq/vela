# lab-read.rsc: add a read-only RouterOS sign-in for students on rsw-01,
# sw-01 or ap-01, and remove it. Several campaigns (Small office rescue,
# Office upgrade, Build the makerspace, Store downtime SOC) let students read
# the router's settings (addresses, routes, firewall rules, the DHCP leases,
# the Wi-Fi registration table) without the full access that could change or
# break the device. Guide: docs/range-tools.md.
#
# Upload this file once in WinBox (Files). Then, in New Terminal, type the
# read-only password for the class (8 or more characters; it is never saved in
# this file) and import:
#   :global velaLabReadKey "THE-CLASS-READ-PASSWORD"
#   /import file-name=lab-read.rsc
# Remove it after the campaign:
#   :global velaLabReadAction "remove"
#   /import file-name=lab-read.rsc
#
# The user is "lab-read" in the group "lab-read": the RouterOS policies read,
# test, winbox and ssh and nothing else, so the sign-in can open every menu
# and run ping and traceroute, but cannot change a setting, add a user, read a
# password, reboot, or reach a terminal that could. The password is a key, so
# it is typed in at import time and lives only in the user record, never here.
# Status: written 2026-12-22, NOT yet run on RouterOS.

:global velaLabReadKey
:global velaLabReadAction
:local act "add"
:if ([:typeof $velaLabReadAction] = "str" && [:len $velaLabReadAction] > 0) do={ :set act $velaLabReadAction }
:set velaLabReadAction ""

:local id [/system identity get name]
:local ok false
:foreach r in={"rsw-01";"sw-01";"ap-01"} do={
  :local p ([:len $id] - [:len $r] - 1)
  :if ($id = $r) do={ :set ok true }
  :if ($p >= 1) do={ :if ([:pick $id $p [:len $id]] = ("-" . $r)) do={ :set ok true } }
}
:if (!$ok) do={ :error ("This device is " . $id . ". lab-read runs on rsw-01, sw-01 or ap-01 only.") }
:if (!($act = "add" || $act = "remove")) do={ :error "velaLabReadAction must be add or remove" }

:if ($act = "remove") do={
  /user remove [find name=lab-read]
  /user group remove [find name=lab-read]
  :put ("   OK    " . $id . ": read-only sign-in lab-read removed")
  :error "done"
}

:if ([:typeof $velaLabReadKey] != "str" || [:len $velaLabReadKey] < 8) do={ :error "Type the read-only password first:  :global velaLabReadKey \"...\"  (8 or more characters), then import again" }

# The read-only group: look, ping and traceroute, in WinBox or over ssh; no write, no sensitive data, no reboot.
:if ([:len [/user group find name=lab-read]] = 0) do={
  /user group add name=lab-read policy=read,test,winbox,ssh comment="Vela lab: students, read-only"
} else={
  /user group set [find name=lab-read] policy=read,test,winbox,ssh
}
:if ([:len [/user find name=lab-read]] = 0) do={
  /user add name=lab-read group=lab-read password=$velaLabReadKey comment="Vela lab: students, read-only"
} else={
  /user set [find name=lab-read] group=lab-read password=$velaLabReadKey disabled=no
}
/system script environment remove [find name="velaLabReadKey"]
:put ("   OK    " . $id . ": read-only sign-in lab-read added (policies read, test, winbox, ssh). Students sign in as lab-read; the password stays only in the user record. Key forgotten.")
:put "   NOTE  Remove it after the campaign:  :global velaLabReadAction \"remove\"  then import again."
