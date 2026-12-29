/* Panel: red vs blue score. The white team (admin) opens a round, logs red's steps and marks the objectives;
   the blue team calls what it sees. The server keeps the score and hides red's side while a round is open. */
(function () {
  "use strict";
  var Vela = window.Vela, D = Vela.desk, esc = D.esc;
  var RESULT = { called: ["✓ called in time", "cov-ok"], late: ["▲ called late", "ts-late"], missed: ["▲ alert, nobody called", "ts-late"], gap: ["✕ gap: no alert", "cov-gap"] };
  var OBJ = { not_tried: "Not reached", stopped: "Stopped by blue", reached: "Reached" };
  function demo() {
    var now = Date.now() / 1000;
    var step = function (n, at, text, technique, result, call) { return { n: n, at: now - 5400 + at, text: text, technique: technique, target: "", call: call, result: result, call_after: call ? 95 : null, alert: result === "gap" ? "" : "VELA Port scan" }; };
    return { now: now, admin: false, sign_in: true, objectives: [], teams: [
      { team: "Team A", blue: 5, red: 3, total: 8, rounds: 2, steps: 3, seen: 2, called: 1, coverage_pct: 67 }, { team: "Team B", blue: 2, red: 0, total: 2, rounds: 2, steps: 4, seen: 1, called: 0, coverage_pct: 25 }],
      rounds: [{ id: 1, blue: "Team A", red: "Team B", minutes: 30, started: now - 5400, ended: now - 3600, open: false, off: [], calls: [{ n: 1, at: now - 5200, by: "analyst 1", text: "Port scan from 192.0.2.66", used: true }],
        steps: [step(1, 60, "Ping sweep", "T1018", "missed"), step(2, 180, "Port scan of ep-02", "T1046", "called", 1), step(3, 900, "Signed in with a found password", "T1078", "gap")],
        objectives: [{ text: "O1: list every service on the targets", result: "reached" }, { text: "O2: sign in to any staff account", result: "stopped" }], points: { red: 3, blue: 3, called: 1, stopped: 1, reached: 1, off: 0 }, seen: 2 }] };
  }

  Vela.panels["team-score"] = {
    title: "Red vs blue score",
    caption: "One round at a time: red attacks, blue calls what it sees, the white team marks both. Red scores 3 for each objective. Blue scores 1 for each step called within 5 minutes and 2 for each objective stopped.",
    mount: function (body, feed, head) {
      body.classList.add("ctf", "ts", "coverage");
      var box = D.box("api/score", "score", feed, 10000), can = Vela.can("analyst"), alerts = [], shape = "", skew = 0;
      if (!D.live) box.state = demo();
      body.innerHTML = '<p class="cf-say" role="status"></p><div class="ts-now"></div><div class="ts-teams"></div><div class="ts-old"></div>';
      var now = body.querySelector(".ts-now"), teams = body.querySelector(".ts-teams"), old = body.querySelector(".ts-old"), say = body.querySelector(".cf-say"), opened = {};
      function speak(t, bad) { say.textContent = t || ""; say.className = "cf-say" + (bad ? " bad" : ""); }
      function round() { return box.state && box.state.rounds.filter(function (r) { return r.open; })[0]; }
      function send(what, word, f) {
        return box.post(what).then(function () { speak(word || ""); if (f) { f.reset(); } if (document.activeElement && body.contains(document.activeElement) && document.activeElement.tagName === "SELECT") document.activeElement.blur(); draw(); },
          function (x) { speak(D.words(x), true); });
      }

      /* The part people type in is built once per round, so nothing they write is lost when a score arrives. */
      function build(r, admin) {
        if (!r) {
          now.innerHTML = admin && D.live ? '<form data-do="start"><h4 class="mc-h">Start a round</h4><div class="cf-bar"><label>Blue (defends) <input name="blue" maxlength="30" required placeholder="Team A" list="ts-names"></label>' +
            '<label>Red (attacks) <input name="red" maxlength="30" required placeholder="Team B" list="ts-names"></label><datalist id="ts-names"></datalist><label><input type="number" name="minutes" min="1" max="240" value="30"> minutes</label></div>' +
            '<label class="ts-wide">Objectives, one per line<textarea name="objectives" rows="4">' + esc(box.state.objectives.join("\n")) + '</textarea></label><div class="cf-bar"><button type="submit">Start the round</button></div></form>'
            : '<p class="dim">No round is open.' + (D.live ? " The white team starts one." : " This is a demo with made-up teams.") + "</p>";
          return;
        }
        now.innerHTML = '<div class="ts-head"><b>' + esc(r.blue) + "</b> defends · <b>" + esc(r.red) + '</b> attacks<span class="ts-clock" role="timer"></span></div>' +
          (admin && !box.state.sign_in ? '<p class="ts-warn">▲ Sign-in is off, so everyone who opens Vela sees red\'s steps. Turn it on before a real round: <code>sudo vela-accounts add NAME --level admin</code></p>' : "") +
          (can ? '<form data-do="call"><h4 class="mc-h">Blue: call what you see</h4><div class="cf-bar"><input name="text" class="ts-long" maxlength="300" required placeholder="Port scan from 10.44.0.48 on ep-02"><select name="event_id" aria-label="The alert it is based on"></select><button type="submit">Call it</button></div></form>' : "") +
          '<div class="ts-calls"></div>' +
          (admin ? '<form data-do="step"><h4 class="mc-h">White team: log a red step</h4><div class="cf-bar"><input name="text" class="ts-long" maxlength="200" required placeholder="Port scan of ep-02"><input name="technique" class="sd-tech" maxlength="9" placeholder="T1046" aria-label="ATT&amp;CK technique">' +
            '<input name="target" class="ts-ip" maxlength="45" placeholder="Target 10.44.0.62" aria-label="Target address"><label>Time <input type="time" step="1" name="at" title="Empty = now"></label><button type="submit">Log it</button></div></form><div class="ts-steps"></div>' +
            '<h4 class="mc-h">Objectives</h4><div class="ts-obj"></div><details><summary>Take points off blue</summary><form data-do="off" class="cf-bar"><input type="number" name="points" min="1" max="20" value="1" aria-label="Points"><input name="why" class="ts-long" maxlength="200" required placeholder="Blocked every address in the lab"><button type="submit">Take off</button></form><div class="ts-off"></div></details>' +
            '<div class="cf-bar ts-end"><button type="button" data-act="end" data-sure="Yes, freeze: end the round">End the round</button></div>' : '<p class="dim">Red\'s steps and the points show when the round ends.</p>');
        options();
      }
      function options() {
        var s = now.querySelector("select[name=event_id]"); if (!s || document.activeElement === s) return;
        var v = s.value;
        s.innerHTML = '<option value="">No alert: seen another way</option>' + alerts.slice(0, 25).map(function (a) { return '<option value="' + esc(a.event.id) + '">' + esc(D.time(new Date(a["@timestamp"]) / 1000) + " " + a.rule.name.slice(0, 60)) + "</option>"; }).join("");
        s.value = v; if (s.selectedIndex < 0) s.value = "";
      }
      function stepsTable(r, admin) {
        if (!r.steps.length) return admin ? '<p class="dim">No steps logged yet.</p>' : "";
        return "<table><thead><tr><th>Time</th><th>Red step</th><th>First alert</th><th>Blue\'s call</th><th>Result</th>" + (admin ? "<th></th>" : "") + "</tr></thead><tbody>" + r.steps.map(function (s) {
          var c = r.calls.filter(function (x) { return x.n === s.call; })[0];
          return "<tr><td>" + D.time(s.at) + "</td><td>" + esc(s.text) + (s.technique ? ' <span class="tech">' + esc(s.technique) + "</span>" : "") + "</td><td>" + (s.alert ? esc(s.alert) + (s.alert_after != null ? ' <span class="dim">+' + s.alert_after + " s</span>" : "") : "–") + "</td><td>" +
            (admin ? '<select data-act="match" data-round="' + r.id + '" data-n="' + s.n + '" aria-label="The call that found this step"><option value="">None</option>' + r.calls.filter(function (x) { return x.n === s.call || !x.used; }).map(function (x) {
              return '<option value="' + x.n + '"' + (x.n === s.call ? " selected" : "") + ">" + D.time(x.at) + " " + esc(x.text.slice(0, 50)) + "</option>"; }).join("") + "</select>" : c ? esc(c.text) : "–") +
            (s.call_after != null ? ' <span class="dim">' + (s.call_after < 0 ? "−" : "+") + Math.abs(s.call_after) + " s</span>" : "") + '</td><td><span class="' + RESULT[s.result][1] + '">' + RESULT[s.result][0] + "</span></td>" +
            (admin ? '<td><button type="button" data-act="unstep" data-round="' + r.id + '" data-n="' + s.n + '" data-sure="Yes, remove" aria-label="Remove this step">✕</button></td>' : "") + "</tr>";
        }).join("") + "</tbody></table>";
      }
      function objectives(r, admin) {
        return "<ul class=\"ts-list\">" + r.objectives.map(function (o, i) {
          return "<li>" + (admin ? '<select data-act="objective" data-round="' + r.id + '" data-n="' + i + '" aria-label="Result">' + Object.keys(OBJ).map(function (k) { return '<option value="' + k + '"' + (k === o.result ? " selected" : "") + ">" + OBJ[k] + "</option>"; }).join("") + "</select> " : "<b>" + OBJ[o.result] + ":</b> ") + esc(o.text) + "</li>";
        }).join("") + "</ul>";
      }
      function calls(r) { return r.calls.length ? '<ul class="ts-list">' + r.calls.slice().reverse().map(function (c) { return "<li><span class=\"dim\">" + D.time(c.at) + " " + esc(c.by) + "</span> " + esc(c.text) + "</li>"; }).join("") + "</ul>" : '<p class="dim">No calls yet.</p>'; }
      function put(sel, html) { var el = now.querySelector(sel); if (el && !D.busy(el)) el.innerHTML = html; }

      function draw() {
        if (box.trouble) speak(box.trouble, true); else if (say.dataset.load) speak("");
        say.dataset.load = box.trouble ? "1" : "";
        var s = box.state; if (!s) return;
        skew = s.now - Date.now() / 1000;
        var r = round(), admin = s.admin && can && Vela.can("admin"), key = (r ? r.id : 0) + "/" + admin + "/" + s.sign_in;
        if (key !== shape) { shape = key; build(r, admin); }
        head.querySelector(".count").textContent = r ? "round open" : D.count(s.rounds.length, "round");
        if (r) {
          put(".ts-calls", calls(r)); put(".ts-steps", stepsTable(r, true));
          put(".ts-obj", objectives(r, true) + (r.points ? "<p>So far: blue <b>" + r.points.blue + "</b>, red <b>" + r.points.red + "</b>.</p>" : ""));
          put(".ts-off", (r.off || []).map(function (o, i) { return "<p>−" + o.points + ": " + esc(o.why) + ' <button type="button" data-act="unoff" data-round="' + r.id + '" data-n="' + i + '">Undo</button></p>'; }).join(""));
        }
        var dl = now.querySelector("datalist"); if (dl) dl.innerHTML = s.teams.map(function (t) { return '<option value="' + esc(t.team) + '">'; }).join("");
        teams.innerHTML = s.teams.length ? '<h4 class="mc-h">Scoreboard</h4><table><thead><tr><th>Team</th><th>As blue</th><th>As red</th><th>Total</th><th title="Steps against this team that raised an alert or were called">Coverage as blue</th></tr></thead><tbody>' +
          s.teams.map(function (t) { return "<tr><td><b>" + esc(t.team) + "</b></td><td>" + t.blue + "</td><td>" + t.red + "</td><td><b>" + t.total + "</b></td><td>" + (t.coverage_pct == null ? "–" : t.coverage_pct + "% (" + t.seen + " of " + t.steps + " steps)") + "</td></tr>"; }).join("") + "</tbody></table>" +
          (D.live ? '<p><a href="api/score/report" target="_blank" rel="noopener">Report for the write-up</a></p>' : "") : "";
        if (!D.busy(old)) old.innerHTML = s.rounds.filter(function (x) { return !x.open; }).map(function (x) {
          return '<details class="ts-round" data-id="' + x.id + '"' + (opened[x.id] ? " open" : "") + "><summary>Round " + x.id + ": " + esc(x.blue) + " " + x.points.blue + ", " + esc(x.red) + " " + x.points.red + "</summary>" +
            "<p>" + esc(x.blue) + " defended: " + x.points.called + " called in time, " + D.count(x.points.stopped, "objective") + " stopped" + (x.points.off ? ", " + D.count(x.points.off, "point") + " off (" + esc(x.off.map(function (o) { return o.why; }).join("; ")) + ")" : "") + ". " + esc(x.red) + " attacked: " + D.count(x.points.reached, "objective") + " reached.</p>" +
            stepsTable(x, admin) + objectives(x, admin) + "<h4 class=\"mc-h\">Blue's calls</h4>" + calls(x) + (admin && D.live ? '<div class="cf-bar"><button type="button" data-act="delete" data-round="' + x.id + '" data-sure="Yes, delete the round">Delete this round</button></div>' : "") + "</details>";
        }).join("");
      }
      function tick() {
        var el = now.querySelector(".ts-clock"), r = round(); if (!el || !r) return;
        var left = Math.round(r.started + r.minutes * 60 - Date.now() / 1000 - skew);
        el.textContent = left > 0 ? Math.floor(left / 60) + ":" + String(left % 60).padStart(2, "0") + " left" : "TIME IS UP";
      }
      old.addEventListener("toggle", function (e) { if (e.target.dataset.id) opened[e.target.dataset.id] = e.target.open; }, true);
      body.addEventListener("submit", function (e) {
        e.preventDefault();
        var f = e.target, v = {}, r = round(), what = f.dataset.do;
        [].forEach.call(f.elements, function (i) { if (i.name) v[i.name] = i.value.trim(); });
        v.do = what; if (r) v.round = r.id;
        if (what === "start") { v.minutes = +v.minutes; v.objectives = v.objectives.split("\n").filter(Boolean); }
        if (what === "off") v.points = +v.points;
        if (what === "step" && v.at) { var t = new Date(), p = v.at.split(":"); t.setHours(+p[0], +p[1], +(p[2] || 0), 0); v.at = t / 1000 + skew; }
        if (document.activeElement) document.activeElement.blur();
        send(v, { start: "The round is open.", call: "Called.", step: "Logged." }[what], f);
      });
      body.addEventListener("click", function (e) {
        var b = e.target.closest("button[data-act]"); if (!b || !D.sure(b)) return;
        b.classList.remove("sure");
        var r = round(), a = b.dataset.act, n = +b.dataset.n;
        send(a === "end" ? { do: "end", round: r.id } : { do: a, round: +b.dataset.round, step: n, off: n }, a === "end" ? "Freeze. The round is over and red's steps are open to everyone." : "");
      });
      body.addEventListener("change", function (e) {
        var s = e.target; if (s.tagName !== "SELECT" || !s.dataset.act) return;
        send(s.dataset.act === "match" ? { do: "match", round: +s.dataset.round, step: +s.dataset.n, call: s.value ? +s.value : null } : { do: "objective", round: +s.dataset.round, objective: +s.dataset.n, result: s.value });
      });
      feed.on("alert", function (a) { alerts.unshift(a); alerts.length = Math.min(alerts.length, 40); options(); });
      box.watch(draw); setInterval(tick, 1000);
    }
  };
})();
