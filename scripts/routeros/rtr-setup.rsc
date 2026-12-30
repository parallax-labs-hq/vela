# rtr-setup.rsc: provision a MikroTik hEX S as rtr-02, the branch router of a
# closed Vela lab (two sites joined by two links), once, for every lab.
# Works on both hEX S models: RB760iGS and the 2025 one, E60iUGS.
# Guide: docs/setup/provision-rtr-02.md
#
# Start from the factory default configuration, connected in WinBox by MAC
# address. Upload this file in WinBox (Files), then in New Terminal:
#   /import file-name=rtr-setup.rsc
# Safe to run again: every step sets the same values.
#
#   1. Name: rtr-02.
#   2. Ports: ether1 (link A) and ether2 (link B) on their own; ether3-ether5
#      and sfp1 in the branch bridge; each port labelled.
#   3. Addresses: branch 10.44.10.1/24 on the bridge, link A 10.44.254.2/30
#      on ether1, link B 10.44.254.6/30 on ether2; the factory range removed.
#   4. DHCP for the branch: 10.44.10.200-10.44.10.254, no gateway, no DNS.
#   5. No routes to anywhere else (the routing lab adds them), no NAT, no
#      DHCP client; the router answers no DNS lookups.
#   6. Both links count as inside the lab, so WinBox, ssh and ping work
#      across them once routes exist; PoE out on ether5 off.
#   7. Management: WinBox and ssh only; time zone.

:global velaName
:global velaTimeZone
# No name given: a device that already has a role name keeps it, so a second run on
# px-rtr-02 stays px-rtr-02 (velaName is forgotten at every restart).
:if ([:typeof $velaName] != "str" || [:len $velaName] = 0) do={
  :set velaName "rtr-02"
  :local id [/system identity get name]
  :local il [:len $id]
  :if ($il > 7 && $il <= 15) do={ :if ([:pick $id ($il - 7) $il] = "-rtr-02") do={ :set velaName $id } }
}
:if ([:typeof $velaTimeZone] != "str" || [:len $velaTimeZone] = 0) do={ :set velaTimeZone "America/Los_Angeles" }
:local name $velaName
:local role "rtr-02"
:local plen ([:len $name] - [:len $role] - 1)
:local named ($name = $role)
# A lab prefix in front (smith-rtr-02, 1-8 letters and digits) only changes the
# name. The branch addresses never move.
:if ($plen >= 1 && $plen <= 8) do={ :if ([:pick $name $plen [:len $name]] = ("-" . $role)) do={ :set named true } }
:if (!$named) do={ :error ("velaName must be rtr-02, or rtr-02 with a lab prefix such as smith-rtr-02 (got " . $name . ")") }
:local lan "10.44.10.1/24"
:local linkA "10.44.254.2/30"
:local linkB "10.44.254.6/30"
:if ([:len [/interface bridge find name=bridge]] = 0) do={ :error "No bridge named 'bridge'. Reset to the factory default configuration first (guide step 3)." }
:put ("Provisioning " . $name . " as the branch router on " . [/system resource get board-name])

:put "== 1/7 Name"
/system identity set name=$name
:put ("   OK    Named " . $name)

:put "== 2/7 Ports"
/ip dhcp-client remove [find]
/interface bridge port remove [find interface=ether1]
/interface bridge port remove [find interface=ether2]
:foreach p in={"ether3";"ether4";"ether5"} do={
  :if ([:len [/interface bridge port find interface=$p]] = 0) do={ /interface bridge port add bridge=bridge interface=$p }
}
:do { :local f [:parse ":if ([:len [/interface bridge port find interface=sfp1]] = 0) do={ /interface bridge port add bridge=bridge interface=sfp1 }"]; $f } on-error={}
/interface ethernet set [find default-name=ether1] disabled=no comment="Link A (main) to rsw-01 ether6: 10.44.254.2/30"
/interface ethernet set [find default-name=ether2] disabled=no comment="Link B (backup) to rsw-01 ether4: 10.44.254.6/30"
/interface ethernet set [find default-name=ether3] comment="Branch: ep-03"
/interface ethernet set [find default-name=ether4] comment="Branch: spare"
/interface ethernet set [find default-name=ether5] comment="Branch: spare (a laptop here reaches rtr-02 by MAC in WinBox)"
:do { :local f [:parse "/interface ethernet set [find default-name=sfp1] comment=\"Spare\""]; $f } on-error={}
:put "   OK    ether1 link A, ether2 link B, ether3-ether5 and sfp1 in the branch bridge; ports labelled"

:put "== 3/7 Addresses"
:foreach a in=[/ip address find] do={
  :local i [/ip address get $a interface]
  :local ad [/ip address get $a address]
  :if (!(($i = "bridge" && $ad = $lan) || ($i = "ether1" && $ad = $linkA) || ($i = "ether2" && $ad = $linkB))) do={ /ip address remove $a }
}
:if ([:len [/ip address find interface=bridge address=$lan]] = 0) do={ /ip address add address=$lan interface=bridge network=10.44.10.0 comment="Branch network" }
:if ([:len [/ip address find interface=ether1 address=$linkA]] = 0) do={ /ip address add address=$linkA interface=ether1 network=10.44.254.0 comment="Link A" }
:if ([:len [/ip address find interface=ether2 address=$linkB]] = 0) do={ /ip address add address=$linkB interface=ether2 network=10.44.254.4 comment="Link B" }
:put "   OK    Branch 10.44.10.1/24, link A 10.44.254.2/30, link B 10.44.254.6/30 (factory 192.168.88.1 removed)"

:put "== 4/7 Branch DHCP: addresses only, no gateway, no DNS"
:if ([:len [/ip pool find name=default-dhcp]] = 0) do={
  /ip pool add name=default-dhcp ranges=10.44.10.200-10.44.10.254
} else={
  /ip pool set [find name=default-dhcp] ranges=10.44.10.200-10.44.10.254
}
:if ([:len [/ip dhcp-server find interface=bridge]] = 0) do={
  /ip dhcp-server add name=defconf interface=bridge address-pool=default-dhcp lease-time=1h
} else={
  /ip dhcp-server set [find interface=bridge] address-pool=default-dhcp disabled=no
}
/ip dhcp-server network remove [find address!="10.44.10.0/24"]
:if ([:len [/ip dhcp-server network find address="10.44.10.0/24"]] = 0) do={
  /ip dhcp-server network add address=10.44.10.0/24 dns-none=yes comment="Vela lab branch: no gateway, no DNS"
}
/ip dhcp-server network set [find address="10.44.10.0/24"] gateway="" dns-server="" dns-none=yes comment="Vela lab branch: no gateway, no DNS"
/ip dhcp-server lease remove [find dynamic=yes]
:put "   OK    Pool 10.44.10.200-10.44.10.254; no gateway and no DNS handed out"

:put "== 5/7 No routes, no NAT, no DNS"
/ip route remove [find dynamic=no]
/ip firewall nat remove [find]
/ip dns set allow-remote-requests=no servers=""
:if ([:len [/ip dns static find name=router.lan]] = 0) do={
  /ip dns static add name=router.lan address=10.44.10.1 comment="Vela lab"
} else={
  /ip dns static set [find name=router.lan] address=10.44.10.1
}
:put "   OK    Only the connected networks; no static routes, no NAT, no DNS lookups answered"

:put "== 6/7 Links inside the lab, PoE off"
# The factory firewall trusts the LAN list only. The links are lab networks
# too, so they join it (and leave the WAN list).
/interface list member remove [find interface=ether1]
/interface list member remove [find interface=ether2]
# The SFP cage can be an internet port too; here it is a branch port.
:do { :local f [:parse "/interface list member remove [find interface=sfp1]"]; $f } on-error={}
:if ([:len [/interface list find name=LAN]] = 0) do={ /interface list add name=LAN }
:foreach p in={"ether1";"ether2"} do={ /interface list member add list=LAN interface=$p comment="Vela lab link" }
:do { :local f [:parse "/interface ethernet poe set [find name=ether5] poe-out=off"]; $f; :put "   OK    ether5 gives no PoE power" } on-error={ :put "   OK    No PoE out on this model" }
:put "   OK    ether1 and ether2 in the LAN list: WinBox, ssh and ping answer across the links"

:put "== 7/7 Management and clock"
# By name, never [find ...]: RouterOS 7.2x also lists each open WinBox or ssh session
# under /ip service, and setting one of those fails ("configured elsewhere").
:foreach s in={"telnet";"ftp";"www";"www-ssl";"api";"api-ssl"} do={ /ip service set $s disabled=yes }
# RouterOS 7.2x adds a reverse-proxy service (port 443); older 7.x has none.
:do { /ip service set reverse-proxy disabled=yes } on-error={}
/ip service set ssh disabled=no
/ip service set winbox disabled=no
/system clock set time-zone-autodetect=no time-zone-name=$velaTimeZone
:put ("   OK    WinBox and ssh only; time zone " . $velaTimeZone)

:put ""
:put "Done. rtr-02 is provisioned: branch 10.44.10.1, links 10.44.254.2 and 10.44.254.6. Upload rtr-check.rsc and run: /import file-name=rtr-check.rsc"
