/* Panels: CTFd (scores, accounts, teams, the door) and the challenge editor (ADR 0010).
   vela-store does the work and checks every order again; these panels only ask. */
(function () {
  "use strict";
  var Vela = window.Vela, cfg = window.VELA_CONFIG, esc = Vela.ctfTools.esc, ago = Vela.ctfTools.ago;
  var TOOLS = { "question": "Question", "juice-shop": "Juice Shop", "dvwa": "DVWA", "null-society": "Null Society" };

  /* Made-up data for the demo page. */
  var DEMO = { frozen: false, undo: false, door: "trials", game: "The Open Door", log: [], teams: [
    { name: "team-1", solved: 5, points: 70, last: 0, last_title: "Zero stars", members: [{ name: "student-01", solved: 3, open: true }, { name: "student-02", solved: 2, open: true }] },
    { name: "student-03", solved: 2, points: 25, last: 0, last_title: "The hidden scoreboard", members: [{ name: "student-03", solved: 2, open: false }] },
    { name: "student-04", solved: 0, points: 0, last: 0, last_title: "", members: [{ name: "student-04", solved: 0, open: false }] }],
    challenges: [{ id: 1, title: "The hidden scoreboard", tool: "juice-shop", built_in: "Score Board", group: "Store warm-up", points: 10, hidden: false, solves: 2, standards: [] },
      { id: 2, title: "Which layer broke?", tool: "question", built_in: "", group: "Week 1", points: 10, hidden: true, solves: 0, standards: [] }] };

  function why() {
    if (!cfg) return "This is a demo with made-up data.";
    if (!cfg.ctfd) return "CTFd is off. To turn it on, connect the Vela server to the update network and type:<pre>sudo vela-ctfd on</pre>";
    if (!cfg.user) return "To use CTFd from here, turn on sign-in. On the Vela server, type:<pre>sudo vela-accounts add admin1 --level admin</pre>";
    if (!cfg.private) return cfg.https ? 'To use CTFd from here, <a href="' + esc(cfg.https) + '#challenges">open Vela over https</a>.' : "To use CTFd from here, turn on https. On the Vela server, type:<pre>sudo vela-https on</pre>";
    return "";
  }

  /* One copy of the state for both panels, asked for again when Vela says something changed. */
  var state = cfg ? null : DEMO, trouble = "", watchers = [], waiting = false, again = false;
  function tell() { watchers.forEach(function (f) { f(); }); }
  function answer(r) { return r.json().then(function (j) { if (!r.ok) throw new Error(j.error || "Vela could not do that."); return j; }); }
  function words(x) { return x instanceof TypeError ? "Vela does not answer." : x.message; }
  function load() {
    if (why()) return Promise.resolve();
    if (waiting) { again = true; return Promise.resolve(); }
    waiting = true;
    return fetch("api/ctfd").then(answer).then(function (s) { state = s; trouble = ""; }, function (x) { trouble = words(x); })
      .then(function () { waiting = false; tell(); if (again) { again = false; load(); } });
  }
  function order(body) {
    if (!cfg) return Promise.reject(new Error("This is a demo: nothing is saved."));
    return fetch("api/ctfd", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(body) }).then(answer)
      .then(function (j) { return load().then(function () { return j; }); });
  }
  var started = false;
  function start(feed) {
    if (started) return; started = true;
    feed.on("ctfd", load); feed.on("instances", function () { if (state && trouble) load(); });
    load(); setInterval(load, 20000);
  }
  /* A button that asks once more, in place, before it does something a class would notice. */
  function sure(b) {
    if (!b.dataset.sure || b.classList.contains("sure")) return true;
    var was = b.textContent; b.textContent = b.dataset.sure; b.classList.add("sure");
    setTimeout(function () { if (b.isConnected) { b.textContent = was; b.classList.remove("sure"); } }, 6000);
    return false;
  }
  function btn(act, label, more) { return '<button type="button" data-act="' + act + '"' + (more || "") + ">" + label + "</button>"; }
  function named(n) { return ' data-name="' + esc(n) + '"'; }
  function count(n, one) { return n + " " + one + (n === 1 ? "" : "s"); }

  Vela.panels["ctfd"] = {
    title: "CTFd", caption: "The scoreboard: students, teams, scores, and who may sign in. A team's score is the sum of what its members solved, each challenge once.",
    mount: function (body, feed, head) {
      body.classList.add("ctf");
      body.innerHTML = '<div class="cf-why ct-how"></div><div class="cf-pw" hidden></div><p class="cf-say" role="status"></p><div class="cf-main"></div>';
      var main = body.querySelector(".cf-main"), pw = body.querySelector(".cf-pw"), say = body.querySelector(".cf-say"), blocked = why(), open = {}, cards = [];
      body.querySelector(".cf-why").innerHTML = blocked;
      function speak(t, bad) { say.textContent = t || ""; say.className = "cf-say" + (bad ? " bad" : ""); }

      function member(m, team) {
        var alone = m.name === team, student = /^student-/.test(m.name), teams = "";
        for (var i = 1; i < 13; i++) teams += '<option value="team-' + i + '"' + (team === "team-" + i ? " selected" : "") + ">Team " + i + "</option>";
        return '<div class="cf-who"><b>' + esc(m.name) + '</b><span class="cf-door ' + (m.open ? "open" : "shut") + '">' + (m.open ? "CAN SIGN IN" : "LOCKED") + "</span>" +
          (blocked ? "" : (state.door === "open" ? "" : m.open ? btn("lock", "Lock", named(m.name)) : btn("open", "Let in", named(m.name))) + btn("password", "New password", named(m.name) + ' data-sure="Yes, change it"') +
            (student ? '<select data-act="team"' + named(m.name) + ' aria-label="Team of ' + esc(m.name) + '"><option value="alone"' + (alone ? " selected" : "") + ">Plays alone</option>" + teams + "</select>" : "") +
            btn("remove", "Remove", named(m.name) + ' data-sure="Yes, remove ' + esc(m.name) + '"')) + "</div>";
      }
      function draw() {
        if (main.contains(document.activeElement) && /SELECT|INPUT/.test(document.activeElement.tagName) || main.querySelector(".sure")) return;   // never redraw under someone's hands
        head.querySelector(".count").textContent = state ? state.teams.length + " on the scoreboard" : "";
        if (trouble) speak(trouble, true); else if (say.classList.contains("bad") && say.dataset.load) speak("");
        say.dataset.load = trouble ? "1" : "";
        if (!state) { main.innerHTML = blocked || trouble ? "" : '<p class="dim">Asking CTFd…</p>'; return; }
        var s = state, now = Date.now() / 1000, everyone = s.door === "open";
        main.innerHTML = '<div class="cf-bar">' + (cfg && cfg.ctfd ? '<a href="' + esc(cfg.ctfd) + '" target="_blank" rel="noopener">Open CTFd</a>' : "") +
          "<span>" + (everyone ? "Open to everyone." : "Opens for each student who finishes " + esc(s.game) + ".") + "</span>" +
          (blocked ? "" : everyone ? btn("shut-all", "Only those who finish") : btn("open-all", "Let everyone in", ' data-sure="Yes, let everyone in"') + btn("shut-all", "Lock everyone out", ' data-sure="Yes, lock everyone out"')) + "</div>" +
          (s.teams.length ? s.teams.map(function (t) {
            return '<details class="cf-row" data-team="' + esc(t.name) + '"' + (open[t.name] ? " open" : "") + "><summary><b>" + esc(t.name) + "</b><span>" + t.solved + " solved</span><span>" + count(t.points, "point") + '</span></summary><div class="cf-in">' +
              (t.last ? '<span class="dim">Last solved: ' + esc(t.last_title) + ", " + ago(now - t.last) + "</span>" : "") + t.members.map(function (m) { return member(m, t.name); }).join("") +
              (blocked ? "" : '<div class="cf-who">' + btn("reset", "Reset scores", named(t.name) + ' data-sure="Yes, clear ' + esc(t.name) + '"') + "</div>") + "</div></details>";
          }).join("") : '<p class="dim">No accounts yet. Make some below.</p>') +
          (blocked ? "" : '<div class="cf-bar" style="margin-top:14px"><input type="number" class="n" min="1" max="40" value="24" aria-label="How many accounts"><select class="kind" aria-label="Kind of account"><option value="student">students</option><option value="team">team sign-ins</option></select>' + btn("accounts", "Make accounts") + "</div>" +
            '<div class="cf-bar"><span>Teams of</span><input type="number" class="size" min="1" max="12" value="3" aria-label="Students per team">' + btn("deal", "Put students in teams", ' data-sure="Yes, move everyone"') + btn("solo", "Everyone plays alone", ' data-sure="Yes, move everyone"') + "</div>" +
            '<div class="cf-bar">' + btn("reset", "Reset every score", named("everyone") + ' data-sure="Yes, clear every score"') + (s.undo ? btn("undo", "Undo last reset") : "") + btn(s.frozen ? "unfreeze" : "freeze", s.frozen ? "Unfreeze scoreboard" : "Freeze scoreboard") + "</div>") +
          (s.frozen ? '<p class="ct-how">Frozen: students see the scores from before the freeze. This panel shows the real ones.</p>' : "") +
          (s.log.length ? '<ul class="cf-log">' + s.log.map(function (l) { return "<li>" + ago(now - l.at) + ": " + esc(l.by) + " " + esc(l.what) + "</li>"; }).join("") + "</ul>" : "");
      }
      body.addEventListener("toggle", function (e) { if (e.target.dataset.team) open[e.target.dataset.team] = e.target.open; }, true);

      function showCards(made, kept) {
        cards = made; pw.hidden = !made.length;
        pw.innerHTML = "<b>Copy or print these now. Vela can't show them again.</b><table>" + made.map(function (m) { return "<tr><td>" + esc(m.name) + "</td><td>" + esc(m.password) + "</td></tr>"; }).join("") + "</table>" +
          '<div class="cf-bar" style="margin:0">' + btn("print", "Print cards") + btn("copy", "Copy") + btn("done", "Done") + "</div>";
        if (kept) speak(count(kept, "account") + " already there, unchanged.");
      }
      function print() {
        var f = document.createElement("iframe"); f.style.cssText = "position:fixed;width:0;height:0;border:0"; document.body.appendChild(f);
        f.contentDocument.write("<!doctype html><title>Sign-in cards</title><style>body{font:15px system-ui;display:grid;grid-template-columns:1fr 1fr;gap:12px}div{border:1px dashed #555;padding:14px;break-inside:avoid}b{font:700 19px monospace}</style>" +
          cards.map(function (m) { return "<div>" + esc(cfg.ctfd) + "<br>Name: <b>" + esc(m.name) + "</b><br>Password: <b>" + esc(m.password) + "</b></div>"; }).join(""));
        f.contentDocument.close(); f.contentWindow.focus(); f.contentWindow.print(); setTimeout(function () { f.remove(); }, 60000);
      }
      function run(what, b) {
        if (b) b.disabled = true;
        speak("Working…");
        order(what).then(function (j) {
          speak(what.do === "undo" ? count(j.back, "solve") + " put back." : what.do === "reset" ? count(j.cleared, "solve") + " cleared and saved." : "Done.");
          if (j.made) showCards(j.made, j.kept);
        }, function (x) { speak(words(x), true); }).then(function () { if (b && b.isConnected) { b.disabled = false; b.classList.remove("sure"); } if (document.activeElement && main.contains(document.activeElement)) document.activeElement.blur(); draw(); });
      }
      body.addEventListener("click", function (e) {
        var b = e.target.closest("button[data-act]"); if (!b || !sure(b)) return;
        var a = b.dataset.act, name = b.dataset.name;
        if (a === "print") return print();
        if (a === "copy") { var t = cards.map(function (m) { return m.name + "\t" + m.password; }).join("\n"); return void navigator.clipboard.writeText(t).then(function () { speak("Copied."); }, function () { speak("The browser did not allow copying.", true); }); }
        if (a === "done") { cards = []; pw.hidden = true; pw.innerHTML = ""; return; }
        run(a === "open" || a === "lock" ? { do: "door", name: name, to: a === "open" ? "open" : "shut" } : a === "open-all" || a === "shut-all" ? { do: "door", name: "everyone", to: a === "open-all" ? "open" : "shut" } :
          a === "accounts" ? { do: a, kind: main.querySelector(".kind").value, count: +main.querySelector(".n").value } : a === "deal" ? { do: "deal", size: Math.round(+main.querySelector(".size").value) } :
          a === "solo" ? { do: "deal", size: 1 } : { do: a, name: name }, b);
      });
      body.addEventListener("change", function (e) { if (e.target.dataset.act === "team") run({ do: "team", name: e.target.dataset.name, team: e.target.value }); });
      watchers.push(draw); draw(); start(feed);
    }
  };

  Vela.panels["challenge-editor"] = {
    title: "Challenge editor", caption: "Write, change, show and hide the challenges students see in CTFd.",
    mount: function (body, feed, head) {
      body.classList.add("ce");
      var blocked = why(), cur = null, dirty = false, game = [];
      body.innerHTML = '<div><div class="ct-how" style="margin-top:0">' + blocked + '</div><div class="cf-bar">' + btn("new", "New challenge") + btn("starter", "Add the starter set") + btn("load", "Load a file") + btn("file", "Save all to a file") +
        '<input type="file" accept=".json,application/json" hidden></div><p class="cf-say" role="status"></p></div><div class="ce-main"><div class="ce-list"></div><form></form></div>';
      var list = body.querySelector(".ce-list"), form = body.querySelector("form"), say = body.querySelector(".cf-say"), pick = body.querySelector("input[type=file]");
      if (cfg && blocked) { body.querySelector(".cf-bar").hidden = true; body.querySelector(".ce-main").hidden = true; }
      function speak(t, bad) { say.textContent = t || ""; say.className = "cf-say" + (bad ? " bad" : ""); }
      function f(n) { return form.elements[n]; }

      function drawList() {
        var all = state ? state.challenges : [];
        head.querySelector(".count").textContent = state ? count(all.length, "challenge") : "";
        var groups = []; all.forEach(function (c) { if (groups.indexOf(c.group) < 0) groups.push(c.group); });
        var auto = state ? state.game : "", shut = {};          // the game's own levels are many and need no editing: folded away, last
        list.querySelectorAll("details").forEach(function (d) { shut[d.dataset.group] = !d.open; });
        groups.sort(function (a, b) { return (a === auto) - (b === auto); });
        list.innerHTML = groups.map(function (g) {
          var fold = shut[g] === undefined ? g === auto : shut[g];
          return '<details data-group="' + esc(g) + '"' + (fold ? "" : " open") + "><summary>" + esc(g) + "</summary>" + all.filter(function (c) { return c.group === g; }).map(function (c) { return '<button type="button" class="ce-item" data-id="' + c.id + '" aria-current="' + (!!cur && cur.id === c.id) + '"><span>' + esc(c.title) + "</span><small>" + count(c.points, "point") + " · " + (c.hidden ? "hidden" : count(c.solves, "solve")) + "</small></button>"; }).join("") +
            '<div class="cf-bar">' + btn("show-group", "Show all", named(g)) + btn("hide-group", "Hide all", named(g) + ' data-sure="Yes, hide them"') + "</div></details>";
        }).join("") || '<p class="dim">No challenges yet. Write one, or add the starter set: eight for the practice stores, ready to use.</p>';
        var row = cur && all.filter(function (c) { return c.id === cur.id; })[0], h = form.querySelector("[data-act=toggle]");
        if (row && h) { cur.hidden = row.hidden; h.textContent = row.hidden ? "Show to students" : "Hide from students"; }
      }
      function builtIns(tool, now) {
        var B = Vela.builtIn, o = [];
        if (tool === "dvwa") o = B.dvwa.map(function (n) { return [n, n]; });
        if (tool === "null-society") o = game.map(function (l) { return [l.key, l.title]; });
        if (tool === "juice-shop") o = B["juice-shop"].map(function (r) { return [r[0], "★".repeat(r[1]) + " " + r[0] + (r[3] ? "" : " (does not work here)"), !r[3]]; });
        if (now && !o.some(function (x) { return x[0] === now; })) o.unshift([now, now]);
        return o.map(function (x) { return '<option value="' + esc(x[0]) + '"' + (x[0] === now ? " selected" : "") + (x[2] && x[0] !== now ? " disabled" : "") + ">" + esc(x[1]) + "</option>"; }).join("");
      }
      var HELP = { "question": "You write the question and the answer.", "juice-shop": "Juice Shop's flaws are built in. Pick one and tell your own story. Vela sees the solve in the team's store, so it needs no answer.",
        "dvwa": "DVWA can't report a solve. Ask for something only a student who did it would know.", "null-society": "A level of the terminal game. Vela sees the solve, so it needs no answer." };
      function draw(c) {
        cur = c; dirty = false;
        if (!c) { form.innerHTML = '<p class="dim">Pick a challenge to change it, or write a new one.</p>'; drawList(); return; }
        var auto = c.tool === "juice-shop" || c.tool === "null-society";
        form.innerHTML = '<label>Title<input name="title" maxlength="80" required></label><div class="ce-two"><label>Tool<select name="tool">' + Object.keys(TOOLS).map(function (k) { return '<option value="' + k + '"' + (k === c.tool ? " selected" : "") + ">" + TOOLS[k] + "</option>"; }).join("") +
          '</select></label><label>Points<input name="points" type="number" min="0" max="10000" required></label></div><p class="ce-note">' + HELP[c.tool] + "</p>" +
          (c.tool === "question" ? "" : '<label>Built-in challenge<select name="built_in"><option value="">Pick one</option>' + builtIns(c.tool, c.built_in) + '</select></label><p class="ce-note task"></p>') +
          '<label>Group (students see challenges under this heading)<input name="group" maxlength="60" placeholder="' + esc(TOOLS[c.tool]) + '"></label><label>Story<textarea name="story" rows="4" maxlength="8000"></textarea></label><label>Hints, one per line<textarea name="hints" rows="2"></textarea></label>' +
          (auto ? "" : '<label>Answers, one per line. Any of them counts<textarea name="answers" rows="2"></textarea></label><label class="tick"><input type="checkbox" name="capitals">Capital letters must match</label>') +
          (c.other_answers ? '<p class="ce-note">It also has ' + count(c.other_answers, "answer") + " set up in CTFd itself. Vela leaves those alone.</p>" : "") +
          '<label>Course standards (only you see these)<input name="standards" list="ce-std" placeholder="apcyb:5.6, netplus:4.3"></label><datalist id="ce-std">' + Object.keys(Vela.standards.items).map(function (k) { return '<option value="' + k + '">' + esc(Vela.standards.items[k]) + "</option>"; }).join("") + "</datalist>" +
          '<div class="cf-bar" style="margin:0"><button type="submit" class="main">Save</button>' + (c.id ? btn("toggle", c.hidden ? "Show to students" : "Hide from students") + btn("delete", "Delete", ' data-sure="Yes, delete it and its solves"') : "") + "</div>" + (c.id ? "" : '<p class="ce-note">A new challenge stays hidden until you show it.</p>');
        ["title", "points", "group", "story"].forEach(function (n) { f(n).value = c[n] == null ? "" : c[n]; });
        f("hints").value = (c.hints || []).join("\n"); f("standards").value = (c.standards || []).join(", ");
        if (f("answers")) { f("answers").value = (c.answers || []).join("\n"); f("capitals").checked = !!c.capitals; }
        task(); drawList();
      }
      function task() {
        var p = form.querySelector(".task"); if (!p) return;
        var r = Vela.builtIn["juice-shop"].filter(function (x) { return cur.tool === "juice-shop" && x[0] === f("built_in").value; })[0];
        p.textContent = r ? "Juice Shop's own task: " + r[4] : ""; p.hidden = !r;
      }
      function read() {
        return { title: f("title").value, tool: f("tool").value, built_in: f("built_in") ? f("built_in").value : "", points: f("points").value === "" ? "" : +f("points").value, group: f("group").value, story: f("story").value,
          hints: f("hints").value.split("\n"), standards: f("standards").value, answers: f("answers") ? f("answers").value.split("\n") : [], capitals: !!f("capitals") && f("capitals").checked };
      }
      function leave() { return !dirty || (speak("Save your changes first, or press New challenge or your pick again to drop them.", true), dirty = false); }
      function openOne(id) {
        if (!cfg) return draw(Object.assign({ story: "", hints: [], answers: [] }, state.challenges.filter(function (c) { return c.id === id; })[0]));
        fetch("api/ctfd/challenge?id=" + id).then(answer).then(function (c) { speak(""); draw(c); }, function (x) { speak(words(x), true); });
      }
      function run(what, done) { speak("Working…"); return order(what).then(done, function (x) { speak(words(x), true); }); }
      function loaded(j) { speak(count(j.added, "challenge") + " added, hidden until you press Show all." + (j.skipped ? " " + j.skipped + " already here." : "") + (j.need_answers ? " " + count(j.need_answers, "question") + (j.need_answers === 1 ? " still needs" : " still need") + " an answer." : "")); }

      form.addEventListener("input", function (e) {
        dirty = true;
        if (e.target.name === "tool") { var c = Object.assign({}, cur, read(), { built_in: "" }); c.standards = c.standards.split(/,\s*/).filter(Boolean); draw(c); dirty = true; }
        if (e.target.name === "built_in") { task(); if (!f("title").value) f("title").value = e.target.selectedOptions[0].textContent.replace(/^★+ /, ""); }
      });
      form.addEventListener("submit", function (e) {
        e.preventDefault();
        var noAnswer = f("answers") && !f("answers").value.trim() && !cur.other_answers;
        run({ do: "save", id: cur.id, challenge: read() }, function (j) { dirty = false; openOne(j.id); setTimeout(function () { speak(noAnswer ? "Saved. Nobody can solve it yet: it needs an answer." : "Saved."); }, 300); });
      });
      body.addEventListener("click", function (e) {
        var item = e.target.closest(".ce-item"), b = e.target.closest("button[data-act]");
        if (item) { if (leave()) openOne(+item.dataset.id); return; }
        if (!b || !sure(b)) return;
        var a = b.dataset.act;
        if (a === "new") { if (leave()) { speak(""); draw({ tool: "question", points: 10 }); f("title").focus(); } }
        if (a === "toggle") { if (!leave()) return; var to = cur.hidden ? "show" : "hide"; run({ do: to, id: cur.id }, function () { speak(to === "hide" ? "Hidden from students." : "Students can see it."); }); }
        if (a === "delete") run({ do: "delete", id: cur.id }, function () { speak("Deleted."); draw(null); });
        if (a === "show-group" || a === "hide-group") run({ do: a.slice(0, 4), group: b.dataset.name }, function (j) { speak(a === "hide-group" ? "Hidden from students." : "Students can see them." + (j.need_answers ? " " + count(j.need_answers, "question") + " stayed hidden: no answer yet." : "")); });
        if (a === "load") pick.click();
        if (a === "starter") fetch("challenges/starter-challenges.json").then(answer).then(function (j) { return run({ do: "load", file: j }, loaded); }, function (x) { speak(words(x), true); });
        if (a === "file") fetch("api/ctfd/file").then(answer).then(function (j) {
          var l = document.createElement("a"); l.href = URL.createObjectURL(new Blob([JSON.stringify(j, null, 1)], { type: "application/json" })); l.download = "vela-challenges.json"; l.click(); URL.revokeObjectURL(l.href);
          speak("Saved to a file. Answers are left out, so you can share it.");
        }).catch(function (x) { speak(words(x), true); });
      });
      pick.addEventListener("change", function () {
        var file = pick.files[0]; pick.value = ""; if (!file) return;
        file.text().then(JSON.parse).then(function (j) { return run({ do: "load", file: j }, loaded); }, function () { speak("That is not a Vela challenge file.", true); });
      });
      feed.on("instances", function (d) { d.forEach(function (x) { x.instances.forEach(function (i) { if (i.tool === "null-society") game = i.levels || []; }); }); });
      watchers.push(function () { drawList(); if (trouble) speak(trouble, true); });
      draw(null); start(feed);
    }
  };
})();
