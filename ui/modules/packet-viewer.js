/* Module: packet viewer (Instruo). Open a capture on the station, read it packet by
   packet: summary list, decoded layers, and the raw bytes. TEST captures are the
   synthetic scenario pcaps; keep one to use it in class after replay clears it. */
(function () {
  "use strict";
  var Vela = window.Vela;
  function esc(s) { return String(s == null ? "" : s).replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }
  function kb(n) { return n < 1024 ? n + " B" : (n / 1024).toFixed(1) + " KB"; }

  Vela.modules["packet-viewer"] = {
    title: "Packet viewer",
    caption: "Open a capture and read it packet by packet: what each layer says, down to the bytes. The same idea as Wireshark, built into the station.",
    mount: function (body, feed, head) {
      body.classList.add("pcapv");
      if (!window.VELA_CONFIG) {
        body.innerHTML = '<p class="dim">The packet viewer reads captures on a station. Open this page from a station (http://sen-N1:8040) to use it. ' +
          'For files on your own computer, use <a href="https://www.wireshark.org/" target="_blank" rel="noopener">Wireshark</a>.</p>';
        head.querySelector(".count").textContent = "needs a station";
        return;
      }
      body.innerHTML = '<div class="pv-tools"><select aria-label="Capture"></select><button type="button" data-act="refresh">↻</button>' +
        '<button type="button" data-act="keep" title="Copy to the kept folder so replay does not clear it">Keep</button>' +
        '<input type="search" placeholder="Filter: an address, a protocol (DNS, HTTP), or words in the info" aria-label="Filter packets"></div>' +
        '<div class="pv-split"><div class="pv-list"><table><thead><tr><th>#</th><th>Time</th><th>Source</th><th>Destination</th><th>Proto</th><th>Len</th><th>Info</th></tr></thead><tbody></tbody></table></div>' +
        '<div class="pv-detail"><p class="dim">Pick a packet to see its layers and bytes.</p></div></div>';
      var sel = body.querySelector("select"), tbody = body.querySelector("tbody"), det = body.querySelector(".pv-detail"), filt = body.querySelector("input");
      var rows = [], current = null, t0 = 0;

      function list() {
        fetch("api/pcaps").then(function (r) { return r.json(); }).then(function (j) {
          var keep = sel.value;
          sel.innerHTML = (j.files || []).map(function (f) {
            var v = f.folder + "/" + f.name;
            return '<option value="' + esc(v) + '">' + (f.folder === "kept" ? "★ " : "") + esc(f.name) + " · " + kb(f.bytes) + "</option>";
          }).join("") || "<option value=\"\">No captures yet</option>";
          if (keep && [].some.call(sel.options, function (o) { return o.value === keep; })) sel.value = keep;
          head.querySelector(".count").textContent = (j.files || []).length + " captures";
          if (!current && sel.value) open(sel.value);
        }).catch(function () {});
      }
      function render() {
        var f = filt.value.trim().toLowerCase();
        tbody.innerHTML = rows.filter(function (r) { return !f || (r.src + " " + r.dst + " " + r.proto + " " + r.info).toLowerCase().indexOf(f) >= 0; })
          .map(function (r) {
            return '<tr data-n="' + r.n + '" class="p-' + r.proto.toLowerCase() + '"><td>' + r.n + "</td><td>" + (r.t - t0).toFixed(3) + "</td><td>" + esc(r.src) + "</td><td>" + esc(r.dst) +
              "</td><td>" + esc(r.proto) + "</td><td>" + r.length + "</td><td>" + esc(r.info) + "</td></tr>";
          }).join("");
      }
      function open(v) {
        current = v; det.innerHTML = '<p class="dim">Pick a packet to see its layers and bytes.</p>';
        fetch("api/pcaps/" + v).then(function (r) { return r.json(); }).then(function (j) {
          if (j.error) { tbody.innerHTML = '<tr><td colspan="7">' + esc(j.error) + "</td></tr>"; return; }
          rows = j.packets || []; t0 = rows.length ? rows[0].t : 0; render();
        });
      }
      function show(n) {
        fetch("api/pcaps/" + current + "/" + n).then(function (r) { return r.json(); }).then(function (p) {
          det.innerHTML = "<h4>Packet " + p.n + " · " + p.length + " bytes</h4>" + p.layers.map(function (l) {
            return '<details open><summary>' + esc(l.layer) + "</summary><dl>" + Object.keys(l.fields).map(function (k) {
              return "<dt>" + esc(k) + "</dt><dd>" + esc(l.fields[k]) + "</dd>"; }).join("") + "</dl></details>";
          }).join("") + "<h4>Bytes</h4><pre>" + esc(p.hex) + "</pre>";
        });
      }
      sel.addEventListener("change", function () { if (sel.value) open(sel.value); });
      filt.addEventListener("input", render);
      tbody.addEventListener("click", function (e) {
        var tr = e.target.closest("tr[data-n]"); if (!tr) return;
        [].forEach.call(tbody.querySelectorAll(".on"), function (x) { x.classList.remove("on"); });
        tr.classList.add("on"); show(+tr.dataset.n);
      });
      body.addEventListener("click", function (e) {
        var b = e.target.closest("button"); if (!b) return;
        if (b.dataset.act === "refresh") list();
        if (b.dataset.act === "keep" && current && current.indexOf("inbox/") === 0) {
          fetch("api/pcaps/keep", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ name: current.slice(6) }) })
            .then(function () { b.textContent = "Kept ✓"; setTimeout(function () { b.textContent = "Keep"; }, 2000); list(); });
        }
      });
      list();
    }
  };
})();
