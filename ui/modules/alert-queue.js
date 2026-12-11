/* Module: alert queue. Compact on the wall; full on the analyst view with filters and event detail. */
(function () {
  "use strict";
  var Vela = window.Vela;
  var SEV = { 1: "LOW", 2: "MED", 3: "HIGH", 4: "CRIT" };

  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }
  function hhmmss(iso, pad) { var t = new Date(iso); return [t.getHours(), t.getMinutes(), t.getSeconds()].map(pad).join(":"); }

  Vela.modules["alert-queue"] = {
    title: "Alert queue",
    caption: "What the sensors flagged, newest first. Click an alert to see what happened in plain words.",
    mount: function (body, feed, head, opts) {
      var compact = opts && opts.compact;
      body.classList.add("alerts");
      if (compact) body.classList.add("compact");
      body.innerHTML = (compact ? "" :
        '<div class="filters" role="group" aria-label="Filter by severity">' +
        '<button data-f="0" aria-pressed="true">ALL</button><button data-f="4" aria-pressed="false">CRIT</button>' +
        '<button data-f="3" aria-pressed="false">HIGH</button><button data-f="2" aria-pressed="false">MED</button>' +
        '<button data-f="1" aria-pressed="false">LOW</button></div>') +
        (compact ? '<div class="list"><ul></ul></div>' : '<div class="split"><div class="list"><ul role="listbox"></ul></div><div class="detail"><p class="dim">Select an alert to see what happened.</p></div></div>');
      var ul = body.querySelector("ul"), detail = body.querySelector(".detail");
      var alerts = [], filter = 0, selected = null, seen = {};

      function render() {
        var shown = alerts.filter(function (a) { return !filter || a.event.severity === filter; }).slice(0, compact ? 7 : 150);
        ul.innerHTML = shown.map(function (a) {
          return '<li role="option" data-id="' + a.event.id + '" aria-selected="' + (a.event.id === selected) + '">' +
            '<span class="sev sev-' + a.event.severity + '">' + SEV[a.event.severity] + "</span>" +
            "<span><div>" + esc(a.rule.name) + '</div><div class="meta">' + Vela.label(a.vela.station) + ' · <span class="ip">' + a.source.ip + "</span> → <span class=\"ip\">" + a.destination.ip + ":" + a.destination.port + "</span></div></span>" +
            '<span class="when">' + hhmmss(a["@timestamp"], feed.pad) + "</span></li>";
        }).join("");
        head.querySelector(".count").textContent = alerts.length + " open";
      }

      function show(a) {
        if (!detail) return;
        selected = a.event.id;
        var tech = a.threat ? a.threat.technique.id + " · " + esc(a.threat.technique.name) : "none";
        detail.innerHTML = '<span class="sev sev-' + a.event.severity + '">' + SEV[a.event.severity] + "</span>" +
          "<h3>" + esc(a.rule.name) + "</h3><p>" + esc(a.message) + "</p>" +
          "<dl><dt>STATION</dt><dd>" + Vela.label(a.vela.station) + "</dd>" +
          '<dt>FROM</dt><dd class="ip">' + a.source.ip + ":" + a.source.port + "</dd>" +
          '<dt>TO</dt><dd class="ip">' + a.destination.ip + ":" + a.destination.port + (a.destination.domain ? " (" + a.destination.domain + ")" : "") + "</dd>" +
          "<dt>ATT&amp;CK</dt><dd>" + tech + "</dd>" +
          "<dt>MODE</dt><dd>" + a.vela.mode + " · " + a.vela.source + "</dd></dl>" +
          "<pre>" + esc(JSON.stringify(a, null, 2)) + "</pre>";
        render();
      }

      ul.addEventListener("click", function (e) {
        var li = e.target.closest("li"); if (!li) return;
        var a = alerts.find(function (x) { return x.event.id === li.dataset.id; });
        if (a) show(a);
      });
      body.querySelectorAll(".filters button").forEach(function (b) {
        b.addEventListener("click", function () {
          filter = +b.dataset.f;
          body.querySelectorAll(".filters button").forEach(function (x) { x.setAttribute("aria-pressed", String(x === b)); });
          render();
        });
      });

      feed.on("alert", function (a) {
        if (seen[a.event.id]) return; seen[a.event.id] = true;
        alerts.unshift(a); if (alerts.length > 300) alerts.pop();
        if (detail && !selected) show(a); else render();
      });
    }
  };
})();
