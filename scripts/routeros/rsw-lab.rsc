# rsw-lab.rsc: build a lab's network profile on rsw-01, sw-01 or ap-01, and
# take it back off. A lab profile is the setup one AP Networking campaign needs
# on top of provisioning (a guest VLAN, zones, the branch links, IPv6); the
# reset removes exactly it and leaves the device provisioned. Guide:
# docs/range-tools.md. Which profile a campaign uses: the campaign's range card.
#
# Upload this file once in WinBox (Files). Then, in New Terminal, choose the
# profile and build it:
#   :global velaLab "net-3-5"
#   /import file-name=rsw-lab.rsc
# Take it back off the same way with the action set to reset:
#   :global velaLab "net-3-5"; :global velaLabAction "reset"
#   /import file-name=rsw-lab.rsc
# List the profiles:
#   :global velaLab "list"
#   /import file-name=rsw-lab.rsc
#
# net-2-6 needs the guest Wi-Fi key on ap-01 (16+ characters, never saved here):
#   :global velaLab "net-2-6"; :global velaGuestKey "THE-GUEST-WIFI-KEY"
#   /import file-name=rsw-lab.rsc
#
#   Profile   Campaign                     What it builds
#   net-2-6   6 Guard the office           Guest VLAN 40 (10.44.4.0/24), the
#                                          lobby guest port ether4, SSID
#                                          vela-guest, the guest-port mirror
#   net-3-5   8 Segment, 9 Game Day        Zones 1 (VLAN 10, 10.44.1.0/24) and
#                                          2 (VLAN 20, 10.44.2.0/24) on rsw-01
#                                          and sw-01, a zone 1 DHCP pool, trunk
#                                          on ether8
#   net-4-4   11 Branch office             rsw-01 ether6 (link A, 10.44.254.1/30)
#                                          and ether4 (link B, 10.44.254.5/30)
#                                          out of the bridge, mirror on link A
#   net-4-6   11 Branch office (phase 2)   The documentation IPv6 network
#                                          2001:db8:44::/64 on rsw-01, router
#                                          advertisements on
#
# Everything the profile creates is tagged in its comment with the profile
# name, so the reset removes exactly it and nothing a lab added by hand. The
# reset does not restore port mirroring or firewall rules a lab planted by
# hand; the campaign's "put it back" step restores rsw-01, sw-01 and ap-01
# from their saved settings as the final word.
# Status: written 2026-12-22, NOT yet run on RouterOS.

:global velaLab
:global velaLabAction
:global velaGuestKey
:local lab ""
:local act "build"
:if ([:typeof $velaLab] = "str") do={ :set lab $velaLab }
:if ([:typeof $velaLabAction] = "str" && [:len $velaLabAction] > 0) do={ :set act $velaLabAction }
# Forget the choice, so a later import never repeats it by accident.
:set velaLab ""
:set velaLabAction ""

:if ($lab = "list" || $lab = "") do={
  :put "Lab profiles (set :global velaLab, then import again):"
  :put "  net-2-6   guest VLAN 40, lobby guest port, SSID vela-guest    (rsw-01, ap-01)"
  :put "  net-3-5   zones 1 and 2, zone 1 DHCP, trunk on ether8         (rsw-01, sw-01)"
  :put "  net-4-4   rsw-01 link ports ether6 (A) and ether4 (B)          (rsw-01)"
  :put "  net-4-6   IPv6 2001:db8:44::/64 with router advertisements     (rsw-01)"
  :put "Build: :global velaLab \"net-3-5\"   Reset: add :global velaLabAction \"reset\""
  :error "listed"
}
:if (!($act = "build" || $act = "reset")) do={ :error "velaLabAction must be build or reset" }
:if (!($lab = "net-2-6" || $lab = "net-3-5" || $lab = "net-4-4" || $lab = "net-4-6")) do={ :error ("No lab profile named " . $lab . ". Set :global velaLab \"list\" and import to see them.") }

# Which device is this? The name may carry a lab prefix (px-rsw-01, smith-rsw-01).
:local id [/system identity get name]
:local role ""
:foreach r in={"rsw-01";"sw-01";"ap-01"} do={
  :local p ([:len $id] - [:len $r] - 1)
  :if ($id = $r) do={ :set role [:pick $r 0 [:find $r "-"]] }
  :if ($p >= 1) do={ :if ([:pick $id $p [:len $id]] = ("-" . $r)) do={ :set role [:pick $r 0 [:find $r "-"]] } }
}
:if ($role = "") do={ :error ("This device is " . $id . ". rsw-lab runs on rsw-01, sw-01 or ap-01 only.") }

:local tag ("vela-lab " . $lab)
:put ("Lab profile " . $lab . ": " . $act . " on " . $id . " (" . $role . ")")

# ---------- helpers ----------
# Remove every object this profile tagged, in the right order (addresses and
# VLAN entries before the interfaces they sit on). Used by every reset.
:local untag do={
  :local t $1
  /ip dhcp-server lease remove [find comment~$t]
  /ip dhcp-server remove [find comment~$t]
  /ip dhcp-server network remove [find comment~$t]
  /ip pool remove [find comment~$t]
  /ipv6 address remove [find comment~$t]
  :do { /ipv6 nd remove [find comment~$t] } on-error={}
  /ip address remove [find comment~$t]
  /interface bridge vlan remove [find comment~$t]
  /interface list member remove [find comment~$t]
  :do { /interface wifi remove [find comment~$t] } on-error={}
  /interface vlan remove [find comment~$t]
}

# ==================================================================
# net-2-6: guest VLAN 40
# ==================================================================
:if ($lab = "net-2-6") do={
  :if ($role = "rsw") do={
    :if ($act = "build") do={
      :if ([:len [/interface vlan find name=vela-guest]] = 0) do={
        /interface vlan add name=vela-guest vlan-id=40 interface=bridge comment=$tag
      }
      /interface list member add list=LAN interface=vela-guest comment=$tag
      :if ([:len [/ip address find interface=vela-guest]] = 0) do={
        /ip address add address=10.44.4.1/24 interface=vela-guest network=10.44.4.0 comment=$tag
      }
      :if ([:len [/ip pool find name=vela-guest-pool]] = 0) do={
        /ip pool add name=vela-guest-pool ranges=10.44.4.200-10.44.4.254 comment=$tag
      }
      :if ([:len [/ip dhcp-server find name=vela-guest]] = 0) do={
        /ip dhcp-server add name=vela-guest interface=vela-guest address-pool=vela-guest-pool lease-time=1h comment=$tag
      }
      :if ([:len [/ip dhcp-server network find address="10.44.4.0/24"]] = 0) do={
        /ip dhcp-server network add address=10.44.4.0/24 gateway=10.44.4.1 dns-none=yes comment=$tag
      }
      # ether4 is the lobby guest port (untagged VLAN 40); ether6 (ap-01) carries VLAN 40 tagged.
      /interface bridge port set [find interface=ether4] pvid=40
      :if ([:len [/interface bridge vlan find vlan-ids=40]] = 0) do={
        /interface bridge vlan add bridge=bridge vlan-ids=40 tagged=bridge,ether6 untagged=ether4 comment=$tag
      }
      /interface bridge set [find name=bridge] vlan-filtering=yes
      # The sensor also watches the guest port.
      :do { /interface ethernet switch port set [find name=ether4] mirror-ingress=yes mirror-egress=yes mirror-ingress-target=ether7 } on-error={ :put "   NOTE  Could not mirror ether4 to ether7 by script: set it by hand (guest-port traffic to the sensor)" }
      :put "   OK    Guest VLAN 40 on 10.44.4.1/24, DHCP .200-.254, ether4 the lobby guest port, VLAN filtering on"
      :put "   NOTE  rsw-01 keeps its factory firewall; the lab writes the guest rules. The guest VLAN is in the LAN list so guests get DHCP."
    } else={
      $untag $tag
      /interface bridge port set [find interface=ether4] pvid=1
      /interface bridge set [find name=bridge] vlan-filtering=no
      :do { /interface ethernet switch port set [find name=ether4] mirror-ingress=no mirror-egress=no } on-error={}
      :put "   OK    Guest VLAN 40 removed; ether4 back to the office VLAN; VLAN filtering off"
    }
  }
  :if ($role = "ap") do={
    :if ($act = "build") do={
      :if ([:typeof $velaGuestKey] != "str" || [:len $velaGuestKey] < 16) do={ :error "net-2-6 needs the guest Wi-Fi key on ap-01: :global velaGuestKey \"...\" (16+ characters), then import again" }
      :if ([:len [/interface wifi find name=wifi-guest]] = 0) do={
        /interface wifi add name=wifi-guest master-interface=wifi1 configuration.ssid=vela-guest security.authentication-types=wpa2-psk,wpa3-psk security.passphrase=$velaGuestKey datapath.bridge=bridge datapath.vlan-id=40 datapath.client-isolation=yes disabled=no comment=$tag
      } else={
        /interface wifi set [find name=wifi-guest] security.passphrase=$velaGuestKey disabled=no
      }
      :if ([:len [/interface bridge vlan find vlan-ids=40]] = 0) do={
        /interface bridge vlan add bridge=bridge vlan-ids=40 tagged=ether1 comment=$tag
      }
      /interface bridge set [find name=bridge] vlan-filtering=yes
      /system script environment remove [find name="velaGuestKey"]
      :put "   OK    SSID vela-guest on VLAN 40, WPA2/WPA3, client isolation; VLAN 40 tagged on ether1; key forgotten"
    } else={
      $untag $tag
      /interface bridge set [find name=bridge] vlan-filtering=no
      :put "   OK    SSID vela-guest removed; VLAN filtering off"
    }
  }
  :if ($role = "sw") do={ :put "   NOTE  net-2-6 has no sw-01 part (the guest network is on rsw-01 and ap-01). Nothing to do." }
}

# ==================================================================
# net-3-5: zones 1 (VLAN 10) and 2 (VLAN 20)
# ==================================================================
:if ($lab = "net-3-5") do={
  :if ($role = "rsw") do={
    :if ($act = "build") do={
      :if ([:len [/interface vlan find name=vela-zone1]] = 0) do={ /interface vlan add name=vela-zone1 vlan-id=10 interface=bridge comment=$tag }
      :if ([:len [/interface vlan find name=vela-zone2]] = 0) do={ /interface vlan add name=vela-zone2 vlan-id=20 interface=bridge comment=$tag }
      :if ([:len [/ip address find interface=vela-zone1]] = 0) do={ /ip address add address=10.44.1.1/24 interface=vela-zone1 network=10.44.1.0 comment=$tag }
      :if ([:len [/ip address find interface=vela-zone2]] = 0) do={ /ip address add address=10.44.2.1/24 interface=vela-zone2 network=10.44.2.0 comment=$tag }
      # A zone 1 DHCP pool (Campaign 9 puts ep-03 on DHCP in zone 1).
      :if ([:len [/ip pool find name=vela-zone1-pool]] = 0) do={ /ip pool add name=vela-zone1-pool ranges=10.44.1.200-10.44.1.254 comment=$tag }
      :if ([:len [/ip dhcp-server find name=vela-zone1]] = 0) do={ /ip dhcp-server add name=vela-zone1 interface=vela-zone1 address-pool=vela-zone1-pool lease-time=1h comment=$tag }
      :if ([:len [/ip dhcp-server network find address="10.44.1.0/24"]] = 0) do={ /ip dhcp-server network add address=10.44.1.0/24 gateway=10.44.1.1 dns-none=yes comment=$tag }
      # ether4 access zone 1; ether8 the trunk (zones 1 and 2 tagged, zone 0 untagged).
      /interface bridge port set [find interface=ether4] pvid=10
      :if ([:len [/interface bridge vlan find vlan-ids=10]] = 0) do={ /interface bridge vlan add bridge=bridge vlan-ids=10 tagged=bridge,ether8 untagged=ether4 comment=$tag }
      :if ([:len [/interface bridge vlan find vlan-ids=20]] = 0) do={ /interface bridge vlan add bridge=bridge vlan-ids=20 tagged=bridge,ether8 comment=$tag }
      /interface bridge set [find name=bridge] vlan-filtering=yes
      :put "   OK    Zones 1 (VLAN 10, 10.44.1.1/24) and 2 (VLAN 20, 10.44.2.1/24); zone 1 DHCP .200-.254; ether4 access zone 1; ether8 trunk; VLAN filtering on"
      :put "   NOTE  The firewall rules are not part of this profile: load them from the instructor packet (Filter between zones)."
    } else={
      $untag $tag
      /interface bridge port set [find interface=ether4] pvid=1
      /interface bridge set [find name=bridge] vlan-filtering=no
      :put "   OK    Zones removed; ether4 back to zone 0; VLAN filtering off"
    }
  }
  :if ($role = "sw") do={
    :if ($act = "build") do={
      # ether1 trunk; ether2 zone 0; ether3, ether4 zone 1; ether5 zone 2.
      /interface bridge port set [find interface=ether3] pvid=10
      /interface bridge port set [find interface=ether4] pvid=10
      /interface bridge port set [find interface=ether5] pvid=20
      :if ([:len [/interface bridge vlan find vlan-ids=10]] = 0) do={ /interface bridge vlan add bridge=bridge vlan-ids=10 tagged=bridge,ether1 untagged=ether3,ether4 comment=$tag }
      :if ([:len [/interface bridge vlan find vlan-ids=20]] = 0) do={ /interface bridge vlan add bridge=bridge vlan-ids=20 tagged=bridge,ether1 untagged=ether5 comment=$tag }
      /interface bridge set [find name=bridge] vlan-filtering=yes
      :put "   OK    ether1 trunk; ether3, ether4 zone 1; ether5 zone 2; ether2 zone 0; VLAN filtering on"
    } else={
      $untag $tag
      /interface bridge port set [find interface=ether3] pvid=1
      /interface bridge port set [find interface=ether4] pvid=1
      /interface bridge port set [find interface=ether5] pvid=1
      /interface bridge set [find name=bridge] vlan-filtering=no
      :put "   OK    Zones removed; ports back to zone 0; VLAN filtering off"
    }
  }
  :if ($role = "ap") do={ :put "   NOTE  net-3-5 has no ap-01 part. Nothing to do." }
}

# ==================================================================
# net-4-4: rsw-01 link ports
# ==================================================================
:if ($lab = "net-4-4") do={
  :if ($role = "rsw") do={
    :if ($act = "build") do={
      # ether6 (link A, the mirrored port) and ether4 (link B) leave the bridge
      # and become point-to-point /30 links to rtr-02.
      /interface bridge port remove [find interface=ether6]
      /interface bridge port remove [find interface=ether4]
      :if ([:len [/ip address find interface=ether6]] = 0) do={ /ip address add address=10.44.254.1/30 interface=ether6 network=10.44.254.0 comment=$tag }
      :if ([:len [/ip address find interface=ether4]] = 0) do={ /ip address add address=10.44.254.5/30 interface=ether4 network=10.44.254.4 comment=$tag }
      :put "   OK    ether6 link A 10.44.254.1/30 (mirrored to ether7), ether4 link B 10.44.254.5/30; both out of the bridge"
      :put "   NOTE  The routes between the sites are the students' job (Paths and failures). ap-01 is unplugged for this lab."
    } else={
      $untag $tag
      :if ([:len [/interface bridge port find interface=ether6]] = 0) do={ /interface bridge port add bridge=bridge interface=ether6 }
      :if ([:len [/interface bridge port find interface=ether4]] = 0) do={ /interface bridge port add bridge=bridge interface=ether4 }
      :put "   OK    ether6 and ether4 back in the lab bridge"
    }
  }
  :if ($role != "rsw") do={ :put ("   NOTE  net-4-4 is rsw-01 only. Nothing to do on " . $id . ".") }
}

# ==================================================================
# net-4-6: documentation IPv6 network
# ==================================================================
:if ($lab = "net-4-6") do={
  :if ($role = "rsw") do={
    :if ($act = "build") do={
      :if ([:len [/ipv6 address find interface=bridge address~"2001:db8:44::1"]] = 0) do={ /ipv6 address add address=2001:db8:44::1/64 interface=bridge advertise=yes comment=$tag }
      :if ([:len [/ipv6 nd find interface=bridge]] = 0) do={ /ipv6 nd add interface=bridge comment=$tag } else={ /ipv6 nd set [find interface=bridge] disabled=no }
      :put "   OK    IPv6 2001:db8:44::1/64 on bridge, router advertisements on (endpoints pick up a 2001:db8:44 address)"
      :put "   NOTE  Documentation range (RFC 3849), closed lab only. Reset removes it."
    } else={
      $untag $tag
      :put "   OK    IPv6 2001:db8:44::/64 removed"
    }
  }
  :if ($role != "rsw") do={ :put ("   NOTE  net-4-6 is rsw-01 only. Nothing to do on " . $id . ".") }
}

:put ("Done. " . $lab . " " . $act . " on " . $id . ". Run the check script: /import file-name=" . [:pick $role 0 3] . "-check.rsc")
