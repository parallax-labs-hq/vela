/*
 * Vela live feed: real events from Detego (vela-store), same shapes as the
 * simulated feed, so no module changes. Used automatically when the page is
 * served by vela-store (which provides api/config.js). Opened as a plain file,
 * the page keeps the simulated feed.
 */
(function () {
  "use strict";
  var Vela = window.Vela, cfg = window.VELA_CONFIG;
  if (!cfg) return;

  var listeners = {};
  function on(type, cb) { (listeners[type] = listeners[type] || []).push(cb); }
  function deliver(type, data) { (listeners[type] || []).forEach(function (cb) { try { cb(data); } catch (e) { console.error(e); } }); }
  function pad(n) { return String(n).padStart(2, "0"); }

  function start() {
    fetch("api/alerts?limit=150").then(function (r) { return r.json(); }).then(function (list) {
      list.reverse().forEach(function (a) { deliver("alert", a); });
    }).catch(function () {});
    var es = new EventSource("api/stream");
    ["alert", "flow", "rate", "health", "story", "triage", "case", "host"].forEach(function (t) {
      es.addEventListener(t, function (m) { try { deliver(t, JSON.parse(m.data)); } catch (e) { console.error(e); } });
    });
    es.onerror = function () { deliver("connection", { ok: false }); };
    es.onopen = function () { deliver("connection", { ok: true }); };
  }

  Vela.feed = { name: "live", mode: cfg.mode, role: cfg.role, station: cfg.station, topology: cfg.topology,
    on: on, emit: deliver, start: start, pad: pad };
})();
