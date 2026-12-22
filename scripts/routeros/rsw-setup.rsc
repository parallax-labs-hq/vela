# rsw-setup.rsc: provision a MikroTik RB5009 as rsw-01, the router-and-switch
# of a closed Vela lab, once, for every lab. Guide: docs/setup/provision-rsw-01.md
#
# Start from the factory default configuration, connected in WinBox by MAC
# address. Upload this file in WinBox (Files), then in New Terminal:
#   /import file-name=rsw-setup.rsc
# A demo device first sets its name (it then takes 10.44.0.101):
#   :global velaName "px-rsw-01"
#   /import file-name=rsw-setup.rsc
# Safe to run again: every step sets the same values.
#
#   1. Name: rsw-01 (or px-rsw-01).
#   2. Ports: ether2-ether6, ether8 and sfp-sfpplus1 in the lab bridge,
#      ether7 out of it, each port labelled with the role it serves.
#   3. Lab address 10.44.0.1/24 on the bridge, off the 192.168.88.x factory range.
#   4. DHCP 10.44.0.200-10.44.0.254 with no gateway and no DNS server.
#   5. DNS: the router answers no lookups; router.lan points at its address.
#   6. Internet port ether1 switched off (the lab is closed).
#   7. ether6 (access point), ether8 (sw-01, the second switch) and
#      sfp-sfpplus1 (srv-01, lab DNS) mirrored to ether7 (sensor capture
#      port); PoE on ether6 for an access point.
#   8. Management: WinBox and ssh only; time zone.

:global velaName
:global velaTimeZone
# No name given: a router that already has a role name keeps it, so a second run
# on px-rsw-01 (velaName is forgotten at every restart) stays px-rsw-01.
:if ([:typeof $velaName] != "str" || [:len $velaName] = 0) do={
  :set velaName "rsw-01"
  :local id [/system identity get name]
  :local il [:len $id]
  :if ($il > 7 && $il <= 15) do={ :if ([:pick $id ($il - 7) $il] = "-rsw-01") do={ :set velaName $id } }
}
:if ([:typeof $velaTimeZone] != "str" || [:len $velaTimeZone] = 0) do={ :set velaTimeZone "America/Los_Angeles" }
:local name $velaName
:local role "rsw-01"
:local plen ([:len $name] - [:len $role] - 1)
:local named ($name = $role)
# A lab prefix in front (smith-rsw-01, 1-8 letters and digits) only changes the
# name. px- (Parallax Labs' demo prefix) also adds 100 to the
# address.
:if ($plen >= 1 && $plen <= 8) do={ :if ([:pick $name $plen [:len $name]] = ("-" . $role)) do={ :set named true } }
:if (!$named) do={ :error ("velaName must be rsw-01, or rsw-01 with a lab prefix such as px-rsw-01 or smith-rsw-01 (got " . $name . ")") }
:local last 1
:if ($name = "px-rsw-01") do={ :set last 101 }
:local addr ("10.44.0." . $last)
:local cidr ($addr . "/24")
:if ([:len [/interface bridge find name=bridge]] = 0) do={ :error "No bridge named 'bridge'. Reset to the factory default configuration first (guide step 3)." }
# Stop before changing anything on the wrong router (a home router can show up
# in WinBox's Neighbors list too): rsw-01 needs all of these ports.
:foreach p in={"ether1";"ether2";"ether3";"ether4";"ether5";"ether6";"ether7";"ether8";"sfp-sfpplus1"} do={
  :if ([:len [/interface ethernet find name=$p]] = 0) do={ :error ("This router (" . [/system resource get board-name] . ") has no port " . $p . ", so it is not rsw-01. Nothing was changed. Check which router WinBox is connected to (guide step 3).") }
}
:put ("Provisioning " . $name . " with lab address " . $cidr . " on " . [/system resource get board-name])

:put "== 1/8 Name"
/system identity set name=$name
:put ("   OK    Named " . $name)

:put "== 2/8 Ports"
:foreach p in={"ether2";"ether3";"ether4";"ether5";"ether6";"ether8";"sfp-sfpplus1"} do={
  :if ([:len [/interface bridge port find interface=$p]] = 0) do={ /interface bridge port add bridge=bridge interface=$p }
}
/interface bridge port remove [find interface=ether7]
/interface ethernet set [find default-name=ether1] comment="Internet port: stays empty (closed lab)"
/interface ethernet set [find default-name=ether2] comment="adm-01 admin console"
/interface ethernet set [find default-name=ether3] comment="sen-N1 sensor"
/interface ethernet set [find default-name=ether4] comment="ep-01 endpoint"
/interface ethernet set [find default-name=ether5] comment="vela-01 Vela server"
/interface ethernet set [find default-name=ether6] comment="ap-01 access point (PoE)"
/interface ethernet set [find default-name=ether7] comment="sen-N1 capture port: mirror of ether6, ether8 and sfp-sfpplus1, not in the bridge"
/interface ethernet set [find default-name=ether8] comment="sw-01 switch uplink (spare lab port without sw-01); mirrored"
/interface ethernet set [find default-name=sfp-sfpplus1] comment="srv-01 lab services (lab DNS) through an S-RJ01 module; mirrored"
:put "   OK    ether2-ether6, ether8 and sfp-sfpplus1 in the lab bridge; ether7 out of it; ports labelled"

:put "== 3/8 Lab address"
/ip address remove [find interface=bridge address!=$cidr]
:if ([:len [/ip address find interface=bridge address=$cidr]] = 0) do={
  /ip address add address=$cidr interface=bridge network=10.44.0.0 comment="Vela lab address"
}
:put ("   OK    " . $cidr . " on bridge (factory 192.168.88.1 removed)")

:put "== 4/8 DHCP: addresses only, no gateway, no DNS"
:if ([:len [/ip pool find name=default-dhcp]] = 0) do={
  /ip pool add name=default-dhcp ranges=10.44.0.200-10.44.0.254
} else={
  /ip pool set [find name=default-dhcp] ranges=10.44.0.200-10.44.0.254
}
:if ([:len [/ip dhcp-server find interface=bridge]] = 0) do={
  /ip dhcp-server add name=defconf interface=bridge address-pool=default-dhcp lease-time=1h
} else={
  /ip dhcp-server set [find interface=bridge] address-pool=default-dhcp disabled=no
}
/ip dhcp-server network remove [find address!="10.44.0.0/24"]
:if ([:len [/ip dhcp-server network find address="10.44.0.0/24"]] = 0) do={
  /ip dhcp-server network add address=10.44.0.0/24 dns-none=yes comment="Vela lab: no gateway, no DNS"
}
/ip dhcp-server network set [find address="10.44.0.0/24"] gateway="" dns-server="" dns-none=yes comment="Vela lab: no gateway, no DNS"
/ip dhcp-server lease remove [find dynamic=yes]
:put "   OK    Pool 10.44.0.200-10.44.0.254; no gateway and no DNS handed out"

:put "== 5/8 DNS"
/ip dns set allow-remote-requests=no servers=""
:if ([:len [/ip dns static find name=router.lan]] = 0) do={
  /ip dns static add name=router.lan address=$addr comment="Vela lab"
} else={
  /ip dns static set [find name=router.lan] address=$addr
}
:put ("   OK    No lookups for the lab; router.lan = " . $addr)

:put "== 6/8 Internet port off"
/ip dhcp-client set [find interface=ether1] disabled=yes
/interface ethernet set [find default-name=ether1] disabled=yes
:put "   OK    ether1 switched off and its DHCP client off: no way out of the lab"

:put "== 7/8 Mirror and PoE"
:local mirrored "both"
:do {
  :local f [:parse "/interface ethernet switch port set [find name=ether6] mirror-ingress=yes mirror-egress=yes mirror-ingress-target=ether7; /interface ethernet switch port set [find name=ether8] mirror-ingress=yes mirror-egress=yes mirror-ingress-target=ether7; /interface ethernet switch set [find] mirror-egress-target=ether7"]
  $f
} on-error={
  :do {
    :local g [:parse "/interface ethernet switch set [find] mirror-source=ether6 mirror-target=ether7"]
    $g
    :set mirrored "ether6"
  } on-error={ :set mirrored "none" }
}
:if ($mirrored = "both") do={ :put "   OK    Every frame in and out of ether6 and ether8 is copied to ether7" }
:if ($mirrored = "ether6") do={ :put "   NOTE  This switch chip mirrors one port only: ether6 is copied to ether7, ether8 is not (guide, Reference)" }
:if ($mirrored = "none") do={ :put "   NOTE  This switch chip did not take the mirror settings: set port mirroring by hand (guide, Reference)" }
# srv-01's port: every lab DNS question and answer reaches the sensor too.
:if ($mirrored = "both") do={
  :do {
    :local h [:parse "/interface ethernet switch port set [find name=sfp-sfpplus1] mirror-ingress=yes mirror-egress=yes mirror-ingress-target=ether7"]
    $h
    :put "   OK    Every frame in and out of sfp-sfpplus1 (srv-01) is copied to ether7"
  } on-error={ :put "   NOTE  sfp-sfpplus1 (srv-01) could not be mirrored: lab DNS traffic between devices on rsw-01 is not seen by the sensor" }
}
:do { :local f [:parse "/interface ethernet poe set [find name=ether6] poe-out=auto-on"]; $f; :put "   OK    ether6 gives PoE power to a device that asks for it" } on-error={ :put "   NOTE  No PoE on this model: power the access point with its own supply" }

:put "== 8/8 Management and clock"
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
:put ("Done. " . $name . " is provisioned at " . $addr . ". Upload rsw-check.rsc and run: /import file-name=rsw-check.rsc")
