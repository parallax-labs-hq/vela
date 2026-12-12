/* Module: detection coverage (PURPLE). For the scenario that is running, which attack
   steps raised the alert they should have, how fast, and which were missed (gaps). */
(function () {
  "use strict";
  var Vela = window.Vela;
  function esc(s) { return String(s == null ? "" : s).replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }

  // Demo (file://): follow the simulated story and count simulated alerts per step.
  function demoTracker(feed) {
    var cov = null;
    feed.on("story", function (st) {
      if (!cov || st.step === 1) cov = { scenario_id: st.scenario_id, station: st.station || "", steps: [] };
      var exp = { 1: [], 2: ["T1046"], 3: ["T1110"], 4: ["T1190"], 5: ["T1005"] }[st.step] || [];
      cov.steps.push({ step: st.step, label: st.label, expected: exp, detected: exp.length ? false : null, missing: exp.slice(), alerts: 0, triaged: 0, t0: Date.now(), time_to_detect_s: null });
    });
    feed.on("alert", function (a) {
      if (!cov || !cov.steps.length) return;
      var s = cov.steps[cov.steps.length - 1], t = a.threat && a.threat.technique.id;
      s.alerts += 1;
      if (t && s.expected.indexOf(t) >= 0 && !s.detected) { s.detected = true; s.missing = []; s.time_to_detect_s = (Date.now() - s.t0) / 1000; }
    });
    return function () {
      if (!cov) return null;
      var e = cov.steps.filter(function (s) { return s.detected !== null; }), d = e.filter(function (s) { return s.detected; });
      return Object.assign({}, cov, { expected: e.length, detected: d.length, score_pct: e.length ? Math.round(100 * d.length / e.length) : null });
    };
  }

  Vela.modules["detection-coverage"] = {
    title: "Detection coverage",
    caption: "PURPLE check: did each attack step raise the alert it should have? A gap is a step with no matching alert. Tune a rule, run the scenario again, and watch the gap close.",
    mount: function (body, feed, head) {
      body.classList.add("coverage");
      var demo = window.VELA_CONFIG ? null : demoTracker(feed);
      function render(cov, prev) {
        if (!cov) { body.innerHTML = '<p class="dim">Waiting for a scenario run…</p>'; head.querySelector(".count").textContent = ""; return; }
        head.querySelector(".count").textContent = cov.score_pct == null ? "" : cov.detected + " / " + cov.expected + " detected";
        var big = cov.score_pct != null ? cov.score_pct + "%" : prev && prev.score_pct != null ? prev.score_pct + '%<span class="cov-sub">last run</span>' : "–";
        body.innerHTML = '<div class="cov-head"><div class="cov-score">' + big + '</div><div>' +
          "<div>Scenario <span class=\"mono\">" + esc(cov.scenario_id) + "</span>" + (cov.station ? " on " + esc(Vela.label(cov.station)) : "") + "</div>" +
          '<div class="dim">Steps that should raise an alert and did, this run so far. Alerts can take up to a minute to arrive.' +
          (prev && prev.score_pct != null ? " Previous run: " + prev.detected + " of " + prev.expected + " (" + prev.score_pct + "%)." : "") + "</div></div>" +
          (window.VELA_CONFIG ? '<a class="cov-dl" href="api/coverage/report" target="_blank" rel="noopener">Gap report</a>' : "") + "</div>" +
          '<table><thead><tr><th>Step</th><th>Expected</th><th>Result</th><th>Time to detect</th><th>Alerts</th><th>Triaged</th></tr></thead><tbody>' +
          cov.steps.map(function (s) {
            var res = s.pending ? '<span class="dim">waiting for alerts…</span>' : s.detected === null ? '<span class="dim">no alert expected</span>' : s.detected ? '<span class="cov-ok">✓ detected</span>'
              : '<span class="cov-gap">✕ gap' + (s.running ? " (so far)" : "") + "</span>";
            return "<tr><td>" + s.step + " " + esc(s.label) + "</td><td>" + (s.expected.map(function (t) {
              return '<span class="tech' + (s.missing.indexOf(t) >= 0 ? " miss" : "") + '">' + esc(t) + "</span>"; }).join(" ") || "–") + "</td><td>" + res +
              "</td><td>" + (s.time_to_detect_s == null ? "–" : Math.round(s.time_to_detect_s) + " s") + "</td><td>" + s.alerts + "</td><td>" + s.triaged + "</td></tr>";
          }).join("") + "</tbody></table>";
      }
      function renderClass(list) {
        head.querySelector(".count").textContent = list.length + " stations";
        body.innerHTML = '<div class="dim" style="margin-bottom:6px">Class view: each station\'s scenario run. ✓ detected, ✕ gap, … waiting for alerts, · no alert expected.</div>' +
          '<table><thead><tr><th>Station</th><th>This run</th><th>Steps</th><th>Last full run</th></tr></thead><tbody>' +
          list.map(function (s) {
            return "<tr><td>" + esc(Vela.label(s.station)) + "</td><td>" + (s.current.score_pct == null ? "–" : s.current.detected + " / " + s.current.expected) + "</td><td>" +
              s.current_steps.map(function (x) { return '<span title="' + esc(x.step + " " + x.label) + '" class="' + (x.detected ? "cov-ok" : x.detected === false ? "cov-gap" : "dim") + '">' +
                (x.detected ? "✓" : x.detected === false ? "✕" : x.pending ? "…" : "·") + "</span>"; }).join(" ") + "</td><td>" +
              (s.last_full && s.last_full.score_pct != null ? '<b>' + s.last_full.score_pct + "%</b> (" + s.last_full.detected + " / " + s.last_full.expected + ")" : "–") + "</td></tr>";
          }).join("") + "</tbody></table>";
      }
      function load() {
        if (demo) { render(demo()); return; }
        if (feed.role === "server") {
          fetch("api/coverage/stations").then(function (r) { return r.json(); }).then(function (j) { renderClass(j.stations || []); }).catch(function () {});
          return;
        }
        fetch("api/coverage").then(function (r) { return r.json(); }).then(function (j) { render(j.coverage, j.previous); }).catch(function () {});
      }
      feed.on("story", function () { setTimeout(load, 500); });
      setInterval(load, 5000);
      load();
    }
  };
})();
