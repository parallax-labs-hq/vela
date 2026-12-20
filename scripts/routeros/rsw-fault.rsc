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
#   Fault      Device                 What it changes
#   port-off   rsw-01, sw-01          switches one Ethernet port off (velaFaultPort,
#                                     default ether4). Never ether1 or ether2
#                                     (ether2 is adm-01, range control)
#   dhcp-off   rsw-01                 switches the lab DHCP server off
#   wifi-off   ap-01                  switches the Wi-Fi interface wifi1 off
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
:local f ""
:local port "ether4"
:local act "plant"
:if ([:typeof $velaFault] = "str") do={ :set f $velaFault }
:if ([:typeof $velaFaultPort] = "str" && [:len $velaFaultPort] > 0) do={ :set port $velaFaultPort }
:if ([:typeof $velaFaultAction] = "str" && [:len $velaFaultAction] > 0) do={ :set act $velaFaultAction }
# Forget the choice, so a later import never repeats it by accident.
:set velaFault ""
:set velaFaultPort ""
:set velaFaultAction ""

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
  :put "  port-off   rsw-01, sw-01   one Ethernet port off (:global velaFaultPort, default ether4)"
  :put "  dhcp-off   rsw-01          the lab DHCP server off"
  :put "  wifi-off   ap-01           Wi-Fi interface wifi1 off"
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

:if ($done = "" && $f != "listed") do={ :error ("No fault named " . $f . ". Set :global velaFault \"list\" and import to see them.") }
:if ($done != "") do={ :put ("   OK    " . $id . " " . $ts . " " . $done) }
