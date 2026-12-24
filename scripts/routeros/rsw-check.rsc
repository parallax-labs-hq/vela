# rsw-check.rsc: confirm rsw-01 (MikroTik RB5009) is ready for every Vela lab.
# Read-only: it changes nothing. Guide: docs/setup/provision-rsw-01.md
#
# Upload this file in WinBox (Files), then in New Terminal:
#   /import file-name=rsw-check.rsc
# For a demo device, first:  :global velaName "px-rsw-01"
# Each line reads PASS, WARN (works, but look at it) or FAIL (fix it), and the
# last line READY or NOT READY.

:global velaName
# No name given: a router that already has a role name keeps it, so px-rsw-01 is
# checked as px-rsw-01 (velaName is forgotten at every restart).
:if ([:typeof $velaName] != "str" || [:len $velaName] = 0) do={
  :set velaName "rsw-01"
  :local id [/system identity get name]
  :local il [:len $id]
  :if ($il > 7 && $il <= 15) do={ :if ([:pick $id ($il - 7) $il] = "-rsw-01") do={ :set velaName $id } }
}
:local name $velaName
:local last 1
:if ($name = "px-rsw-01") do={ :set last 101 }
:local addr ("10.44.0." . $last)
:local cidr ($addr . "/24")
:local fails 0
:local warns 0
:put ("Checking " . $name . " (lab address " . $cidr . ")")
:put ""

# Hardware and software
:local model [/system resource get board-name]
:if ([:typeof [:find $model "RB5009"]] != "nil") do={ :put ("PASS  Model " . $model) } else={ :set warns ($warns + 1); :put ("WARN  Model " . $model . ": this check is written for the RB5009") }
:local ver [/system resource get version]
:if ([:pick $ver 0 1] = "7") do={ :put ("PASS  RouterOS " . $ver) } else={ :set fails ($fails + 1); :put ("FAIL  RouterOS " . $ver . ": install RouterOS 7 (guide step 4)") }
:do {
  :local fwNow [/system routerboard get current-firmware]
  :local fwNew [/system routerboard get upgrade-firmware]
  :if ($fwNow = $fwNew) do={ :put ("PASS  Firmware " . $fwNow . " matches RouterOS") } else={ :set warns ($warns + 1); :put ("WARN  Firmware " . $fwNow . ", RouterOS offers " . $fwNew . ": run /system routerboard upgrade, then /system reboot") }
} on-error={ :put "NOTE  No RouterBOARD firmware to compare (virtual router)" }

# Name
:local ident [/system identity get name]
:if ($ident = $name) do={ :put ("PASS  Name is " . $name) } else={ :set fails ($fails + 1); :put ("FAIL  Name is " . $ident . ", expected " . $name . " (run rsw-setup.rsc)") }

# Lab address
:local good [:len [/ip address find interface=bridge address=$cidr disabled=no]]
:local all [:len [/ip address find]]
:if ($good = 1) do={ :put ("PASS  " . $cidr . " on bridge") } else={ :set fails ($fails + 1); :put ("FAIL  " . $cidr . " is not on bridge (run rsw-setup.rsc)") }
:if ($all = 1) do={ :put "PASS  No other address on the router" } else={ :set fails ($fails + 1); :put "FAIL  The router has other addresses (such as the factory 192.168.88.1): run rsw-setup.rsc" }

# DHCP
:local pool [:tostr [/ip pool get [find name=default-dhcp] ranges]]
:if ($pool = "10.44.0.200-10.44.0.254") do={ :put "PASS  DHCP pool 10.44.0.200-10.44.0.254" } else={ :set fails ($fails + 1); :put ("FAIL  DHCP pool is " . $pool . " (run rsw-setup.rsc)") }
:local srv [/ip dhcp-server find interface=bridge disabled=no]
:if ([:len $srv] = 1) do={ :put "PASS  DHCP server on the lab bridge" } else={ :set fails ($fails + 1); :put "FAIL  No DHCP server running on the lab bridge" }
:local nets [/ip dhcp-server network find]
:if ([:len $nets] = 1 && [/ip dhcp-server network get ($nets->0) address] = "10.44.0.0/24") do={
  :put "PASS  One DHCP network: 10.44.0.0/24"
  :local gw [:tostr [/ip dhcp-server network get ($nets->0) gateway]]
  :if ($gw = "" || $gw = "0.0.0.0") do={ :put "PASS  DHCP hands out no gateway" } else={ :set fails ($fails + 1); :put ("FAIL  DHCP hands out the gateway " . $gw . ": it must be empty") }
  :local dns [:tostr [/ip dhcp-server network get ($nets->0) dns-server]]
  :local dnsNone [/ip dhcp-server network get ($nets->0) dns-none]
  # Lab DNS on for a lab: DHCP may name srv-01 (or vela-01 with --lab-dns) and nothing else.
  :local srvDns ("10.44.0." . ($last + 10))
  :local velaDns ("10.44.0." . ($last + 9))
  :if ($dns = "" && $dnsNone = true) do={ :put "PASS  DHCP hands out no DNS server (lab DNS off)" } else={
    :if ($dnsNone = false && ($dns = $srvDns || $dns = $velaDns)) do={ :put ("PASS  DHCP hands out lab DNS " . $dns . " (lab DNS on; the guide's off line turns it off after the lab)") } else={ :set fails ($fails + 1); :put ("FAIL  DHCP hands out the DNS server '" . $dns . "': only srv-01 or vela-01 may be named (run rsw-setup.rsc to turn it off)") }
  }
} else={ :set fails ($fails + 1); :put "FAIL  DHCP networks are not exactly 10.44.0.0/24 (run rsw-setup.rsc)" }

# Closed lab
:if ([/ip dns get allow-remote-requests] = false) do={ :put "PASS  Router answers no DNS lookups" } else={ :set fails ($fails + 1); :put "FAIL  Router answers DNS lookups (allow-remote-requests)" }
:if ([/interface get [find default-name=ether1] disabled] = true) do={ :put "PASS  Internet port ether1 switched off" } else={ :set fails ($fails + 1); :put "FAIL  Internet port ether1 is on: run rsw-setup.rsc" }
:if ([:len [/ip dhcp-client find disabled=no]] = 0) do={ :put "PASS  No DHCP client (the router asks no network for an address)" } else={ :set fails ($fails + 1); :put "FAIL  A DHCP client is on" }
:if ([:len [/ip route find dst-address=0.0.0.0/0 active=yes]] = 0) do={ :put "PASS  No default route (no way out)" } else={ :set fails ($fails + 1); :put "FAIL  The router has a default route" }

# Ports, mirror and PoE
:local inBridge 0
:foreach p in={"ether2";"ether3";"ether4";"ether5";"ether6";"ether8";"sfp-sfpplus1"} do={ :if ([:len [/interface bridge port find interface=$p disabled=no]] = 1) do={ :set inBridge ($inBridge + 1) } }
:if ($inBridge = 7) do={ :put "PASS  ether2-ether6, ether8 and sfp-sfpplus1 in the lab bridge" } else={ :set fails ($fails + 1); :put "FAIL  Some of ether2-ether6, ether8 and sfp-sfpplus1 are not in the lab bridge (run rsw-setup.rsc)" }
:if ([:len [/interface bridge port find interface=ether7]] = 0) do={ :put "PASS  ether7 (capture port) is not in the bridge" } else={ :set fails ($fails + 1); :put "FAIL  ether7 is in the bridge: it must carry only the mirror copy" }
:local mir "none"
:local mir8 "none"
:do { :local f [:parse ":return [/interface ethernet switch port get [find name=ether6] mirror-ingress-target]"]; :set mir [:tostr [$f]] } on-error={}
:do { :local f [:parse ":if ([/interface ethernet switch port get [find name=ether8] mirror-ingress] = true) do={ :return [/interface ethernet switch port get [find name=ether8] mirror-ingress-target] }; :return \"none\""]; :set mir8 [:tostr [$f]] } on-error={}
:if ($mir != "ether7") do={ :do { :local g [:parse ":return [/interface ethernet switch get [find] mirror-target]"]; :set mir [:tostr [$g]] } on-error={} }
:if ($mir = "ether7") do={ :put "PASS  ether6 is mirrored to ether7" } else={ :set fails ($fails + 1); :put "FAIL  ether6 is not mirrored to ether7 (run rsw-setup.rsc)" }
:if ($mir8 = "ether7") do={ :put "PASS  ether8 (sw-01 uplink) is mirrored to ether7" } else={ :set warns ($warns + 1); :put "WARN  ether8 is not mirrored to ether7: the sensor cannot see traffic to and from sw-01 (run rsw-setup.rsc)" }
:local mirS "none"
:do { :local f [:parse ":if ([/interface ethernet switch port get [find name=sfp-sfpplus1] mirror-ingress] = true) do={ :return [/interface ethernet switch port get [find name=sfp-sfpplus1] mirror-ingress-target] }; :return \"none\""]; :set mirS [:tostr [$f]] } on-error={}
:if ($mirS = "ether7") do={ :put "PASS  sfp-sfpplus1 (srv-01, lab DNS) is mirrored to ether7" } else={ :set warns ($warns + 1); :put "WARN  sfp-sfpplus1 is not mirrored to ether7: the sensor cannot see lab DNS traffic to srv-01 (run rsw-setup.rsc)" }
:do {
  :local f [:parse ":return [/interface ethernet poe get [find name=ether6] poe-out]"]
  :local po [:tostr [$f]]
  :if ($po = "auto-on") do={ :put "PASS  PoE on ether6: auto-on" } else={ :set warns ($warns + 1); :put ("WARN  PoE on ether6 is " . $po . ": an access point there gets no power") }
} on-error={ :put "PASS  No PoE on this model (an access point needs its own power supply)" }

# School guard (school-guard.rsc): fine on or off, never half on. (Bridge filter
# rules only match "disabled=yes"; "disabled=no" finds nothing on RouterOS 7.24.)
:local sg [:len [/interface bridge filter find comment~"vela school-guard"]]
:if ($sg = 0) do={ :put "NOTE  School guard is off: turn it on before school workstations join the lab Wi-Fi" } else={
  :local sgOk true
  :if ([:len [/interface bridge filter find comment~"vela school-guard: drop the rest"]] != 4) do={ :set sgOk false }
  :if ([:len [/interface bridge filter find comment~"vela school-guard" disabled=yes]] > 0) do={ :set sgOk false }
  :if ([:len [/interface bridge port find interface=ether6 hw=no]] != 1) do={ :set sgOk false }
  :if ($sgOk) do={ :put "PASS  School guard is on: lab Wi-Fi reaches only vela-01 and the practice targets" } else={ :set fails ($fails + 1); :put "FAIL  School guard is damaged: turn it on again with school-guard.rsc" }
}

# Management
:local svcOn 0
:foreach s in={"telnet";"ftp";"www";"www-ssl";"api";"api-ssl"} do={ :if (![/ip service get $s disabled]) do={ :set svcOn ($svcOn + 1) } }
:do { :if (![/ip service get reverse-proxy disabled]) do={ :set svcOn ($svcOn + 1) } } on-error={}
:if ($svcOn = 0) do={ :put "PASS  Only WinBox and ssh are on" } else={ :set warns ($warns + 1); :put "WARN  Telnet, FTP, web, API or reverse-proxy service is on" }
:if ([:len [/user find name=admin]] = 1) do={ :put "PASS  admin account present (password set in guide step 3)" }

:put ""
:if ($fails = 0) do={ :put ("READY: " . $name . " passed with " . $warns . " warning(s).") } else={ :put ("NOT READY: " . $fails . " FAIL line(s), " . $warns . " warning(s). Fix the FAIL lines and run again.") }
