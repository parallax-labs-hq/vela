/* Module: network map. Class network in Argo names; stations light up by alert severity. */
(function () {
  "use strict";
  var Vela = window.Vela;
  var NS = "http://www.w3.org/2000/svg";
  var SEV = { 1: "LOW", 2: "MED", 3: "HIGH", 4: "CRIT" };
  var ROLE = { "router": "Router", "switch": "Switch", "class server": "Class server", "wi-fi ap": "Wi-Fi AP", "station": "Pi" };

  function el(tag, attrs, parent) {
    var n = document.createElementNS(NS, tag);
    for (var k in attrs) n.setAttribute(k, attrs[k]);
    if (parent) parent.appendChild(n);
    return n;
  }

  Vela.modules["network-map"] = {
    title: "Class network",
    caption: "Your class network. Each station's outline shows its worst alert from the last few seconds.",
    mount: function (body, feed, head) {
      body.classList.add("netmap");
      var topo = feed.topology;
      var W = 920, H = 380;
      var svg = el("svg", { viewBox: "0 0 " + W + " " + H, role: "img", "aria-label": "Class network map" }, body);
      var links = el("g", {}, svg), nodes = el("g", {}, svg);

      var pos = { "rtr-01": [450, 40], "sw-01": [450, 140], "vela-01": [190, 140], "ap-01": [710, 140] };
      var n = topo.stations.length, gap = Math.min(152, 840 / Math.max(1, n));
      topo.stations.forEach(function (s, i) { pos[s.id] = [W / 2 - (n - 1) * gap / 2 + i * gap, 272]; });

      function link(a, b) { el("line", { class: "link", x1: pos[a][0], y1: pos[a][1], x2: pos[b][0], y2: pos[b][1] }, links); }
      link("rtr-01", "sw-01"); link("sw-01", "vela-01"); link("sw-01", "ap-01");
      topo.stations.forEach(function (s) { link("sw-01", s.id); });

      var refs = {};
      function node(d, w) {
        var p = pos[d.id], g = el("g", { class: "node", transform: "translate(" + (p[0] - w / 2) + "," + (p[1] - 26) + ")" }, nodes);
        el("rect", { width: w, height: 52 }, g);
        var t = el("text", { x: 12, y: 22 }, g); t.textContent = Vela.label(d.id);
        var r = el("text", { x: 12, y: 40, class: "role" }, g); r.textContent = d.role === "station" ? "Pi" : (ROLE[d.role] || d.role) + " · " + d.ip;
        var b = el("text", { x: w - 10, y: 40, "text-anchor": "end", class: "badge" }, g);
        var tag = el("text", { x: w / 2, y: -10, "text-anchor": "middle", class: "red-tag" }, g);
        refs[d.id] = { g: g, badge: b, tag: tag, worst: 0, open: 0, timer: null };
        return g;
      }
      topo.devices.forEach(function (d) { node(d, 210); });
      topo.stations.forEach(function (s) {
        node(s, 144);
        var p = pos[s.id], sb = el("g", { class: "sandbox", transform: "translate(" + (p[0] - 60) + "," + (p[1] + 40) + ")" }, nodes);
        el("rect", { width: 120, height: 24, rx: 4 }, sb);
        var t1 = el("text", { x: 60, y: 16, "text-anchor": "middle" }, sb); t1.textContent = "sandbox";
        var tt = el("title", {}, sb); tt.textContent = s.id + " sandbox " + s.sandbox + " (no route out)";
        var nt = el("title", {}, refs[s.id].g); nt.textContent = s.id + " · " + s.ip;
      });
      var legend = document.createElement("div");
      legend.className = "legend";
      legend.innerHTML = '<span><span class="sev sev-1">LOW</span><span class="sev sev-2">MED</span><span class="sev sev-3">HIGH</span><span class="sev sev-4">CRIT</span> worst alert on a station (last 12 s)</span>' +
        '<span><span class="sandbox-key"></span> sandbox: practice network with no route out</span>' +
        '<span><span class="red-key">◎ RED active</span> an attack step is running there</span>';
      body.appendChild(legend);
      feed.on("story", function (st) {
        Object.keys(refs).forEach(function (id) { refs[id].tag.textContent = st.station === id ? "◎ RED ACTIVE · " + st.label.toUpperCase() : ""; });
      });

      feed.on("alert", function (a) {
        var r = refs[a.vela.station]; if (!r) return;
        var sev = a.event.severity;
        r.open += 1;
        r.worst = Math.max(r.worst, sev);
        r.g.setAttribute("class", "node hit hit-" + r.worst);
        r.badge.textContent = r.open + " · " + SEV[r.worst];
        r.badge.setAttribute("fill", getComputedStyle(document.documentElement).getPropertyValue(["", "--sev-low", "--sev-med", "--sev-high", "--sev-crit"][r.worst]));
        clearTimeout(r.timer);
        r.timer = setTimeout(function () { r.worst = 0; r.open = 0; r.g.setAttribute("class", "node"); r.badge.textContent = ""; }, 12000);
      });
      head.querySelector(".count").textContent = topo.stations.length + (topo.stations.length === 1 ? " station" : " stations");
    }
  };
})();
