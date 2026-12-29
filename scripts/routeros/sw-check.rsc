# sw-check.rsc: confirm sw-01 (MikroTik hEX S) is ready for every Vela lab.
# Read-only: it changes nothing. Guide: docs/setup/provision-sw-01.md
#
# Upload this file in WinBox (Files), then in New Terminal:
#   /import file-name=sw-check.rsc
# For a demo device, first:  :global velaName "px-sw-01"
# Each line reads PASS, WARN (works, but look at it) or FAIL (fix it), and the
# last line READY or NOT READY.

:global velaName
# No name given: a device that already has a role name keeps it, so a second run on
# px-sw-01 stays px-sw-01 (velaName is forgotten at every restart).
:if ([:typeof $velaName] != "str" || [:len $velaName] = 0) do={
  :set velaName "sw-01"
  :local id [/system identity get name]
  :local il [:len $id]
  :if ($il > 6 && $il <= 14) do={ :if ([:pick $id ($il - 6) $il] = "-sw-01") do={ :set velaName $id } }
}
:local name $velaName
:local last 2
:if ($name = "px-sw-01") do={ :set last 102 }
:local addr ("10.44.0." . $last)
:local cidr ($addr . "/24")
:local fails 0
:local warns 0
:put ("Checking " . $name . " (lab address " . $cidr . ")")
:put ""

# Hardware and software
:local model [/system resource get board-name]
:if ([:typeof [:find $model "RB760iGS"]] != "nil") do={ :put ("PASS  Model " . $model . " (hEX S)") } else={ :set warns ($warns + 1); :put ("WARN  Model " . $model . ": this check is written for the hEX S (RB760iGS)") }
:local ver [/system resource get version]
:if ([:pick $ver 0 1] = "7") do={ :put ("PASS  RouterOS " . $ver) } else={ :set fails ($fails + 1); :put ("FAIL  RouterOS " . $ver . ": install RouterOS 7 (guide step 4)") }
:do {
  :local fwNow [/system routerboard get current-firmware]
  :local fwNew [/system routerboard get upgrade-firmware]
  :if ($fwNow = $fwNew) do={ :put ("PASS  Firmware " . $fwNow . " matches RouterOS") } else={ :set warns ($warns + 1); :put ("WARN  Firmware " . $fwNow . ", RouterOS offers " . $fwNew . ": run /system routerboard upgrade, then /system reboot") }
} on-error={ :put "NOTE  No RouterBOARD firmware to compare (virtual router)" }

# Name
:local ident [/system identity get name]
:if ($ident = $name) do={ :put ("PASS  Name is " . $name) } else={ :set fails ($fails + 1); :put ("FAIL  Name is " . $ident . ", expected " . $name . " (run sw-setup.rsc)") }

# Ports: one plain switch
:local inBridge 0
:foreach p in={"ether1";"ether2";"ether3";"ether4";"ether5"} do={ :if ([:len [/interface bridge port find interface=$p bridge=bridge disabled=no]] = 1) do={ :set inBridge ($inBridge + 1) } }
:if ($inBridge = 5) do={ :put "PASS  ether1-ether5 in the bridge (ether1 is the uplink)" } else={ :set fails ($fails + 1); :put "FAIL  Some of ether1-ether5 are not in the bridge (run sw-setup.rsc)" }
:if ([/interface get [find default-name=ether1] disabled] = false) do={ :put "PASS  ether1 (uplink) switched on" } else={ :set fails ($fails + 1); :put "FAIL  ether1 is switched off: it is the uplink to rsw-01 (run sw-setup.rsc)" }
:if ([:len [/interface list member find interface=ether1]] = 0) do={ :put "PASS  ether1 is no longer an internet (WAN) port" } else={ :set warns ($warns + 1); :put "WARN  ether1 is still in an interface list (run sw-setup.rsc)" }
:if ([/interface bridge get [find name=bridge] vlan-filtering] = false) do={ :put "PASS  VLAN filtering off (a plain switch; segmented labs turn it on)" } else={ :set warns ($warns + 1); :put "WARN  VLAN filtering is on: a lab's VLAN settings are still here. Restore sw-01-provisioned or run sw-setup.rsc" }
:local hw 0
:foreach b in=[/interface bridge port find bridge=bridge] do={ :if ([/interface bridge port get $b hw] = true) do={ :set hw ($hw + 1) } }
:if ($hw >= 5) do={ :put "PASS  Hardware switching on for the ports (frames between them skip the processor)" } else={ :set warns ($warns + 1); :put "WARN  Hardware switching (hw offload) is off on some ports: traffic still flows, more slowly" }

# Lab address
:local good [:len [/ip address find interface=bridge address=$cidr disabled=no]]
:local all [:len [/ip address find]]
:if ($good = 1) do={ :put ("PASS  " . $cidr . " on bridge") } else={ :set fails ($fails + 1); :put ("FAIL  " . $cidr . " is not on bridge (run sw-setup.rsc)") }
:if ($all = 1) do={ :put "PASS  No other address on the switch" } else={ :set fails ($fails + 1); :put "FAIL  The switch has other addresses (such as the factory 192.168.88.1): run sw-setup.rsc" }

# No DHCP, no routing
:if ([:len [/ip dhcp-server find]] = 0) do={ :put "PASS  No DHCP server (rsw-01 is the lab's only one)" } else={ :set fails ($fails + 1); :put "FAIL  sw-01 runs a DHCP server: two on one network hand out clashing addresses (run sw-setup.rsc)" }
:if ([:len [/ip dhcp-client find disabled=no]] = 0) do={ :put "PASS  No DHCP client" } else={ :set fails ($fails + 1); :put "FAIL  A DHCP client is on (run sw-setup.rsc)" }
:if ([:len [/ip route find dst-address=0.0.0.0/0 active=yes]] = 0) do={ :put "PASS  No default route (no way out)" } else={ :set fails ($fails + 1); :put "FAIL  sw-01 has a default route" }
:if ([:len [/ip firewall nat find]] = 0) do={ :put "PASS  No NAT rules" } else={ :set warns ($warns + 1); :put "WARN  NAT rules are present: a plain switch needs none (run sw-setup.rsc)" }
:if ([/ip dns get allow-remote-requests] = false) do={ :put "PASS  Answers no DNS lookups" } else={ :set fails ($fails + 1); :put "FAIL  Answers DNS lookups (allow-remote-requests)" }

# PoE and management
:do {
  :local f [:parse ":return [/interface ethernet poe get [find name=ether5] poe-out]"]
  :local po [:tostr [$f]]
  :if ($po = "off") do={ :put "PASS  PoE out on ether5: off" } else={ :set warns ($warns + 1); :put ("WARN  PoE out on ether5 is " . $po . ": set it off unless a device there needs power") }
} on-error={ :put "PASS  No PoE out on this model" }
:local svcOn 0
:foreach s in={"telnet";"ftp";"www";"www-ssl";"api";"api-ssl"} do={ :if (![/ip service get $s disabled]) do={ :set svcOn ($svcOn + 1) } }
:do { :if (![/ip service get reverse-proxy disabled]) do={ :set svcOn ($svcOn + 1) } } on-error={}
:if ($svcOn = 0) do={ :put "PASS  Only WinBox and ssh are on" } else={ :set warns ($warns + 1); :put "WARN  Telnet, FTP, web, API or reverse-proxy service is on" }
:if ([:len [/user find name=admin]] = 1) do={ :put "PASS  admin account present (password set in guide step 3)" }

# On the bench: rsw-01 answers through the uplink
:if ([/interface get [find default-name=ether1] running] = true) do={
  :local r [/ping 10.44.0.1 count=2]
  :if ($r > 0) do={ :put "PASS  rsw-01 (10.44.0.1) answers through the uplink" } else={ :set warns ($warns + 1); :put "WARN  Uplink connected, but rsw-01 (10.44.0.1) does not answer ping" }
} else={ :set warns ($warns + 1); :put "WARN  Uplink (ether1) not connected: fine until sw-01 joins the bench" }

:put ""
:if ($fails = 0) do={ :put ("READY: " . $name . " passed with " . $warns . " warning(s).") } else={ :put ("NOT READY: " . $fails . " FAIL line(s), " . $warns . " warning(s). Fix the FAIL lines and run again.") }
