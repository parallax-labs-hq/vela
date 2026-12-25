/* Panel: hardware check. Each device's latest vela-hardware report: what is wrong and how to fix it, worst first. */
(function () {
  "use strict";
  var Vela = window.Vela, OLD = 2 * 86400;
  var WORD = { ok: "PASS", warn: "WARN", fail: "FAIL" }, ORDER = { fail: 0, warn: 1, ok: 2 };
  function esc(s) { return String(s == null ? "" : s).replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }
  function ago(sec) {
    var h = Math.floor(sec / 3600), d = Math.floor(h / 24);
    return d >= 2 ? d + " days ago" : h >= 1 ? h + " h ago" : "just now";
  }

  Vela.panels["hardware-check"] = {
    title: "Hardware check",
    caption: "Drives, memory, temperature, free space and network ports of each device. Every device checks itself once a day and at every start.",
    mount: function (body, feed, head) {
      var devices = [];
      body.classList.add("hw");
      function draw() {
        if (!devices.length) {
          body.innerHTML = '<p class="dim">No device has sent a check yet. Run <b>sudo vela-hardware</b> on one while it is on the lab network.</p>';
          return;
        }
        var now = Date.now() / 1000;
        devices.sort(function (a, b) { return ORDER[a.result] - ORDER[b.result] || (a.device < b.device ? -1 : 1); });
        body.innerHTML = devices.map(function (d) {
          var bad = d.items.filter(function (i) { return i.level !== "ok"; }), old = now - d.checked > OLD;
          return '<div class="hw-dev"><div class="hw-line"><b>' + esc(Vela.label(d.device)) + '</b><span class="hw-state ' + d.result + '">' + WORD[d.result] + "</span>" +
            '<span class="dim">' + (old ? "OLD: last checked " : "checked ") + ago(now - d.checked) + "</span></div>" +
            bad.map(function (i) {
              return '<p class="hw-item"><b>' + esc(i.area) + ":</b> " + esc(i.what) + "." + (i.fix ? ' <span class="hw-fix">' + esc(i.fix) + (/sudo /.test(i.fix) ? "" : ".") + "</span>" : "") + "</p>";
            }).join("") +
            '<details><summary>' + (d.items.length - bad.length) + " healthy</summary>" + d.items.filter(function (i) { return i.level === "ok"; }).map(function (i) {
              return '<p class="hw-item dim">' + esc(i.area) + ": " + esc(i.what) + "</p>";
            }).join("") + "</details></div>";
        }).join("");
        var n = devices.filter(function (d) { return d.result !== "ok"; }).length;
        head.querySelector(".count").textContent = n ? n + " need" + (n === 1 ? "s" : "") + " a look" : devices.length + " healthy";
      }
      feed.on("hardware", function (list) { devices = list.slice(); draw(); });
      draw();
      setInterval(function () { if (!body.querySelector("details[open]")) draw(); }, 600000);
    }
  };
})();
