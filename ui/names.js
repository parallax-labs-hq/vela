/*
 * Names: Vela's names for devices, stations, modules and views are defaults.
 * Each class can rename them; renames live in this browser (later: on athena).
 * Fixed names that never change: Vela and its three layers.
 */
(function () {
  "use strict";
  var Vela = (window.Vela = window.Vela || { modules: {} });
  var KEY = "vela.names.v1";
  var map = {};
  try { map = JSON.parse(localStorage.getItem(KEY) || "{}"); } catch (e) { map = {}; }

  Vela.names = {
    // kind: "device" | "module" | "view"
    get: function (kind, id, fallback) { var v = map[kind + ":" + id]; return v ? v : fallback; },
    set: function (kind, id, value) {
      var k = kind + ":" + id; value = (value || "").trim().slice(0, 28);
      if (value) map[k] = value; else delete map[k];
    },
    save: function () { try { localStorage.setItem(KEY, JSON.stringify(map)); } catch (e) {} },
    reset: function () { map = {}; try { localStorage.removeItem(KEY); } catch (e) {} },
    key: KEY
  };
  // Display name for a device or station id, e.g. "argus-01" -> "ARGUS-01" unless renamed.
  Vela.label = function (id) { return Vela.names.get("device", id, String(id).toUpperCase()); };
  window.addEventListener("storage", function (e) { if (e.key === KEY) location.reload(); });
})();
