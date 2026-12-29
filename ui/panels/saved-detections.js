/* Panel: saved detections. A search the team keeps: it raises an alert when a new event matches.
   Also the form other panels use to save one, and the anomaly threshold in the Event rate panel. */
(function () {
  "use strict";
  var Vela = window.Vela, D = Vela.desk, esc = D.esc;
  var SEV = { 1: "LOW", 2: "MED", 3: "HIGH", 4: "CRIT" };
  var DEMO = { detections: [
    { id: 1, name: "VELA Event rate: one address opening many connections", query: "is:connection", per_minute: 100, severity: 2, enabled: false, builtin: true, alerts: 0 },
    { id: 2, name: "SQL injection in the store", query: "union select|%27", per_minute: 0, severity: 3, technique: "T1190", enabled: true, alerts: 4, analyst: "analyst 1" }] };
  Vela.detections = function (feed) {
    var b = D.box("api/detections", "detections", feed, 20000);
    if (!D.live && !b.state) b.state = DEMO;
    return b;
  };

  /* The form: name, search, every match or over a limit, severity, technique. done(saved) closes it. */
  Vela.detectionForm = function (el, box, d, done) {
    el.innerHTML = '<form class="sd-form"><label>Name<input name="name" maxlength="80" required placeholder="SQL injection in the store"></label>' +
      '<label>Search<input name="query" maxlength="400" required placeholder="path:%27"></label>' +
      '<div class="cf-bar"><label>Alert <select name="when"><option value="0">on every match</option><option value="1">when one address goes over a limit</option></select></label>' +
      '<label class="sd-limit">Limit <input type="number" name="per_minute" min="1" max="100000"> a minute</label>' +
      '<label>Severity <select name="severity">' + [1, 2, 3, 4].map(function (s) { return '<option value="' + s + '">' + SEV[s] + "</option>"; }).join("") + "</select></label>" +
      '<label>ATT&amp;CK (optional) <input name="technique" class="sd-tech" maxlength="9" placeholder="T1190"></label></div>' +
      '<div class="cf-bar"><button type="submit">Save detection</button><button type="button" data-act="cancel">Cancel</button><span class="cf-say" role="status"></span></div></form>';
    var f = el.querySelector("form"), say = el.querySelector(".cf-say"), g = f.elements;
    g.namedItem("name").value = d.name || ""; g.namedItem("query").value = d.query || ""; g.namedItem("severity").value = d.severity || 2; g.namedItem("technique").value = d.technique || "";
    g.namedItem("when").value = d.per_minute ? "1" : "0"; g.namedItem("per_minute").value = d.per_minute || 20;
    function limit() { f.querySelector(".sd-limit").hidden = g.namedItem("when").value === "0"; }
    limit(); g.namedItem("when").addEventListener("change", limit);
    f.addEventListener("submit", function (e) {
      e.preventDefault();
      box.post({ id: d.id, name: g.namedItem("name").value, query: g.namedItem("query").value, severity: +g.namedItem("severity").value, technique: g.namedItem("technique").value,
        per_minute: g.namedItem("when").value === "1" ? +g.namedItem("per_minute").value : 0 })
        .then(function () { el.innerHTML = ""; done(true); }, function (x) { say.textContent = D.words(x); say.className = "cf-say bad"; });
    });
    f.querySelector("[data-act=cancel]").addEventListener("click", function () { el.innerHTML = ""; done(false); });
    g.namedItem(d.name ? "query" : "name").focus();
  };

  /* What a search found, in words: total, span, addresses. */
  Vela.searchSummary = function (r) {
    return "<p><b>" + D.count(r.total, "event") + (r.total === 1 ? " matches" : " match") + "</b> of " + r.stored + " stored" + (r.complete ? "." : ". The search ran out of time after the newest " + r.looked + ": add a word to make it faster.") +
      (r.total ? "<br>First " + esc(D.stamp(r.first)) + ", last " + esc(D.stamp(r.last)) + "." : "") + "</p>" +
      (r.total ? '<p class="es-who"><span class="dim">' + D.count(r.address_count, "address").replace("addresss", "addresses") + ":</span> " +
        r.addresses.map(function (a) { return '<button type="button" data-add="from:' + esc(a.ip) + '" title="Add this address to the search"><span class="ip">' + esc(a.ip) + "</span> × " + a.count + "</button>"; }).join(" ") +
        (r.address_count > r.addresses.length ? ' <span class="dim">and ' + (r.address_count - r.addresses.length) + " more</span>" : "") + "</p>" : "");
  };

  Vela.panels["saved-detections"] = {
    title: "Saved detections",
    caption: "Searches your team turned into detections. Each one raises an alert when a new event matches. Test one against the stored events first and count the false positives.",
    mount: function (body, feed, head) {
      body.classList.add("ctf", "sd");
      var box = Vela.detections(feed), can = Vela.can("analyst"), ran = {}, editing = false;
      body.innerHTML = '<div class="cf-bar">' + (can ? '<button type="button" data-act="new">New detection</button>' : "") + '<span class="cf-say" role="status"></span></div><div class="sd-edit"></div><div class="sd-list"></div>';
      var list = body.querySelector(".sd-list"), edit = body.querySelector(".sd-edit"), say = body.querySelector(".cf-say");
      function speak(t, bad) { say.textContent = t || ""; say.className = "cf-say" + (bad ? " bad" : ""); }
      function draw() {
        if (box.trouble) speak(box.trouble, true); else if (say.classList.contains("bad") && box.state && !editing) speak("");
        if (!box.state || D.busy(list)) return;
        var all = box.state.detections;
        head.querySelector(".count").textContent = all.filter(function (d) { return d.enabled; }).length + " on";
        list.innerHTML = all.map(function (d) {
          return '<div class="sd-row' + (d.enabled ? "" : " off") + '" data-id="' + d.id + '"><div class="sd-top"><span class="sev sev-' + d.severity + '">' + SEV[d.severity] + "</span><b>" + esc(d.name) + "</b>" +
            '<button class="switch" role="switch" data-act="toggle" aria-label="' + esc(d.name) + '" aria-checked="' + !!d.enabled + '"' + (can ? "" : " disabled") + "></button></div>" +
            '<div class="dim"><code>' + esc(d.query) + "</code> · " + (d.per_minute ? "over " + d.per_minute + " a minute from one address" : "every match") + (d.technique ? " · " + esc(d.technique) : "") + " · " + D.count(d.alerts || 0, "alert") +
            (d.analyst ? " · by " + esc(d.analyst) : "") + "</div>" +
            '<div class="cf-bar"><button type="button" data-act="run">Test on stored events</button>' + (can ? '' + (d.builtin ? '<span class="dim">Set its limit in the Event rate panel.</span>' : '<button type="button" data-act="edit">Change</button><button type="button" data-act="delete" data-sure="Yes, delete it">Delete</button>') : "") + "</div>" +
            (ran[d.id] ? '<div class="sd-ran">' + ran[d.id] + "</div>" : "") + "</div>";
        }).join("");
      }
      function form(d) { editing = true; speak(""); Vela.detectionForm(edit, box, d, function (saved) { editing = false; if (saved) speak("Saved. It watches new events from now on."); draw(); }); }
      body.addEventListener("click", function (e) {
        var b = e.target.closest("[data-act]"); if (!b || b.disabled || b.closest(".sd-form")) return;
        if (b.dataset.act === "new") return form({});
        var row = b.closest(".sd-row"); if (!row || !D.sure(b)) return;
        var id = +row.dataset.id, d = box.state.detections.filter(function (x) { return x.id === id; })[0]; if (!d) return;
        b.classList.remove("sure");
        if (b.dataset.act === "edit") return form(d);
        if (b.dataset.act === "toggle") box.post({ id: id, enabled: !d.enabled }).then(function () { speak(d.enabled ? "Off." : "On. It watches new events from now on."); }, function (x) { speak(D.words(x), true); });
        if (b.dataset.act === "delete") box.post({ do: "delete", id: id }).then(function () { speak("Deleted."); }, function (x) { speak(D.words(x), true); });
        if (b.dataset.act === "run") {
          if (!D.live) return speak("This is a demo: there are no stored events to search.");
          ran[id] = '<p class="dim">Searching…</p>'; draw();
          D.get("api/search?q=" + encodeURIComponent(d.query)).then(function (r) { ran[id] = Vela.searchSummary(r).replace(/<button[^>]*>/g, "<span>").replace(/<\/button>/g, "</span>"); }, function (x) { ran[id] = "<p>" + esc(D.words(x)) + "</p>"; }).then(draw);
        }
      });
      feed.on("alert", function (a) { if (a.event.dataset === "vela.detection" && Date.now() - new Date(a["@timestamp"]) < 60000) box.load(); });   // its alert count went up
      box.watch(draw);
    }
  };
})();
