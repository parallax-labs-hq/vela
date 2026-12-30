# rtr-check.rsc: confirm rtr-02 (MikroTik hEX S) is ready as the branch router
# for every Vela lab. Read-only: it changes nothing. Guide: docs/setup/provision-rtr-02.md
#
# Upload this file in WinBox (Files), then in New Terminal:
#   /import file-name=rtr-check.rsc
# Each line reads PASS, WARN (works, but look at it) or FAIL (fix it), and the
# last line READY or NOT READY.

:global velaName
# No name given: a device that already has a role name keeps it, so a second run on
# px-rtr-02 stays px-rtr-02 (velaName is forgotten at every restart).
:if ([:typeof $velaName] != "str" || [:len $velaName] = 0) do={
  :set velaName "rtr-02"
  :local id [/system identity get name]
  :local il [:len $id]
  :if ($il > 7 && $il <= 15) do={ :if ([:pick $id ($il - 7) $il] = "-rtr-02") do={ :set velaName $id } }
}
:local name $velaName
:local fails 0
:local warns 0
:put ("Checking " . $name . " (branch 10.44.10.1/24, links 10.44.254.2/30 and 10.44.254.6/30)")
:put ""

# Hardware and software
# Both hEX S models call themselves "hEX S"; the model code tells them apart.
:local model [/system resource get board-name]
:local code ""
:do { :set code [:tostr [/system routerboard get model]] } on-error={}
:local new2025 false
:if ([:typeof [:find $code "E60iUGS"]] != "nil") do={ :set new2025 true }
:if ($new2025) do={ :put ("PASS  Model " . $model . " 2025 (" . $code . "): takes the arm RouterOS file") } else={
  :if ([:typeof [:find $code "RB760iGS"]] != "nil") do={ :put ("PASS  Model " . $model . " (" . $code . "): takes the mmips RouterOS file") } else={ :set warns ($warns + 1); :put ("WARN  Model " . $model . " " . $code . ": this check is written for the hEX S (RB760iGS or E60iUGS)") }
}
:local ver [/system resource get version]
:if ([:pick $ver 0 1] = "7") do={ :put ("PASS  RouterOS " . $ver) } else={ :set fails ($fails + 1); :put ("FAIL  RouterOS " . $ver . ": install RouterOS 7 (guide step 4)") }
:do {
  :local fwNow [/system routerboard get current-firmware]
  :local fwNew [/system routerboard get upgrade-firmware]
  :if ($fwNow = $fwNew) do={ :put ("PASS  Firmware " . $fwNow . " matches RouterOS") } else={ :set warns ($warns + 1); :put ("WARN  Firmware " . $fwNow . ", RouterOS offers " . $fwNew . ": run /system routerboard upgrade, then /system reboot") }
} on-error={ :put "NOTE  No RouterBOARD firmware to compare (virtual router)" }

# Name
:local ident [/system identity get name]
:if ($ident = $name) do={ :put ("PASS  Name is " . $name) } else={ :set fails ($fails + 1); :put ("FAIL  Name is " . $ident . ", expected " . $name . " (run rtr-setup.rsc)") }

# Ports
:if ([:len [/interface bridge port find interface=ether1]] = 0 && [:len [/interface bridge port find interface=ether2]] = 0) do={ :put "PASS  ether1 and ether2 (the links) are out of the bridge" } else={ :set fails ($fails + 1); :put "FAIL  ether1 or ether2 is in the bridge: the links must be routed ports (run rtr-setup.rsc)" }
:local inBridge 0
:foreach p in={"ether3";"ether4";"ether5"} do={ :if ([:len [/interface bridge port find interface=$p bridge=bridge disabled=no]] = 1) do={ :set inBridge ($inBridge + 1) } }
:if ($inBridge = 3) do={ :put "PASS  ether3-ether5 in the branch bridge" } else={ :set fails ($fails + 1); :put "FAIL  Some of ether3-ether5 are not in the branch bridge (run rtr-setup.rsc)" }
:if ([/interface get [find default-name=ether1] disabled] = false && [/interface get [find default-name=ether2] disabled] = false) do={ :put "PASS  Both link ports switched on" } else={ :set fails ($fails + 1); :put "FAIL  A link port is switched off (run rtr-setup.rsc)" }

# Addresses
:if ([:len [/ip address find interface=bridge address="10.44.10.1/24" disabled=no]] = 1) do={ :put "PASS  Branch 10.44.10.1/24 on bridge" } else={ :set fails ($fails + 1); :put "FAIL  10.44.10.1/24 is not on bridge (run rtr-setup.rsc)" }
:if ([:len [/ip address find interface=ether1 address="10.44.254.2/30" disabled=no]] = 1) do={ :put "PASS  Link A 10.44.254.2/30 on ether1" } else={ :set fails ($fails + 1); :put "FAIL  10.44.254.2/30 is not on ether1 (run rtr-setup.rsc)" }
:if ([:len [/ip address find interface=ether2 address="10.44.254.6/30" disabled=no]] = 1) do={ :put "PASS  Link B 10.44.254.6/30 on ether2" } else={ :set fails ($fails + 1); :put "FAIL  10.44.254.6/30 is not on ether2 (run rtr-setup.rsc)" }
:if ([:len [/ip address find]] = 3) do={ :put "PASS  No other address (the factory 192.168.88.1 is gone)" } else={ :set fails ($fails + 1); :put "FAIL  rtr-02 has other addresses: run rtr-setup.rsc" }

# DHCP for the branch
:local pool [:tostr [/ip pool get [find name=default-dhcp] ranges]]
:if ($pool = "10.44.10.200-10.44.10.254") do={ :put "PASS  DHCP pool 10.44.10.200-10.44.10.254" } else={ :set fails ($fails + 1); :put ("FAIL  DHCP pool is " . $pool . " (run rtr-setup.rsc)") }
:local nets [/ip dhcp-server network find]
:if ([:len $nets] = 1 && [/ip dhcp-server network get ($nets->0) address] = "10.44.10.0/24") do={
  :local gw [:tostr [/ip dhcp-server network get ($nets->0) gateway]]
  :if ($gw = "" || $gw = "0.0.0.0") do={ :put "PASS  DHCP hands out no gateway and no DNS" } else={ :set fails ($fails + 1); :put ("FAIL  DHCP hands out the gateway " . $gw . ": it must be empty") }
} else={ :set fails ($fails + 1); :put "FAIL  DHCP networks are not exactly 10.44.10.0/24 (run rtr-setup.rsc)" }

# Provisioned state: no routes yet
:if ([:len [/ip route find dynamic=no]] = 0) do={ :put "PASS  No static routes (provisioned state: only the connected networks)" } else={ :set warns ($warns + 1); :put "WARN  Static routes are present: a lab's routes are still here. Restore rtr-02-provisioned or run rtr-setup.rsc" }
:if ([:len [/ip route find dst-address=0.0.0.0/0 active=yes]] = 0) do={ :put "PASS  No default route (no way out)" } else={ :set fails ($fails + 1); :put "FAIL  rtr-02 has a default route" }
:if ([:len [/ip dhcp-client find disabled=no]] = 0) do={ :put "PASS  No DHCP client" } else={ :set fails ($fails + 1); :put "FAIL  A DHCP client is on (run rtr-setup.rsc)" }
:if ([:len [/ip firewall nat find]] = 0) do={ :put "PASS  No NAT rules" } else={ :set warns ($warns + 1); :put "WARN  NAT rules are present (run rtr-setup.rsc)" }
:if ([/ip dns get allow-remote-requests] = false) do={ :put "PASS  Answers no DNS lookups" } else={ :set fails ($fails + 1); :put "FAIL  Answers DNS lookups (allow-remote-requests)" }
:if ([:len [/interface list member find list=LAN interface=ether1]] = 1 && [:len [/interface list member find list=LAN interface=ether2]] = 1) do={ :put "PASS  Both links count as inside the lab (LAN list)" } else={ :set fails ($fails + 1); :put "FAIL  A link is not in the LAN list: the firewall blocks WinBox and ssh across it (run rtr-setup.rsc)" }

# Management
:local svcOn 0
:foreach s in={"telnet";"ftp";"www";"www-ssl";"api";"api-ssl"} do={ :if (![/ip service get $s disabled]) do={ :set svcOn ($svcOn + 1) } }
:do { :if (![/ip service get reverse-proxy disabled]) do={ :set svcOn ($svcOn + 1) } } on-error={}
:if ($svcOn = 0) do={ :put "PASS  Only WinBox and ssh are on" } else={ :set warns ($warns + 1); :put "WARN  Telnet, FTP, web, API or reverse-proxy service is on" }
:if ([:len [/user find name=admin]] = 1) do={ :put "PASS  admin account present (password set in guide step 3)" }

# Cabled for the routing lab: rsw-01 answers across a link
:if ([/interface get [find default-name=ether1] running] = true) do={
  :local r [/ping 10.44.254.1 count=2]
  :if ($r > 0) do={ :put "PASS  rsw-01 answers across link A (10.44.254.1)" } else={ :set warns ($warns + 1); :put "WARN  Link A connected, but 10.44.254.1 does not answer (rsw-01 gets its link addresses from the lab's profile)" }
} else={ :put "PASS  Link A not cabled (rtr-02 is put away or waiting for its lab)" }

:put ""
:if ($fails = 0) do={ :put ("READY: " . $name . " passed with " . $warns . " warning(s).") } else={ :put ("NOT READY: " . $fails . " FAIL line(s), " . $warns . " warning(s). Fix the FAIL lines and run again.") }
