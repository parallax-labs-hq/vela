# ap-check.rsc: confirm ap-01 (MikroTik cAP ax) is ready for every Vela lab.
# Read-only: it changes nothing. Guide: docs/setup/provision-ap-01.md
#
# Upload this file in WinBox (Files), then in New Terminal:
#   /import file-name=ap-check.rsc
# For a demo device, first:  :global velaName "px-ap-01"
# Each line reads PASS, WARN (works, but look at it) or FAIL (fix it), and the
# last line READY or NOT READY.

:global velaName
# No name given: an access point that already has a role name keeps it, so
# px-ap-01 stays px-ap-01 (velaName is forgotten at every restart).
:if ([:typeof $velaName] != "str" || [:len $velaName] = 0) do={
  :set velaName "ap-01"
  :local id [/system identity get name]
  :local il [:len $id]
  :if ($il > 6 && $il <= 14) do={ :if ([:pick $id ($il - 6) $il] = "-ap-01") do={ :set velaName $id } }
}
:local name $velaName
:local last 3
:if ($name = "px-ap-01") do={ :set last 103 }
:local cidr ("10.44.0." . $last . "/24")
:local fails 0
:local warns 0
:put ("Checking " . $name . " (lab address " . $cidr . ")")
:put ""

# Hardware and software
:local model [/system resource get board-name]
:if ([:typeof [:find $model "cAP"]] != "nil") do={ :put ("PASS  Model " . $model) } else={ :set warns ($warns + 1); :put ("WARN  Model " . $model . ": this check is written for the cAP ax") }
:local ver [/system resource get version]
:if ([:pick $ver 0 1] = "7") do={ :put ("PASS  RouterOS " . $ver) } else={ :set fails ($fails + 1); :put ("FAIL  RouterOS " . $ver . ": install RouterOS 7 (guide step 4)") }
:do {
  :local fwNow [/system routerboard get current-firmware]
  :local fwNew [/system routerboard get upgrade-firmware]
  :if ($fwNow = $fwNew) do={ :put ("PASS  Firmware " . $fwNow . " matches RouterOS") } else={ :set warns ($warns + 1); :put ("WARN  Firmware " . $fwNow . ", RouterOS offers " . $fwNew . ": run /system routerboard upgrade, then /system reboot") }
} on-error={ :put "NOTE  No RouterBOARD firmware to compare (virtual router)" }

# Name and address
:local ident [/system identity get name]
:if ($ident = $name) do={ :put ("PASS  Name is " . $name) } else={ :set fails ($fails + 1); :put ("FAIL  Name is " . $ident . ", expected " . $name . " (run ap-setup.rsc)") }
:if ([:len [/ip address find interface=bridge address=$cidr disabled=no]] = 1) do={ :put ("PASS  " . $cidr . " on bridge") } else={ :set fails ($fails + 1); :put ("FAIL  " . $cidr . " is not on bridge (run ap-setup.rsc)") }
:if ([:len [/ip address find]] = 1) do={ :put "PASS  No other address on the access point" } else={ :set fails ($fails + 1); :put "FAIL  The access point has other addresses: run ap-setup.rsc" }
:if ([:len [/ip dhcp-client find disabled=no]] = 0) do={ :put "PASS  No DHCP client" } else={ :set fails ($fails + 1); :put "FAIL  A DHCP client is on" }
:if ([:len [/ip dhcp-server find disabled=no]] = 0) do={ :put "PASS  No DHCP server (rsw-01 hands out addresses)" } else={ :set fails ($fails + 1); :put "FAIL  A DHCP server is on: two would fight over the lab" }
:if ([:len [/ip route find dst-address=0.0.0.0/0 active=yes]] = 0) do={ :put "PASS  No default route (no way out)" } else={ :set fails ($fails + 1); :put "FAIL  The access point has a default route" }

# Bridge
:local w1 [/interface get [find default-name=wifi1] name]
:if ([:len [/interface bridge port find interface=ether1 disabled=no]] = 1 && [:len [/interface bridge port find interface=$w1 disabled=no]] = 1) do={ :put "PASS  ether1 and wifi1 in the lab bridge" } else={ :set fails ($fails + 1); :put "FAIL  ether1 and wifi1 are not both in the lab bridge" }

# Wi-Fi
:do {
  :local f [:parse ":local i [/interface wifi find default-name=wifi1]; :return {[/interface wifi get \$i disabled];[/interface wifi get \$i configuration.ssid];[/interface wifi get \$i configuration.mode];[/interface wifi get \$i datapath.client-isolation];[:tostr [/interface wifi get \$i security.authentication-types]]}"]
  :local r [$f]
  :if (($r->0) = false) do={ :put "PASS  wifi1 (5 GHz) on" } else={ :set fails ($fails + 1); :put "FAIL  wifi1 is off" }
  :if (($r->1) = "vela-lab") do={ :put "PASS  SSID vela-lab" } else={ :set fails ($fails + 1); :put ("FAIL  SSID is " . ($r->1) . ", expected vela-lab") }
  :if (($r->2) = "ap") do={ :put "PASS  Mode: access point" } else={ :set fails ($fails + 1); :put "FAIL  wifi1 is not in access point mode" }
  :if (($r->3) = true) do={ :put "PASS  Client isolation on (workstations can't reach each other)" } else={ :set fails ($fails + 1); :put "FAIL  Client isolation is off" }
  :if ([:typeof [:find ($r->4) "wpa"]] != "nil") do={ :put ("PASS  Security " . ($r->4)) } else={ :set fails ($fails + 1); :put "FAIL  wifi1 has no WPA2/WPA3 security" }
} on-error={ :set warns ($warns + 1); :put "WARN  Could not read wifi1's settings; check them in WinBox (WiFi, wifi1)" }
:if ([:len [/interface wifi find default-name=wifi2 disabled=no]] = 0) do={ :put "PASS  wifi2 (2.4 GHz) off" } else={ :set warns ($warns + 1); :put "WARN  wifi2 (2.4 GHz) is on: school IT approved only one lab SSID band" }

# Management
:local svcOn 0
:foreach s in={"telnet";"ftp";"www";"www-ssl";"api";"api-ssl"} do={ :if (![/ip service get $s disabled]) do={ :set svcOn ($svcOn + 1) } }
:do { :if (![/ip service get reverse-proxy disabled]) do={ :set svcOn ($svcOn + 1) } } on-error={}
:if ($svcOn = 0) do={ :put "PASS  Only WinBox and ssh are on" } else={ :set warns ($warns + 1); :put "WARN  Telnet, FTP, web, API or reverse-proxy service is on" }
:if ([/ip dns get allow-remote-requests] = false) do={ :put "PASS  Answers no DNS lookups" } else={ :set fails ($fails + 1); :put "FAIL  Answers DNS lookups (allow-remote-requests)" }

# School guard (school-guard.rsc)
:if ([:len [/interface bridge filter find comment~"vela school-guard"]] = 3 && [:len [/interface bridge filter find comment~"vela school-guard" disabled=yes]] = 0) do={ :put "PASS  School guard is on: nobody on the lab Wi-Fi can sign in to this access point" } else={ :put "NOTE  School guard is off: turn it on before school workstations join the lab Wi-Fi" }

:put ""
:if ($fails = 0) do={ :put ("READY: " . $name . " passed with " . $warns . " warning(s).") } else={ :put ("NOT READY: " . $fails . " FAIL line(s), " . $warns . " warning(s). Fix the FAIL lines and run again.") }
