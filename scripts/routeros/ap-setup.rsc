# ap-setup.rsc: provision a MikroTik cAP ax as ap-01, the plain access point
# of a closed Vela lab, once, for every lab. Guide: docs/setup/provision-ap-01.md
#
# Start from an empty configuration (/system reset-configuration
# no-defaults=yes skip-backup=yes), connected in WinBox by MAC address.
# Upload this file in WinBox (Files), then in New Terminal type the class
# Wi-Fi key (16 or more characters; it is never saved in this file):
#   :global velaWifiKey "THE-CLASS-WIFI-KEY"
#   /import file-name=ap-setup.rsc
# A demo device first sets its name (it then takes 10.44.0.103):
#   :global velaName "px-ap-01"
# Safe to run again: every step sets the same values.
#
#   1. Name: ap-01 (or px-ap-01).
#   2. Bridge: ether1 (cable to rsw-01 port 6, PoE in) and wifi1 together,
#      so Wi-Fi clients get their address from rsw-01. No DHCP server here.
#   3. Lab address 10.44.0.3/24 on the bridge, no gateway, no DHCP client.
#   4. Wi-Fi: wifi1 (5 GHz) SSID vela-lab, WPA2/WPA3, client isolation;
#      wifi2 (2.4 GHz) off.
#   5. Management: WinBox and ssh only; no DNS answers; time zone.
#   6. The key is removed from the router's memory.

:global velaName
:global velaTimeZone
:global velaWifiKey
# No name given: an access point that already has a role name keeps it, so
# px-ap-01 stays px-ap-01 (velaName is forgotten at every restart).
:if ([:typeof $velaName] != "str" || [:len $velaName] = 0) do={
  :set velaName "ap-01"
  :local id [/system identity get name]
  :local il [:len $id]
  :if ($il > 6 && $il <= 14) do={ :if ([:pick $id ($il - 6) $il] = "-ap-01") do={ :set velaName $id } }
}
:if ([:typeof $velaTimeZone] != "str" || [:len $velaTimeZone] = 0) do={ :set velaTimeZone "America/Los_Angeles" }
:local name $velaName
:local role "ap-01"
:local plen ([:len $name] - [:len $role] - 1)
:local named ($name = $role)
# A lab prefix in front (smith-ap-01, 1-8 letters and digits) only changes the
# name. px- (Parallax Labs' demo prefix) also adds 100 to the
# address.
:if ($plen >= 1 && $plen <= 8) do={ :if ([:pick $name $plen [:len $name]] = ("-" . $role)) do={ :set named true } }
:if (!$named) do={ :error ("velaName must be ap-01, or ap-01 with a lab prefix such as px-ap-01 or smith-ap-01 (got " . $name . ")") }
:if ([:typeof $velaWifiKey] != "str" || [:len $velaWifiKey] < 16) do={ :error "Type the class Wi-Fi key first:  :global velaWifiKey \"...\"  (16 or more characters), then import again" }
:local last 3
:if ($name = "px-ap-01") do={ :set last 103 }
:local cidr ("10.44.0." . $last . "/24")
:if ([:len [/interface wifi find default-name=wifi1]] = 0) do={ :error "No wifi1 interface: this script is for the cAP ax (RouterOS 7 with the wifi package)" }
:put ("Provisioning " . $name . " with lab address " . $cidr . " on " . [/system resource get board-name])

:put "== 1/6 Name"
/system identity set name=$name
:put ("   OK    Named " . $name)

:put "== 2/6 Bridge"
# auto-mac=no needs an admin-mac on RouterOS 7.24 ("invalid mac address"):
# the bridge keeps ether1's address, as the factory setup does.
:local mac [/interface ethernet get [find default-name=ether1] mac-address]
:if ([:len [/interface bridge find name=bridge]] = 0) do={ /interface bridge add name=bridge auto-mac=no admin-mac=$mac comment="vela: lab bridge" }
:local w1 [/interface get [find default-name=wifi1] name]
:foreach p in={"ether1";$w1} do={
  :if ([:len [/interface bridge port find interface=$p]] = 0) do={ /interface bridge port add bridge=bridge interface=$p }
}
/interface bridge port set [find interface=ether1] comment="vela: cable to rsw-01 port 6 (PoE in)"
/interface bridge port set [find interface=$w1] comment="vela: lab Wi-Fi vela-lab"
:if ([:len [/ip dhcp-server find]] > 0) do={ /ip dhcp-server remove [find] }
:put "   OK    ether1 and wifi1 bridged; no DHCP server (rsw-01 hands out addresses)"

:put "== 3/6 Lab address"
:if ([:len [/ip address find address=$cidr interface=bridge]] = 0) do={ /ip address add address=$cidr interface=bridge comment="vela: lab address" }
/ip address remove [find where !(address=$cidr && interface="bridge")]
:if ([:len [/ip dhcp-client find]] > 0) do={ /ip dhcp-client remove [find] }
:do { /ip route remove [find where dst-address=0.0.0.0/0 && static] } on-error={}
:put ("   OK    " . $cidr . " on bridge; no gateway; no DHCP client")

:put "== 4/6 Wi-Fi"
/interface wifi set [find default-name=wifi1] configuration.mode=ap configuration.ssid=vela-lab configuration.country="United States" security.authentication-types=wpa2-psk,wpa3-psk security.passphrase=$velaWifiKey datapath.client-isolation=yes disabled=no
:if ([:len [/interface wifi find default-name=wifi2]] > 0) do={ /interface wifi set [find default-name=wifi2] disabled=yes }
:put "   OK    wifi1 (5 GHz): SSID vela-lab, WPA2/WPA3, client isolation; wifi2 (2.4 GHz) off"
:put "   NOTE  Set the channel and power school IT approved (guide step 7)"

:put "== 5/6 Management"
# By name, never [find ...]: RouterOS 7.2x also lists each open WinBox or ssh session
# under /ip service, and setting one of those fails ("configured elsewhere").
:foreach s in={"telnet";"ftp";"www";"www-ssl";"api";"api-ssl"} do={ /ip service set $s disabled=yes }
# RouterOS 7.2x adds a reverse-proxy service (port 443); older 7.x has none.
:do { /ip service set reverse-proxy disabled=yes } on-error={}
/ip service set ssh disabled=no
/ip service set winbox disabled=no
/ip dns set allow-remote-requests=no
/system clock set time-zone-autodetect=no time-zone-name=$velaTimeZone
:put ("   OK    WinBox and ssh only; no DNS answers; time zone " . $velaTimeZone)

:put "== 6/6 Forget the key"
/system script environment remove [find name="velaWifiKey"]
:put "   OK    Key removed from the terminal's memory (it stays only in the Wi-Fi settings)"
:put ""
:put ("Done. " . $name . " is provisioned. Check it:  /import file-name=ap-check.rsc")
