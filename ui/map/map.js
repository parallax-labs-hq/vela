/* Network Map: drawing, dragging, views, details. Discovery data comes from Vela (vela-store) or the sample. */
(function () {
  "use strict";
  var Core = window.MapCore, TYPES = Core.TYPES, NS = "http://www.w3.org/2000/svg";
  function $(id) { return document.getElementById(id); }
  function esc(s) { return String(s == null ? "" : s).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  function clone(o) { return JSON.parse(JSON.stringify(o)); }
  var LIVE = !!window.VELA_CONFIG, KEY = "vela.map.v1." + (LIVE ? "live" : "sample");
  var still = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  var ZONE = ["#a78bfa", "#22d3ee", "#f472d0", "#94a3b8", "#60a5fa"], SEV = ["", "LOW", "MED", "HIGH", "CRIT"];
  var HEAD = 46, PX = 132, PY = 134, UH = 44, RACK_U = 12;      // room title height, desk pitch, rack unit height
  var stage = $("stage"), svg = $("svg"), world = $("world");
  if (location.hash === "#panel") document.body.classList.add("in-panel");
  document.body.classList.toggle("live", LIVE);

  /* ---- State: discovery is "data"; everything a person changed is "st", saved in this browser ---- */
  var data = LIVE ? Core.fromVela([], window.VELA_CONFIG.topology, null) : window.MAP_SAMPLE;
  function fresh() { return { v: 1, view: "logical", ports: false, pos: {}, places: clone(data.places), rooms: clone(data.rooms), names: {}, types: {}, notes: {}, expected: {}, confirmed: {}, hidden: {}, hiddenLinks: {}, added: [], addedLinks: [] }; }
  function read(text) {
    var o = JSON.parse(text), f = fresh();
    if (!o || o.v !== 1) throw new Error("not a layout");
    Object.keys(f).forEach(function (k) { if (o[k] == null || Array.isArray(o[k]) !== Array.isArray(f[k]) || typeof o[k] !== typeof f[k]) o[k] = f[k]; });
    o.rooms = o.rooms.filter(function (r) { return r && r.id && [r.x, r.y, r.w, r.h].every(isFinite); });
    if (!o.rooms.length) o.rooms = f.rooms;
    Object.keys(o.pos).forEach(function (k) { var p = o.pos[k]; if (!p || !isFinite(p.x) || !isFinite(p.y)) delete o.pos[k]; });
    Object.keys(o.places).forEach(function (k) { if (!Array.isArray(o.places[k])) delete o.places[k]; });
    o.added = o.added.filter(function (d) { return d && d.id && TYPES[d.type]; });
    o.addedLinks = o.addedLinks.filter(function (l) { return l && l.a && l.b; });
    return o;
  }
  var st;
  try { st = read(localStorage.getItem(KEY)); } catch (e) { st = fresh(); }
  var undo = [], redo = [], last = JSON.stringify(st);
  function store() { try { localStorage.setItem(KEY, last); } catch (e) {} }
  function commit() {
    var now = JSON.stringify(st);
    if (now === last) return;
    undo.push(last); if (undo.length > 100) undo.shift();
    redo = []; last = now; store(); render();
  }
  function step(from, to) { if (!from.length) return; to.push(last); last = from.pop(); st = JSON.parse(last); store(); trace = null; render(); }

  /* ---- Devices and links as shown ---- */
  var devs = [], by = {}, links = [], nets = [], auto = {}, bend = {};
  var velaNames = {};
  try { velaNames = JSON.parse(localStorage.getItem("vela.names.v1") || "{}"); } catch (e) {}   // "Rename things" in Vela
  function collect() {
    devs = data.assets.concat(st.added.map(function (d) { return Object.assign({ services: {}, names: [], sensors: [], planned: true }, d); }))
      .filter(function (d) { return !st.hidden[d.id]; })
      .map(function (d) { return Object.assign({}, d, { type: TYPES[st.types[d.id]] ? st.types[d.id] : d.type, label: st.names[d.id] || velaNames["device:" + d.id] || (d.id === "internet" ? "Internet" : d.name || d.id) }); });
    by = {}; devs.forEach(function (d) { by[d.id] = d; });
    // Once a switch reports a cable, the one a person drew between the same two is no longer needed.
    var known = {};
    data.links.forEach(function (l) { if (l.source !== "guess" && l.kind !== "mirror") known[l.a + "|" + l.b] = known[l.b + "|" + l.a] = 1; });
    links = data.links.concat(st.addedLinks.filter(function (l) { return !known[l.a + "|" + l.b]; })).map(function (l) {
      l = Object.assign({}, l); l.id = Core.linkId(l);
      if (l.source === "guess" && st.confirmed[l.id]) l.source = "confirmed";
      return l;
    }).filter(function (l) { return by[l.a] && by[l.b] && !st.hiddenLinks[l.id]; });
    nets = data.networks.map(function (n, i) { return Object.assign({ color: ZONE[i % ZONE.length] }, n); });
    var plan = Core.layout(devs, links); auto = plan.pos; bend = plan.bend;
  }
  function netOf(d) { var c = Core.net24(d.ip); return nets.filter(function (n) { return n.cidr === c; })[0]; }
  function netLabel(n) { return n.name || "Network"; }

  /* ---- Where things are drawn ---- */
  var override = null;             // positions during discovery and while dragging
  function room(id) { return st.rooms.filter(function (r) { return r.id === id; })[0]; }
  function grid(r) { return r.kind === "rack" ? { c: 1, r: RACK_U } : { c: Math.max(1, Math.floor((r.w - 16) / PX)), r: Math.max(1, Math.floor((r.h - HEAD) / PY)) }; }
  function toPlace(d) { return d.type !== "internet" && !placed(d.id); }   // the internet has no room
  function placed(id) { var p = st.places[id], r = p && room(p[0]), g = r && grid(r); return r && p[1] < g.c && p[2] < g.r ? p : null; }
  function spotXY(r, c, row) {
    if (r.kind === "rack") return { x: r.x + r.w / 2 + 12, y: r.y + HEAD + 14 + UH * (row + 0.5), rack: true };
    var g = grid(r), pad = (r.w - g.c * PX) / 2;
    return { x: r.x + pad + PX * (c + 0.5), y: r.y + HEAD + PY * row + 46 };
  }
  function trayBox() {
    var L = Infinity, B = -Infinity, R = -Infinity;
    st.rooms.forEach(function (r) { L = Math.min(L, r.x); R = Math.max(R, r.x + r.w); B = Math.max(B, r.y + r.h); });
    var n = devs.filter(toPlace).length, w = Math.max(700, R - L), cols = Math.floor((w - 16) / PX);
    return { x: L, y: B + 60, w: w, h: HEAD + Math.max(1, Math.ceil(n / cols)) * PY, cols: cols, n: n };
  }
  var XY = {};
  function locate() {
    XY = {};
    if (st.view === "logical") devs.forEach(function (d) { XY[d.id] = st.pos[d.id] || auto[d.id]; });
    else {
      var t = trayBox(), i = 0;
      devs.forEach(function (d) {
        var p = placed(d.id);
        if (d.type === "internet") XY[d.id] = { x: t.x + 480, y: Math.min.apply(0, st.rooms.map(function (r) { return r.y; })) - 100 };
        else if (p) XY[d.id] = spotXY(room(p[0]), p[1], p[2]);
        else { XY[d.id] = { x: t.x + 8 + PX * (i % t.cols + 0.5), y: t.y + HEAD + PY * Math.floor(i / t.cols) + 46 }; i++; }
      });
    }
    if (override) Object.keys(override).forEach(function (id) { if (XY[id]) XY[id] = override[id]; });
  }

  /* ---- Drawing ---- */
  var sel = null, selLink = null, trace = null, shown = null, connectFrom = null, connecting = false;
  function wirePath(l) {
    var a = XY[l.a], b = XY[l.b];
    if (st.view === "logical") {
      // A second link between the same two devices bows out so both can be seen.
      var kid = bend[l.b] ? l.b : bend[l.a] ? l.a : null;
      if (kid && !override && !st.pos[l.a] && !st.pos[l.b]) { var up = kid === l.b ? a : b, dn = XY[kid]; return kid === l.b ? "M" + up.x + " " + up.y + "L" + dn.x + " " + bend[kid] + "L" + dn.x + " " + dn.y : "M" + dn.x + " " + dn.y + "L" + dn.x + " " + bend[kid] + "L" + up.x + " " + up.y; }
      if (l.kind !== "mirror") return "M" + a.x + " " + a.y + "L" + b.x + " " + b.y;
      var dx = b.x - a.x, dy = b.y - a.y, len = Math.hypot(dx, dy) || 1;
      return "M" + a.x + " " + a.y + "Q" + ((a.x + b.x) / 2 - dy / len * 44) + " " + ((a.y + b.y) / 2 + dx / len * 44) + " " + b.x + " " + b.y;
    }
    // Cables leave a rack unit on the right, and reach a desk from above unless the other end is lower.
    function end(p, o) {
      if (p.rack) return { x: p.x + 140, y: p.y, dx: 60, dy: 0 };
      return o.y <= p.y + 40 ? { x: p.x, y: p.y - 28, dx: 0, dy: -34 - Math.abs(o.x - p.x) * 0.06 } : { x: p.x, y: p.y, dx: o.x < p.x ? -70 : 70, dy: 0 };
    }
    var s = end(a, b), e = end(b, a), bow = a.rack && b.rack ? 26 + Math.abs(a.y - b.y) * 0.12 : 0;
    if (bow) return "M" + s.x + " " + s.y + "C" + (s.x + bow) + " " + s.y + " " + (e.x + bow) + " " + e.y + " " + e.x + " " + e.y;
    return "M" + s.x + " " + s.y + "C" + (s.x + s.dx) + " " + (s.y + s.dy) + " " + (e.x + e.dx) + " " + (e.y + e.dy) + " " + e.x + " " + e.y;
  }
  function portText(l) {
    if (st.view !== "logical") return "";
    var near = sel && (l.a === sel || l.b === sel);
    if (!(st.ports || near || selLink === l.id)) return "";
    var a = XY[l.a], b = XY[l.b], len = Math.hypot(b.x - a.x, b.y - a.y) || 1, side = l.kind === "mirror" ? 26 : 0;
    function at(p, q, t, off) { var u = Math.min(0.46, off / len); return t && t !== "Wi-Fi" ? '<text class="port" text-anchor="middle" x="' + (p.x + (q.x - p.x) * u + side * (a.y - b.y) / len) + '" y="' + (p.y + (q.y - p.y) * u + 4 + side * (b.x - a.x) / len) + '">' + esc(t) + "</text>" : ""; }
    // Only the switch's end is known (the usual case for a computer): its port goes above the device, where labels can't pile up.
    var one = !l.aPort !== !l.bPort && l.kind !== "mirror" && (l.aPort ? l.b : l.a), end = one && XY[one];
    if (one && !TYPES[by[one].type].relay && end.y > (one === l.b ? a : b).y + 40) return '<text class="port" text-anchor="middle" x="' + end.x + '" y="' + (end.y - 39) + '">' + esc(l.aPort || l.bPort) + "</text>";
    // Labels under a device clear its name; above it, only its tile.
    return at(a, b, l.aPort, b.y > a.y + 40 ? 92 : 62) + at(b, a, l.bPort, a.y > b.y + 40 ? 92 : 68);
  }
  function drawZones() {
    return nets.map(function (n) {
      var pts = devs.filter(function (d) { return !TYPES[d.type].relay && Core.net24(d.ip) === n.cidr && (!shown || shown.nodes[d.id]); }).map(function (d) { return XY[d.id]; });
      if (!pts.length || shown) return "";
      var x = Math.min.apply(0, pts.map(function (p) { return p.x; })) - 64, y = Math.min.apply(0, pts.map(function (p) { return p.y; })) - 74;
      var X = Math.max.apply(0, pts.map(function (p) { return p.x; })) + 64, Y = Math.max.apply(0, pts.map(function (p) { return p.y; })) + 74;
      // At least as wide as its label.
      var w = Math.max(X - x, 28 + Math.max(netLabel(n).length * 8.6, (n.cidr + (n.vlan ? "  VLAN " + n.vlan : "")).length * 7.9));
      x -= (w - (X - x)) / 2;
      return '<g class="zone" data-net="' + esc(n.cidr) + '"><rect x="' + x + '" y="' + y + '" width="' + w + '" height="' + (Y - y + 44) + '" rx="14" fill="' + n.color + '" stroke="' + n.color + '"/>' +
        '<text x="' + (x + 14) + '" y="' + (Y + 12) + '" fill="' + n.color + '">' + esc(netLabel(n)) + '<tspan x="' + (x + 14) + '" dy="19">' + esc(n.cidr + (n.vlan ? "  VLAN " + n.vlan : "")) + "</tspan></text></g>";
    }).join("");
  }
  function drawRooms() {
    var t = trayBox();
    return st.rooms.map(function (r) {
      var s = '<g class="room" data-room="' + esc(r.id) + '"><rect class="floor" x="' + r.x + '" y="' + r.y + '" width="' + r.w + '" height="' + r.h + '" rx="6"/>' +
        '<g class="title"><rect x="' + r.x + '" y="' + r.y + '" width="' + r.w + '" height="' + (HEAD - 6) + '" fill="transparent"/><text x="' + (r.x + 16) + '" y="' + (r.y + 29) + '">' + esc(r.name) + "</text></g>", g = grid(r), i, j;
      if (r.kind === "rack") {
        var x = r.x + 34, y = r.y + HEAD + 8;
        s += '<rect class="rail" x="' + x + '" y="' + y + '" width="' + (r.w - 50) + '" height="' + (UH * RACK_U + 12) + '" rx="4"/>';
        for (i = 0; i < RACK_U; i++) s += '<rect class="u" x="' + (x + 6) + '" y="' + (y + 6 + i * UH + 2) + '" width="' + (r.w - 62) + '" height="' + (UH - 4) + '" rx="3"/><text class="unum" x="' + (r.x + 24) + '" y="' + (y + 6 + i * UH + 26) + '" text-anchor="end" style="font:12px var(--mono);fill:#8f92b5">' + (RACK_U - i) + "</text>";
      } else {
        for (j = 0; j < g.r; j++) for (i = 0; i < g.c; i++) { var p = spotXY(r, i, j); s += '<rect class="spot" x="' + (p.x - 58) + '" y="' + (p.y - 40) + '" width="116" height="122" rx="8"/>'; }
        s += '<path class="grip" d="M' + (r.x + r.w - 4) + " " + (r.y + r.h - 22) + "v18h-18z\"/>";
      }
      return s + "</g>";
    }).join("") + '<g class="tray"><rect class="floor" x="' + t.x + '" y="' + t.y + '" width="' + t.w + '" height="' + t.h + '" rx="6"/><text x="' + (t.x + 16) + '" y="' + (t.y + 29) + '" style="font:600 17px var(--head);fill:var(--ink)">' +
      (t.n ? "Not placed yet: drag these into a room" : "Everything is placed") + "</text></g>";
  }
  function drawNode(d) {
    if (shown && !shown.nodes[d.id]) return "";
    var p = XY[d.id], cls = "node", isNew = d.isNew && !st.expected[d.id], tag = "";
    if (sel === d.id || connectFrom === d.id) cls += " sel";
    if (trace && trace.ok && trace.hops.some(function (h) { return h.id === d.id; })) cls += " on-path";
    if (d.planned) cls += " planned";
    if (d.type === "unknown") cls += " unknown";
    function chip(x, y, text, color) { var w = text.length * 7 + 10; return '<rect x="' + (x - w) + '" y="' + y + '" width="' + w + '" height="17" rx="4" fill="' + color + '"/><text class="tag" x="' + (x - w / 2) + '" y="' + (y + 12.5) + '" text-anchor="middle" fill="#120d05">' + text + "</text>"; }
    var worst = Math.max(0, Math.min(4, d.worst | 0)), sevColor = ["", "#94a3b8", "#fbbf24", "#fb923c", "#ff6b6b"][worst], rack = p.rack, s;
    var open = '<g class="' + cls + (rack ? " unit" : "") + '" data-id="' + esc(d.id) + '" tabindex="0" role="button" aria-label="' + esc(d.label + ", " + TYPES[d.type].name) + '" transform="translate(' + p.x + " " + p.y + ')">';
    if (rack) {
      s = '<rect class="tile" x="-142" y="-20" width="284" height="40" rx="4"/><image href="' + Core.icon(d.type) + '" x="-134" y="-15" width="30" height="30"/>' +
        '<text class="name" x="-92" y="5">' + esc(cut(d.label, 14)) + '</text><text class="addr" x="132" y="5" text-anchor="end">' + esc(worst ? "" : d.ip) + "</text>";
      if (worst) s += chip(132, -8, SEV[worst], sevColor);
      return open + s + "</g>";
    }
    // Routers and switches have cables below them, so their label gets a backing.
    s = TYPES[d.type].relay && st.view === "logical" ? '<rect x="-46" y="36" width="92" height="' + (d.ip ? 37 : 20) + '" rx="4" fill="#0f1020"/>' : "";
    s += '<rect class="tile" x="-31" y="-31" width="62" height="62" rx="12"/><image href="' + Core.icon(d.type) + '" x="-23" y="-23" width="46" height="46"/>' +
      '<text class="name" text-anchor="middle" y="50">' + esc(cut(d.label, 16)) + "</text>";
    if (d.ip && d.ip !== d.label) s += '<text class="addr" text-anchor="middle" y="67">' + esc(d.ip) + "</text>";
    else if (d.planned || d.type === "unknown") s += '<text class="addr" text-anchor="middle" y="67">' + (d.planned ? "planned" : "unknown") + "</text>";
    if (worst) s += chip(44, -40, SEV[worst], sevColor);
    if (isNew) s += chip(-12, -40, "NEW", "#22d3ee");
    return open + s + "</g>";
  }
  function cut(s, n) { return s.length > n ? s.slice(0, n - 1) + "…" : s; }
  function drawWires() {
    return links.map(function (l) {
      if (shown && !shown.links[l.id]) return "";
      var on = trace && trace.ok && trace.hops.some(function (h) { return h.link && h.link.id === l.id; });
      var cls = "wire " + l.kind + (l.source === "guess" ? " guess" : "") + (selLink === l.id ? " sel" : "") + (on ? " on-path" : ""), p = wirePath(l);
      return '<g class="' + cls + '" data-link="' + esc(l.id) + '"><path class="hit" d="' + p + '"/><path class="line" d="' + p + '"/></g>';
    }).join("");
  }
  // Everything that moves is redrawn from XY; a few hundred devices stay smooth.
  function paint() {
    locate();
    $("back").innerHTML = st.view === "logical" ? drawZones() : drawRooms();
    var wires = drawWires(), nodes = devs.map(drawNode).join("");
    // In a rack the cables run in front of the faceplates' edge; on the logical map they run behind the icons.
    $("wires").innerHTML = wires; $("nodes").innerHTML = nodes;
    $("over").innerHTML = shown ? "" : links.map(portText).join("");
    world.setAttribute("class", trace && trace.ok ? "dimmed" : "");
  }
  function render() {
    if (sel && st.hidden[sel]) sel = null;
    collect();
    if (sel && !by[sel]) sel = null;
    if (selLink && !links.some(function (l) { return l.id === selLink; })) selLink = null;
    if (trace && trace.hops && !trace.hops.every(function (h) { return by[h.id]; })) trace = null;
    paint(); side();
    $("v-logical").setAttribute("aria-pressed", st.view === "logical");
    $("v-physical").setAttribute("aria-pressed", st.view === "physical");
    $("ports").setAttribute("aria-pressed", !!st.ports); $("ports").disabled = st.view !== "logical";
    $("undo").disabled = !undo.length; $("redo").disabled = !redo.length;
    $("arrange").textContent = st.view === "logical" ? "Arrange" : "Place the rest";
    $("find-list").innerHTML = devs.map(function (d) { return '<option value="' + esc(d.label) + '">' + esc(d.ip) + "</option>"; }).join("");
  }

  /* ---- Pan and zoom ---- */
  var cam = { k: 1, x: 0, y: 0 }, touched = false;
  function aim() { world.setAttribute("transform", "translate(" + cam.x + " " + cam.y + ") scale(" + cam.k + ")"); stage.style.backgroundPosition = cam.x + "px " + cam.y + "px"; }
  function toWorld(cx, cy) { var r = svg.getBoundingClientRect(); return { x: (cx - r.left - cam.x) / cam.k, y: (cy - r.top - cam.y) / cam.k }; }
  function zoomAt(cx, cy, f) {
    var r = svg.getBoundingClientRect(), k = Math.max(0.15, Math.min(3, cam.k * f)), px = cx - r.left, py = cy - r.top;
    cam.x = px - (px - cam.x) * k / cam.k; cam.y = py - (py - cam.y) * k / cam.k; cam.k = k; touched = true; aim();
  }
  function fit() {
    var L = Infinity, T = Infinity, R = -Infinity, B = -Infinity;
    function box(x, y, X, Y) { L = Math.min(L, x); T = Math.min(T, y); R = Math.max(R, X); B = Math.max(B, Y); }
    if (st.view === "physical") { st.rooms.concat([trayBox()]).forEach(function (r) { box(r.x, r.y, r.x + r.w, r.y + r.h); }); }
    if (st.view === "physical") devs.forEach(function (d) { if (d.type === "internet") { var q = XY[d.id]; box(q.x - 50, q.y - 40, q.x + 50, q.y + 60); } });
    else Object.keys(XY).forEach(function (id) { var p = XY[id]; box(p.x - 70, p.y - 45, p.x + 70, p.y + 122); });
    var w = svg.clientWidth, h = svg.clientHeight; if (!isFinite(L) || !w || !h) return;
    var foot = $("key").offsetHeight ? 44 : 8;
    cam.k = Math.max(0.15, Math.min(1.5, Math.min((w - 40) / (R - L), (h - 24 - foot) / (B - T))));
    cam.x = (w - (L + R) * cam.k) / 2; cam.y = (h - foot - (T + B) * cam.k) / 2 + 4; touched = false; aim();
  }
  svg.addEventListener("wheel", function (e) { e.preventDefault(); zoomAt(e.clientX, e.clientY, Math.exp(-e.deltaY * (e.ctrlKey ? 0.01 : 0.0015))); }, { passive: false });
  function zoomMid(f) { var r = svg.getBoundingClientRect(); zoomAt(r.left + r.width / 2, r.top + r.height / 2, f); }
  $("z-in").onclick = function () { zoomMid(1.25); }; $("z-out").onclick = function () { zoomMid(0.8); }; $("z-fit").onclick = fit;
  var sizeWatch = new ResizeObserver(function () { if (!touched) fit(); }); sizeWatch.observe(stage);

  /* ---- Dragging ---- */
  var fingers = {}, act = null;
  function nearestSpot(pt, id) {
    var best = null;
    st.rooms.forEach(function (r) {
      if (pt.x < r.x || pt.x > r.x + r.w || pt.y < r.y || pt.y > r.y + r.h) return;
      var g = grid(r), taken = {};
      devs.forEach(function (d) { var p = placed(d.id); if (p && p[0] === r.id && d.id !== id) taken[p[1] + "," + p[2]] = 1; });
      for (var c = 0; c < g.c; c++) for (var w = 0; w < g.r; w++) {
        if (taken[c + "," + w]) continue;
        var s = spotXY(r, c, w), q = Math.hypot(s.x - pt.x, s.y - pt.y);
        if (!best || q < best.q) best = { q: q, at: [r.id, c, w] };
      }
      if (!best) best = { q: 0, at: null, full: r.name };
    });
    return best;
  }
  function drop(id, pt) {
    if (st.view === "physical" && by[id] && by[id].type === "internet") return;
    if (st.view === "logical") { st.pos[id] = { x: Math.round(pt.x), y: Math.round(pt.y) }; return; }
    var s = nearestSpot(pt, id);
    if (s && s.at) st.places[id] = s.at;
    else if (s) say(s.full + " is full. Make it larger, or use another room.", 4000);
    else delete st.places[id];
  }
  function hoverRoom(pt) {
    [].forEach.call(document.querySelectorAll(".room"), function (el) { var r = room(el.dataset.room); el.classList.toggle("drop", !!pt && pt.x >= r.x && pt.x <= r.x + r.w && pt.y >= r.y && pt.y <= r.y + r.h); });
  }
  svg.addEventListener("pointerdown", function (e) {
    if (e.button > 0 || shown) return;
    fingers[e.pointerId] = { x: e.clientX, y: e.clientY };
    try { svg.setPointerCapture(e.pointerId); } catch (x) {}
    var ids = Object.keys(fingers);
    if (ids.length === 2) {
      if (act && act.moved) finish(true);
      var a = fingers[ids[0]], b = fingers[ids[1]]; act = { kind: "pinch", d: Math.hypot(a.x - b.x, a.y - b.y), mx: (a.x + b.x) / 2, my: (a.y + b.y) / 2 }; return;
    }
    if (ids.length > 2) return;
    var t = e.target, n = t.closest(".node"), z = t.closest(".zone text"), g = t.closest(".room .grip"), rt = t.closest(".room .title"), w = t.closest(".wire"), p = toWorld(e.clientX, e.clientY);
    act = { kind: "pan", sx: e.clientX, sy: e.clientY, cam: { x: cam.x, y: cam.y }, from: p, moved: false };
    if (n) { act.kind = "node"; act.id = n.dataset.id; act.start = { x: XY[act.id].x, y: XY[act.id].y }; }
    else if (z) { act.kind = "zone"; act.net = z.closest(".zone").dataset.net; act.starts = devs.filter(function (d) { return !TYPES[d.type].relay && Core.net24(d.ip) === act.net; }).map(function (d) { return [d.id, XY[d.id].x, XY[d.id].y]; }); }
    else if (g || rt) { act.kind = g ? "size" : "room"; act.room = room(t.closest(".room").dataset.room); act.r0 = clone(act.room); }
    else if (w) act.link = w.dataset.link;
  });
  svg.addEventListener("pointermove", function (e) {
    if (!fingers[e.pointerId] || !act) return;
    fingers[e.pointerId] = { x: e.clientX, y: e.clientY };
    if (act.kind === "pinch") {
      var ids = Object.keys(fingers); if (ids.length < 2) return;
      var a = fingers[ids[0]], b = fingers[ids[1]], d = Math.hypot(a.x - b.x, a.y - b.y) || 1, mx = (a.x + b.x) / 2, my = (a.y + b.y) / 2;
      cam.x += mx - act.mx; cam.y += my - act.my; zoomAt(mx, my, d / (act.d || 1)); act.d = d; act.mx = mx; act.my = my; return;
    }
    if (!act.moved && Math.hypot(e.clientX - act.sx, e.clientY - act.sy) < 5) return;
    act.moved = true;
    var p = toWorld(e.clientX, e.clientY), dx = p.x - act.from.x, dy = p.y - act.from.y;
    if (act.kind === "pan" || connecting) { stage.classList.add("panning"); cam.x = act.cam.x + e.clientX - act.sx; cam.y = act.cam.y + e.clientY - act.sy; touched = true; aim(); return; }
    if (act.kind === "node") { override = {}; override[act.id] = { x: act.start.x + dx, y: act.start.y + dy }; paint(); if (st.view === "physical") hoverRoom(p); }
    if (act.kind === "zone") { override = {}; act.starts.forEach(function (s) { override[s[0]] = { x: s[1] + dx, y: s[2] + dy }; }); paint(); }
    if (act.kind === "room") { act.room.x = Math.round(act.r0.x + dx); act.room.y = Math.round(act.r0.y + dy); paint(); }
    if (act.kind === "size") { act.room.w = Math.max(PX + 40, Math.round(act.r0.w + dx)); act.room.h = Math.max(HEAD + PY + 10, Math.round(act.r0.h + dy)); paint(); }
  });
  function finish(cancel) {
    var a = act; act = null; stage.classList.remove("panning");
    if (!a) return;
    if (a.moved && a.kind !== "pan" && a.kind !== "pinch" && !connecting) {
      var o = override; override = null;
      if (cancel) { if (a.r0) Object.assign(a.room, a.r0); render(); return; }
      if (a.kind === "node") { sel = a.id; selLink = null; drop(a.id, o[a.id]); }
      if (a.kind === "zone") Object.keys(o).forEach(function (id) { st.pos[id] = { x: Math.round(o[id].x), y: Math.round(o[id].y) }; });
      if (JSON.stringify(st) === last) render(); else commit();
      return;
    }
    override = null;
    if (a.moved || cancel || a.kind === "pinch") return;
    if (a.kind === "node") pick(a.id);
    else if (a.kind === "room" || a.kind === "size") roomPanel(a.room.id);
    else if (a.link) { selLink = a.link; sel = null; trace = null; roomSel = null; render(); }
    else if (a.kind === "zone") netPanel(a.net);
    else { sel = selLink = trace = roomSel = null; if (connecting) setConnect(false); render(); }
  }
  function lift(cancel) { return function (e) { if (!fingers[e.pointerId]) return; delete fingers[e.pointerId]; if (act && act.kind === "pinch") { if (!Object.keys(fingers).length) act = null; return; } finish(cancel); }; }
  svg.addEventListener("pointerup", lift(false)); svg.addEventListener("pointercancel", lift(true));

  function pick(id) {
    if (connecting) {
      if (!connectFrom) { connectFrom = id; say("Now click the device at the other end."); paint(); return; }
      if (connectFrom === id) return;
      var a = by[connectFrom], b = by[id], wifi = /access-point/.test(a.type + b.type) && /phone|laptop|smart-device/.test(a.type + b.type);
      if (links.some(function (l) { return l.kind !== "mirror" && ((l.a === a.id && l.b === b.id) || (l.a === b.id && l.b === a.id)); })) { setConnect(false); say("Those two are already connected.", 3500); return; }
      var l = { a: a.id, b: b.id, aPort: "", bPort: "", kind: wifi ? "wifi" : "ethernet", source: "you" };
      st.addedLinks.push(l); setConnect(false); selLink = Core.linkId(l); sel = null; delete st.hiddenLinks[selLink]; commit(); return;
    }
    sel = id; selLink = null; trace = null; roomSel = null; render();
  }
  function setConnect(on) {
    connecting = on; connectFrom = null; $("connect").setAttribute("aria-pressed", on); stage.classList.toggle("connecting", on);
    if (on) say("Click the first device, then the second. Esc cancels."); else hush();
    paint();
  }

  /* ---- Messages on the map ---- */
  var noteTimer;
  function say(text, ms, btn, fn) {
    clearTimeout(noteTimer); var n = $("notice"); n.textContent = text; n.hidden = false;
    if (btn) { var b = document.createElement("button"); b.type = "button"; b.textContent = btn; b.onclick = fn; n.appendChild(b); }
    if (ms) noteTimer = setTimeout(hush, ms);
  }
  function hush() { clearTimeout(noteTimer); $("notice").hidden = true; }

  /* ---- Discovery, played back in the order a real one happens ---- */
  var play = 0;
  function stopPlay() { play++; shown = null; override = null; hush(); render(); fit(); }
  function discover() {
    if (shown) { stopPlay(); return; }
    if (LIVE) { load(true); return; }
    sel = selLink = trace = roomSel = null; if (connecting) setConnect(false);
    if (st.view !== "logical") { st.view = "logical"; last = JSON.stringify(st); store(); }
    render(); fit();
    if (still) { say("Discovery finished: " + devs.length + " devices.", 4000); return; }
    var run = ++play, goal = {}, from = {}, queue = devs.slice().sort(function (a, b) { return Core.net24(a.ip) < Core.net24(b.ip) ? -1 : 1; });
    devs.forEach(function (d) { goal[d.id] = XY[d.id]; });
    var xs = devs.map(function (d) { return goal[d.id].x; }), ys = devs.map(function (d) { return goal[d.id].y; }), mx = (Math.min.apply(0, xs) + Math.max.apply(0, xs)) / 2, my = Math.min.apply(0, ys), cols = Math.ceil(Math.sqrt(queue.length * 2.2));
    queue.forEach(function (d, i) { from[d.id] = { x: mx + (i % cols - (cols - 1) / 2) * 138, y: my + 110 + Math.floor(i / cols) * 140 }; });
    shown = { nodes: {}, links: {} }; override = from; paint(); side();
    var i = 0, j = 0;
    function after(ms, fn) { setTimeout(function () { if (run === play) fn(); }, ms); }
    say("1 of 3. Listening: the sensor notes every address it hears.", 0, "Skip", stopPlay);
    (function hear() {
      if (i < queue.length) { shown.nodes[queue[i++].id] = 1; paint(); after(130, hear); return; }
      after(700, function () { say("2 of 3. Asking the switches which device is on which port.", 0, "Skip", stopPlay); wire(); });
    })();
    function wire() {
      if (j < links.length) { shown.links[links[j++].id] = 1; paint(); after(110, wire); return; }
      after(600, function () { say("3 of 3. Arranging the map.", 0, "Skip", stopPlay); var t0 = performance.now(); requestAnimationFrame(function glide(t) {
        if (run !== play) return;
        var u = Math.min(1, Math.max(0, (t - t0) / 1100)), e = 1 - Math.pow(1 - u, 3); override = {};
        devs.forEach(function (d) { var f = from[d.id], g = goal[d.id]; override[d.id] = { x: f.x + (g.x - f.x) * e, y: f.y + (g.y - f.y) * e }; });
        paint();
        if (u < 1) requestAnimationFrame(glide); else { stopPlay(); var fresh = devs.filter(function (d) { return d.isNew && !st.expected[d.id]; }).length; say("Found " + devs.length + " devices" + (fresh ? ", " + fresh + " of them new." : "."), 5000); }
      }); });
    }
  }
  function load(loud) {
    function get(path) { return fetch("../api/" + path).then(function (r) { if (!r.ok) throw new Error(r.status); return r.json(); }); }
    // An older Vela has no wiring to give: the map still works, with guesses.
    Promise.all([get("assets"), get("wiring").catch(function () { return {}; })]).then(function (both) {
      var j = both[0];
      var first = !data.assets.some(function (a) { return a.last_seen; });
      data = Core.fromVela(j.assets || [], window.VELA_CONFIG.topology, both[1].wiring);
      footer();
      if (act || shown) return;
      if (loud || !side.busy()) render(); else { collect(); paint(); }
      if (first || !touched) fit();
      if (loud) say("Read " + devs.length + " devices from Vela.", 3500);
    }).catch(function () { if (loud) say("Vela did not answer. The map shows what it read last.", 5000); });
  }

  /* ---- Path animation ---- */
  function runTrace(to) {
    trace = Core.path(devs, links, sel, to); trace.from = sel; trace.to = to; render();
    if (!trace.ok || still) return;
    var mine = trace, k = 1, t0 = performance.now();
    requestAnimationFrame(function go(t) {
      if (trace !== mine) return;
      var h = mine.hops[k], el = document.querySelector('.wire[data-link="' + (window.CSS && CSS.escape ? CSS.escape(h.link.id) : h.link.id) + '"] .line');
      if (!el) return;
      var u = Math.min(1, Math.max(0, (t - t0) / 700)), n = el.getTotalLength(), p = el.getPointAtLength(n * (h.link.a === h.id ? 1 - u : u));
      var dot = document.querySelector(".packet"); if (!dot) { dot = document.createElementNS(NS, "circle"); dot.setAttribute("class", "packet"); dot.setAttribute("r", 9); $("over").appendChild(dot); }
      dot.setAttribute("cx", p.x); dot.setAttribute("cy", p.y);
      if (u >= 1) { k++; t0 = t; }
      if (k < mine.hops.length) requestAnimationFrame(go); else setTimeout(function () { dot.remove(); }, 500);
    });
  }

  /* ---- Details panel ---- */
  var roomSel = null, netSel = null;
  function roomPanel(id) { sel = selLink = trace = netSel = null; roomSel = id; render(); }
  function netPanel(c) { sel = selLink = trace = roomSel = null; netSel = c; render(); netSel = null; }
  function ago(t) { if (!t) return ""; var s = Math.max(0, Date.now() / 1000 - t); return s < 90 ? "just now" : s < 5400 ? Math.round(s / 60) + " min ago" : s < 129600 ? Math.round(s / 3600) + " h ago" : Math.round(s / 86400) + " days ago"; }
  function devBtn(d, small) { return '<button type="button" data-pick="' + esc(d.id) + '"><img src="' + Core.icon(d.type) + '" alt=""><span>' + esc(d.label) + "<small>" + esc(small) + "</small></span></button>"; }
  var KNOWN = { lldp: "The switch named its neighbor (LLDP).", "mac-table": "The switch learned this device's MAC address on the port.", behind: "The switch sees this device through the one it is connected to here.", shared: "Several devices share one switch port, so a small switch or hub that Vela cannot read is probably in between.", guess: "A guess. Nothing has confirmed where this device plugs in.", confirmed: "You confirmed this link.", you: "You added this link." };
  var STALE = "This switch did not answer the last time Vela asked, so its cables are as Vela last saw them.";
  var KIND = { ethernet: "Ethernet", wifi: "Wi-Fi", mirror: "Mirror port: a copy of the switch's traffic, for the sensor" };
  function side() {
    var el = $("side"), h = "", d = sel && by[sel], l = selLink && links.filter(function (x) { return x.id === selLink; })[0], r = roomSel && room(roomSel);
    var back = '<button type="button" class="back" data-do="back">Close</button>';
    if (shown) h = "<h2>How discovery works</h2><p><b>Listening</b> finds addresses, names and services. Vela does this today.</p><p><b>Asking the switches</b> finds which device is on which port. Until an administrator turns this on, a real network starts with guessed links.</p><p><b>Rooms and racks</b> can't be discovered. A person places devices in the Physical view.</p>";
    else if (d) {
      var n = netOf(d), p = placed(d.id), mine = links.filter(function (x) { return x.a === d.id || x.b === d.id; }), svcs = Object.keys(d.services || {});
      h = back + '<div class="head"><img src="' + Core.icon(d.type) + '" alt=""><div><h2>' + esc(d.label) + '</h2><p class="dim">' + esc(TYPES[d.type].name) + (d.planned ? ", planned (you added it)" : "") + "</p></div></div>";
      if (d.isNew && !st.expected[d.id]) h += '<p class="warn">New since ' + ago(d.first_seen) + '. Is it supposed to be here?</p><div class="row"><button type="button" data-do="expected">Yes, it belongs here</button></div>';
      if (d.readError) h += '<p class="warn">' + STALE + "</p>";
      if (d.moved) h += '<p class="warn">This device moved, and the switches still point at each other. Unplug its cable for a few seconds and plug it back in, and the map will show the right port.</p>';
      if (d.sharedPort) h += '<p class="warn">Several devices were seen on ' + esc(d.sharedPort) + ". Look at that cable: a small switch or hub is probably there.</p>";
      h += "<dl>" + [["Address", d.ip && '<span class="mono">' + esc(d.ip) + "</span>"], ["Named by", d.byPlan && !st.names[d.id] ? "The lab's address plan" : ""], ["Network", n && esc(netLabel(n) + (n.vlan ? ", VLAN " + n.vlan : ""))], ["MAC", d.mac && '<span class="mono">' + esc(d.mac) + "</span>"], ["Maker", esc(d.vendor)], ["Software", esc(d.about)], ["Ports read", d.isRead ? ago(d.readAt) : ""],
        ["Services", svcs.map(function (k) { return '<span class="mono">' + esc(k) + "</span> " + esc(d.services[k].name); }).join("<br>")], ["Also called", esc((d.names || []).join(", "))],
        ["Alerts", d.alerts ? '<span class="sev s' + (d.worst | 0) + '">' + SEV[d.worst | 0] + "</span> " + (d.alerts | 0) + (d.alerts === 1 ? " alert" : " alerts") : ""], ["First seen", ago(d.first_seen)], ["Last seen", ago(d.last_seen)], ["Seen by", esc((d.sensors || []).join(", "))],
        ["Outside", d.outside ? (d.outside | 0) + " addresses" : ""], ["Place", d.type === "internet" ? "" : esc(p ? room(p[0]).name : "Not placed yet")]]
        .map(function (x) { return x[1] ? "<dt>" + x[0] + "</dt><dd>" + x[1] + "</dd>" : ""; }).join("") + "</dl>";
      h += '<h3>Connected to</h3><div class="list">' + (mine.map(function (x) { var o = by[x.a === d.id ? x.b : x.a], my = x.a === d.id ? x.aPort : x.bPort, their = x.a === d.id ? x.bPort : x.aPort; return devBtn(o, (x.kind === "mirror" ? "Mirror, " : x.kind === "wifi" ? "Wi-Fi" : "") + (x.kind === "wifi" ? "" : (my && their ? my + " to " + their : my || their ? "Port " + (my || their) : "Port unknown")) + (x.source === "guess" ? ", a guess" : "")); }).join("") || '<p class="dim">Nothing yet. Use Connect to add a link.</p>') + "</div>";
      h += '<h3>Send a test packet to</h3><div class="row"><select id="trace-to" aria-label="Destination">' + devs.filter(function (o) { return o.id !== d.id; }).map(function (o) { return '<option value="' + esc(o.id) + '"' + (trace && trace.to === o.id ? " selected" : "") + ">" + esc(o.label) + "</option>"; }).join("") + '</select><button type="button" class="primary" data-do="trace">Send</button></div>';
      if (trace && trace.ok) h += '<ol class="hops">' + trace.hops.map(function (x) { return "<li><b>" + esc(by[x.id].label) + "</b> " + esc(x.why) + "</li>"; }).join("") + '</ol><p class="dim">' + (trace.guessed ? "Part of this path is a guess. " : "") + "The path follows the wiring only. Firewall rules could still block it.</p>";
      else if (trace) h += '<p class="warn">' + esc(trace.why) + "</p>";
      h += '<label>Name on the map<input id="f-name" maxlength="28" value="' + esc(d.label) + '"></label><label>Type<select id="f-type">' + Object.keys(TYPES).map(function (t) { return '<option value="' + t + '"' + (t === d.type ? " selected" : "") + ">" + TYPES[t].name + "</option>"; }).join("") + "</select></label>" +
        '<label>Notes<textarea id="f-note" maxlength="600">' + esc(st.notes[d.id] || "") + "</textarea></label>" +
        '<div class="row"><button type="button" data-do="' + (d.planned ? "delete" : "hide") + '">' + (d.planned ? "Delete this device" : "Hide from the map") + "</button></div>";
    } else if (l) {
      h = back + "<h2>" + esc(by[l.a].label + " to " + by[l.b].label) + '</h2><dl><dt>Type</dt><dd>' + KIND[l.kind] + "</dd>" + [l.a, l.b].map(function (id, i) { var q = i ? l.bPort : l.aPort; return "<dt>" + esc(by[id].label) + '</dt><dd class="mono">' + esc(q || "port unknown") + "</dd>"; }).join("") +
        (l.note ? "<dt>Port label</dt><dd>" + esc(l.note) + "</dd>" : "") + (l.seen ? "<dt>Last seen</dt><dd>" + ago(l.seen) + "</dd>" : "") +
        "<dt>How we know</dt><dd" + (l.source === "guess" ? ' class="warn"' : "") + ">" + (KNOWN[l.source] || "") + "</dd></dl><div class=\"row\">" +
        (l.source === "guess" ? '<button type="button" class="primary" data-do="confirm">Confirm this link</button><button type="button" data-do="unlink">Wrong, remove it</button>' : l.source === "you" ? '<button type="button" data-do="unlink">Delete this link</button>' : "") + "</div>";
    } else if (r) {
      h = back + "<h2>" + esc(r.name) + '</h2><p class="dim">' + (r.kind === "rack" ? "A rack with " + RACK_U + " units. Drag its title to move it." : "Drag the title to move it, or the corner to resize it.") + '</p><label>Room name<input id="f-room" maxlength="28" value="' + esc(r.name) + '"></label><h3>In this room</h3><div class="list">' +
        (devs.filter(function (x) { var q = placed(x.id); return q && q[0] === r.id; }).map(function (x) { return devBtn(x, x.ip || TYPES[x.type].name); }).join("") || '<p class="dim">Empty.</p>') + '</div><div class="row">' + (st.rooms.length > 1 ? '<button type="button" data-do="room-del">Delete this room</button>' : "") + "</div>";
    } else if (netSel) {
      var w = nets.filter(function (x) { return x.cidr === netSel; })[0];
      h = back + "<h2>" + esc(netLabel(w)) + '</h2><p class="mono">' + esc(w.cidr + (w.vlan ? ", VLAN " + w.vlan : "")) + '</p><div class="list">' + devs.filter(function (x) { return Core.net24(x.ip) === w.cidr; }).map(function (x) { return devBtn(x, x.ip + ", " + TYPES[x.type].name); }).join("") + "</div>";
    } else {
      var fresh = devs.filter(function (x) { return x.isNew && !st.expected[x.id]; }), guess = links.filter(function (x) { return x.source === "guess"; }), away = devs.filter(toPlace), hid = Object.keys(st.hidden).length;
      h = "<h2>" + esc(data.site) + "</h2><p>" + devs.length + " devices on " + nets.length + (nets.length === 1 ? " network. " : " networks. ") + "Click one to see its details, or drag it to move it.</p>";
      if (st.view === "physical") h += '<div class="row"><button type="button" data-do="room-add">Add a room</button><button type="button" data-do="rack-add">Add a rack</button></div>';
      var mute = devs.filter(function (x) { return x.readError; }), hubs = devs.filter(function (x) { return x.sharedPort; }), moved = devs.filter(function (x) { return x.moved; });
      h += '<h3>Worth checking</h3><div class="list">' + mute.map(function (x) { return devBtn(x, "Did not answer. Its cables may be out of date"); }).join("") + hubs.map(function (x) { return devBtn(x, "Several devices share " + x.sharedPort); }).join("") + moved.map(function (x) { return devBtn(x, "Moved. Unplug it and plug it in again"); }).join("") + fresh.map(function (x) { return devBtn(x, "New device, first seen " + ago(x.first_seen)); }).join("") +
        (guess.length > 3 ? '<p class="warn">' + guess.length + (data.wiring ? " links are guesses, because no switch has seen those devices." : " links are guesses, because Vela has not read a switch yet.") + " Click a dashed link to confirm or remove it.</p>" : guess.map(function (x) { return '<button type="button" data-wire="' + esc(x.id) + '"><img src="icons/unknown.svg" alt=""><span>' + esc(by[x.a].label + " to " + by[x.b].label) + "<small>This link is a guess</small></span></button>"; }).join("")) +
        (st.view === "physical" && away.length ? "<p>" + away.length + (away.length === 1 ? " device is" : " devices are") + " not placed in a room.</p>" : "") + (!fresh.length && !guess.length && !mute.length && !hubs.length && !moved.length ? '<p class="dim">Nothing right now.</p>' : "") + "</div>";
      h += '<h3>Networks</h3><div class="list">' + nets.map(function (x) { return '<button type="button" data-net="' + esc(x.cidr) + '"><span class="swatch" style="border-color:' + x.color + ";background:" + x.color + '33"></span><span>' + esc(netLabel(x)) + "<small>" + esc(x.cidr + (x.vlan ? ", VLAN " + x.vlan : "")) + ", " + devs.filter(function (y) { return Core.net24(y.ip) === x.cidr; }).length + " devices</small></span></button>"; }).join("") + "</div>";
      if (hid) h += '<div class="row"><button type="button" data-do="unhide">Show ' + hid + " hidden</button></div>";
    }
    el.innerHTML = h;
    var s = $("trace-to"); if (s && !trace) { var far = devs.filter(function (o) { return d.ip && o.ip && Core.net24(o.ip) !== Core.net24(d.ip) && !TYPES[o.type].relay; })[0]; if (far) s.value = far.id; }
  }
  side.busy = function () { return $("side").contains(document.activeElement) && /INPUT|TEXTAREA|SELECT/.test(document.activeElement.tagName); };
  $("side").addEventListener("click", function (e) {
    var b = e.target.closest("button"); if (!b) return;
    if (b.dataset.pick) { pick(b.dataset.pick); return; }
    if (b.dataset.wire) { selLink = b.dataset.wire; render(); return; }
    if (b.dataset.net) { netPanel(b.dataset.net); return; }
    var l = links.filter(function (x) { return x.id === selLink; })[0];
    switch (b.dataset.do) {
      case "back": sel = selLink = trace = roomSel = null; render(); break;
      case "expected": st.expected[sel] = true; commit(); break;
      case "trace": runTrace($("trace-to").value); break;
      case "hide": st.hidden[sel] = true; commit(); break;
      case "unhide": st.hidden = {}; commit(); break;
      case "delete": var gone = sel; st.added = st.added.filter(function (d) { return d.id !== gone; }); st.addedLinks = st.addedLinks.filter(function (x) { return x.a !== gone && x.b !== gone; }); ["pos", "places", "names", "types", "notes"].forEach(function (k) { delete st[k][gone]; }); commit(); break;
      case "confirm": st.confirmed[l.id] = true; commit(); break;
      case "unlink": if (l.source === "you") st.addedLinks = st.addedLinks.filter(function (x) { return Core.linkId(x) !== l.id; }); else st.hiddenLinks[l.id] = true; commit(); break;
      case "room-del": st.rooms = st.rooms.filter(function (r) { return r.id !== roomSel; }); roomSel = null; commit(); break;
      case "room-add": case "rack-add":
        var rack = b.dataset.do === "rack-add", R = Math.max.apply(0, st.rooms.map(function (r) { return r.x + r.w; })), T = Math.min.apply(0, st.rooms.map(function (r) { return r.y; })), n = 1;
        while (room("r" + n)) n++;
        st.rooms.push({ id: "r" + n, name: rack ? "New rack" : "New room", kind: rack ? "rack" : "room", x: R + 60, y: T, w: rack ? 360 : 440, h: rack ? 640 : 330 }); roomSel = "r" + n; commit(); fit(); break;
    }
  });
  $("side").addEventListener("change", function (e) {
    var t = e.target, v = t.value.trim();
    if (t.id === "f-name") { if (v && v !== sel) st.names[sel] = v; else delete st.names[sel]; commit(); }
    if (t.id === "f-type") { st.types[sel] = t.value; commit(); }
    if (t.id === "f-note") { if (v) st.notes[sel] = v; else delete st.notes[sel]; commit(); }
    if (t.id === "f-room" && v) { room(roomSel).name = v; commit(); }
  });

  /* ---- Add devices from the palette: drag one out, or click it ---- */
  $("palette").innerHTML = "<b>Add a device</b>" + Object.keys(TYPES).filter(function (t) { return t !== "unknown"; }).map(function (t) { return '<button type="button" data-type="' + t + '"><img src="' + Core.icon(t) + '" alt="">' + TYPES[t].name + "</button>"; }).join("");
  function addDevice(type, pt) {
    var n = 1, used = {}, pre = TYPES[type].prefix, all = data.assets.concat(st.added);
    all.forEach(function (d) { used[d.id] = used[st.names[d.id]] = 1; });
    function nm() { return pre + (type === "sensor" ? n : ("0" + n).slice(-2)); }
    while (used[nm()]) n++;
    var id = nm(); st.added.push({ id: id, type: type }); sel = id; selLink = trace = roomSel = null;
    drop(id, pt); commit();
  }
  var grab = null;
  $("palette").addEventListener("pointerdown", function (e) { var b = e.target.closest("button"); if (!b || e.button > 0) return; grab = { type: b.dataset.type, x: e.clientX, y: e.clientY, el: null }; });
  window.addEventListener("pointermove", function (e) {
    if (!grab) return;
    if (!grab.el) { if (Math.hypot(e.clientX - grab.x, e.clientY - grab.y) < 6) return; grab.el = new Image(); grab.el.src = Core.icon(grab.type); grab.el.className = "ghost"; grab.el.alt = ""; document.body.appendChild(grab.el); }
    grab.el.style.left = e.clientX + "px"; grab.el.style.top = e.clientY + "px";
  });
  window.addEventListener("pointerup", function (e) {
    var g = grab; grab = null; if (!g || !g.el) return;
    g.el.remove(); g.el = null; dragged = Date.now();
    var r = svg.getBoundingClientRect();
    if (e.clientX > r.left && e.clientX < r.right && e.clientY > r.top && e.clientY < r.bottom && !shown) addDevice(g.type, toWorld(e.clientX, e.clientY));
  });
  window.addEventListener("pointercancel", function () { if (grab && grab.el) grab.el.remove(); grab = null; });
  var dragged = 0;
  $("palette").addEventListener("dragstart", function (e) { e.preventDefault(); });
  $("palette").addEventListener("click", function (e) {
    var b = e.target.closest("button"); if (!b || shown || Date.now() - dragged < 300) return;
    var r = svg.getBoundingClientRect(), p = toWorld(r.left + r.width / 2, r.top + r.height / 2), tries = 0;
    // Step aside until the new device is not on top of another.
    while (st.view === "logical" && tries++ < 60 && devs.some(function (d) { return Math.abs(XY[d.id].x - p.x) < 100 && Math.abs(XY[d.id].y - p.y) < 100; })) { p.x += 60; if (tries % 8 === 0) { p.x -= 480; p.y += 110; } }
    addDevice(b.dataset.type, p);
  });

  /* ---- Toolbar and keys ---- */
  function setView(v) { if (shown) stopPlay(); if (connecting) setConnect(false); st.view = v; roomSel = null; last = JSON.stringify(st); store(); render(); fit(); }
  $("v-logical").onclick = function () { setView("logical"); }; $("v-physical").onclick = function () { setView("physical"); };
  $("discover").onclick = discover; if (LIVE) $("discover").textContent = "Read again";
  $("connect").onclick = function () { if (shown) stopPlay(); setConnect(!connecting); };
  $("ports").onclick = function () { st.ports = !st.ports; last = JSON.stringify(st); store(); render(); };
  $("undo").onclick = function () { if (!shown) step(undo, redo); }; $("redo").onclick = function () { if (!shown) step(redo, undo); };
  $("arrange").onclick = function () {
    if (shown) return;
    if (st.view === "logical") { st.pos = {}; commit(); fit(); return; }
    var left = 0;
    devs.filter(toPlace).forEach(function (d) {
      var want = TYPES[d.type].rack ? "rack" : "room", done = st.rooms.slice().sort(function (a, b) { return (b.kind === want) - (a.kind === want); }).some(function (r) {
        var g = grid(r);
        for (var w = 0; w < g.r; w++) for (var c = 0; c < g.c; c++) if (!devs.some(function (o) { var p = placed(o.id); return p && p[0] === r.id && p[1] === c && p[2] === w; })) { st.places[d.id] = [r.id, c, w]; return true; }
        return false;
      });
      if (!done) left++;
    });
    commit(); say(left ? left + " did not fit. Add a room or make one larger." : "Placed in the first free spots. Drag them to where they really are.", 5000);
  };
  function find() {
    var q = $("find").value.trim().toLowerCase(); if (!q) return;
    var d = devs.filter(function (x) { return x.label.toLowerCase() === q || x.ip === q; })[0] || devs.filter(function (x) { return (x.label + " " + (x.ip || "") + " " + (x.names || []).join(" ") + " " + TYPES[x.type].name).toLowerCase().indexOf(q) >= 0; })[0];
    if (!d) { say("Nothing on the map matches that.", 3000); return; }
    if (shown) stopPlay();
    if (connecting) setConnect(false);
    pick(d.id); var p = XY[d.id]; cam.k = Math.max(cam.k, 0.9); cam.x = svg.clientWidth / 2 - p.x * cam.k; cam.y = svg.clientHeight / 2 - p.y * cam.k; touched = true; aim();
  }
  $("find").addEventListener("change", find);
  $("find").addEventListener("keydown", function (e) { if (e.key === "Enter") find(); });

  var dlg = $("file");
  $("layout").onclick = function () { $("file-text").value = JSON.stringify(st, null, 1); $("file-msg").textContent = ""; dlg.showModal(); };
  $("file-close").onclick = function () { dlg.close(); };
  $("file-copy").onclick = function () {
    var t = $("file-text"); t.select();
    (navigator.clipboard ? navigator.clipboard.writeText(t.value) : Promise.reject()).then(function () { $("file-msg").textContent = "Copied."; }, function () { $("file-msg").textContent = "Press Ctrl+C (or Command+C) to copy the selected text."; });
  };
  $("file-load").onclick = function () { try { st = read($("file-text").value); } catch (e) { $("file-msg").textContent = "That text is not a layout file."; return; } sel = selLink = trace = roomSel = null; dlg.close(); commit(); render(); fit(); };
  $("file-reset").onclick = function () { var v = st.view; st = fresh(); st.view = v; sel = selLink = trace = roomSel = null; dlg.close(); commit(); fit(); say("Reset. Undo brings your layout back.", 5000); };

  document.addEventListener("keydown", function (e) {
    var typing = /INPUT|TEXTAREA|SELECT/.test(e.target.tagName), k = e.key.toLowerCase();
    if (dlg.open) return;
    if (k === "escape") { if (shown) stopPlay(); else if (connecting) setConnect(false); else { sel = selLink = trace = roomSel = null; render(); } return; }
    if (typing || shown) return;
    if ((e.ctrlKey || e.metaKey) && k === "z") { e.preventDefault(); if (e.shiftKey) step(redo, undo); else step(undo, redo); return; }
    if ((e.ctrlKey || e.metaKey) && k === "y") { e.preventDefault(); step(redo, undo); return; }
    if (e.ctrlKey || e.metaKey || e.altKey) return;
    var n = document.activeElement && document.activeElement.closest && document.activeElement.closest(".node"), id = n && n.dataset.id;
    function refocus() { var m = [].filter.call(document.querySelectorAll(".node"), function (x) { return x.dataset.id === id; })[0]; if (m) m.focus({ preventScroll: true }); }
    if (id && (k === "enter" || k === " ")) { e.preventDefault(); pick(id); refocus(); return; }
    var mv = { arrowleft: [-1, 0], arrowright: [1, 0], arrowup: [0, -1], arrowdown: [0, 1] }[k];
    if (id && mv) {
      e.preventDefault(); var p = XY[id], s = st.view === "logical" ? 12 : p.rack ? UH : PX;
      drop(id, { x: p.x + mv[0] * s, y: p.y + mv[1] * s }); commit(); refocus(); return;
    }
    if (k === "f") fit();
    if ((k === "delete" || k === "backspace") && (sel || selLink)) { var b = $("side").querySelector("[data-do=delete],[data-do=unlink]"); if (b) { e.preventDefault(); b.click(); } }
  });
  // Another window (or the panel in Vela) changed the layout.
  window.addEventListener("storage", function (e) { if (e.key !== KEY || !e.newValue || e.newValue === last || act) return; try { st = read(e.newValue); } catch (x) { return; } last = JSON.stringify(st); undo = []; redo = []; render(); if (!touched) fit(); });

  function sample(cls, text) { return '<span><svg viewBox="0 0 30 8" class="wire ' + cls + '"><path class="line" d="M1 4H29"/></svg>' + text + "</span>"; }
  $("key").innerHTML = sample("", "Cable") + sample("wifi", "Wi-Fi") + sample("mirror", "Mirror port") + sample("guess", "Guess");
  $("source").textContent = LIVE ? "VELA DATA" : "SAMPLE DATA";
  function footer() { $("foot-source").textContent = !LIVE ? "Made-up network for trying the map. Changes are saved in this browser only." : data.wiring ? "Cables read from the switches. Nothing on the network was scanned." : "Read from Vela's passive discovery. Nothing on the network was scanned."; }
  footer();
  render(); fit();
  if (LIVE) { load(); setInterval(load, 15000); }
})();
