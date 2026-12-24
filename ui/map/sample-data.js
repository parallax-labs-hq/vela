/*
 * Sample network for the map (made up; nothing here was seen on a real network).
 * Addresses are documentation ranges (RFC 5737), MACs are RFC 7042.
 *
 * "assets" has the same shape as Vela's GET /api/assets, plus id, type, mac and
 * vendor. "links" is what a switch neighbor table (LLDP) and MAC table would add:
 * vela-wiring reads those on a Vela server; without it, the wiring is a guess.
 *
 * link.source: "lldp" (the switch named its neighbor), "mac-table" (the switch
 * learned the address on that port), "guess" (nobody has confirmed it).
 */
(function () {
  "use strict";
  var now = Date.now() / 1000;
  function a(id, type, ip, mac, vendor, more) {
    var o = { id: id, type: type, ip: ip, mac: mac ? "00:00:5E:00:53:" + mac : "", vendor: vendor || "", role: "endpoint", services: {}, names: [],
      talked_to: 0, alerts: 0, worst: 0, sensors: ["sen-N1"], events: 0, first_seen: now - 9 * 86400, last_seen: now - 20 };
    for (var k in more || {}) o[k] = more[k];
    return o;
  }
  function svc() { var s = {}; for (var i = 0; i < arguments.length; i += 2) s[arguments[i]] = { name: arguments[i + 1], seen: 10 }; return s; }
  function l(x, xp, y, yp, kind, source) { return { a: x, aPort: xp, b: y, bPort: yp, kind: kind || "ethernet", source: source || "lldp" }; }

  window.MAP_SAMPLE = {
    site: "Sample network",
    networks: [
      { cidr: "192.0.2.0/24", name: "Servers and management", vlan: 10 },
      { cidr: "198.51.100.0/24", name: "Endpoints", vlan: 20 },
      { cidr: "203.0.113.0/24", name: "Guest Wi-Fi", vlan: 30 }
    ],
    assets: [
      a("internet", "internet", "", "", "", { role: "outside", sensors: [] }),
      a("rtr-01", "router", "192.0.2.1", "01", "Router vendor", { role: "seen", services: svc("tcp/22", "ssh"), gateways: ["192.0.2.1", "198.51.100.1", "203.0.113.1"] }),
      a("sw-01", "switch", "192.0.2.2", "02", "Switch vendor", { role: "seen", services: svc("tcp/22", "ssh") }),
      a("sw-02", "switch", "192.0.2.3", "03", "Switch vendor", { role: "seen", services: svc("tcp/22", "ssh") }),
      a("ap-01", "access-point", "192.0.2.4", "04", "Wi-Fi vendor", { role: "seen" }),
      a("vela-01", "server", "192.0.2.10", "10", "PC vendor", { role: "server", services: svc("tcp/8040", "http", "tcp/22", "ssh"), names: ["vela.example"] }),
      a("srv-01", "server", "192.0.2.11", "11", "PC vendor", { role: "server", services: svc("udp/53", "dns", "tcp/80", "http"), names: ["files.example"], alerts: 2, worst: 2 }),
      a("sen-N1", "sensor", "192.0.2.21", "21", "Raspberry Pi", { role: "endpoint" }),
      a("adm-01", "admin", "192.0.2.51", "51", "PC vendor", { talked_to: 210 }),
      a("ep-01", "computer", "198.51.100.61", "61", "PC vendor", { talked_to: 540, alerts: 6, worst: 3 }),
      a("ep-02", "computer", "198.51.100.62", "62", "PC vendor", { talked_to: 322 }),
      a("ep-03", "computer", "198.51.100.63", "63", "PC vendor", { talked_to: 118 }),
      a("ep-04", "laptop", "198.51.100.64", "64", "PC vendor", { talked_to: 87, last_seen: now - 5400 }),
      a("prn-01", "printer", "198.51.100.70", "70", "Printer vendor", { role: "server", services: svc("tcp/631", "ipp") }),
      a("198.51.100.214", "unknown", "198.51.100.214", "D6", "Not recognized", { talked_to: 41, alerts: 1, worst: 1, first_seen: now - 420, isNew: true }),
      a("guest-01", "phone", "203.0.113.201", "A1", "Phone vendor", { talked_to: 66, last_seen: now - 300 }),
      a("guest-02", "phone", "203.0.113.202", "A2", "Phone vendor", { talked_to: 24, last_seen: now - 900 }),
      a("guest-03", "laptop", "203.0.113.203", "A3", "PC vendor", { talked_to: 158 })
    ],
    links: [
      l("internet", "", "rtr-01", "ether1"),
      l("rtr-01", "ether2", "sw-01", "port 24"),
      l("sw-01", "port 23", "sw-02", "port 24"),
      l("sw-01", "port 1", "vela-01", "eth0", "ethernet", "mac-table"),
      l("sw-01", "port 2", "srv-01", "eth0", "ethernet", "mac-table"),
      l("sw-01", "port 3", "adm-01", "eth0", "ethernet", "mac-table"),
      l("sw-01", "port 4", "ap-01", "ether1"),
      l("sw-01", "port 5", "sen-N1", "eth0", "ethernet", "mac-table"),
      l("sw-01", "port 6", "sen-N1", "eth1", "mirror", "mac-table"),
      l("sw-02", "port 1", "ep-01", "eth0", "ethernet", "mac-table"),
      l("sw-02", "port 2", "ep-02", "eth0", "ethernet", "mac-table"),
      l("sw-02", "port 3", "ep-03", "eth0", "ethernet", "mac-table"),
      l("sw-02", "port 4", "ep-04", "eth0", "ethernet", "mac-table"),
      l("sw-02", "port 5", "prn-01", "eth0", "ethernet", "mac-table"),
      l("sw-02", "", "198.51.100.214", "", "ethernet", "guess"),
      l("ap-01", "Wi-Fi", "guest-01", "Wi-Fi", "wifi", "mac-table"),
      l("ap-01", "Wi-Fi", "guest-02", "Wi-Fi", "wifi", "mac-table"),
      l("ap-01", "Wi-Fi", "guest-03", "Wi-Fi", "wifi", "mac-table")
    ],
    // Where things physically are. Discovery can never learn this: a person places devices.
    rooms: [
      { id: "closet", name: "Network closet", kind: "rack", x: 0, y: 0, w: 360, h: 640 },
      { id: "room-101", name: "Room 101", kind: "room", x: 420, y: 0, w: 700, h: 330 },
      { id: "office", name: "Office", kind: "room", x: 1180, y: 0, w: 440, h: 330 },
      { id: "hall", name: "Hallway", kind: "room", x: 420, y: 390, w: 1200, h: 250 }
    ],
    places: {
      "rtr-01": ["closet", 0, 0], "sw-01": ["closet", 0, 1], "srv-01": ["closet", 0, 4], "vela-01": ["closet", 0, 5], "sen-N1": ["closet", 0, 6],
      "ep-01": ["room-101", 0, 0], "ep-02": ["room-101", 1, 0], "ep-03": ["room-101", 2, 0], "ep-04": ["room-101", 3, 0], "sw-02": ["room-101", 4, 0],
      "adm-01": ["office", 0, 0], "prn-01": ["office", 2, 0], "ap-01": ["hall", 4, 0]
    }
  };
})();
