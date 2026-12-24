# school-guard.rsc: keep school workstations on the lab Wi-Fi away from
# everything except the Vela server and the practice targets. Runs on rsw-01
# and on ap-01. Guide: docs/setup/classroom-wifi.md
#
# Upload this file once in WinBox (Files). Then, in New Terminal:
#   :global velaGuard "on"
#   /import file-name=school-guard.rsc
# Turn it off the same way with "off". With no velaGuard set, the script only
# says whether the guard is on. Both settings survive a restart. Safe to repeat.
#
# On rsw-01 the guard covers ether6, the access point's port. What passes:
#   - to and from vela-01 (10.44.0.10, on ether5), except ssh to it
#   - to and from each practice target (ep-10, 10.44.0.70), except ssh to it
#   - DHCP with rsw-01, so workstations get an address
#   - adm-01 (ether2) managing ap-01 by address, WinBox and ssh
# Everything else on ether6 is dropped in both directions, so sen-RT1, the
# endpoints, the sensors and adm-01 cannot reach a workstation, and a
# workstation cannot reach them or sign in to rsw-01. On px-rsw-01 every
# address is 100 higher. Other targets: a list, set before "on", such as
#   :global velaTargets "10.44.0.70,10.44.0.71"
#
# On ap-01 the guard stops workstations from signing in to the access point
# itself and from using its address.
#
# How it works: bridge filter rules, which only see traffic that passes through
# the router's processor. So the guard also takes ether6 off the switch chip's
# shortcut between ports (hw=no), and "off" puts it back.
#
# Turn it off for a lab that puts something other than ap-01 on ether6, or that
# uses Wi-Fi for a lab device (ep-04) or a guest VLAN.
# Limit: rules go by address and port. A device on another lab port that takes
# a practice target's address is let through, so do not run the arp-path play
# against a practice target while workstations are joined.

:global velaGuard
:global velaTargets
:local act "status"
:if ([:typeof $velaGuard] = "str" && [:len $velaGuard] > 0) do={ :set act $velaGuard }
:local targets ""
:if ([:typeof $velaTargets] = "str") do={ :set targets $velaTargets }
# Forget the choice, so a later import never repeats it by accident.
:set velaGuard ""
:set velaTargets ""
:if (!($act = "on" || $act = "off" || $act = "status")) do={ :error "velaGuard must be on or off" }

# Which device is this? The name may carry a lab prefix (px-rsw-01, smith-rsw-01).
:local id [/system identity get name]
:local role ""
:foreach r in={"rsw-01";"ap-01"} do={
  :local p ([:len $id] - [:len $r] - 1)
  :if ($id = $r) do={ :set role $r }
  :if ($p >= 1) do={ :if ([:pick $id $p [:len $id]] = ("-" . $r)) do={ :set role $r } }
}
:if ($role = "") do={ :error ("This device is " . $id . ". school-guard runs on rsw-01 or ap-01 only. Nothing was changed.") }
:local plus 0
:if ([:pick $id 0 3] = "px-") do={ :set plus 100 }
:local net "10.44.0."
:local rtr ($net . (1 + $plus))
:local ap ($net . (3 + $plus))
:local vela ($net . (10 + $plus))
:local adm ($net . (51 + $plus))
:if ($targets = "") do={ :set targets ($net . (70 + $plus)) }
:local tag "vela school-guard"

:if ($act = "status") do={
  :if ([:len [/interface bridge filter find comment~$tag]] > 0) do={ :put ("School guard is ON on " . $id) } else={ :put ("School guard is OFF on " . $id) }
  :put "Change it: :global velaGuard \"on\" (or \"off\"), then import this file again"
}

:if ($act = "off") do={
  /interface bridge filter remove [find comment~$tag]
  :if ($role = "rsw-01") do={ /interface bridge port set [find interface=ether6] hw=yes }
  :if ($role = "rsw-01") do={ :put ("School guard is OFF on " . $id . ". Devices on the lab Wi-Fi can reach the whole lab network.") } else={ :put ("School guard is OFF on " . $id . ". Devices on the lab Wi-Fi can reach its sign-in.") }
}

:if ($act = "on" && $role = "rsw-01") do={
  :if ([:len [/interface bridge port find interface=ether6]] = 0) do={ :error "ether6 is not in the lab bridge, so a lab profile is still on. Run rsw-setup.rsc first. Nothing was changed." }
  :if ([/interface bridge get [find name=bridge] vlan-filtering] = true) do={ :error "VLAN filtering is on, so a lab profile is still on. Reset it (rsw-lab.rsc) first. Nothing was changed." }
  # Every address is checked before anything changes.
  :local list [:toarray $targets]
  :foreach t in=$list do={
    :if ([:typeof [:toip $t]] != "ip") do={ :error ("velaTargets has something that is not an address: " . $t . ". Nothing was changed.") }
  }
  /interface bridge filter remove [find comment~$tag]
  /interface bridge port set [find interface=ether6] hw=no
  /interface bridge filter
  # The Vela server, on its own port only.
  add chain=forward action=accept in-interface=ether6 out-interface=ether5 mac-protocol=arp arp-dst-address=($vela . "/32") comment="$tag: find vela-01"
  add chain=forward action=drop in-interface=ether6 out-interface=ether5 mac-protocol=ip dst-address=($vela . "/32") ip-protocol=tcp dst-port=22 comment="$tag: no ssh to vela-01"
  add chain=forward action=accept in-interface=ether6 out-interface=ether5 mac-protocol=ip dst-address=($vela . "/32") comment="$tag: to vela-01"
  add chain=forward action=accept in-interface=ether5 out-interface=ether6 mac-protocol=arp arp-src-address=($vela . "/32") comment="$tag: vela-01 answers"
  add chain=forward action=accept in-interface=ether5 out-interface=ether6 mac-protocol=ip src-address=($vela . "/32") comment="$tag: from vela-01"
  # The practice targets.
  :foreach t in=$list do={
    :local c ([:toip $t] . "/32")
    add chain=forward action=accept in-interface=ether6 mac-protocol=arp arp-dst-address=$c comment="$tag: find target $t"
    add chain=forward action=drop in-interface=ether6 mac-protocol=ip dst-address=$c ip-protocol=tcp dst-port=22 comment="$tag: no ssh to target $t"
    add chain=forward action=accept in-interface=ether6 mac-protocol=ip dst-address=$c comment="$tag: to target $t"
    add chain=forward action=accept out-interface=ether6 mac-protocol=arp arp-src-address=$c comment="$tag: target $t answers"
    add chain=forward action=accept out-interface=ether6 mac-protocol=ip src-address=$c comment="$tag: from target $t"
  }
  # adm-01 manages ap-01.
  add chain=forward action=accept in-interface=ether2 out-interface=ether6 mac-protocol=arp arp-src-address=($adm . "/32") arp-dst-address=($ap . "/32") comment="$tag: adm-01 finds ap-01"
  add chain=forward action=accept in-interface=ether6 out-interface=ether2 mac-protocol=arp arp-src-address=($ap . "/32") arp-dst-address=($adm . "/32") comment="$tag: ap-01 answers adm-01"
  :foreach port in={22;8291} do={
    add chain=forward action=accept in-interface=ether2 out-interface=ether6 mac-protocol=ip src-address=($adm . "/32") dst-address=($ap . "/32") ip-protocol=tcp dst-port=$port comment="$tag: adm-01 manages ap-01"
    add chain=forward action=accept in-interface=ether6 out-interface=ether2 mac-protocol=ip src-address=($ap . "/32") dst-address=($adm . "/32") ip-protocol=tcp src-port=$port comment="$tag: ap-01 to adm-01"
  }
  add chain=forward action=drop in-interface=ether6 comment="$tag: drop the rest from Wi-Fi"
  add chain=forward action=drop out-interface=ether6 comment="$tag: drop the rest to Wi-Fi"
  # rsw-01 itself: DHCP only, both ways. The output rules also stop another
  # lab device from reaching a workstation by routing through rsw-01.
  add chain=input action=accept in-interface=ether6 mac-protocol=arp arp-dst-address=($rtr . "/32") comment="$tag: find rsw-01 (DHCP)"
  add chain=input action=accept in-interface=ether6 mac-protocol=ip dst-address=($rtr . "/32") ip-protocol=udp dst-port=67 comment="$tag: DHCP renewal"
  add chain=input action=accept in-interface=ether6 mac-protocol=ip dst-address=255.255.255.255/32 ip-protocol=udp dst-port=67 comment="$tag: DHCP request"
  add chain=input action=drop in-interface=ether6 comment="$tag: drop the rest from Wi-Fi to rsw-01"
  add chain=output action=accept out-interface=ether6 mac-protocol=arp arp-src-address=($rtr . "/32") comment="$tag: rsw-01 answers (DHCP)"
  add chain=output action=accept out-interface=ether6 mac-protocol=ip src-address=($rtr . "/32") ip-protocol=udp src-port=67 comment="$tag: DHCP answer"
  add chain=output action=drop out-interface=ether6 comment="$tag: drop the rest from rsw-01 to Wi-Fi"
  :put ("School guard is ON on " . $id . ". Workstations on the lab Wi-Fi reach only vela-01 (" . $vela . ") and " . $targets . ".")
}

:if ($act = "on" && $role = "ap-01") do={
  :if ([:len [/interface wifi find default-name=wifi1]] = 0) do={ :error "No wifi1 interface, so this is not ap-01. Nothing was changed." }
  :local w1 [/interface wifi get [find default-name=wifi1] name]
  /interface bridge filter remove [find comment~$tag]
  /interface bridge filter
  add chain=forward action=drop in-interface=$w1 mac-protocol=arp arp-src-address=($ap . "/32") comment="$tag: nobody on Wi-Fi uses the address of ap-01"
  add chain=forward action=drop in-interface=$w1 mac-protocol=ip src-address=($ap . "/32") comment="$tag: nobody on Wi-Fi uses the address of ap-01"
  add chain=input action=drop in-interface=$w1 comment="$tag: no sign-in to ap-01 from Wi-Fi"
  :put ("School guard is ON on " . $id . ". Nobody on the lab Wi-Fi can sign in to the access point.")
}
