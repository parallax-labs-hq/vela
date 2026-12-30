# sw-setup.rsc: provision a MikroTik hEX S as sw-01, the second switch of a
# closed Vela lab (the AP Networking bench), once, for every lab.
# Works on both hEX S models: RB760iGS and the 2025 one, E60iUGS.
# Guide: docs/setup/provision-sw-01.md
#
# Start from the factory default configuration, connected in WinBox by MAC
# address. Upload this file in WinBox (Files), then in New Terminal:
#   /import file-name=sw-setup.rsc
# A demo device first sets its name (it then takes 10.44.0.102):
#   :global velaName "px-sw-01"
#   /import file-name=sw-setup.rsc
# Safe to run again: every step sets the same values.
#
#   1. Name: sw-01 (or px-sw-01).
#   2. Ports: every port in one bridge (a plain switch), including ether1,
#      which becomes the uplink to rsw-01 ether8; each port labelled.
#   3. Lab address 10.44.0.2/24 on the bridge, off the 192.168.88.x factory range.
#   4. No DHCP server (rsw-01 is the lab's only one) and no DHCP client.
#   5. No routing: no NAT, no default route; the router answers no DNS lookups.
#   6. PoE out on ether5 off (nothing on the bench takes power from it).
#   7. Management: WinBox and ssh only; time zone.

:global velaName
:global velaTimeZone
# No name given: a device that already has a role name keeps it, so a second run on
# px-sw-01 stays px-sw-01 (velaName is forgotten at every restart).
:if ([:typeof $velaName] != "str" || [:len $velaName] = 0) do={
  :set velaName "sw-01"
  :local id [/system identity get name]
  :local il [:len $id]
  :if ($il > 6 && $il <= 14) do={ :if ([:pick $id ($il - 6) $il] = "-sw-01") do={ :set velaName $id } }
}
:if ([:typeof $velaTimeZone] != "str" || [:len $velaTimeZone] = 0) do={ :set velaTimeZone "America/Los_Angeles" }
:local name $velaName
:local role "sw-01"
:local plen ([:len $name] - [:len $role] - 1)
:local named ($name = $role)
# A lab prefix in front (smith-sw-01, 1-8 letters and digits) only changes the
# name. px- (Parallax Labs' demo prefix) also adds 100 to the
# address.
:if ($plen >= 1 && $plen <= 8) do={ :if ([:pick $name $plen [:len $name]] = ("-" . $role)) do={ :set named true } }
:if (!$named) do={ :error ("velaName must be sw-01, or sw-01 with a lab prefix such as px-sw-01 or smith-sw-01 (got " . $name . ")") }
:local last 2
:if ($name = "px-sw-01") do={ :set last 102 }
:local addr ("10.44.0." . $last)
:local cidr ($addr . "/24")
:if ([:len [/interface bridge find name=bridge]] = 0) do={ :error "No bridge named 'bridge'. Reset to the factory default configuration first (guide step 3)." }
:put ("Provisioning " . $name . " with lab address " . $cidr . " on " . [/system resource get board-name])

:put "== 1/7 Name"
/system identity set name=$name
:put ("   OK    Named " . $name)

:put "== 2/7 Ports: one plain switch"
# ether1 is the factory internet (WAN) port: it leaves the WAN list, loses
# its DHCP client and joins the bridge as the uplink.
/ip dhcp-client remove [find interface=ether1]
/interface list member remove [find interface=ether1]
# The SFP cage can be an internet port too: the same goes for it, if it is there.
:do { :local f [:parse "/ip dhcp-client remove [find interface=sfp1]; /interface list member remove [find interface=sfp1]"]; $f } on-error={}
:foreach p in={"ether1";"ether2";"ether3";"ether4";"ether5"} do={
  :if ([:len [/interface bridge port find interface=$p]] = 0) do={ /interface bridge port add bridge=bridge interface=$p }
}
:do { :local f [:parse ":if ([:len [/interface bridge port find interface=sfp1]] = 0) do={ /interface bridge port add bridge=bridge interface=sfp1 }"]; $f } on-error={}
/interface bridge port set [find bridge=bridge] disabled=no
/interface bridge set [find name=bridge] vlan-filtering=no comment="sw-01: one plain switch (Vela lab)"
/interface ethernet set [find default-name=ether1] disabled=no comment="Uplink to rsw-01 ether8"
/interface ethernet set [find default-name=ether2] comment="ops-01 team seat"
/interface ethernet set [find default-name=ether3] comment="ep-02 endpoint"
/interface ethernet set [find default-name=ether4] comment="ep-03 endpoint, or sen-RT1"
/interface ethernet set [find default-name=ether5] comment="ep-10 practice target"
:do { :local f [:parse "/interface ethernet set [find default-name=sfp1] comment=\"Spare\""]; $f } on-error={}
:put "   OK    ether1-ether5 and sfp1 in one bridge; ether1 is the uplink; ports labelled"

:put "== 3/7 Lab address"
/ip address remove [find interface!=bridge]
/ip address remove [find interface=bridge address!=$cidr]
:if ([:len [/ip address find interface=bridge address=$cidr]] = 0) do={
  /ip address add address=$cidr interface=bridge network=10.44.0.0 comment="Vela lab address"
}
:put ("   OK    " . $cidr . " on bridge (factory 192.168.88.1 removed)")

:put "== 4/7 No DHCP server, no DHCP client"
/ip dhcp-server remove [find]
/ip dhcp-server network remove [find]
/ip dhcp-server lease remove [find]
/ip pool remove [find name=default-dhcp]
/ip dhcp-client remove [find]
:put "   OK    rsw-01 stays the lab's only DHCP server; sw-01 asks no network for an address"

:put "== 5/7 No routing, no DNS"
/ip firewall nat remove [find]
/ip route remove [find dst-address=0.0.0.0/0 dynamic=no]
/ip dns set allow-remote-requests=no servers=""
/ip dns static remove [find name=router.lan]
:put "   OK    No NAT, no default route, no DNS lookups answered"

:put "== 6/7 PoE out off"
:do { :local f [:parse "/interface ethernet poe set [find name=ether5] poe-out=off"]; $f; :put "   OK    ether5 gives no PoE power (ep-10 has its own supply)" } on-error={ :put "   OK    No PoE out on this model" }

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
:put ("Done. " . $name . " is provisioned at " . $addr . ". Upload sw-check.rsc and run: /import file-name=sw-check.rsc")
