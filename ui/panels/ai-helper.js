/* Panel: AI triage helper (ADR 0011). A small model on the Vela server suggests a stage, a priority and how sure
   it is for each group of alerts. People agree or disagree, with proof. It never changes an alert. */
(function () {
  "use strict";
  var Vela = window.Vela, D = Vela.desk, esc = D.esc;
  var STAGE = { recon: "Recon: looking around", access: "Access: trying to get in", action: "Action: doing something inside", not_an_attack: "Not an attack" };
  var PRIO = { 1: "1 · act now", 2: "2 · look soon", 3: "3 · can wait" }, VERDICT = { agree: "✓ Agree", disagree: "✕ Disagree", cant_tell: "? Can't tell" };
  var DEMO = { installed: true, on: true, secrets: false, waiting: 0, trouble: "", calls: [
    { id: 1, src: "192.0.2.66", rule: "VELA Port scan (many ports, one source)", count: 14, stage: "recon", priority: 2, confidence: 88, reason: "One address tried many ports on one target in a few seconds. That is looking around, not getting in.", evidence: [], answers: [{ by: "analyst 1", verdict: "agree", proof: "14 ports in 3 seconds, no sign-in" }] },
    { id: 2, src: "192.0.2.66", rule: "VELA SSH password guessing", count: 9, stage: "recon", priority: 3, confidence: 93, reason: "The source is only looking at what answers.", evidence: [], answers: [] }] };

  Vela.panels["ai-helper"] = {
    title: "AI triage helper",
    caption: "A small AI model on the Vela server reads each group of alerts and suggests what it is. It makes mistakes, and it never changes an alert: your team decides, with proof.",
    mount: function (body, feed, head) {
      body.classList.add("ctf", "ai");
      var box = D.box("api/helper", "helper", feed, 10000);
      if (!D.live) box.state = DEMO;
      body.innerHTML = '<p class="cf-say" role="status"></p><div class="ai-top"></div><div class="ai-calls"></div>';
      var top = body.querySelector(".ai-top"), list = body.querySelector(".ai-calls"), say = body.querySelector(".cf-say"), drafts = {};
      function speak(t, bad) { say.textContent = t || ""; say.className = "cf-say" + (bad ? " bad" : ""); }
      function draw() {
        if (box.trouble) speak(box.trouble, true);
        var s = box.state; if (!s) return;
        head.querySelector(".count").textContent = !s.installed ? "not installed" : s.on ? D.count(s.calls.length, "call") : "off";
        if (!s.installed) { top.innerHTML = '<p class="ct-how">The helper is not on this server yet. Connect the Vela server to the update network and type:</p><pre>sudo vela-helper on</pre>'; list.innerHTML = ""; return; }
        if (!top.querySelector(".sure")) top.innerHTML = '<div class="cf-bar"><b class="hw-state ' + (s.on ? "ok" : "off") + '">' + (s.on ? "ON" : "OFF") + "</b>" +
          (D.live && Vela.can("admin") ? '<button type="button" data-act="switch"' + (s.on || !s.calls.length ? "" : ' data-sure="Yes, start fresh"') + ">" + (s.on ? "Switch off" : "Switch on") + "</button>" : "") +
          "<span>" + (s.trouble ? "▲ " + esc(s.trouble) : s.waiting ? "Reading " + D.count(s.waiting, "group") + " of alerts…" : s.on ? "Waiting for new alerts." : "An admin switches it on for the class.") + "</span></div>" +
          (s.on || s.calls.length ? '<p class="ai-note">▲ At least one call in every run is wrong. Check each one against the alerts before you trust it.</p>' : "");
        if (D.busy(list)) return;
        list.innerHTML = s.calls.slice().reverse().map(function (c) {
          return '<article class="ai-call" data-id="' + c.id + '"><div class="dim">' + esc(c.rule) + " · from <span class=\"ip\">" + esc(c.src) + "</span> · " + D.count(c.count, "alert") + '</div><div class="ai-says"><b>' + STAGE[c.stage] + "</b><span>Priority " + PRIO[c.priority] +
            '</span><span class="ct-bar">' + c.confidence + '% sure<span class="ct-track"><i style="width:' + c.confidence + '%"></i></span></span></div><p>' + esc(c.reason) + "</p>" +
            (c.evidence.length ? '<div class="cf-bar"><span class="dim">Evidence it used:</span>' + c.evidence.map(function (id, i) { return '<button type="button" data-ev="' + esc(id) + '">Alert ' + (i + 1) + "</button>"; }).join("") + "</div>" : "") +
            (c.secret ? '<p class="ai-secret">Only admins see this: ' + (c.secret.wrong ? "✕ this call is WRONG. The rule says: " + esc(STAGE[c.secret.right]) + (c.secret.planted ? " (Vela planted this one)." : " (the model's own mistake).") : c.secret.right ? "✓ it matches the rule." : "Vela can't check this one.") + "</p>" : "") +
            (c.answers.length ? '<ul class="ts-list">' + c.answers.map(function (a) { return "<li><b>" + VERDICT[a.verdict] + "</b> <span class=\"dim\">" + esc(a.by) + ":</span> " + esc(a.proof) + "</li>"; }).join("") + "</ul>" : "") +
            (Vela.can("analyst") ? '<div class="cf-bar"><input class="ts-long" maxlength="500" placeholder="Your proof: what in the alerts shows it?" aria-label="Your proof" value="' + esc(drafts[c.id] || "") + '">' + Object.keys(VERDICT).map(function (v) { return '<button type="button" data-v="' + v + '">' + VERDICT[v] + "</button>"; }).join("") + "</div>" : "") + "</article>";
        }).join("") || (s.on ? '<p class="dim">No alerts since it was switched on.</p>' : "");
      }
      list.addEventListener("input", function (e) { drafts[e.target.closest(".ai-call").dataset.id] = e.target.value; });
      body.addEventListener("click", function (e) {
        var b = e.target.closest("button"); if (!b || !D.sure(b)) return;
        b.classList.remove("sure");
        if (b.dataset.act === "switch") return void box.post({ on: !box.state.on }).then(function () { drafts = {}; speak(""); }, function (x) { speak(D.words(x), true); });
        if (b.dataset.ev) { feed.emit("show-alert", b.dataset.ev); return; }
        if (b.dataset.v) {
          var card = b.closest(".ai-call"), id = +card.dataset.id;
          box.post({ call: id, verdict: b.dataset.v, proof: card.querySelector("input").value }).then(function () { delete drafts[id]; speak("Saved."); draw(); }, function (x) { speak(D.words(x), true); });
        }
      });
      box.watch(draw);
    }
  };
})();
