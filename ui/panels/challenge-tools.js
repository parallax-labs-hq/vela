/* Panels: Juice Shop and DVWA (ADR 0008), view only. What vela-instances on ep-10 last reported. */
(function () {
  "use strict";
  var Vela = window.Vela, QUIET = 70;   // seconds without a report (one comes every 20 s)
  var WORD = { up: "UP", starting: "STARTING", stopped: "STOPPED", quiet: "NO REPORT" }, LOOK = { up: "ok", starting: "warn", stopped: "off", quiet: "fail" };
  function esc(s) { return String(s == null ? "" : s).replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }
  function ago(sec) {
    var m = Math.floor(sec / 60), h = Math.floor(m / 60), d = Math.floor(h / 24);
    return d >= 1 ? d + (d === 1 ? " day ago" : " days ago") : h >= 1 ? h + " h ago" : m >= 1 ? m + " min ago" : "just now";
  }
  function title(name) { return name === "store" ? "Class store" : name === "dvwa" ? "DVWA" : name.replace("team-", "Team "); }

  /* Everything on the network that runs this tool: [{device, store, state, now, ...instance}] */
  function rows(devices, got, tool) {
    var out = [], since = (Date.now() - got) / 1000;
    devices.forEach(function (d) {
      var now = d.now + since, quiet = now - (d.received || d.now) > QUIET && Vela.feed.name === "live";
      d.instances.forEach(function (i) {
        if (i.tool === tool) out.push(Object.assign({}, i, { device: d.device, store: d.store, now: now, state: quiet ? "quiet" : i.state }));
      });
    });
    return out;
  }
  function state(r) { return '<span class="hw-state ' + LOOK[r.state] + '">' + WORD[r.state] + "</span>"; }

  function panel(tool, caption, empty, draw) {
    return {
      title: tool === "dvwa" ? "DVWA" : "Juice Shop", caption: caption,
      mount: function (body, feed, head) {
        var devices = [], got = Date.now();
        body.classList.add("hw", "ct");
        function show() {
          var list = rows(devices, got, tool), up = list.filter(function (r) { return r.state === "up"; }).length;
          body.innerHTML = list.length ? draw(list) : '<p class="dim">' + empty + "</p>";
          head.querySelector(".count").textContent = list.length ? up + " of " + list.length + " up" : "";
        }
        feed.on("instances", function (d) { devices = d; got = Date.now(); show(); });
        show();
        setInterval(show, 15000);
      }
    };
  }

  Vela.panels["juice-shop"] = panel("juice-shop",
    "The practice stores: which are running, and how far each team has got. View only: resets are typed on the device that runs them.",
    "No practice store has reported yet. On ep-10, <b>sudo vela-instances</b> lists the stores there.",
    function (list) {
      return list.map(function (r) {
        var known = typeof r.solved === "number", last = (r.recent || [])[0];
        return '<div class="hw-dev"><div class="hw-line"><b>' + title(r.name) + "</b>" + state(r) + '<span class="dim">' + esc(Vela.label(r.device)) + " port " + r.port + "</span></div>" +
          (known ? '<div class="ct-bar"><span class="ct-track" aria-hidden="true"><i style="width:' + Math.min(100, 100 * r.solved / Math.max(1, r.usable)) + '%"></i></span><span>' + r.solved + " of " + r.usable + " solved</span></div>" : "") +
          (known || r.reset ? '<p class="hw-item dim">' + [
            last ? "Last solved: " + esc(last.name) + ", " + ago(r.now - last.at) : known ? "Nothing solved yet" : "",
            r.reset ? "Reset " + ago(r.now - r.reset) : ""].filter(Boolean).join(" · ") + "</p>" : "") + "</div>";
      }).join("") +
        '<p class="ct-how">To give a team a clean store, type this on ' + esc(Vela.label(list[0].device)) + ". Its progress is saved first, and <b>undo</b> puts it back.</p>" +
        "<pre>sudo vela-instances reset team-1</pre>";
    });

  Vela.panels["dvwa"] = panel("dvwa",
    "The class's practice site for short web security exercises. It keeps no score, so this shows only whether it is running.",
    "No DVWA has reported yet. On ep-10, <b>sudo vela-instances</b> shows whether it is running.",
    function (list) {
      return list.map(function (r) {
        return '<div class="hw-dev"><div class="hw-line"><b>DVWA</b>' + state(r) + '<span class="dim">' + esc(Vela.label(r.device)) + " port " + r.port + "</span></div></div>";
      }).join("") + '<p class="ct-how">To clean it, open DVWA, go to <b>Setup / Reset DB</b> and select <b>Create / Reset Database</b>.</p>';
    });
})();
