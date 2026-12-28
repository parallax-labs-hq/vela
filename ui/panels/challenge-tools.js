/* Panels: Juice Shop and DVWA (ADR 0008): what vela-instances on ep-10 last reported, and for a
   signed-in admin over https the buttons that send it an order (ADR 0009). vela-store checks every order itself. */
(function () {
  "use strict";
  var Vela = window.Vela, QUIET = 70;   // seconds without a report (one comes every 20 s)
  var WORD = { up: "UP", starting: "STARTING", stopped: "STOPPED", quiet: "NO REPORT" }, LOOK = { up: "ok", starting: "warn", stopped: "off", quiet: "fail" };
  function esc(s) { return String(s == null ? "" : s).replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }
  function ago(sec) {
    var m = Math.floor(sec / 60), h = Math.floor(m / 60), d = Math.floor(h / 24);
    return d >= 1 ? d + (d === 1 ? " day ago" : " days ago") : h >= 1 ? h + " h ago" : m >= 1 ? m + " min ago" : "just now";
  }
  Vela.ctfTools = { esc: esc, ago: ago };
  function title(name) { return name === "store" ? "Class store" : name === "dvwa" ? "DVWA" : name.replace("team-", "Team "); }

  /* Why there are no buttons here, or "" when there are. */
  function blocked(device) {
    var cfg = window.VELA_CONFIG;
    if (!cfg) return "This is a demo, so it has no buttons.";
    if (!cfg.user) return "To get buttons here, turn on sign-in. On the Vela server, type:<pre>sudo vela-accounts add admin1 --level admin</pre>";
    if (!cfg.private) return cfg.https ? 'To get buttons here, <a href="' + esc(cfg.https) + '#challenges">open Vela over https</a>.' : "To get buttons here, turn on https. On the Vela server, type:<pre>sudo vela-https on</pre>";
    if (!device.orders_on) return esc(Vela.label(device.device)) + " is not taking orders from Vela. To pair it, type this on the Vela server and follow what it says:<pre>sudo vela-https pair " + esc(device.device) + "</pre>";
    return "";
  }
  function button(r, order, label, again) {
    return '<button type="button" class="mc-check" data-device="' + esc(r.device) + '" data-order="' + order + '" data-target="' + esc(r.name) + '"' + (again ? " data-again" : "") + ">" + label + "</button>";
  }
  var DOING = { reset: "Resetting", undo: "Putting progress back", start: "Starting", stop: "Stopping" };
  function lastOrder(r) { return (r.orders || []).filter(function (o) { return o.target === r.name || (o.target || "").split(":")[0] === r.name || (o.target === "teams" && /^team-/.test(r.name)); }).pop(); }
  function busy(r) { var o = lastOrder(r); return o && (o.state === "waiting" || o.state === "running") ? o : null; }
  function buttons(r) {
    if (r.why) return "";
    var o = busy(r), on = r.state !== "stopped";
    if (o) return '<p class="hw-item ct-busy" role="status">' + DOING[o.order] + "…</p>";
    var failed = lastOrder(r);
    return '<div class="mc-actions">' + (r.tool === "juice-shop" ? button(r, "reset", "Reset") + (r.saved && on ? button(r, "undo", "Undo last reset") : "") : "") +
      (on ? button(r, "stop", "Stop") : button(r, "start", "Start")) + "</div>" +
      (failed && failed.state === "failed" && r.now - failed.at < 300 ? '<p class="hw-item ct-failed">✕ ' + esc(failed.text || "That did not work.") + "</p>" : "");
  }

  /* Everything on the network that runs this tool: [{device, store, state, now, ...instance}] */
  function rows(devices, got, tool) {
    var out = [], since = (Date.now() - got) / 1000;
    devices.forEach(function (d) {
      var now = d.now + since, quiet = now - (d.received || d.now) > QUIET && Vela.feed.name === "live";
      d.instances.forEach(function (i) {
        if (i.tool === tool) out.push(Object.assign({}, i, { device: d.device, store: d.store, now: now, orders: d.orders, why: blocked(d), state: quiet ? "quiet" : i.state }));
      });
    });
    return out;
  }
  function state(r) { return '<span class="hw-state ' + LOOK[r.state] + '">' + WORD[r.state] + "</span>"; }

  function panel(tool, caption, empty, draw) {
    return {
      title: { "dvwa": "DVWA", "null-society": "Null Society" }[tool] || "Juice Shop", caption: caption,
      mount: function (body, feed, head) {
        var devices = [], got = Date.now(), asking = 0;
        body.classList.add("hw", "ct");
        body.addEventListener("click", function (e) {
          var b = e.target.closest("button[data-order]"); if (!b) return;
          if (b.hasAttribute("data-again")) {            // the whole class: ask once more, in place
            b.removeAttribute("data-again"); b.textContent = b.dataset.sure || "Yes, reset every team"; b.classList.add("ct-sure");
            asking = Date.now(); return;
          }
          asking = 0; b.disabled = true;
          fetch("api/orders", { method: "POST", headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ device: b.dataset.device, order: b.dataset.order, target: b.dataset.target }) })
            .then(function (r) { return r.json().then(function (j) { if (!r.ok) throw new Error(j.error); }); })
            .catch(function (x) {
              var p = document.createElement("p"); p.className = "hw-item ct-failed"; p.setAttribute("role", "alert");
              p.textContent = "✕ " + (x instanceof TypeError ? "Vela does not answer." : x.message);
              b.disabled = false; b.parentNode.insertAdjacentElement("afterend", p);
            });
        });
        function show() {
          if (Date.now() - asking < 8000) return;       // don't redraw under a question
          var list = rows(devices, got, tool), up = list.filter(function (r) { return r.state === "up"; }).length;
          body.innerHTML = list.length ? draw(list) : '<p class="dim">' + empty + "</p>";
          head.querySelector(".count").textContent = list.length ? up + " of " + list.length + " up" : "";
        }
        feed.on("instances", function (d) { devices = d; got = Date.now(); show(); });
        show();
        setInterval(show, 15000);
      }
    };
  }

  Vela.panels["juice-shop"] = panel("juice-shop",
    "The practice stores: which are running, and how far each team has got. A reset saves the team's progress first.",
    "No practice store has reported yet. On ep-10, <b>sudo vela-instances</b> lists the stores there.",
    function (list) {
      return list.map(function (r) {
        var known = typeof r.solved === "number", last = (r.recent || [])[0];
        return '<div class="hw-dev"><div class="hw-line"><b>' + title(r.name) + "</b>" + state(r) + '<span class="dim">' + esc(Vela.label(r.device)) + " port " + r.port + "</span></div>" +
          (known ? '<div class="ct-bar"><span class="ct-track" aria-hidden="true"><i style="width:' + Math.min(100, 100 * r.solved / Math.max(1, r.usable)) + '%"></i></span><span>' + r.solved + " of " + r.usable + " solved</span></div>" : "") +
          (known || r.reset ? '<p class="hw-item dim">' + [
            last ? "Last solved: " + esc(last.name) + ", " + ago(r.now - last.at) : known ? "Nothing solved yet" : "",
            r.reset ? "Reset " + ago(r.now - r.reset) : ""].filter(Boolean).join(" · ") + "</p>" : "") + buttons(r) + "</div>";
      }).join("") + (!list[0].why ? (list.some(function (r) { return /^team-/.test(r.name); })
        ? '<div class="mc-actions ct-all">' + button({ device: list[0].device, name: "teams" }, "reset", "Reset every team", true) + "</div>" : "") :
        '<div class="ct-how">' + list[0].why + "</div>" +
        '<p class="ct-how">To give a team a clean store, type this on ' + esc(Vela.label(list[0].device)) + ". Its progress is saved first, and <b>undo</b> puts it back.</p>" +
        "<pre>sudo vela-instances reset team-1</pre>");
    });

  /* A terminal game: every seat, and which of its locks are open. */
  Vela.panels["null-society"] = panel("null-society",
    "The terminal game: how far each student has got. Finishing it opens CTFd for them.",
    "The terminal game has not reported yet. It runs on ep-10.",
    function (list) {
      return list.map(function (r) {
        var levels = r.levels || [], o = busy(r), bad = lastOrder(r);
        var seats = (r.seats || []).map(function (s) {
          var n = Object.keys(s.done).length, all = levels.length && n === levels.length;
          var next = levels.filter(function (l) { return !s.done[l.key]; })[0], last = levels.filter(function (l) { return s.done[l.key]; }).sort(function (a, b) { return s.done[b.key] - s.done[a.key]; })[0];
          return '<div class="cg-seat"><span class="cg-name">' + esc(s.name) + '</span><span class="ct-track" title="' + esc(all ? "Finished" : next ? "Working on: " + next.title : "") + '"><i style="width:' + (100 * n / Math.max(1, levels.length)) + '%"></i></span><span class="cg-n">' + n + " of " + levels.length + "</span>" +
            '<span class="dim cg-last">' + (all ? "Finished" : last ? esc(last.title) + ", " + ago(r.now - s.done[last.key]) : "Not started") + "</span>" +
            (r.why || o || !n ? "<span></span>" : button({ device: r.device, name: r.name + ":" + s.name }, "reset", "Reset", true).replace("data-again", 'data-again data-sure="Yes, start ' + esc(s.name) + ' over"')) + "</div>";
        }).join("");
        return '<div class="hw-dev"><div class="hw-line"><b>' + esc(r.title || "Terminal game") + "</b>" + state(r) + '<span class="dim">' + esc(Vela.label(r.device)) + " port " + r.port + "</span></div>" + (seats || '<p class="dim">No seats yet.</p>') +
          (o ? '<p class="hw-item ct-busy" role="status">Resetting ' + esc(o.target.split(":")[1]) + "…</p>" : "") +
          (bad && bad.state === "failed" && r.now - bad.at < 300 ? '<p class="hw-item ct-failed">✕ ' + esc(bad.text || "That did not work.") + "</p>" : "") +
          (r.why ? '<div class="ct-how">' + r.why + "</div>" : seats && !o ? '<div class="mc-actions ct-all">' + button({ device: r.device, name: r.name + ":all" }, "reset", "Reset every seat", true).replace("data-again", 'data-again data-sure="Yes, start everyone over"') + "</div>" : "") + "</div>";
      }).join("");
    });

  Vela.panels["dvwa"] = panel("dvwa",
    "The class's practice site for short web security exercises. It keeps no score, so this shows only whether it is running.",
    "No DVWA has reported yet. On ep-10, <b>sudo vela-instances</b> shows whether it is running.",
    function (list) {
      return list.map(function (r) {
        return '<div class="hw-dev"><div class="hw-line"><b>DVWA</b>' + state(r) + '<span class="dim">' + esc(Vela.label(r.device)) + " port " + r.port + "</span></div>" + buttons(r) + "</div>";
      }).join("") + '<p class="ct-how">To clean it, open DVWA, go to <b>Setup / Reset DB</b> and select <b>Create / Reset Database</b>.</p>';
    });
})();
