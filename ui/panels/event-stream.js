/* Panel: event stream. A sample of raw connections the sensors see, newest on top,
   and a search through every stored event. A good search can be saved as a detection. */
(function () {
  "use strict";
  var Vela = window.Vela, D = Vela.desk, esc = D.esc;
  Vela.panels["event-stream"] = {
    title: "Event stream",
    caption: "A sample of raw connections the sensors log, newest on top. This is what alerts are found in. Search it to look through every stored event, and save a good search as a detection.",
    mount: function (body, feed, head) {
      body.classList.add("stream", "ctf");
      body.innerHTML = '<form class="cf-bar es-bar" role="search"><input type="search" name="q" maxlength="400" aria-label="Search the stored events" placeholder="Search: union select   path:%27   from:10.44.0.48   status>=400" autocomplete="off" spellcheck="false">' +
        '<button type="submit">Search</button><button type="button" data-act="live" hidden>Back to live</button>' + (Vela.can("analyst") ? '<button type="button" data-act="save" hidden>Save as detection</button>' : "") + "</form>" +
        '<div class="es-save"></div><div class="es-found" hidden></div><ul></ul>';
      var ul = body.querySelector("ul"), form = body.querySelector("form"), q = form.elements.namedItem("q"), found = body.querySelector(".es-found"), save = body.querySelector(".es-save");
      var back = body.querySelector("[data-act=live]"), keep = body.querySelector("[data-act=save]"), count = head.querySelector(".count");
      var paused = false, n = 0, asked = 0, searching = false, events = [];
      ul.addEventListener("mouseenter", function () { paused = true; if (!searching) count.textContent = "paused (hover)"; });
      ul.addEventListener("mouseleave", function () { paused = false; });
      feed.on("flow", function (f) {
        n += 1; if (paused || searching) return;
        var t = new Date(f.t), li = document.createElement("li");
        li.textContent = [t.getHours(), t.getMinutes(), t.getSeconds()].map(feed.pad).join(":") + "  " + Vela.label(f.sensor) + "  " + (f.proto || "").toUpperCase() + "  " + f.src + " → " + f.dst + "  " + f.what;
        ul.insertBefore(li, ul.firstChild);
        while (ul.children.length > 120) ul.removeChild(ul.lastChild);
        count.textContent = n + " events";
      });

      function show(on) { searching = on; ul.hidden = on; found.hidden = !on; back.hidden = !on; if (keep) keep.hidden = !on; if (!on) { save.innerHTML = ""; count.textContent = n + " events"; } }
      function run() {
        var text = q.value.trim(), mine = ++asked; if (!text) return show(false);
        show(true); save.innerHTML = "";
        if (!D.live) {     // the demo stores nothing: look at the lines on screen
          var hits = [].filter.call(ul.children, function (li) { return text.toLowerCase().split(/\s+/).every(function (w) { return li.textContent.toLowerCase().indexOf(w) >= 0; }); });
          found.innerHTML = '<p class="dim">Demo: this looks only at the lines on screen. In a lab, Vela searches every stored event.</p><ul>' + hits.map(function (li) { return "<li>" + esc(li.textContent) + "</li>"; }).join("") + "</ul>";
          count.textContent = hits.length + " found"; return;
        }
        found.innerHTML = '<p class="dim">Searching…</p>'; count.textContent = "searching";
        D.get("api/search?q=" + encodeURIComponent(text)).then(function (r) {
          if (mine !== asked) return;
          events = r.events; count.textContent = r.total + " found";
          found.innerHTML = Vela.searchSummary(r) + '<ul class="es-rows">' + r.rows.map(function (f, i) {
            return '<li><button type="button" data-i="' + i + '" aria-expanded="false">' + esc(D.stamp(f.at) + "  " + Vela.label(f.sensor) + "  " + (f.proto || "").toUpperCase() + "  " + f.src + (f.dst ? " → " + f.dst : "") + "  " + f.what) + "</button></li>";
          }).join("") + "</ul>" + (r.total > r.rows.length ? '<p class="dim">The newest ' + r.rows.length + " are shown.</p>" : "");
        }).catch(function (x) { if (mine === asked) { found.innerHTML = '<p class="cf-say bad">' + esc(D.words(x)) + "</p>"; count.textContent = ""; } });
      }
      form.addEventListener("submit", function (e) { e.preventDefault(); run(); });
      back.addEventListener("click", function () { asked++; q.value = ""; show(false); });
      if (keep) keep.addEventListener("click", function () { Vela.detectionForm(save, Vela.detections(feed), { query: q.value.trim(), severity: 3 }, function (ok) { if (ok) save.innerHTML = '<p class="es-ok" role="status">✓ Saved. New events that match now raise an alert. See it under Saved detections.</p>'; }); });
      found.addEventListener("click", function (e) {
        var a = e.target.closest("[data-add]"), b = e.target.closest("[data-i]");
        if (a) { if (q.value.indexOf(a.dataset.add) < 0) q.value = q.value.trim() + " " + a.dataset.add; run(); }
        if (b) {
          var li = b.parentNode, pre = li.querySelector("pre");
          b.setAttribute("aria-expanded", String(!pre));
          if (pre) pre.remove(); else { pre = document.createElement("pre"); pre.textContent = JSON.stringify(events[+b.dataset.i], null, 2); li.appendChild(pre); }
        }
      });
    }
  };
})();
