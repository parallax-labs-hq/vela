/*
 * Vela BLUE client (Phase 2): triage and cases.
 * Served by vela-store: talks to /api/triage and /api/cases, so every window and
 * every analyst on the range sees the same state.
 * Opened as a file (demo): keeps the same data in this browser (localStorage),
 * so the demo works offline with the same buttons.
 */
(function () {
  "use strict";
  var Vela = window.Vela, live = !!window.VELA_CONFIG;
  var KEY = "vela.blue.demo.v1";
  var listeners = [];

  var STATES = { "new": "New", investigating: "Investigating", resolved: "Resolved" };
  var DISPOSITIONS = { true_positive: "True positive", false_positive: "False positive", benign: "Benign" };
  var CASE_STATUSES = { open: "Open", investigating: "Investigating", closed: "Closed" };

  function changed(kind, data) { listeners.forEach(function (cb) { try { cb(kind, data); } catch (e) { console.error(e); } }); }
  function analyst() { if (Vela.user) return Vela.user.name; try { return localStorage.getItem("vela.analyst") || ""; } catch (e) { return ""; } }

  function http(method, path, body) {
    return fetch(path, { method: method, headers: { "Content-Type": "application/json" }, body: body ? JSON.stringify(body) : undefined })
      .then(function (r) { return r.json().then(function (j) { if (!r.ok) throw new Error(j.error || r.status); return j; }); });
  }

  // ---- demo store (file:// only) ----
  function load() { try { return JSON.parse(localStorage.getItem(KEY)) || { triage: {}, cases: [], seq: 0 }; } catch (e) { return { triage: {}, cases: [], seq: 0 }; } }
  function save(db) { try { localStorage.setItem(KEY, JSON.stringify(db)); } catch (e) {} }
  var alertsById = {};
  function demoCase(c) {
    var tl = c.event_ids.map(function (id) { return alertsById[id]; }).filter(Boolean)
      .sort(function (a, b) { return a["@timestamp"] < b["@timestamp"] ? -1 : 1; });
    var tech = {}; tl.forEach(function (e) { if (e.threat) tech[e.threat.technique.id] = 1; });
    return Object.assign({}, c, { timeline: tl, techniques: Object.keys(tech).sort(), alert_count: c.event_ids.length });
  }
  var demo = {
    triage: function (b) {
      var db = load(), now = Date.now() / 1000, out = {};
      b.ids.forEach(function (id) {
        var old = db.triage[id] || {};
        db.triage[id] = out[id] = { state: b.state, disposition: b.disposition || null, analyst: b.analyst, note: b.note || old.note || "", updated: now };
      });
      save(db); return Promise.resolve(out);
    },
    cases: function () { return Promise.resolve(load().cases.map(demoCase).sort(function (a, b) { return b.updated - a.updated; })); },
    getCase: function (id) { var c = load().cases.filter(function (x) { return x.id === id; })[0]; return c ? Promise.resolve(demoCase(c)) : Promise.reject(new Error("no such case")); },
    createCase: function (b) {
      var db = load(), now = Date.now() / 1000; db.seq += 1;
      var c = { id: db.seq, title: b.title, status: "open", severity: b.severity || 2, analyst: b.analyst, summary: b.summary || "",
        created: now, updated: now, event_ids: (b.event_ids || []).slice(), notes: [] };
      db.cases.push(c); save(db); return Promise.resolve(demoCase(c));
    },
    edit: function (id, fn) {
      var db = load(), c = db.cases.filter(function (x) { return x.id === id; })[0];
      if (!c) return Promise.reject(new Error("no such case"));
      fn(c); c.updated = Date.now() / 1000; save(db); return Promise.resolve(demoCase(c));
    }
  };

  Vela.blue = {
    live: live, STATES: STATES, DISPOSITIONS: DISPOSITIONS, CASE_STATUSES: CASE_STATUSES,
    analyst: analyst,
    setAnalyst: function (n) { try { localStorage.setItem("vela.analyst", n.slice(0, 40)); } catch (e) {} },
    on: function (cb) { listeners.push(cb); },
    remember: function (a) { alertsById[a.event.id] = a; },
    triageOf: function (a) {
      if (a.vela && a.vela.triage && live) return a.vela.triage;
      if (!live) return load().triage[a.event.id] || { state: "new" };
      return { state: "new" };
    },
    explain: function (a) {
      if (a.vela && a.vela.explain) return a.vela.explain;
      return { what: a.message || "The sensor matched a detection rule.", why: "", next: [], source: "demo" };
    },
    triage: function (ids, state, disposition, note) {
      var b = { ids: ids, state: state, disposition: disposition || null, note: note || "", analyst: analyst() };
      return (live ? http("POST", "api/triage", b) : demo.triage(b)).then(function (r) { changed("triage", r); return r; });
    },
    cases: function () { return live ? http("GET", "api/cases") : demo.cases(); },
    getCase: function (id) { return live ? http("GET", "api/cases/" + id) : demo.getCase(id); },
    createCase: function (title, ids, severity) {
      var b = { title: title, event_ids: ids || [], severity: severity || 2, analyst: analyst() };
      return (live ? http("POST", "api/cases", b) : demo.createCase(b)).then(function (c) { changed("case", c); return c; });
    },
    addToCase: function (id, ids) {
      return (live ? http("POST", "api/cases/" + id + "/alerts", { event_ids: ids })
        : demo.edit(id, function (c) { ids.forEach(function (x) { if (c.event_ids.indexOf(x) < 0) c.event_ids.push(x); }); }))
        .then(function (c) { changed("case", c); return c; });
    },
    updateCase: function (id, fields) {
      return (live ? http("POST", "api/cases/" + id, fields) : demo.edit(id, function (c) { Object.assign(c, fields); }))
        .then(function (c) { changed("case", c); return c; });
    },
    addNote: function (id, text) {
      return (live ? http("POST", "api/cases/" + id + "/notes", { text: text, analyst: analyst() })
        : demo.edit(id, function (c) { c.notes.push({ ts: Date.now() / 1000, analyst: analyst(), text: text }); }))
        .then(function (c) { changed("case", c); return c; });
    },
    reportUrl: function (id) { return live ? "api/cases/" + id + "/report" : null; }
  };

  // Other windows and other analysts: the live feed relays triage and case events.
  if (Vela.feed && Vela.feed.on) {
    Vela.feed.on("triage", function (d) { changed("triage", d); });
    Vela.feed.on("case", function (d) { changed("case", d); });
  }
})();
