# snmp-read.rsc: let Vela read this switch's port tables, so the Network Map
# shows the real cables. For rsw-01, sw-01 and ap-01. Read-only: Vela can see
# which device is on which port, and cannot change anything.
# Guide: docs/setup/network-map-cables.md
#
# Upload this file once in WinBox (Files). Then, in New Terminal, type a read
# key (12 to 64 letters, digits, dots, dashes or underscores; the same key on
# every switch; it is never saved in this file) and import:
#   :global velaReadKey "YOUR-READ-KEY"
#   /import file-name=snmp-read.rsc
# Turn it off again:
#   :global velaReadAction "remove"
#   /import file-name=snmp-read.rsc
# Safe to run again: every step sets the same values.
#
#   1. SNMP version 3 only, as "vela-read": signed (SHA1) and encrypted (AES),
#      read access, no write access.
#   2. Answers only vela-01 (10.44.0.10) and px-vela-01 (10.44.0.110).
#   3. The factory "public" community is closed.

:global velaReadKey
:global velaReadAction
:local act "add"
:if ([:typeof $velaReadAction] = "str" && [:len $velaReadAction] > 0) do={ :set act $velaReadAction }
:set velaReadAction ""

:local id [/system identity get name]
:local ok false
:foreach r in={"rsw-01";"sw-01";"ap-01"} do={
  :local p ([:len $id] - [:len $r] - 1)
  :if ($id = $r) do={ :set ok true }
  :if ($p >= 1) do={ :if ([:pick $id $p [:len $id]] = ("-" . $r)) do={ :set ok true } }
}
:if (!$ok) do={ :error ("This device is " . $id . ". snmp-read runs on rsw-01, sw-01 or ap-01 only.") }
:if (!($act = "add" || $act = "remove")) do={ :error "velaReadAction must be add or remove" }

# Closed either way: "public" answers nobody.
/snmp community set [find default=yes] read-access=no write-access=no addresses=127.0.0.1/32

:if ($act = "remove") do={
  /snmp set enabled=no
  /snmp community remove [find name=vela-read]
  :put ("   OK    " . $id . ": SNMP off, vela-read removed")
} else={
  :if ([:typeof $velaReadKey] != "str" || [:len $velaReadKey] < 12) do={ :error "Type the read key first:  :global velaReadKey \"...\"  (12 or more characters), then import again" }
  :if (!($velaReadKey ~ "^[A-Za-z0-9._-]+\$") || [:len $velaReadKey] > 64) do={ :error "The read key can hold letters, digits, dots, dashes and underscores only, 64 at most" }
  :if ([:len [/snmp community find name=vela-read]] = 0) do={ /snmp community add name=vela-read }
  /snmp community set [find name=vela-read] addresses=10.44.0.10/32,10.44.0.110/32 security=private read-access=yes write-access=no authentication-protocol=SHA1 encryption-protocol=AES authentication-password=$velaReadKey encryption-password=$velaReadKey
  /snmp set enabled=yes
  :put ("   OK    " . $id . ": vela-01 can read the port tables (SNMPv3, read-only, encrypted). Nothing else gets an answer.")
  :if ([:len [/ip neighbor discovery-settings get discover-interface-list]] = 0 || [:tostr [/ip neighbor discovery-settings get discover-interface-list]] = "none") do={ :put "   NOTE  Neighbor discovery is off, so switches cannot name each other. The map still works from the MAC tables." }
}
/system script environment remove [find name="velaReadKey"]
