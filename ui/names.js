/*
 * Names: Vela's names for devices, sensors, panels and views are defaults.
 * Each class can rename them; renames live in this browser (later: on arx).
 * Fixed names that never change: Vela and its three layers.
 */
(function () {
  "use strict";
  var Vela = (window.Vela = window.Vela || { panels: {} });
  var KEY = "vela.names.v1";
  var map = {};
  try { map = JSON.parse(localStorage.getItem(KEY) || "{}"); } catch (e) { map = {}; }
  // Panels were called modules until 2026-12-22: keep names people saved under the old word.
  Object.keys(map).forEach(function (k) {
    if (k.indexOf("module:") !== 0) return;
    var id = "panel:" + k.slice(7);
    if (!map[id]) map[id] = map[k];
    delete map[k];
  });

  Vela.names = {
    // kind: "device" | "panel" | "view"
    get: function (kind, id, fallback) { var v = map[kind + ":" + id]; return v ? v : fallback; },
    set: function (kind, id, value) {
      var k = kind + ":" + id; value = (value || "").trim().slice(0, 28);
      if (value) map[k] = value; else delete map[k];
    },
    save: function () { try { localStorage.setItem(KEY, JSON.stringify(map)); } catch (e) {} },
    reset: function () { map = {}; try { localStorage.removeItem(KEY); } catch (e) {} },
    key: KEY
  };
  // Display name for a device or sensor id, e.g. "sen-N1" -> "SEN-N1" unless renamed.
  Vela.label = function (id) { return Vela.names.get("device", id, String(id).toUpperCase()); };
  window.addEventListener("storage", function (e) { if (e.key === KEY) location.reload(); });
})();
