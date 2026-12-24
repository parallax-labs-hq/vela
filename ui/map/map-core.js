/*
 * Map core: no drawing here. Turns discovery data into devices and links,
 * works out the automatic layout, and finds the path between two devices.
 */
(function () {
  "use strict";
  var Core = (window.MapCore = {});

  // type -> name on screen, default name prefix, icon file in icons/, and whether it passes traffic on.
  Core.TYPES = {
    "router":        { name: "Router", prefix: "rtr-", relay: true, rack: true },
    "switch":        { name: "Switch", prefix: "sw-", relay: true, rack: true },
    "router-switch": { name: "Router and switch", prefix: "rsw-", relay: true, rack: true },
    "firewall":      { name: "Firewall", prefix: "fw-", relay: true, rack: true },
    "access-point":  { name: "Access point", prefix: "ap-", relay: true },
    "server":        { name: "Server", prefix: "srv-", rack: true },
    "sensor":        { name: "Sensor", prefix: "sen-N", rack: true },
    "computer":      { name: "Computer", prefix: "ep-" },
    "laptop":        { name: "Laptop", prefix: "ep-" },
    "admin":         { name: "Admin console", prefix: "adm-" },
    "phone":         { name: "Phone or tablet", prefix: "phone-" },
    "printer":       { name: "Printer", prefix: "prn-" },
    "smart-device":  { name: "Smart device", prefix: "iot-" },
    "internet":      { name: "Internet", prefix: "internet-", relay: true },
    "unknown":       { name: "Unknown device", prefix: "device-" }
  };
  Core.icon = function (type) { return "icons/" + (Core.TYPES[type] ? type : "unknown") + ".svg"; };
  Core.isRouter = function (t) { return t === "router" || t === "router-switch" || t === "firewall"; };
  Core.linkId = function (l) { return [l.a, l.aPort || "", l.b, l.bPort || "", l.kind].join("|"); };

  function net24(ip) { var p = String(ip || "").split("."); return p.length === 4 ? p.slice(0, 3).join(".") + ".0/24" : ""; }
  Core.net24 = net24;

  /* ---- Reading Vela ---- */
  // Addresses that belong on the map: private ranges and the documentation ranges Vela's TEST mode uses.
  function isLocal(ip) {
    return /^(10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.|192\.0\.2\.|198\.51\.100\.|203\.0\.113\.)/.test(ip);
  }
  function isHost(ip) { return /^\d+\.\d+\.\d+\.\d+$/.test(ip) && !/\.255$/.test(ip) && +ip.split(".")[0] < 224 && !/^(0|127)\./.test(ip); }
  var ROLE_TYPE = [[/router and switch|router-switch/i, "router-switch"], [/router|gateway/i, "router"], [/switch/i, "switch"], [/ap$|access point|wi-?fi/i, "access-point"],
    [/sensor/i, "sensor"], [/admin/i, "admin"], [/server/i, "server"], [/endpoint/i, "computer"]];
  function typeFromRole(role) { for (var i = 0; i < ROLE_TYPE.length; i++) if (ROLE_TYPE[i][0].test(role || "")) return ROLE_TYPE[i][1]; return "unknown"; }

  // A device that names itself in Vela's way (ap-01, px-sw-01) says what it is.
  var NAME_TYPE = { rsw: "router-switch", rtr: "router", sw: "switch", fw: "firewall", ap: "access-point", sen: "sensor", srv: "server", vela: "server", ep: "computer", adm: "admin", ops: "computer", prn: "printer" };
  function typeFromName(name) { var m = /(?:^|-)(rsw|rtr|sw|fw|ap|sen|srv|vela|ep|adm|ops|prn)-[A-Z]*\d+$/i.exec(name || ""); return m ? NAME_TYPE[m[1].toLowerCase()] : ""; }
  // Vela's lab address plan (docs/range-builds.md section 2): each job keeps its last number, a px- demo device adds 100.
  var PLAN = [[3, 4, "ap-0", 2], [10, 10, "vela-0", 9], [11, 19, "srv-0", 10], [21, 39, "sen-N", 20], [41, 42, "sen-S", 40], [45, 46, "sen-H", 44], [48, 49, "sen-RT", 47], [51, 59, "adm-0", 50], [61, 89, "ep-", 60], [91, 99, "ops-0", 90]];
  Core.planName = function (ip) {
    var m = /^10\.44\.(\d+)\.(\d+)$/.exec(ip || ""); if (!m || m[1] === "10" || m[1] === "254") return "";
    var n = +m[2], px = n > 100 && n < 200; if (px) n -= 100;
    var p = PLAN.filter(function (x) { return n >= x[0] && n <= x[1]; })[0]; if (!p) return "";
    return (px ? "px-" : "") + p[2] + (p[2] === "ep-" && n - p[3] < 10 ? "0" : "") + (n - p[3]);
  };

  // assets = GET /api/assets, topology = VELA_CONFIG.topology, wiring = GET /api/wiring (null until Vela has read a switch).
  // A device no switch has seen gets a guessed link, so nothing floats loose.
  Core.fromVela = function (assets, topology, wiring) {
    var byIp = {}, out = [], outside = 0, nets = {}, links = [], macs = (wiring && wiring.macs) || {};
    var read = ((wiring && wiring.switches) || []).filter(function (s) { return s.read; });
    ((topology && topology.devices) || []).concat((topology && topology.sensors) || []).forEach(function (d) {
      var o = { id: d.id, type: typeFromRole(d.role), ip: d.ip || "", services: {}, names: [], sensors: [], configured: true };
      if (o.ip) byIp[o.ip] = o;
      out.push(o);
    });
    assets.forEach(function (a) {
      if (!isHost(a.ip)) return;
      if (!isLocal(a.ip)) { outside++; return; }
      var o = byIp[a.ip];
      if (o) { for (var k in a) if (k !== "role") o[k] = a[k]; o.role = a.role; return; }
      o = { type: typeFromRole(a.role) }; for (var j in a) o[j] = a[j];
      o.id = a.ip; byIp[a.ip] = o; out.push(o);
    });
    if (read.length) out = addWiring(out, byIp, wiring, read, macs, links);
    out.forEach(function (d) { if (d.ip) nets[net24(d.ip)] = 1; });
    var router = out.filter(function (d) { return Core.isRouter(d.type); })[0], sw = out.filter(function (d) { return d.type === "switch"; })[0];
    if (read.length) sw = out.filter(function (d) { return d.isRead && d.type === "switch"; })[0] || out.filter(function (d) { return d.isRead; })[0];
    var hub = sw || router, wired = {};
    links.forEach(function (l) { wired[l.a] = wired[l.b] = 1; });
    out.forEach(function (d) {
      var name = !d.configured && !d.name && !d.isRead && Core.planName(d.ip);
      if (name) { d.name = name; d.byPlan = true; d.type = typeFromName(name); }
    });
    if (outside) {
      out.unshift({ id: "internet", type: "internet", ip: "", services: {}, names: [], sensors: [], outside: outside });
      if (router || hub) links.push({ a: "internet", b: (router || hub).id, kind: "ethernet", source: "guess" });
    }
    if (hub) out.forEach(function (d) {
      if (d === hub || d.type === "internet" || wired[d.id]) return;
      links.push({ a: hub.id, b: d.id, kind: "ethernet", source: "guess" });
    });
    return { site: "Vela network", live: true, wiring: read.length > 0, assets: out, links: links,
      networks: Object.keys(nets).sort().map(function (c) { return { cidr: c, name: "", vlan: (out.filter(function (d) { return d.vlan && net24(d.ip) === c; })[0] || {}).vlan }; }),
      rooms: [{ id: "closet", name: "Network closet", kind: "rack", x: 0, y: 0, w: 360, h: 640 }, { id: "room-1", name: "Room 1", kind: "room", x: 420, y: 0, w: 960, h: 640 }], places: {} };
  };

  // Adds what the switches said: MACs, devices nobody had heard from, and the real cables.
  function addWiring(out, byIp, wiring, read, macs, links) {
    var byMac = {}, hubs = {};
    // Vela's built-in example devices (documentation addresses) step aside for the real network.
    out = out.filter(function (d) { return !(d.configured && !d.last_seen && /^(192\.0\.2|198\.51\.100|203\.0\.113)\./.test(d.ip)); });
    function add(d) { d = Object.assign({ type: "unknown", ip: "", services: {}, names: [], sensors: [] }, d); out.push(d); if (d.ip) byIp[d.ip] = d; return d; }
    function called(d, name) {
      if (!name || d.configured) return;
      if (name !== d.id) d.name = name;
      var t = typeFromName(name); if (t) d.type = t;
    }
    // One switch answers on several addresses: one device on the map.
    read.forEach(function (s) {
      var ips = s.ips && s.ips.length ? s.ips : [s.ip], d = ips.map(function (i) { return byIp[i]; }).filter(function (x) { return x && out.indexOf(x) >= 0; })[0];
      d = d || add({ id: s.ip, ip: s.ip, type: "switch" });
      out = out.filter(function (x) { return x === d || ips.indexOf(x.ip) < 0; });
      ips.forEach(function (i) { byIp[i] = d; });
      if (d.type === "unknown" || d.type === "computer" || (d.type === "server" && !d.configured)) d.type = "switch";
      called(d, s.name); d.isRead = true; d.readAt = s.read; d.readError = s.error || ""; d.about = s.about || "";
    });
    // Vela lists its sensors by name only; the plan says which address each one has.
    out.forEach(function (d) {
      if (d.ip || d.type !== "sensor") return;
      var ip = Object.keys(byIp).concat(Object.keys(macs)).filter(function (x) { return Core.planName(x) === d.id; })[0], heard = ip && byIp[ip];
      if (!ip) return;
      if (heard) { for (var k in heard) if (k !== "id" && k !== "type" && k !== "configured") d[k] = heard[k]; heard.gone = true; }
      d.ip = ip; byIp[ip] = d;
    });
    out = out.filter(function (d) { return !d.gone; });
    // The same MAC on two addresses is one device: show the address in use, and keep the other in its details.
    var alias = wiring.aliases || {};
    Object.keys(alias).forEach(function (ip) {
      var old = byIp[ip], d = byIp[alias[ip]];
      if (!old || old.configured || old.isRead || old === d) return;
      d = d || add({ id: alias[ip], ip: alias[ip], type: old.type });
      d.names = (d.names || []).concat(ip); byIp[ip] = d;
      out = out.filter(function (x) { return x !== old; });
    });
    Object.keys(macs).forEach(function (ip) {
      var d = byIp[ip] || (isHost(ip) ? add({ id: ip, ip: ip }) : null);
      if (d) { d.mac = macs[ip]; byMac[macs[ip]] = byMac[macs[ip]] || d; }
    });
    function find(e) {
      if (e.hub) return hubs[e.hub] || (hubs[e.hub] = add({ id: "hub:" + e.hub, name: "Unknown switch", type: "switch", sharedPort: e.hub }));
      var d = (e.ip && byIp[e.ip]) || (e.mac && byMac[e.mac]) || (e.name && out.filter(function (x) { return x.configured && x.id === e.name; })[0]);
      if (!d) d = add({ id: e.ip || e.mac || e.name, ip: e.ip || "", mac: e.mac || "" });
      if (e.mac) { byMac[e.mac] = byMac[e.mac] || d; d.mac = d.mac || e.mac; }
      called(d, e.name);
      return d;
    }
    (wiring.moved || []).forEach(function (m) { find({ mac: m }).moved = true; });
    (wiring.links || []).forEach(function (l) {
      var a = find(l.a), b = find(l.b);
      if (a === b) return;
      if (l.vlan) b.vlan = l.vlan;
      links.push({ a: a.id, aPort: l.a_port || "", b: b.id, bPort: l.b_port || "", kind: l.kind === "wifi" ? "wifi" : "ethernet", source: l.source, seen: l.seen, note: l.a_label || "" });
    });
    return out;
  }

  /* ---- Automatic layout: a tree from the internet or router down. Devices with nothing below them stack in blocks. ---- */
  var CW = 124, CH = 138, GAP = 40;
  // Returns positions, plus "bend": second-row devices, whose cable drops through the gap in the first row.
  Core.layout = function (devices, links) {
    var bend = {}, ids = devices.map(function (d) { return d.id; }), by = {}, adj = {}, pos = {}, seen = {};
    devices.forEach(function (d) { by[d.id] = d; adj[d.id] = []; });
    links.forEach(function (l) {
      if (l.kind === "mirror" || !adj[l.a] || !adj[l.b]) return;
      if (adj[l.a].indexOf(l.b) < 0) adj[l.a].push(l.b);
      if (adj[l.b].indexOf(l.a) < 0) adj[l.b].push(l.a);
    });
    function rank(id) { var t = by[id].type; return t === "internet" ? 0 : Core.isRouter(t) ? 1 : t === "switch" ? 2 : t === "access-point" ? 3 : 4; }
    function ipKey(id) { return (by[id].ip || "999").split(".").map(function (x) { return ("00" + x).slice(-3); }).join("") + id; }
    function order(a, b) { return rank(a) - rank(b) || (ipKey(a) < ipKey(b) ? -1 : 1); }
    // Breadth first, so a loop in the wiring still gives one parent per device.
    function tree(root) {
      var kids = {}, q = [root]; seen[root] = 1;
      while (q.length) {
        var n = q.shift(); kids[n] = [];
        adj[n].slice().sort(order).forEach(function (m) { if (!seen[m]) { seen[m] = 1; kids[n].push(m); q.push(m); } });
      }
      return kids;
    }
    function measure(id, kids) {
      var node = { id: id, parts: [] }, groups = {}, subs = [];
      kids[id].forEach(function (k) {
        if (kids[k].length) { subs.push(measure(k, kids)); return; }
        var n = net24(by[k].ip); (groups[n] = groups[n] || []).push(k);
      });
      var blocks = Object.keys(groups).sort().map(function (n) {
        var list = groups[n], cols = list.length <= 4 ? list.length : Math.ceil(Math.sqrt(list.length * 1.8));
        return { leaf: list, cols: cols, w: cols * CW + (list.length > cols ? CW / 2 : 0) };
      });
      node.parts = blocks.concat(subs);
      node.w = Math.max(CW, node.parts.reduce(function (s, p) { return s + p.w; }, 0) + GAP * Math.max(0, node.parts.length - 1));
      return node;
    }
    function place(node, left, y) {
      pos[node.id] = { x: left + node.w / 2, y: y };
      var x = left + (node.w - node.parts.reduce(function (s, p) { return s + p.w; }, 0) - GAP * Math.max(0, node.parts.length - 1)) / 2;
      node.parts.forEach(function (p) {
        if (p.leaf) p.leaf.forEach(function (id, i) {
          var r = Math.floor(i / p.cols), c = i % p.cols;
          pos[id] = { x: x + CW / 2 + c * CW + (r % 2 ? CW / 2 : 0), y: y + CH * 1.35 + r * CH };
          if (r === 1) bend[id] = y + CH * 1.35 - 56;
        });
        else place(p, x, y + CH * 1.35);
        x += p.w + GAP;
      });
      if (node.parts.length === 1 && !node.parts[0].leaf) pos[node.id].x = pos[node.parts[0].id].x;
    }
    var left = 0, loose = [];
    ids.slice().sort(order).forEach(function (id) {
      if (seen[id]) return;
      if (!adj[id].length) { seen[id] = 1; loose.push(id); return; }
      var t = measure(id, tree(id)); place(t, left, 0); left += t.w + GAP;
    });
    // Devices with no known link wait in rows on the right.
    var cols = Math.max(1, Math.ceil(Math.sqrt(loose.length * 1.6)));
    loose.forEach(function (id, i) { pos[id] = { x: left + CW / 2 + (i % cols) * CW, y: Math.floor(i / cols) * CH }; });
    return { pos: pos, bend: bend };
  };

  /* ---- Path between two devices, with a plain reason for every hop ---- */
  Core.path = function (devices, links, from, to) {
    var by = {}, adj = {};
    devices.forEach(function (d) { by[d.id] = d; adj[d.id] = []; });
    links.forEach(function (l) { if (l.kind !== "mirror" && adj[l.a] && adj[l.b]) { adj[l.a].push([l.b, l]); adj[l.b].push([l.a, l]); } });
    function walk(a, b) {
      var prev = {}, q = [a]; prev[a] = [null, null];
      while (q.length) {
        var n = q.shift();
        if (n === b) { var out = []; while (prev[n][0]) { out.unshift({ id: n, link: prev[n][1] }); n = prev[n][0]; } return out; }
        if (n !== a && !(Core.TYPES[by[n].type] || {}).relay) continue;
        adj[n].forEach(function (e) { if (!prev[e[0]]) { prev[e[0]] = [n, e[1]]; q.push(e[0]); } });
      }
      return null;
    }
    var na = net24(by[from].ip), nb = net24(by[to].ip), steps = null, crosses = !!na && !!nb && na !== nb;
    if (crosses && !Core.isRouter(by[from].type) && !Core.isRouter(by[to].type)) {
      devices.filter(function (d) { return Core.isRouter(d.type); }).some(function (r) {
        var one = walk(from, r.id), two = one && walk(r.id, to);
        if (one && two) { steps = one.concat(two); return true; }
        return false;
      });
      if (!steps) return { ok: false, why: "These two are on different networks, and the map has no router that connects them." };
    } else steps = walk(from, to);
    if (!steps) return { ok: false, why: "The map has no chain of links between these two. Add the missing link with Connect." };
    var hops = [{ id: from, why: crosses ? "Different network, so it sends to its gateway." : "Starts here." }];
    steps.forEach(function (s, i) {
      var t = by[s.id].type, last = i === steps.length - 1, why;
      if (last) why = "Arrives.";
      else if (Core.isRouter(t)) why = crosses ? "Routes from " + na + " to " + nb + "." : "Passes it on.";
      else if (t === "switch") why = "Switches by MAC address.";
      else if (t === "access-point") why = "Bridges Wi-Fi and cable.";
      else why = "Passes it on.";
      hops.push({ id: s.id, link: s.link, why: why });
    });
    return { ok: true, hops: hops, guessed: steps.some(function (s) { return s.link.source === "guess"; }) };
  };
})();
