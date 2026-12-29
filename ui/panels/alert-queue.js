/* Panel: alert queue. Compact on the wall; full on the analyst view with filters and event detail. */
(function () {
  "use strict";
  var Vela = window.Vela;
  var SEV = { 1: "LOW", 2: "MED", 3: "HIGH", 4: "CRIT" };

  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }
  function hhmmss(iso, pad) { var t = new Date(iso); return [t.getHours(), t.getMinutes(), t.getSeconds()].map(pad).join(":"); }

  Vela.panels["alert-queue"] = {
    title: "Alert queue",
    caption: "What the sensors flagged, newest first. Click an alert to see what happened in plain words, triage it, or open a case.",
    mount: function (body, feed, head, opts) {
      var compact = opts && opts.compact;
      body.classList.add("alerts");
      if (compact) body.classList.add("compact");
      body.innerHTML = (compact ? "" :
        '<div class="filters" role="group" aria-label="Filter by severity">' +
        '<button data-f="0" aria-pressed="true">ALL</button><button data-f="4" aria-pressed="false">CRIT</button>' +
        '<button data-f="3" aria-pressed="false">HIGH</button><button data-f="2" aria-pressed="false">MED</button>' +
        '<button data-f="1" aria-pressed="false">LOW</button>' +
        '<span class="sep"></span><button data-s="open" aria-pressed="true">OPEN</button><button data-s="resolved" aria-pressed="false">RESOLVED</button><button data-s="all" aria-pressed="false">EVERY STATE</button></div>') +
        (compact ? '<div class="list"><ul></ul></div>' : '<div class="split"><div class="list"><ul role="listbox"></ul></div><div class="detail"><p class="dim">Select an alert to see what happened.</p></div></div>');
      var ul = body.querySelector("ul"), detail = body.querySelector(".detail");
      var alerts = [], filter = 0, stateFilter = "open", selected = null, seen = {};
      var blue = Vela.blue;
      function tri(a) { return blue ? blue.triageOf(a) : { state: "new" }; }
      function stateOk(a) {
        var st = tri(a).state;
        return stateFilter === "all" || (stateFilter === "resolved" ? st === "resolved" : st !== "resolved");
      }

      function where(a) {   // network alerts: from -> to; ANIMUS host alerts: the change itself
        if (!a.source || !a.source.ip) return esc(a.message || (a.host && a.host.name) || "");
        var to = a.destination && a.destination.ip ? esc(a.destination.ip) + (a.destination.port != null ? ":" + esc(a.destination.port) : "") : "";
        return '<span class="ip">' + esc(a.source.ip) + "</span>" + (to ? ' → <span class="ip">' + to + "</span>" : "");
      }
      function render() {
        var shown = alerts.filter(function (a) { return (!filter || a.event.severity === filter) && (compact || stateOk(a)); }).slice(0, compact ? 7 : 150);
        ul.innerHTML = shown.map(function (a) {
          return '<li role="option" data-id="' + a.event.id + '" aria-selected="' + (a.event.id === selected) + '">' +
            '<span class="sev sev-' + a.event.severity + '">' + SEV[a.event.severity] + "</span>" +
            "<span><div>" + esc(a.rule.name) + '</div><div class="meta">' + Vela.label(a.vela.sensor) + " · " + where(a) + "</div></span>" +
            '<span class="when">' + (compact ? "" : '<span class="tri tri-' + tri(a).state + '">' + esc((blue ? blue.STATES[tri(a).state] : "") || "") + "</span> ") + hhmmss(a["@timestamp"], feed.pad) + "</span></li>";
        }).join("");
        var open = alerts.filter(function (a) { return tri(a).state !== "resolved"; }).length;
        head.querySelector(".count").textContent = open + " open";
      }

      function show(a) {
        if (!detail) return;
        selected = a.event.id;
        var tech = a.threat ? '<button type="button" class="tech" data-lookup="' + esc(a.threat.technique.id) + '" title="Look up in Lookups">' + esc(a.threat.technique.id) + "</button> · " + esc(a.threat.technique.name) : "none";
        detail.innerHTML = '<span class="sev sev-' + a.event.severity + '">' + SEV[a.event.severity] + "</span>" +
          "<h3>" + esc(a.rule.name) + "</h3>" + explainHtml(a) + triageHtml(a) +
          "<dl><dt>SENSOR</dt><dd>" + Vela.label(a.vela.sensor) + "</dd>" +
          (a.source && a.source.ip ? '<dt>FROM</dt><dd class="ip">' + esc(a.source.ip) + (a.source.port != null ? ":" + esc(a.source.port) : "") + "</dd>" +
            (a.destination && a.destination.ip ? '<dt>TO</dt><dd class="ip">' + esc(a.destination.ip) + (a.destination.port != null ? ":" + esc(a.destination.port) : "") + (a.destination.domain ? " (" + esc(a.destination.domain) + ")" : "") + "</dd>" : "") +
            (a.url && a.url.path ? "<dt>REQUEST</dt><dd>" + esc(a.url.path) + "</dd>" : "")
            : "<dt>CHANGE</dt><dd>" + esc(a.message || "") + "</dd>") +
          "<dt>ATT&amp;CK</dt><dd>" + tech + "</dd>" +
          "<dt>MODE</dt><dd>" + a.vela.mode + " · " + a.vela.source + "</dd></dl>" +
          "<details><summary>Raw event (JSON)</summary><pre>" + esc(JSON.stringify(a, null, 2)) + "</pre></details>";
        fillCases(detail.querySelector(".triage select"));
        render();
      }

      function explainHtml(a) {
        var x = blue ? blue.explain(a) : { what: a.message };
        return '<div class="explain"><p><b>What happened.</b> ' + esc(x.what || "") + "</p>" +
          (x.why ? "<p><b>Why it matters.</b> " + esc(x.why) + "</p>" : "") +
          (x.next && x.next.length ? "<p><b>Check next.</b></p><ul>" + x.next.map(function (n) { return "<li>" + esc(n) + "</li>"; }).join("") + "</ul>" : "") +
          "</div>";
      }
      function triageHtml(a) {
        if (!blue) return "";
        var t = tri(a), D = blue.DISPOSITIONS;
        return '<div class="triage" data-id="' + esc(a.event.id) + '">' +
          '<div class="tri-now">Triage: <span class="tri tri-' + t.state + '">' + esc(blue.STATES[t.state] || t.state) + "</span>" +
          (t.disposition ? " · " + esc(D[t.disposition] || t.disposition) : "") + (t.analyst ? " · " + esc(t.analyst) : "") + "</div>" +
          (!Vela.can("analyst") ? (t.note ? "<p>" + esc(t.note) + "</p>" : "") + "</div>" :
          '<div class="tri-btns"><button data-t="investigating">Investigate</button>' +
          '<button data-t="resolved" data-d="true_positive">Resolve: true positive</button>' +
          '<button data-t="resolved" data-d="false_positive">Resolve: false positive</button>' +
          '<button data-t="resolved" data-d="benign">Resolve: benign</button>' +
          '<button data-t="new">Reopen</button></div>' +
          '<textarea rows="2" placeholder="Analyst note (optional): what you checked and why">' + esc(t.note || "") + "</textarea>" +
          '<div class="tri-btns"><button data-c="new">+ New case from this alert</button><select aria-label="Add to case"><option value="">Add to case…</option></select></div></div>');
      }
      function fillCases(sel) {
        if (!blue || !sel) return;
        blue.cases().then(function (list) {
          sel.innerHTML = '<option value="">Add to case…</option>' + list.filter(function (c) { return c.status !== "closed"; })
            .map(function (c) { return '<option value="' + c.id + '">#' + c.id + " " + esc(c.title) + "</option>"; }).join("");
        }).catch(function () {});
      }
      if (detail) detail.addEventListener("click", function (e) {
        var lk = e.target.closest("[data-lookup]");
        if (lk && Vela.lookup) { Vela.lookup(lk.dataset.lookup); return; }
        var b = e.target.closest("button"), box = e.target.closest(".triage"); if (!b || !box || !blue) return;
        var id = box.dataset.id, note = box.querySelector("textarea").value;
        var a = alerts.find(function (x) { return x.event.id === id; });
        if (b.dataset.t) {
          blue.triage([id], b.dataset.t, b.dataset.d, note).then(function (r) {
            if (a && r[id]) { a.vela.triage = r[id]; show(a); }
          }).catch(function (err) { box.querySelector(".tri-now").textContent = "Triage failed: " + err.message; });
        } else if (b.dataset.c === "new" && a) {
          // Title starts as the rule name; rename it on the case board.
          blue.createCase(a.rule.name, [id], a.event.severity).then(function (c) {
            return blue.triage([id], "investigating", null, note);
          }).then(function (r) { if (r[id]) { a.vela.triage = r[id]; show(a); } });
        }
      });
      if (detail) detail.addEventListener("change", function (e) {
        var sel = e.target.closest("select"), box = e.target.closest(".triage"); if (!sel || !box || !sel.value) return;
        blue.addToCase(+sel.value, [box.dataset.id]).then(function () { sel.value = ""; sel.options[0].textContent = "Added ✓ · add to another case…"; });
      });
      if (blue) blue.on(function (kind, data) {
        if (kind !== "triage" || !data) return;
        alerts.forEach(function (a) { if (data[a.event.id]) a.vela.triage = data[a.event.id]; });
        var cur = alerts.find(function (x) { return x.event.id === selected; });
        if (cur && data[selected]) show(cur); else render();
      });

      ul.addEventListener("click", function (e) {
        var li = e.target.closest("li"); if (!li) return;
        var a = alerts.find(function (x) { return x.event.id === li.dataset.id; });
        if (a) show(a);
      });
      body.querySelectorAll(".filters button[data-f]").forEach(function (b) {
        b.addEventListener("click", function () {
          filter = +b.dataset.f;
          body.querySelectorAll(".filters button[data-f]").forEach(function (x) { x.setAttribute("aria-pressed", String(x === b)); });
          render();
        });
      });
      body.querySelectorAll(".filters button[data-s]").forEach(function (b) {
        b.addEventListener("click", function () {
          stateFilter = b.dataset.s;
          body.querySelectorAll(".filters button[data-s]").forEach(function (x) { x.setAttribute("aria-pressed", String(x === b)); });
          render();
        });
      });

      if (!compact) feed.on("show-alert", function (id) {   // the AI helper points at its evidence
        var a = alerts.find(function (x) { return x.event.id === id; }); if (!a) return;
        show(a); var li = ul.querySelector('[aria-selected="true"]'); if (li) li.scrollIntoView({ block: "nearest" });
      });
      feed.on("alert", function (a) {
        if (seen[a.event.id]) return; seen[a.event.id] = true;
        if (blue) blue.remember(a);
        alerts.unshift(a); if (alerts.length > 300) alerts.pop();
        if (detail && !selected) show(a); else render();
      });
    }
  };
})();
