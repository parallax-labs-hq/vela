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

  // assets = GET /api/assets, topology = VELA_CONFIG.topology. Vela has no wiring data yet, so every link is a guess.
  Core.fromVela = function (assets, topology) {
    var byIp = {}, out = [], outside = 0, nets = {}, links = [];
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
      o.id = a.ip; out.push(o);
    });
    out.forEach(function (d) { if (d.ip) nets[net24(d.ip)] = 1; });
    var router = out.filter(function (d) { return Core.isRouter(d.type); })[0], sw = out.filter(function (d) { return d.type === "switch"; })[0];
    var hub = sw || router;
    if (outside) {
      out.unshift({ id: "internet", type: "internet", ip: "", services: {}, names: [], sensors: [], outside: outside });
      if (router || hub) links.push({ a: "internet", b: (router || hub).id, kind: "ethernet", source: "guess" });
    }
    if (hub) out.forEach(function (d) {
      if (d === hub || d.type === "internet") return;
      links.push({ a: hub.id, b: d.id, kind: "ethernet", source: "guess" });
    });
    return { site: "Vela network", live: true, assets: out, links: links,
      networks: Object.keys(nets).sort().map(function (c) { return { cidr: c, name: "" }; }),
      rooms: [{ id: "closet", name: "Network closet", kind: "rack", x: 0, y: 0, w: 360, h: 640 }, { id: "room-1", name: "Room 1", kind: "room", x: 420, y: 0, w: 960, h: 640 }], places: {} };
  };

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
