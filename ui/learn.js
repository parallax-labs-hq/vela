/*
 * Teaching panel (design draft). The Proto button in the top bar opens a wide
 * left panel that explains the module in focus and ties it to learning
 * standards. Click any module to focus it; the panel follows.
 *
 * Layout of the panel, top to bottom:
 *   head       module in focus, tabs (This module / All modules), framework filter
 *   EVERY      learning targets, what it shows, data source, key terms, questions
 *   PER MODULE one section of its own (learn/content.js "deep")
 *   TEACHER    instructor notes (Teacher role only; a demo switch for now)
 *
 * Content is data (learn/content.js, learn/standards.js), so a lab can add or
 * remap standards without touching this file.
 */
(function () {
  "use strict";
  var Vela = window.Vela, S = Vela.standards, C = Vela.learn;
  if (!S || !C || document.body.classList.contains("touring")) return;

  var KEY_OPEN = "vela.learn.open", KEY_FW = "vela.learn.frameworks", KEY_W = "vela.learn.width", KEY_T = "vela.learn.teacher";
  function get(k, d) { try { var v = localStorage.getItem(k); return v === null ? d : JSON.parse(v); } catch (e) { return d; } }
  function put(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) {} }
  function esc(x) { return String(x).replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }

  var fwOn = get(KEY_FW, S.frameworks.map(function (f) { return f.id; }));
  var teacher = get(KEY_T, false), tab = "module", focus = null;
  var FW = {}; S.frameworks.forEach(function (f) { FW[f.id] = f; });

  // Top bar button: the Proto cutout from AI Education
  var btn = document.createElement("button");
  btn.type = "button"; btn.className = "learn-btn"; btn.setAttribute("aria-pressed", "false");
  btn.setAttribute("aria-controls", "learn");
  btn.title = "Teaching panel: learning targets and help for the module in focus";
  btn.innerHTML = '<img src="assets/proto-icon.png" alt="" width="34" height="34"><span class="learn-btn-label">LEARN</span>';
  document.querySelector(".topbar .brand").appendChild(btn);

  // The panel itself, left of the module rail
  var aside = document.createElement("aside");
  aside.className = "learn"; aside.id = "learn"; aside.hidden = true; aside.setAttribute("aria-label", "Teaching panel");
  var frame = document.getElementById("frame");
  frame.insertBefore(aside, frame.firstChild);
  var grip = document.createElement("div");
  grip.className = "learn-grip"; grip.title = "Drag to resize. Double-click to reset.";
  frame.insertBefore(grip, aside.nextSibling);

  var w = get(KEY_W, 0);
  if (w) aside.style.flexBasis = w + "px";
  grip.addEventListener("pointerdown", function (e) {
    e.preventDefault(); grip.setPointerCapture(e.pointerId); document.body.classList.add("dragging");
    var x0 = e.clientX, w0 = aside.getBoundingClientRect().width;
    function move(ev) { w = Math.max(340, Math.min(window.innerWidth * 0.5, w0 + ev.clientX - x0)); aside.style.flexBasis = w + "px"; }
    function up() { grip.removeEventListener("pointermove", move); grip.removeEventListener("pointerup", up); document.body.classList.remove("dragging"); put(KEY_W, Math.round(w)); }
    grip.addEventListener("pointermove", move); grip.addEventListener("pointerup", up);
  });
  grip.addEventListener("dblclick", function () { aside.style.flexBasis = ""; put(KEY_W, 0); });

  function setOpen(on) {
    aside.hidden = !on; grip.hidden = !on;
    document.body.classList.toggle("learning", on);
    btn.setAttribute("aria-pressed", String(on)); put(KEY_OPEN, on);
    if (on && !focus) pickDefault();
    markFocus(); render();
  }
  btn.addEventListener("click", function () { setOpen(aside.hidden); });

  // Focus follows the module you click
  function shown() { return Array.prototype.map.call(document.querySelectorAll("#workspace .panel"), function (p) { return p.dataset.mod; }); }
  function pickDefault() { var s = shown(); focus = s[0] || Object.keys(C)[0]; }
  function markFocus() {
    document.querySelectorAll(".panel.learn-focus").forEach(function (p) { p.classList.remove("learn-focus"); });
    if (aside.hidden || !focus) return;
    var p = document.querySelector('#workspace .panel[data-mod="' + focus + '"]'); if (p) p.classList.add("learn-focus");
  }
  document.getElementById("workspace").addEventListener("pointerdown", function (e) {
    var p = e.target.closest(".panel"); if (!p || !C[p.dataset.mod] || p.dataset.mod === focus) return;
    focus = p.dataset.mod; tab = "module"; markFocus(); if (!aside.hidden) render();
  });
  document.getElementById("rail").addEventListener("click", function (e) {
    var b = e.target.closest("button[data-mod]"); if (!b || !C[b.dataset.mod]) return;
    focus = b.dataset.mod; tab = "module"; setTimeout(function () { markFocus(); if (!aside.hidden) render(); }, 0);
  });

  function chip(id) {
    var fw = id.split(":")[0], code = id.split(":")[1], f = FW[fw];
    return '<a class="std std-' + fw + '" href="' + f.src + '" target="_blank" rel="noopener" title="' + esc(f.name + " " + f.version + ": " + S.items[id]) + '">' +
      '<span class="std-fw">' + esc(f.short) + '</span><span class="std-code">' + esc(code.replace("skill-", "Skill ")) + '</span><span class="std-title">' + esc(S.items[id]) + "</span></a>";
  }
  function targetsFor(id) { return (C[id].targets || []).filter(function (t) { return fwOn.indexOf(t.split(":")[0]) >= 0 && S.items[t]; }); }
  function title(id) { return Vela.modules[id] ? Vela.modules[id].title : id; }

  function renderModule() {
    var c = C[focus]; if (!c) return '<p class="dim">This module has no teaching content yet.</p>';
    var feed = Vela.feed, mode = feed.mode === "LIVE" ? "LIVE" : "TEST";
    var src = feed.name === "live" ? (mode === "LIVE" ? "Real sensors on the lab network." : "Scenario traffic through the real sensors.") : "Simulated demo data. No real network.";
    var groups = S.frameworks.filter(function (f) { return fwOn.indexOf(f.id) >= 0; }).map(function (f) {
      var list = targetsFor(focus).filter(function (t) { return t.indexOf(f.id + ":") === 0; });
      return list.length ? '<div class="std-group"><div class="std-group-name">' + esc(f.name) + ' <span class="dim">' + esc(f.version) + "</span></div>" + list.map(chip).join("") + "</div>" : "";
    }).join("");
    var d = c.deep, deep = d.steps
      ? "<ol>" + d.steps.map(function (s) { return "<li>" + esc(s) + "</li>"; }).join("") + "</ol>"
      : '<dl class="learn-rows">' + d.rows.map(function (r) { return "<dt>" + esc(r[0]) + "</dt><dd>" + esc(r[1]) + "</dd>"; }).join("") + "</dl>";
    return '<div class="learn-cols">' +
      '<section class="learn-sec every"><h3><span class="tag">EVERY MODULE</span>Learning targets</h3>' + (groups || '<p class="dim">No targets for the frameworks you selected.</p>') + "</section>" +
      '<section class="learn-sec every"><h3><span class="tag">EVERY MODULE</span>What it shows</h3><p>' + esc(c.what) + "</p>" +
      '<p class="learn-src"><span class="mode-chip mode-' + mode.toLowerCase() + '">' + mode + "</span>" + esc(src) + "</p></section>" +
      '<section class="learn-sec every"><h3><span class="tag">EVERY MODULE</span>Key terms</h3><dl class="learn-terms">' +
        c.terms.map(function (t) { return "<dt>" + esc(t[0]) + "</dt><dd>" + esc(t[1]) + "</dd>"; }).join("") + "</dl></section>" +
      '<section class="learn-sec every"><h3><span class="tag">EVERY MODULE</span>Questions to ask</h3><ul>' +
        c.questions.map(function (q) { return "<li>" + esc(q) + "</li>"; }).join("") + "</ul></section>" +
      '<section class="learn-sec own"><h3><span class="tag own">THIS MODULE</span>' + esc(d.title) + "</h3>" + deep + "</section>" +
      (teacher ? '<section class="learn-sec teacher"><h3><span class="tag teacher">TEACHER ONLY</span>Instructor notes</h3><p>' + esc(c.notes) + "</p></section>" : "") +
      "</div>";
  }

  function renderAll() {
    var fws = S.frameworks.filter(function (f) { return fwOn.indexOf(f.id) >= 0; });
    var mods = Object.keys(C);
    var head = "<tr><th>Module</th>" + fws.map(function (f) { return "<th>" + esc(f.short) + "</th>"; }).join("") + "</tr>";
    var rows = mods.map(function (id) {
      return '<tr><th><button type="button" data-focus="' + id + '">' + esc(title(id)) + "</button></th>" + fws.map(function (f) {
        var codes = C[id].targets.filter(function (t) { return t.indexOf(f.id + ":") === 0; }).map(function (t) {
          return '<span class="code" title="' + esc(S.items[t]) + '">' + esc(t.split(":")[1].replace("skill-", "Skill ")) + "</span>";
        });
        return "<td>" + (codes.join(" ") || '<span class="dim">—</span>') + "</td>";
      }).join("") + "</tr>";
    }).join("");
    var used = {}; mods.forEach(function (id) { C[id].targets.forEach(function (t) { used[t] = 1; }); });
    return '<p class="dim">Which standards each module covers. Use it to pick modules for a lesson, or to find standards no module covers yet.</p>' +
      '<table class="learn-matrix"><thead>' + head + "</thead><tbody>" + rows + "</tbody></table>" +
      '<p class="dim">' + Object.keys(used).length + " standards mapped across " + mods.length + " modules.</p>";
  }

  function render() {
    if (aside.hidden) return;
    aside.innerHTML =
      '<div class="learn-head">' +
        '<img src="assets/proto-icon.png" alt="" width="44" height="44">' +
        '<div class="learn-title"><div class="learn-kicker">TEACHING PANEL</div><h2>' + esc(tab === "module" ? title(focus) : "All modules") + "</h2></div>" +
        '<button type="button" class="learn-close" aria-label="Close the teaching panel">✕</button>' +
      "</div>" +
      '<div class="learn-tabs" role="tablist">' +
        '<button role="tab" data-tab="module" aria-selected="' + (tab === "module") + '">This module</button>' +
        '<button role="tab" data-tab="all" aria-selected="' + (tab === "all") + '">All modules</button>' +
        '<label class="learn-teacher"><input type="checkbox"' + (teacher ? " checked" : "") + "> Instructor notes</label>" +
      "</div>" +
      '<div class="learn-fw" role="group" aria-label="Frameworks to show">' + S.frameworks.map(function (f) {
        return '<button type="button" class="std-' + f.id + '" data-fw="' + f.id + '" aria-pressed="' + (fwOn.indexOf(f.id) >= 0) + '" title="' + esc(f.name + " " + f.version) + '">' + esc(f.short) + "</button>";
      }).join("") + "</div>" +
      '<div class="learn-body">' + (tab === "module" ? renderModule() : renderAll()) + "</div>" +
      '<div class="learn-foot dim">Standards: short forms of the official documents. Click a code for the source.</div>';
  }

  aside.addEventListener("click", function (e) {
    var t = e.target;
    if (t.closest(".learn-close")) return setOpen(false);
    var b = t.closest("[data-tab]"); if (b) { tab = b.dataset.tab; return render(); }
    b = t.closest("[data-fw]");
    if (b) { var id = b.dataset.fw, i = fwOn.indexOf(id); if (i >= 0) fwOn.splice(i, 1); else fwOn.push(id); put(KEY_FW, fwOn); return render(); }
    b = t.closest("[data-focus]"); if (b) { focus = b.dataset.focus; tab = "module"; markFocus(); return render(); }
  });
  aside.addEventListener("change", function (e) { if (e.target.closest(".learn-teacher")) { teacher = e.target.checked; put(KEY_T, teacher); render(); } });

  if (get(KEY_OPEN, false)) setOpen(true);
})();
