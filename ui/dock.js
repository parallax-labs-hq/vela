/*
 * Dock layout: modules live in panels that can be resized, dragged to dock
 * beside another panel, expanded to fill the view or half of it, closed to the
 * toolbox rail, and brought back. The page never scrolls; panels scroll inside.
 *
 * Layout is a tree: { split: "row"|"col", ratio, a, b } or { leaf: "<module id>" }.
 */
(function () {
  "use strict";
  var Vela = window.Vela;

  function div(cls) { var d = document.createElement("div"); if (cls) d.className = cls; return d; }
  function clone(o) { return JSON.parse(JSON.stringify(o)); }

  function leaves(n, out) { out = out || []; if (!n) return out; if (n.leaf) out.push(n.leaf); else { leaves(n.a, out); leaves(n.b, out); } return out; }
  function remove(n, id) {
    if (!n) return null;
    if (n.leaf) return n.leaf === id ? null : n;
    var a = remove(n.a, id), b = remove(n.b, id);
    if (!a) return b; if (!b) return a;
    n.a = a; n.b = b; return n;
  }
  function wrap(target, id, side, ratio) {
    var leaf = { leaf: id }, dir = side === "left" || side === "right" ? "row" : "col";
    var first = side === "left" || side === "top";
    return { split: dir, ratio: first ? ratio : 1 - ratio, a: first ? leaf : target, b: first ? target : leaf };
  }
  function insertAt(n, targetId, id, side) {
    if (n.leaf) return n.leaf === targetId ? wrap(n, id, side, 0.5) : n;
    n.a = insertAt(n.a, targetId, id, side); n.b = insertAt(n.b, targetId, id, side); return n;
  }

  Vela.Dock = function (opts) {
    var ws = opts.workspace, rail = opts.rail, panels = opts.panels, key = opts.storageKey;
    var tree = null, maxed = null, locked = false;
    try { locked = localStorage.getItem("vela.layout.locked") === "1"; } catch (e) {}
    // Layouts saved before 2026-12-16 call the sensor health panel "station-health".
    try { tree = JSON.parse((localStorage.getItem(key) || "null").replace(/"station-health"/g, '"sensor-health"')); } catch (e) { tree = null; }
    var stored = null;
    try { stored = localStorage.getItem(key); } catch (e) {}
    if (stored === null || (tree && leaves(tree).some(function (id) { return !panels[id]; }))) tree = clone(opts.preset);

    var overlay = div("dock-hint"), ghost = div("dock-ghost");

    function save() { try { localStorage.setItem(key, JSON.stringify(tree)); } catch (e) {} }

    function build(n) {
      if (n.leaf) return panels[n.leaf].el;
      var box = div("split split-" + n.split), A = build(n.a), B = build(n.b), bar = div("splitter");
      function size() { A.style.flex = n.ratio + " 1 0"; B.style.flex = (1 - n.ratio) + " 1 0"; }
      size();
      bar.addEventListener("pointerdown", function (e) {
        e.preventDefault(); bar.setPointerCapture(e.pointerId); box.classList.add("resizing");
        var r = box.getBoundingClientRect();
        function move(ev) {
          var t = n.split === "row" ? (ev.clientX - r.left) / r.width : (ev.clientY - r.top) / r.height;
          n.ratio = Math.max(0.12, Math.min(0.88, t)); size();
        }
        function up() { bar.removeEventListener("pointermove", move); bar.removeEventListener("pointerup", up); box.classList.remove("resizing"); save(); }
        bar.addEventListener("pointermove", move); bar.addEventListener("pointerup", up);
      });
      bar.addEventListener("dblclick", function () { n.ratio = 0.5; size(); save(); });
      box.appendChild(A); box.appendChild(bar); box.appendChild(B);
      return box;
    }

    function render() {
      ws.innerHTML = "";
      Object.keys(panels).forEach(function (id) { panels[id].el.style.flex = ""; panels[id].el.classList.toggle("maxed", id === maxed); });
      if (maxed) ws.appendChild(panels[maxed].el);
      else if (tree) ws.appendChild(build(tree));
      else { var empty = div("dock-empty"); empty.innerHTML = '<p>This view is empty.</p><button type="button" data-act="open-library">+ Add panel</button><p class="dim">or drag a panel in from the list on the left.</p>'; ws.appendChild(empty); }
      ws.appendChild(overlay); ws.appendChild(ghost);
      renderRail();
      window.dispatchEvent(new Event("resize"));
    }

    function renderRail() {
      var open = leaves(tree);
      rail.querySelectorAll("[data-mod]").forEach(function (b) {
        var on = open.indexOf(b.dataset.mod) !== -1;
        b.setAttribute("aria-pressed", String(on));
        b.title = on ? "Open. Drag onto a panel edge to move it" : "In toolbox. Click to open, or drag onto a panel edge";
      });
    }

    // Actions
    function dockHalf(id, side) {
      maxed = null;
      tree = remove(tree, id);
      tree = tree ? wrap(tree, id, side, 0.5) : { leaf: id };
      save(); render();
    }
    function close(id) { maxed = null; tree = remove(tree, id); save(); render(); }
    function open(id) {
      if (leaves(tree).indexOf(id) !== -1) { flash(id); return; }
      tree = tree ? wrap(tree, id, "right", 0.32) : { leaf: id };
      tree.ratio = 0.68; save(); render();
    }
    function toggleMax(id) { maxed = maxed === id ? null : id; render(); }
    function flash(id) { var el = panels[id].el; el.classList.remove("flash"); void el.offsetWidth; el.classList.add("flash"); }
    function reset() { tree = clone(opts.preset); maxed = null; save(); render(); }

    // Drag to dock (from a panel header or from the rail)
    function zoneAt(x, y, dragId) {
      var w = ws.getBoundingClientRect(), edge = 28;
      if (x < w.left + edge) return { side: "left", rect: { l: 0, t: 0, w: w.width / 2, h: w.height } };
      if (x > w.right - edge) return { side: "right", rect: { l: w.width / 2, t: 0, w: w.width / 2, h: w.height } };
      if (y < w.top + edge) return { side: "top", rect: { l: 0, t: 0, w: w.width, h: w.height / 2 } };
      if (y > w.bottom - edge) return { side: "bottom", rect: { l: 0, t: w.height / 2, w: w.width, h: w.height / 2 } };
      var hit = document.elementFromPoint(x, y), p = hit && hit.closest(".panel");
      if (!p || !ws.contains(p) || p.dataset.mod === dragId || maxed) return null;
      var r = p.getBoundingClientRect(), fx = (x - r.left) / r.width, fy = (y - r.top) / r.height;
      var d = { left: fx, right: 1 - fx, top: fy, bottom: 1 - fy }, side = "left";
      for (var k in d) if (d[k] < d[side]) side = k;
      var L = r.left - w.left, T = r.top - w.top;
      var rect = side === "left" ? { l: L, t: T, w: r.width / 2, h: r.height } : side === "right" ? { l: L + r.width / 2, t: T, w: r.width / 2, h: r.height }
        : side === "top" ? { l: L, t: T, w: r.width, h: r.height / 2 } : { l: L, t: T + r.height / 2, w: r.width, h: r.height / 2 };
      return { side: side, target: p.dataset.mod, rect: rect };
    }

    function startDrag(e, id, label, fromRail) {
      if (e.button !== 0) return;
      if (locked) { if (fromRail) open(id); return; }
      var sx = e.clientX, sy = e.clientY, dragging = false, zone = null;
      function move(ev) {
        if (!dragging && Math.abs(ev.clientX - sx) + Math.abs(ev.clientY - sy) < 6) return;
        if (!dragging) { dragging = true; document.body.classList.add("dragging"); ghost.textContent = label; ghost.style.display = "block"; }
        var w = ws.getBoundingClientRect();
        ghost.style.left = (ev.clientX - w.left + 12) + "px"; ghost.style.top = (ev.clientY - w.top + 12) + "px";
        zone = zoneAt(ev.clientX, ev.clientY, id);
        if (zone) { var r = zone.rect; overlay.style.cssText = "display:block;left:" + r.l + "px;top:" + r.t + "px;width:" + r.w + "px;height:" + r.h + "px"; }
        else overlay.style.display = "none";
      }
      function up() {
        window.removeEventListener("pointermove", move); window.removeEventListener("pointerup", up);
        document.body.classList.remove("dragging"); overlay.style.display = "none"; ghost.style.display = "none";
        if (!dragging) { if (fromRail) open(id); return; }
        if (!zone) return;
        maxed = null;
        if (zone.target) { tree = remove(tree, id); tree = tree ? insertAt(tree, zone.target, id, zone.side) : { leaf: id }; save(); render(); }
        else dockHalf(id, zone.side);
      }
      window.addEventListener("pointermove", move); window.addEventListener("pointerup", up);
    }

    // Wire panel headers
    Object.keys(panels).forEach(function (id) {
      var p = panels[id], head = p.el.querySelector(".panel-head");
      head.addEventListener("pointerdown", function (e) { if (e.target.closest("button, .menu")) return; startDrag(e, id, p.title); });
      head.addEventListener("dblclick", function (e) { if (!e.target.closest("button")) toggleMax(id); });
      p.el.querySelector("[data-act=max]").addEventListener("click", function () { toggleMax(id); });
      p.el.querySelector("[data-act=close]").addEventListener("click", function () { if (!locked) close(id); });
      var menuBtn = p.el.querySelector("[data-act=menu]"), menu = p.el.querySelector(".menu");
      menuBtn.addEventListener("click", function (e) { e.stopPropagation(); var openNow = menu.hidden; closeMenus(); menu.hidden = !openNow; });
      menu.addEventListener("click", function (e) {
        var b = e.target.closest("button"); if (!b) return; menu.hidden = true;
        var a = b.dataset.do;
        if (a === "fill") { maxed = id; render(); } else if (a === "close") close(id); else dockHalf(id, a);
      });
    });
    function closeMenus() { ws.ownerDocument.querySelectorAll(".panel .menu").forEach(function (m) { m.hidden = true; }); }
    document.addEventListener("click", closeMenus);
    document.addEventListener("keydown", function (e) { if (e.key === "Escape") { closeMenus(); if (maxed) { maxed = null; render(); } } });

    // Wire rail
    rail.querySelectorAll("[data-mod]").forEach(function (b) {
      b.addEventListener("pointerdown", function (e) { startDrag(e, b.dataset.mod, panels[b.dataset.mod].title, true); });
    });
    var resetBtn = rail.querySelector("[data-act=reset]"); if (resetBtn) resetBtn.addEventListener("click", reset);
    var lockBtn = rail.querySelector("[data-act=lock]");
    function applyLock() {
      document.body.classList.toggle("locked", locked);
      if (lockBtn) { lockBtn.setAttribute("aria-pressed", String(locked)); lockBtn.textContent = locked ? "▣ Layout locked" : "▢ Lock layout"; }
    }
    if (lockBtn) lockBtn.addEventListener("click", function () { locked = !locked; try { localStorage.setItem("vela.layout.locked", locked ? "1" : "0"); } catch (e) {} applyLock(); });
    applyLock();

    // Mirror: another window showing this view follows layout changes.
    window.addEventListener("storage", function (e) {
      if (e.key === key && e.newValue) { try { tree = JSON.parse(e.newValue); maxed = null; render(); } catch (err) {} }
      if (e.key === "vela.layout.locked") { locked = e.newValue === "1"; applyLock(); }
    });

    render();
    return { open: open, close: close, reset: reset, isOpen: function (id) { return leaves(tree).indexOf(id) !== -1; } };
  };
})();
