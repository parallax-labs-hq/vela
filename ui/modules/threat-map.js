/* Module: threat map. Simulated attacks fly from source to target across a dot-matrix world. */
(function () {
  "use strict";
  var Vela = window.Vela;
  var SEV = { 1: "LOW", 2: "MED", 3: "HIGH", 4: "CRIT" };
  var LIFE = 2600;

  Vela.modules["threat-map"] = {
    title: "Threat map",
    caption: "Pretend attacks from around the world flying to two fictional companies. Line color is the alert level.",
    mount: function (body, feed, head) {
      body.classList.add("threatmap");
      body.innerHTML = '<div class="fig"><canvas aria-label="World threat map, simulated"></canvas></div>' +
        '<div class="tm-side"><div class="tm-legend"><span class="sev sev-1">LOW</span><span class="sev sev-2">MED</span><span class="sev sev-3">HIGH</span><span class="sev sev-4">CRIT</span></div>' +
        '<div class="tm-counts"></div><ul class="tm-feed"></ul></div>';
      var canvas = body.querySelector("canvas"), feedEl = body.querySelector(".tm-feed"), countsEl = body.querySelector(".tm-counts");
      var css = getComputedStyle(document.documentElement);
      var COL = { 1: css.getPropertyValue("--sev-low").trim(), 2: css.getPropertyValue("--sev-med").trim(), 3: css.getPropertyValue("--sev-high").trim(), 4: css.getPropertyValue("--sev-crit").trim() };
      var dots = Vela.worldDots, rowsBits = dots.rows.map(function (hex) {
        var bits = []; for (var i = 0; i < hex.length; i++) { var v = parseInt(hex[i], 16); for (var k = 3; k >= 0; k--) bits.push((v >> k) & 1); } return bits;
      });
      var latSpan = dots.top + 58, active = [], counts = {}, total = 0, base = null, geo = null;

      function layout() {
        var w = canvas.clientWidth, h = canvas.clientHeight, ar = 360 / latSpan;
        var mw = Math.min(w, h * ar), mh = mw / ar;
        geo = { w: w, h: h, x0: (w - mw) / 2, y0: (h - mh) / 2, mw: mw, mh: mh };
        // Pre-render the dot map once per size.
        var dpr = window.devicePixelRatio || 1;
        base = document.createElement("canvas"); base.width = w * dpr; base.height = h * dpr;
        var b = base.getContext("2d"); b.scale(dpr, dpr);
        var cell = mw / dots.cols, r = Math.max(1, cell * 0.36);
        b.fillStyle = "#4b5088";
        rowsBits.forEach(function (bits, ri) {
          var y = geo.y0 + (ri + 0.5) * (mh / rowsBits.length);
          bits.forEach(function (on, ci) { if (on) { b.beginPath(); b.arc(geo.x0 + (ci + 0.5) * cell, y, r, 0, 6.283); b.fill(); } });
        });
      }
      function proj(lat, lon) { return [geo.x0 + (lon + 180) / 360 * geo.mw, geo.y0 + (dots.top - lat) / latSpan * geo.mh]; }

      function frame() {
        requestAnimationFrame(frame);
      if (feed.name === "live") {
        var note = document.createElement("div");
        note.className = "tm-note";
        note.textContent = "No internet threat feed here: Vela only watches the lab network. This map runs in the simulated demo.";
        body.querySelector(".fig").appendChild(note);
      }
        if (!canvas.isConnected) return;
        var w = canvas.clientWidth, h = canvas.clientHeight; if (!w || !h) return;
        if (!geo || geo.w !== w || geo.h !== h) layout();
        var dpr = window.devicePixelRatio || 1;
        if (canvas.width !== w * dpr) { canvas.width = w * dpr; canvas.height = h * dpr; }
        var c = canvas.getContext("2d"); c.setTransform(1, 0, 0, 1, 0, 0); c.clearRect(0, 0, canvas.width, canvas.height);
        c.drawImage(base, 0, 0); c.setTransform(dpr, 0, 0, dpr, 0, 0);
        var now = Date.now();
        active = active.filter(function (a) { return now - a.t0 < LIFE + 900; });
        // Targets
        var seen = {};
        active.forEach(function (a) { seen[a.dst.note] = a.dst; });
        Object.keys(seen).forEach(function (k) {
          var p = proj(seen[k].lat, seen[k].lon);
          c.fillStyle = "#22d3ee"; c.beginPath(); c.arc(p[0], p[1], 3.5, 0, 6.283); c.fill();
        });
        active.forEach(function (a) {
          var s = proj(a.src.lat, a.src.lon), d = proj(a.dst.lat, a.dst.lon);
          var dist = Math.hypot(d[0] - s[0], d[1] - s[1]), cx = (s[0] + d[0]) / 2, cy = (s[1] + d[1]) / 2 - dist * 0.32;
          var t = Math.min(1, (now - a.t0) / LIFE), tail = Math.max(0, t - 0.35), col = COL[a.severity];
          function pt(u) { var m = 1 - u; return [m * m * s[0] + 2 * m * u * cx + u * u * d[0], m * m * s[1] + 2 * m * u * cy + u * u * d[1]]; }
          c.strokeStyle = col; c.lineWidth = 2; c.lineCap = "round"; c.globalAlpha = 0.9;
          c.beginPath(); var p0 = pt(tail); c.moveTo(p0[0], p0[1]);
          for (var u = tail; u <= t; u += 0.02) { var q = pt(u); c.lineTo(q[0], q[1]); }
          var hd = pt(t); c.lineTo(hd[0], hd[1]); c.stroke();
          c.globalAlpha = 1; c.fillStyle = col; c.beginPath(); c.arc(s[0], s[1], 2.5, 0, 6.283); c.fill();
          if (t < 1) { c.beginPath(); c.arc(hd[0], hd[1], 3, 0, 6.283); c.fill(); }
          else { var k = (now - a.t0 - LIFE) / 900; c.globalAlpha = 1 - k; c.lineWidth = 1.5; c.beginPath(); c.arc(d[0], d[1], 4 + k * 16, 0, 6.283); c.stroke(); c.globalAlpha = 1; }
        });
        // Target labels
        c.font = "12px system-ui, sans-serif"; c.fillStyle = "#e6e7f2";
        Object.keys(seen).forEach(function (k) {
          var t = seen[k], p = proj(t.lat, t.lon), tw = c.measureText(t.label).width;
          var x = t.side === "left" ? p[0] - tw - 8 : t.side === "below" ? p[0] - tw / 2 : p[0] + 8, y = t.side === "below" ? p[1] + 18 : p[1] + 4;
          c.fillStyle = "rgba(15,16,32,0.75)"; c.fillRect(x - 3, y - 11, tw + 6, 15); c.fillStyle = "#e6e7f2"; c.fillText(t.label, x, y);
        });
      }
      requestAnimationFrame(frame);

      function esc(x) { return String(x).replace(/[&<>"]/g, function (ch) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[ch]; }); }
      feed.on("threat", function (a) {
        a.t0 = Date.now(); active.push(a); if (active.length > 60) active.shift();
        total += 1; counts[a.type] = (counts[a.type] || 0) + 1;
        var li = document.createElement("li");
        li.innerHTML = '<span class="sev sev-' + a.severity + '">' + SEV[a.severity] + '</span><span><b>' + esc(a.type) + "</b> from " + esc(a.src.city) +
          ' <span class="ip">' + a.src.ip + "</span> → " + esc(a.dst.name) + "</span>";
        feedEl.insertBefore(li, feedEl.firstChild);
        while (feedEl.children.length > 14) feedEl.removeChild(feedEl.lastChild);
        countsEl.innerHTML = Object.keys(counts).sort(function (x, y) { return counts[y] - counts[x]; }).slice(0, 4)
          .map(function (k) { return "<div><span>" + esc(k) + "</span><b>" + counts[k] + "</b></div>"; }).join("");
        head.querySelector(".count").textContent = total + " attacks (simulated)";
      });
    }
  };
})();
