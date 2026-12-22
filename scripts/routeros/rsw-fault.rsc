# rsw-fault.rsc: plant and clear named lab faults on rsw-01, sw-01 or ap-01,
# for troubleshooting labs. Guide: docs/range-tools.md. Which faults each
# team gets: the instructor packet.
#
# Upload this file once in WinBox (Files). Then, in New Terminal, choose the
# fault and import:
#   :global velaFault "port-off"; :global velaFaultPort "ether4"
#   /import file-name=rsw-fault.rsc
# Clear it the same way with the action set to clear:
#   :global velaFault "port-off"; :global velaFaultPort "ether4"; :global velaFaultAction "clear"
#   /import file-name=rsw-fault.rsc
# List the faults:
#   :global velaFault "list"
#   /import file-name=rsw-fault.rsc
#
#   Fault        Device               What it changes
#   port-off     rsw-01, sw-01        switches one Ethernet port off (velaFaultPort,
#                                     default ether4). Never ether1 or ether2
#                                     (ether2 is adm-01, range control)
#   dhcp-off     rsw-01               switches the lab DHCP server off
#   wifi-off     ap-01                switches the Wi-Fi interface wifi1 off
#   pool-shrink  rsw-01               shrinks a DHCP pool to the addresses already
#                                     leased, so the next device gets a 169.254
#                                     address (velaFaultPool, default the zone 1
#                                     pool vela-zone1-pool). Clear puts .200-.254 back
#   rule-up      rsw-01               moves a firewall filter rule to the top of its
#                                     chain, above the rule it should follow
#                                     (velaFaultRule, a comment substring, default
#                                     "drop"). Clear moves it to the bottom
#   poe-cycle    rsw-01               switches ether6 PoE off and on every few minutes
#                                     (velaFaultInterval, default 4m), so ap-01 keeps
#                                     dropping. Clear removes it and powers ether6 on
#   ap-channel   ap-01                forces wifi1 onto one fixed channel
#                                     (velaFaultChannel, a frequency in MHz, default
#                                     5180), to crowd it with the practice router.
#                                     Clear sets the channel back to automatic
#
# The record of what changed is printed here, on the administrator's
# terminal, and nowhere on the device: in a troubleshooting lab students have
# full access, so a note or log entry on the device would give the fault
# away. Clearing needs no record (the same line with "clear" undoes it), and
# restoring the saved settings undoes everything at once.
# Status: written 2026-12-15, NOT yet run on RouterOS.

:global velaFault
:global velaFaultPort
:global velaFaultAction
:global velaFaultPool
:global velaFaultRule
:global velaFaultInterval
:global velaFaultChannel
:local f ""
:local port "ether4"
:local act "plant"
:local pool "vela-zone1-pool"
:local rule "drop"
:local interval "4m"
:local channel "5180"
:if ([:typeof $velaFault] = "str") do={ :set f $velaFault }
:if ([:typeof $velaFaultPort] = "str" && [:len $velaFaultPort] > 0) do={ :set port $velaFaultPort }
:if ([:typeof $velaFaultAction] = "str" && [:len $velaFaultAction] > 0) do={ :set act $velaFaultAction }
:if ([:typeof $velaFaultPool] = "str" && [:len $velaFaultPool] > 0) do={ :set pool $velaFaultPool }
:if ([:typeof $velaFaultRule] = "str" && [:len $velaFaultRule] > 0) do={ :set rule $velaFaultRule }
:if ([:typeof $velaFaultInterval] = "str" && [:len $velaFaultInterval] > 0) do={ :set interval $velaFaultInterval }
:if ([:typeof $velaFaultChannel] = "str" && [:len $velaFaultChannel] > 0) do={ :set channel $velaFaultChannel }
# Forget the choice, so a later import never repeats it by accident.
:set velaFault ""
:set velaFaultPort ""
:set velaFaultAction ""
:set velaFaultPool ""
:set velaFaultRule ""
:set velaFaultInterval ""
:set velaFaultChannel ""

:local id [/system identity get name]
:local role ""
# The name may carry a lab prefix (px-rsw-01, smith-rsw-01).
:foreach r in={"rsw-01";"sw-01";"ap-01"} do={
  :local p ([:len $id] - [:len $r] - 1)
  :if ($id = $r) do={ :set role [:pick $r 0 [:find $r "-"]] }
  :if ($p >= 1) do={ :if ([:pick $id $p [:len $id]] = ("-" . $r)) do={ :set role [:pick $r 0 [:find $r "-"]] } }
}
:if ($role = "") do={ :error ("This device is " . $id . ". rsw-fault runs on rsw-01, sw-01 or ap-01 only.") }
:if (!($act = "plant" || $act = "clear")) do={ :error "velaFaultAction must be plant or clear" }

:if ($f = "list" || $f = "") do={
  :put "Faults (set :global velaFault, then import again):"
  :put "  port-off     rsw-01, sw-01  one Ethernet port off (:global velaFaultPort, default ether4)"
  :put "  dhcp-off     rsw-01         the lab DHCP server off"
  :put "  wifi-off     ap-01          Wi-Fi interface wifi1 off"
  :put "  pool-shrink  rsw-01         a DHCP pool down to its leased addresses (:global velaFaultPool, default vela-zone1-pool)"
  :put "  rule-up      rsw-01         a filter rule to the top of its chain (:global velaFaultRule, a comment substring, default drop)"
  :put "  poe-cycle    rsw-01         ether6 PoE off and on every few minutes (:global velaFaultInterval, default 4m)"
  :put "  ap-channel   ap-01          wifi1 onto one fixed channel (:global velaFaultChannel, MHz, default 5180)"
  :put "Clear: the same lines plus  :global velaFaultAction \"clear\""
  :set f "listed"
}

:local ts ([/system clock get date] . " " . [/system clock get time])
:local done ""

:if ($f = "port-off") do={
  :if ($role = "ap") do={ :error "port-off is for rsw-01 or sw-01." }
  :if ($port = "ether1" || $port = "ether2") do={ :error ($port . " is never switched off by a fault (ether1 internet port stays empty; ether2 is adm-01, range control).") }
  :local i [/interface ethernet find default-name=$port]
  :if ([:len $i] = 0) do={ :error ("No Ethernet port " . $port . " on " . $id) }
  :if ($act = "plant") do={
    /interface ethernet set $i disabled=yes
    :set done ("port-off " . $port . ": switched off. Undo: /interface ethernet set [find default-name=" . $port . "] disabled=no")
  } else={
    /interface ethernet set $i disabled=no
    :set done ("port-off " . $port . ": switched back on")
  }
}

:if ($f = "dhcp-off") do={
  :if ($role != "rsw") do={ :error "dhcp-off is for rsw-01 (the lab DHCP server)." }
  :if ([:len [/ip dhcp-server find]] = 0) do={ :error "No DHCP server on this router." }
  :if ($act = "plant") do={
    /ip dhcp-server set [find] disabled=yes
    :set done "dhcp-off: DHCP server off. Undo: /ip dhcp-server set [find] disabled=no"
  } else={
    /ip dhcp-server set [find] disabled=no
    :set done "dhcp-off: DHCP server back on"
  }
}

:if ($f = "wifi-off") do={
  :if ($role != "ap") do={ :error "wifi-off is for ap-01." }
  :local w [/interface wifi find default-name=wifi1]
  :if ([:len $w] = 0) do={ :error "No wifi1 interface on this access point." }
  :if ($act = "plant") do={
    /interface wifi set $w disabled=yes
    :set done "wifi-off: wifi1 off. Undo: /interface wifi set [find default-name=wifi1] disabled=no"
  } else={
    /interface wifi set $w disabled=no
    :set done "wifi-off: wifi1 back on"
  }
}

:if ($f = "pool-shrink") do={
  :if ($role != "rsw") do={ :error "pool-shrink is for rsw-01 (the lab DHCP server)." }
  :local pid [/ip pool find name=$pool]
  :if ([:len $pid] = 0) do={ :error ("No DHCP pool named " . $pool . " on this router. The zone profile (rsw-lab net-3-5) makes vela-zone1-pool; the guest profile makes vela-guest-pool.") }
  :if ($act = "plant") do={
    # The addresses this pool has actually handed out, lowest first.
    :local leased [/ip dhcp-server lease find dynamic=yes]
    :local lo ""
    :local hi ""
    :foreach l in=$leased do={
      :local a [/ip dhcp-server lease get $l address]
      :local last [:tonum [:pick $a ([:find $a "." ([:find $a "." ([:find $a "." 0] + 1)] + 1)] + 1) [:len $a]]]
      :if ($lo = "" || $last < [:tonum [:pick $lo ([:find $lo "." ([:find $lo "." ([:find $lo "." 0] + 1)] + 1)] + 1) [:len $lo]]]) do={ :set lo $a }
      :if ($hi = "" || $last > [:tonum [:pick $hi ([:find $hi "." ([:find $hi "." ([:find $hi "." 0] + 1)] + 1)] + 1) [:len $hi]]]) do={ :set hi $a }
    }
    :if ($lo = "") do={ :error ("No addresses are leased from " . $pool . " yet. Have the lab's device(s) get an address first, then plant pool-shrink (so the pool shrinks to what is in use).") }
    /ip pool set $pid ranges=($lo . "-" . $hi)
    :set done ("pool-shrink " . $pool . ": range is now " . $lo . "-" . $hi . " (every address leased). The next device gets a 169.254 address. Undo: /ip pool set [find name=" . $pool . "] ranges=<base>.200-<base>.254")
  } else={
    :local cur [:tostr [/ip pool get $pid ranges]]
    :local base [:pick $cur 0 ([:find $cur "." ([:find $cur "." ([:find $cur "." 0] + 1)] + 1)])]
    /ip pool set $pid ranges=($base . ".200-" . $base . ".254")
    :set done ("pool-shrink " . $pool . ": range back to " . $base . ".200-" . $base . ".254")
  }
}

:if ($f = "rule-up") do={
  :if ($role != "rsw") do={ :error "rule-up is for rsw-01 (the firewall)." }
  :local rid [/ip firewall filter find comment~$rule]
  :if ([:len $rid] = 0) do={ :error ("No firewall filter rule whose comment contains '" . $rule . "'. The lab's rules carry a comment (for example lab8). Set :global velaFaultRule to a word from the one you want moved.") }
  :local one [:pick $rid 0]
  :local chain [/ip firewall filter get $one chain]
  :if ($act = "plant") do={
    :local first [:pick [/ip firewall filter find chain=$chain] 0]
    /ip firewall filter move $one destination=[find chain=$chain]->0
    :set done ("rule-up: moved the " . $chain . " rule '" . [/ip firewall filter get $one comment] . "' to the top of its chain. It now decides before the rules above it did. Undo: drag it back in WinBox, or reset the lab profile.")
  } else={
    :local ids [/ip firewall filter find chain=$chain]
    /ip firewall filter move $one destination=($ids->([:len $ids] - 1))
    :set done ("rule-up: moved the rule back to the bottom of the " . $chain . " chain")
  }
}

:if ($f = "poe-cycle") do={
  :if ($role != "rsw") do={ :error "poe-cycle is for rsw-01 (ap-01 is powered from its ether6)." }
  :if ([:len [/interface ethernet find default-name=ether6]] = 0) do={ :error "No ether6 on this router." }
  :if ($act = "plant") do={
    /system scheduler remove [find name=vela-lab-poe-cycle]
    /system scheduler add name=vela-lab-poe-cycle interval=$interval on-event="/interface ethernet set [find default-name=ether6] poe-out=off; :delay 20s; /interface ethernet set [find default-name=ether6] poe-out=auto-on"
    :set done ("poe-cycle: ether6 PoE now drops for 20s every " . $interval . " (ap-01 keeps disappearing). Undo: /system scheduler remove [find name=vela-lab-poe-cycle]; /interface ethernet set [find default-name=ether6] poe-out=auto-on")
  } else={
    /system scheduler remove [find name=vela-lab-poe-cycle]
    :do { /interface ethernet poe set [find name=ether6] poe-out=auto-on } on-error={}
    :set done "poe-cycle: scheduler removed, ether6 PoE back on"
  }
}

:if ($f = "ap-channel") do={
  :if ($role != "ap") do={ :error "ap-channel is for ap-01 (its Wi-Fi channel)." }
  :local w [/interface wifi find default-name=wifi1]
  :if ([:len $w] = 0) do={ :error "No wifi1 interface on this access point." }
  :if ($act = "plant") do={
    /interface wifi set $w channel.frequency=$channel
    :set done ("ap-channel: wifi1 forced onto " . $channel . " MHz. Put the practice router on the same channel next to it to crowd it. Undo: /interface wifi set [find default-name=wifi1] channel.frequency=\"\"  (back to automatic), or restore ap-01's saved settings")
  } else={
    /interface wifi set $w channel.frequency=""
    :set done "ap-channel: wifi1 channel back to automatic"
  }
}

:if ($done = "" && $f != "listed") do={ :error ("No fault named " . $f . ". Set :global velaFault \"list\" and import to see them.") }
:if ($done != "") do={ :put ("   OK    " . $id . " " . $ts . " " . $done) }
