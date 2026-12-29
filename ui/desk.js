/*
 * Shared by the panels that keep their state on the server (saved detections,
 * red vs blue score, AI triage helper): one copy of the state per address,
 * fetched again whenever Vela says it changed, plus a few small tools.
 */
(function () {
  "use strict";
  var Vela = window.Vela, live = !!window.VELA_CONFIG, boxes = {};
  function esc(s) { return String(s == null ? "" : s).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  function answer(r) { return r.json().then(function (j) { if (!r.ok) throw new Error(j.error || "Vela could not do that."); return j; }); }
  function words(x) { return x instanceof TypeError || x instanceof SyntaxError ? "Vela does not answer." : x.message; }
  function pad(n) { return String(n).padStart(2, "0"); }

  Vela.desk = {
    live: live, esc: esc, words: words,
    count: function (n, one) { return n + " " + one + (n === 1 ? "" : "s"); },
    time: function (sec) { var t = new Date(sec * 1000); return [t.getHours(), t.getMinutes(), t.getSeconds()].map(pad).join(":"); },
    stamp: function (iso) {   // date and time, for events that may be days old
      var t = new Date(iso); if (isNaN(t)) return "";
      return t.getFullYear() + "-" + pad(t.getMonth() + 1) + "-" + pad(t.getDate()) + " " + [t.getHours(), t.getMinutes(), t.getSeconds()].map(pad).join(":");
    },
    get: function (url) { return fetch(url).then(answer); },
    // A button that asks once more, in place, before something a class would notice.
    sure: function (b) {
      if (!b.dataset.sure || b.classList.contains("sure")) return true;
      var was = b.textContent; b.textContent = b.dataset.sure; b.classList.add("sure");
      setTimeout(function () { if (b.isConnected) { b.textContent = was; b.classList.remove("sure"); } }, 6000);
      return false;
    },
    // Someone is typing or choosing in here, or a button waits for its second press: do not redraw under their hands.
    busy: function (el) {
      var a = document.activeElement;
      return (el.contains(a) && /INPUT|SELECT|TEXTAREA/.test(a.tagName)) || !!el.querySelector(".sure");
    },
    // The state behind one address. watch(cb) runs cb() after every change.
    box: function (url, kind, feed, every) {
      if (boxes[url]) return boxes[url];
      var b = boxes[url] = { state: null, trouble: "", watchers: [] }, asking = false, again = false;
      function tell() { b.watchers.forEach(function (f) { f(); }); }
      b.load = function () {
        if (!live) return;
        if (asking) { again = true; return; }
        asking = true;
        fetch(url).then(answer).then(function (s) { b.state = s; b.trouble = ""; }, function (x) { b.trouble = words(x); })
          .then(function () { asking = false; tell(); if (again) { again = false; b.load(); } });
      };
      b.post = function (body) {
        if (!live) return Promise.reject(new Error("This is a demo: nothing is saved."));
        return fetch(url, { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(Object.assign({ analyst: Vela.blue ? Vela.blue.analyst() : "" }, body)) })
          .then(answer).then(function (s) { b.state = s; b.trouble = ""; tell(); return s; });
      };
      b.watch = function (cb) { b.watchers.push(cb); cb(); };
      if (live) { feed.on(kind, b.load); b.load(); setInterval(b.load, every || 15000); }
      return b;
    }
  };
})();
