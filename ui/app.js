/* Vela UI shell: picks a view from the address (#tour, #wall, ...), builds the panels, starts the feed. */
(function () {
  "use strict";
  var Vela = window.Vela, feed = Vela.feed;

  // Every panel, in library order. Each is mounted once and keeps collecting events even when not shown.
  var PANELS = ["threat-map", "scenario-steps", "alert-queue", "event-rate", "network-map",
    "sensor-health", "hardware-check", "top-talkers", "attack-techniques", "event-stream", "toolkit-panel", "missions-panel", "case-board", "discovered-hosts", "lookup-panel", "packet-viewer", "detection-coverage", "saved-detections", "team-score", "ai-helper", "map-app", "juice-shop", "dvwa", "null-society", "ctfd", "challenge-editor"];
  var ICONS = { "threat-map": "◍", "scenario-steps": "▶", "alert-queue": "!", "event-rate": "▮", "network-map": "◇",
    "sensor-health": "♥", "hardware-check": "⛭", "top-talkers": "≡", "attack-techniques": "⌗", "event-stream": "›", "toolkit-panel": "⚙", "missions-panel": "◎", "case-board": "▤", "discovered-hosts": "⌖", "lookup-panel": "?", "packet-viewer": "≋", "detection-coverage": "◑", "this-machine": "◉", "saved-detections": "◈", "team-score": "⚔", "ai-helper": "✦", "map-app": "⛶", "juice-shop": "▣", "dvwa": "▢", "null-society": "⊘", "ctfd": "⚑", "challenge-editor": "✎" };
  // One panel per challenge tool (ADR 0008): offered only when a device on the network runs that tool.
  var TOOL = { "juice-shop": true, "dvwa": true, "null-society": true, "ctfd": true, "challenge-editor": true }, toolsHere = {};
  if (!window.VELA_CONFIG || window.VELA_CONFIG.ctfd) toolsHere = { "ctfd": true, "challenge-editor": true };   // CTFd runs next to Vela (ADR 0010)
  function offered(id) { return !TOOL[id] || toolsHere[id]; }
  // ANIMUS (SPEC section 3) watches one computer, so it gets only the panels that make sense for one
  // computer, and no network panels at all. TEST and LIVE never show the This machine panel.
  var ANIMUS = feed.mode === "ANIMUS";
  if (ANIMUS) PANELS = ["this-machine", "alert-queue", "case-board", "attack-techniques", "lookup-panel"];

  // The toolkit's switches are for the admin (SPEC section 4, ADR 0003).
  if (!Vela.can("admin")) PANELS = PANELS.filter(function (id) { return id !== "toolkit-panel" && !TOOL[id]; });

  function L(id) { return { leaf: id }; }
  function R(r, a, b) { return { split: "row", ratio: r, a: a, b: b }; }
  function C(r, a, b) { return { split: "col", ratio: r, a: a, b: b }; }

  // Built-in views are starting layouts; each remembers its own changes. People can add their own views too.
  var BUILT_IN = [
    { slug: "tour", name: "Tour", tour: true },
    { slug: "wall", name: "Wall", preset: R(0.62, C(0.7, L("threat-map"), L("event-rate")), C(0.4, L("scenario-steps"), C(0.48, L("detection-coverage"), L("alert-queue")))) },
    { slug: "network", name: "Network", preset: R(0.6, C(0.55, L("network-map"), L("discovered-hosts")), C(0.5, L("event-stream"), C(0.5, L("sensor-health"), L("top-talkers")))) },
    { slug: "map", name: "Map", preset: L("map-app") },
    { slug: "analyst", name: "Analyst", preset: R(0.5, L("alert-queue"), C(0.58, L("case-board"), R(0.45, L("attack-techniques"), L("lookup-panel")))) },
    { slug: "hunt", name: "Hunt", preset: R(0.58, L("event-stream"), C(0.62, L("saved-detections"), L("event-rate"))) },
    { slug: "ai", name: "AI helper", ai: true, preset: R(0.5, L("ai-helper"), L("alert-queue")) },
    { slug: "red-vs-blue", name: "Red vs blue", preset: R(0.58, L("team-score"), C(0.6, L("alert-queue"), L("detection-coverage"))) },
    { slug: "tools", name: "Tools", preset: R(0.64, L("packet-viewer"), L("lookup-panel")) },
    { slug: "admin", name: "Admin", preset: R(0.62, C(0.55, L("toolkit-panel"), L("missions-panel")), C(0.4, L("sensor-health"), L("hardware-check"))) },
    { slug: "challenges", name: "Challenges", tools: true,
      preset: toolsHere.ctfd ? R(0.62, R(0.47, C(0.45, L("null-society"), L("juice-shop")), L("ctfd")), L("challenge-editor")) : R(0.6, L("juice-shop"), C(0.6, L("null-society"), L("dvwa"))) }
  ];
  if (ANIMUS) BUILT_IN = [
    { slug: "machine", name: "This machine", preset: R(0.5, L("this-machine"), C(0.62, L("alert-queue"), L("attack-techniques"))) },
    { slug: "analyst", name: "Analyst", preset: R(0.5, L("alert-queue"), C(0.58, L("case-board"), L("lookup-panel"))) }
  ];
  if (!Vela.can("admin")) BUILT_IN = BUILT_IN.filter(function (v) { return v.slug !== "admin" && !v.tools; });
  var CUSTOM_KEY = ANIMUS ? "vela.views.custom.animus.v1" : "vela.views.custom.v1";
  function loadCustom() { try { return JSON.parse(localStorage.getItem(CUSTOM_KEY) || "[]"); } catch (e) { return []; } }
  function saveCustom(list) { try { localStorage.setItem(CUSTOM_KEY, JSON.stringify(list)); } catch (e) {} }
  var custom = loadCustom();
  BUILT_IN.forEach(function (v) { v.defaultName = v.name; v.name = Vela.names.get("view", v.slug, v.name); });
  PANELS.forEach(function (id) { var m = Vela.panels[id]; m.defaultTitle = m.title; m.title = Vela.names.get("panel", id, m.title); });
  var VIEWS = BUILT_IN.concat(custom.map(function (c) { return { slug: c.slug, name: c.name, preset: null, custom: true }; }));

  function viewFromHash() {
    var h = location.hash.replace("#", "");
    for (var i = 0; i < VIEWS.length; i++) if (VIEWS[i].slug === h) return i;
    return 0;
  }
  var vi = viewFromHash(), view = VIEWS[vi];

  // Mode and source shown in the top bar. Live data comes from vela-store; files use simulated data.
  var live = feed.name === "live";
  document.body.classList.toggle("mode-live", feed.mode === "LIVE");
  document.body.classList.toggle("mode-animus", ANIMUS);
  document.body.classList.toggle("mode-test", feed.mode !== "LIVE" && !ANIMUS);
  var banner = document.querySelector(".mode-banner");
  if (feed.mode === "LIVE") banner.innerHTML = '<span class="live-dot" aria-hidden="true"></span>LIVE';
  if (ANIMUS) banner.innerHTML = '<span class="animus-ring" aria-hidden="true"></span>ANIMUS · THIS MACHINE';
  document.getElementById("where").textContent = live
    ? (ANIMUS ? Vela.label(feed.sensor) + " · WATCHED MACHINE" : feed.role === "server" ? Vela.label(feed.sensor) + " · CLASS WALL" : Vela.label(feed.sensor) + " · SENSOR")
    : "DEMO · SIMULATED DATA";
  document.querySelector(".footnote").textContent = live
    ? (ANIMUS ? "ANIMUS: this one computer, watched with its owner's permission. No network traffic is captured."
      : feed.mode === "LIVE" ? "LIVE: the lab network Parallax Labs controls, or a network whose owner gave written permission. Never a school or district network without district IT's written permission." : "TEST: synthetic scenario traffic through the real Detego pipeline. No real network data.")
      + " · Parallax Labs · an independent project"
    : document.querySelector(".footnote").textContent;
  window.addEventListener("hashchange", function () { if (viewFromHash() !== vi || location.hash.replace("#", "") !== view.slug) location.reload(); });
  window.addEventListener("storage", function (e) { if (e.key === CUSTOM_KEY) location.reload(); });
  document.title = "Vela · " + view.name + " · " + (ANIMUS ? "ANIMUS" : feed.mode === "LIVE" ? "LIVE" : "TEST · SANDBOX");

  // View tabs along the top
  var tabs = document.getElementById("view-tabs"), toolTab = null;
  VIEWS.forEach(function (v, i) {
    var a = document.createElement("a");
    a.href = "#" + v.slug; a.textContent = (v.tour ? "▶ " : "") + v.name;
    if (i === vi) a.setAttribute("aria-current", "page");
    if (v.ai) a.hidden = i !== vi && !!window.VELA_CONFIG && !window.VELA_CONFIG.helper;   // only where the helper is installed
    if (v.tools) { toolTab = a; a.hidden = i !== vi && !toolsHere.ctfd; }
    if (v.custom) {
      a.className = "custom"; a.title = "Double-click to rename";
      a.addEventListener("dblclick", function (e) {
        e.preventDefault(); a.contentEditable = "true"; a.focus();
        document.getSelection().selectAllChildren(a);
      });
      a.addEventListener("keydown", function (e) { if (e.key === "Enter") { e.preventDefault(); a.blur(); } });
      a.addEventListener("blur", function () {
        if (a.contentEditable !== "true") return;
        a.contentEditable = "false";
        var name = a.textContent.trim().slice(0, 24) || v.name;
        custom.forEach(function (c) { if (c.slug === v.slug) c.name = name; });
        saveCustom(custom); a.textContent = name; v.name = name;
      });
      if (i === vi) {
        var x = document.createElement("button");
        x.type = "button"; x.className = "tab-x"; x.textContent = "✕"; x.title = "Delete this view";
        x.addEventListener("click", function () {
          custom = custom.filter(function (c) { return c.slug !== v.slug; }); saveCustom(custom);
          try { localStorage.removeItem("vela.layout.v2." + v.slug); } catch (e) {}
          location.hash = "#wall";
        });
        tabs.appendChild(a); tabs.appendChild(x); return;
      }
    }
    tabs.appendChild(a);
  });
  var addView = document.createElement("button");
  addView.type = "button"; addView.className = "add-view"; addView.textContent = "+ New view";
  addView.title = "Make an empty view and fill it with panels";
  addView.addEventListener("click", function () {
    var n = 1; while (custom.some(function (c) { return c.slug === "view-" + n; })) n++;
    custom.push({ slug: "view-" + n, name: "My view " + n }); saveCustom(custom);
    location.hash = "#view-" + n;
  });
  tabs.appendChild(addView);

  // One box per panel
  var panels = {}, rail = document.getElementById("rail"), list = rail.querySelector(".rail-list");
  PANELS.forEach(function (id) {
    var mod = Vela.panels[id];
    var el = document.createElement("section");
    el.className = "panel"; el.dataset.mod = id;
    el.innerHTML = '<div class="panel-head" title="Drag to dock. Double-click to expand.">' +
      '<span class="grip" aria-hidden="true">⠿</span><span class="title">' + mod.title + '</span><span class="count"></span>' +
      '<button type="button" data-act="menu" aria-label="Dock options">▾</button>' +
      '<button type="button" data-act="max" aria-label="Expand to fill the view">⤢</button>' +
      '<button type="button" data-act="close" aria-label="Remove from this view">✕</button>' +
      '<div class="menu" hidden>' +
      '<button data-do="fill">Fill view</button><button data-do="left">Left half</button><button data-do="right">Right half</button>' +
      '<button data-do="top">Top half</button><button data-do="bottom">Bottom half</button><button data-do="close">Remove from view</button></div>' +
      '</div><div class="panel-caption">' + mod.caption + '</div><div class="panel-body"></div>';
    mod.mount(el.querySelector(".panel-body"), feed, el.querySelector(".panel-head"), {});
    panels[id] = { el: el, title: mod.title };

    var b = document.createElement("button");
    b.type = "button"; b.dataset.mod = id;
    b.innerHTML = '<span class="ico" aria-hidden="true">' + ICONS[id] + "</span><span>" + mod.title + "</span>";
    b.hidden = !offered(id);
    list.appendChild(b);
  });

  var ws = document.getElementById("workspace");
  if (view.tour) {
    document.body.classList.add("touring");
    Vela.tour(ws, feed);
  } else {
    var dock = Vela.Dock({ workspace: ws, rail: rail, panels: panels, preset: view.preset || null,
      storageKey: "vela.layout.v2." + view.slug });

    // The hardware warning in the top bar opens the panel that explains it.
    if (location.hash === "#admin" && sessionStorage.getItem("vela.hw.open")) {
      sessionStorage.removeItem("vela.hw.open");
      if (!dock.isOpen("hardware-check")) dock.open("hardware-check");
    }

    // Panel library: add or remove panels on this view
    var lib = document.getElementById("library"), libGrid = lib.querySelector(".lib-grid");
    function renderLib() {
      libGrid.innerHTML = PANELS.filter(offered).map(function (id) {
        var on = dock.isOpen(id), m = Vela.panels[id];
        return '<div class="lib-card' + (on ? " on" : "") + '"><div class="lib-title"><span class="ico">' + ICONS[id] + "</span>" + m.title + "</div>" +
          '<p>' + m.caption + '</p><button type="button" data-id="' + id + '">' + (on ? "✓ In this view · Remove" : "+ Add to view") + "</button></div>";
      }).join("");
    }
    libGrid.addEventListener("click", function (e) {
      var b = e.target.closest("button[data-id]"); if (!b) return;
      if (dock.isOpen(b.dataset.id)) dock.close(b.dataset.id); else dock.open(b.dataset.id);
      renderLib();
    });
    function openLib() { renderLib(); lib.hidden = false; }
    rail.querySelector("[data-act=library]").addEventListener("click", openLib);
    lib.querySelector("[data-act=done]").addEventListener("click", function () { lib.hidden = true; });
    lib.addEventListener("click", function (e) { if (e.target === lib) lib.hidden = true; });
    document.addEventListener("keydown", function (e) { if (e.key === "Escape") lib.hidden = true; });
    ws.addEventListener("click", function (e) { if (e.target.closest("[data-act=open-library]")) openLib(); });
  }

  // Names dialog: rename views, panels and devices. Vela and the three layers stay fixed.
  var LAYERS = [["Layer 1", "Revelo", "screens"], ["Layer 2", "Detego", "monitoring"], ["Layer 3", "Instruo", "toolkit"]];
  var namesDlg = document.getElementById("names");
  function esc(x) { return String(x).replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }
  function row(kind, id, def) {
    var cur = Vela.names.get(kind, id, "");
    return '<label class="nm-row"><span class="nm-def">' + esc(def) + '</span><input type="text" maxlength="28" data-kind="' + kind + '" data-id="' + id + '" placeholder="' + esc(def) + '" value="' + esc(cur) + '"></label>';
  }
  function openNames() {
    var devs = feed.topology.devices.concat(feed.topology.sensors);
    namesDlg.querySelector(".nm-body").innerHTML =
      '<section><h3>Fixed names</h3><p class="dim">Set by Parallax Labs. These are the same in every lab.</p>' +
      '<div class="nm-row fixed"><span class="nm-def">Product</span><span>🔒 Vela</span></div>' +
      '<div class="nm-row fixed"><span class="nm-def">Modes</span><span>🔒 TEST · LIVE · ANIMUS</span></div>' +
      LAYERS.map(function (l) { return '<div class="nm-row fixed"><span class="nm-def">' + l[0] + "</span><span>🔒 " + l[1] + ' <em class="dim">(' + l[2] + ')</em></span></div>'; }).join("") + "</section>" +
      '<section><h3>Views</h3>' + BUILT_IN.map(function (v) { return row("view", v.slug, v.defaultName); }).join("") + '<p class="dim">Your own views: double-click their tab to rename.</p></section>' +
      '<section><h3>Panels</h3>' + PANELS.map(function (id) { return row("panel", id, Vela.panels[id].defaultTitle); }).join("") + "</section>" +
      '<section><h3>Devices</h3>' + devs.map(function (d) { return row("device", d.id, d.id.toUpperCase()); }).join("") + "</section>";
    namesDlg.hidden = false;
  }
  rail.querySelector("[data-act=names]").addEventListener("click", openNames);
  namesDlg.querySelector("[data-act=cancel]").addEventListener("click", function () { namesDlg.hidden = true; });
  namesDlg.querySelector("[data-act=save]").addEventListener("click", function () {
    namesDlg.querySelectorAll("input[data-kind]").forEach(function (inp) { Vela.names.set(inp.dataset.kind, inp.dataset.id, inp.value); });
    Vela.names.save(); location.reload();
  });
  namesDlg.querySelector("[data-act=defaults]").addEventListener("click", function () {
    namesDlg.querySelectorAll("input[data-kind]").forEach(function (inp) { inp.value = ""; });
  });

  var story = document.getElementById("story");
  if (live) story.innerHTML = ANIMUS
    ? '<strong>Watching</strong><span class="text">this computer. New startup items, services, scheduled tasks, accounts and listening ports raise alerts, and so do files on the watch list.</span>'
    : feed.mode === "LIVE"
    ? '<strong>Watching</strong><span class="text">the lab network. Alerts appear as the sensors see them.</span>'
    : '<span class="text">Waiting for the TEST scenario (vela-replay)…</span>';
  feed.on("connection", function (c) { document.body.classList.toggle("disconnected", !c.ok); });
  feed.on("story", function (st) {
    story.innerHTML = '<span class="step">STEP ' + st.step + "/" + st.steps + "</span><strong></strong><span class=\"text\"></span>";
    story.querySelector("strong").textContent = st.label;
    story.querySelector(".text").textContent = st.text;
    story.classList.toggle("attack", !!st.sensor);
  });

  // A challenge tool showed up on the network: offer its panel and the Challenges view.
  feed.on("instances", function (devices) {
    devices.forEach(function (d) {
      d.instances.forEach(function (i) {
        if (toolsHere[i.tool]) return;
        toolsHere[i.tool] = true;
        if (toolTab) toolTab.hidden = false;
        var b = list.querySelector('button[data-mod="' + i.tool + '"]');
        if (b) b.hidden = false;
      });
    });
  });

  // A device with hardware trouble: say so on every view, to whoever can fix it. Only real reports, never the demo's.
  var chip = document.getElementById("hw-chip");
  if (live && !ANIMUS && Vela.can("admin")) {
    feed.on("hardware", function (list) {
      var bad = list.filter(function (d) { return d.result === "fail"; }), soon = list.filter(function (d) { return d.result === "warn"; });
      var show = bad.length ? bad : soon;
      chip.hidden = !show.length;
      chip.className = "hw-chip " + (bad.length ? "fail" : "warn");
      chip.textContent = (bad.length ? "✕ HARDWARE: " : "▲ HARDWARE: ") + (show.length === 1 ? Vela.label(show[0].device) : show.length + " DEVICES");
      chip.title = show.map(function (d) { return d.device + ": " + ((d.items.filter(function (i) { return i.level === d.result; })[0] || {}).what || ""); }).join("\n");
    });
    chip.addEventListener("click", function () {
      if (view.slug === "admin") { if (!dock.isOpen("hardware-check")) dock.open("hardware-check"); return; }
      try { sessionStorage.setItem("vela.hw.open", "1"); } catch (e) {}
      location.hash = "#admin";
    });
  }

  var clock = document.getElementById("clock");
  setInterval(function () { var t = new Date(); clock.textContent = [t.getHours(), t.getMinutes(), t.getSeconds()].map(feed.pad).join(":"); }, 1000);

  feed.start();
})();
