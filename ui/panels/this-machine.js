/* Panel: this machine (ANIMUS). The watched computer at a glance, plus what changed on it.
   Facts come from vela-host through vela-store (/api/host and the "host" stream event);
   changes are the osquery.* records (new rows are alerts, removed rows are events). */
(function () {
  "use strict";
  var Vela = window.Vela;
  var LABEL = { startup_items: "Startup item", services: "Service", scheduled_tasks: "Scheduled task",
    users: "User account", listening_ports: "Listening port", watched_files: "Watched file" };
  var ACT = { added: "+ NEW", removed: "− GONE", changed: "≠ CHANGED", read: "◉ READ" };

  function esc(s) { return String(s == null ? "" : s).replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }
  function uptime(sec) {
    sec = +sec || 0;
    var d = Math.floor(sec / 86400), h = Math.floor(sec % 86400 / 3600), m = Math.floor(sec % 3600 / 60);
    return (d ? d + " d " : "") + (d || h ? h + " h " : "") + m + " min";
  }
  function gb(bytes) { return bytes ? (bytes / 1073741824).toFixed(1) + " GB" : "n/a"; }
  function when(iso, pad) { var t = new Date(iso); return [t.getHours(), t.getMinutes(), t.getSeconds()].map(pad).join(":"); }

  Vela.panels["this-machine"] = {
    title: "This machine",
    caption: "The one computer Animus watches: its system facts, and every startup item, service, scheduled task, account or listening port that appeared or disappeared since the baseline. Files on its watch list show here too, when someone reads or changes them.",
    mount: function (body, feed, head) {
      body.classList.add("machine");
      body.innerHTML = '<div class="mc-facts"><p class="dim">Waiting for the host sensor (vela-host)…</p></div>' +
        '<h4 class="mc-h">What changed</h4><ul class="mc-changes"><li class="dim">No changes since the baseline yet.</li></ul>';
      var factsEl = body.querySelector(".mc-facts"), list = body.querySelector(".mc-changes");
      var changes = [], seen = {}, facts = null, health = null;

      function drawFacts(f) {
        if (f) facts = f; f = facts;
        if (!f) return;
        var h = health || {};
        var os = f.os || {}, sys = f.system || {}, disk = f.disk || {};
        var free = disk.total_gb ? Math.round(100 * disk.free_gb / disk.total_gb) : null;
        factsEl.innerHTML = '<dl class="mc-grid">' +
          "<dt>SYSTEM</dt><dd>" + esc((os.name || "") + " " + (os.version || "")) + "</dd>" +
          "<dt>PROCESSOR</dt><dd>" + esc(sys.cpu_brand || "n/a") + "</dd>" +
          "<dt>MEMORY</dt><dd>" + gb(+sys.physical_memory) + "</dd>" +
          "<dt>UP FOR</dt><dd>" + uptime((f.uptime || {}).total_seconds) + "</dd>" +
          "<dt>PROCESSES</dt><dd>" + esc((f.processes || {}).count || "n/a") + "</dd>" +
          (h.cpu != null ? "<dt>CPU</dt><dd>" + '<span class="meter' + (h.cpu >= 85 ? " warn" : "") + '"><span style="width:' + h.cpu + '%"></span></span>' + h.cpu + "%</dd>" +
            "<dt>MEMORY USED</dt><dd>" + esc(h.ram_gb) + " of " + esc(h.ram_total_gb) + " GB</dd>" +
            (h.temp_c != null ? "<dt>TEMPERATURE</dt><dd>" + h.temp_c + " °C" + (h.temp_c >= 70 ? " · WARM" : "") + "</dd>" : "") : "") +
          "<dt>DISK FREE</dt><dd>" + (free == null ? "n/a" : '<span class="meter' + (free < 10 ? " warn" : "") + '"><span style="width:' + (100 - free) + '%"></span></span>' +
            esc(disk.free_gb) + " of " + esc(disk.total_gb) + " GB") + "</dd>" +
          "</dl>" + (feed.name === "live" ? '<div class="mc-actions"><button type="button" class="mc-check" title="Ask osquery now instead of waiting for the next minute">Check now</button>' +
            '<a class="cov-dl" href="api/host/report" target="_blank" rel="noopener">Host report</a></div>' : "");
      }
      function drawChanges() {
        if (!changes.length) return;
        list.innerHTML = changes.slice(0, 60).map(function (e) {
          var q = (e.osquery || {}).question || e.event.dataset.replace("osquery.", "");
          var act = ACT[e.event.action] ? e.event.action : "removed";
          return '<li class="' + act + '"><span class="mc-act">' + ACT[act] + "</span>" +
            '<span class="mc-what"><b>' + esc(LABEL[q] || q) + "</b> " + esc((e.message || "").replace(/^(New|Removed|Watched) [^:]*: /, "")) + "</span>" +
            '<span class="when">' + when(e["@timestamp"], feed.pad) + "</span></li>";
        }).join("");
        head.querySelector(".count").textContent = changes.length + " change" + (changes.length === 1 ? "" : "s");
      }
      function addChange(e) {
        if (!e || !e.event || String(e.event.dataset || "").indexOf("osquery.") !== 0 || seen[e.event.id]) return;
        seen[e.event.id] = true;
        changes.push(e);
        changes.sort(function (a, b) { return a["@timestamp"] < b["@timestamp"] ? 1 : -1; });
        drawChanges();
      }

      factsEl.addEventListener("click", function (e) {
        var b = e.target.closest(".mc-check"); if (!b) return;
        b.disabled = true; b.textContent = "Checking…";
        fetch("api/host/check", { method: "POST" }).catch(function () {});
        setTimeout(function () { b.disabled = false; b.textContent = "Check now"; }, 8000);
      });
      feed.on("host", function (m) { if (m && m.host) drawFacts(m.host); });
      feed.on("health", function (list) {   // vela-store's own CPU, memory and temperature (Linux; not on Windows)
        var mine = (list || []).filter(function (x) { return x.sensor === feed.sensor; })[0];
        if (mine) { health = mine; drawFacts(null); }
      });
      feed.on("alert", addChange);
      if (feed.name === "live") {
        fetch("api/host").then(function (r) { return r.json(); }).then(function (d) {
          var k = Object.keys(d.machines || {}); if (k.length) drawFacts(d.machines[k[0]]);
        }).catch(function () {});
        var poll = function () {   // removed rows are plain events, so read them from the store
          fetch("api/events?kind=event&limit=300").then(function (r) { return r.json(); }).then(function (l) { l.forEach(addChange); }).catch(function () {});
        };
        poll(); setInterval(poll, 15000);
      }
    }
  };
})();
