/*
 * Learning layer (design draft). Vela looks and works like an industry SOC.
 * The Parallax mark (the icon) is the "cheat button": it sits on things the way a minimize
 * button does, and nothing teaching-related appears until it is clicked.
 *
 *   On a panel's title bar (beside ⤢ and ✕):
 *     - panel at normal size: opens the analysis popup (the alert queue walks
 *       the selected alert through triage; other panels open a practice sheet)
 *     - panel full screen: opens or closes the learning pane on its left:
 *       what the tool is, its manuals and references (official docs,
 *       first, because real analysts learn from the manuals), learning
 *       targets, a walkthrough, key terms, questions, instructor notes. Expanding a panel never opens it alone.
 *   In the top bar: switches hover tooltips on or off for the whole screen
 *     (panel titles, severity, addresses, mode banner, view tabs), each with
 *     a plain definition and the standards it ties to, plus a Standards map
 *     button in the rail.
 *
 * Words: a view is the whole screen, a panel is one tool, the pane is the
 * learning content inside a full-screen panel (pending parallax's approval).
 * An admin can hide every icon (for assessments) with the "Learning icons"
 * switch in the Admin view's Action toolkit.
 *
 * Everything here also lives in Vela's documentation (docs/panels/), the
 * full reference; the icon is the shortcut, and every section links there.
 * Shortcut content is data: learn/content.js and learn/standards.js.
 */
(function () {
  "use strict";
  var Vela = window.Vela, S = Vela.standards, C = Vela.learn, feed = Vela.feed;
  if (!S || !C) return;

  var KEY_ON = "vela.learn.on", KEY_FW = "vela.learn.frameworks", KEY_T = "vela.learn.teacher";
  function get(k, d) { try { var v = localStorage.getItem(k); return v === null ? d : JSON.parse(v); } catch (e) { return d; } }
  function put(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) {} }
  function esc(x) { return String(x).replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }
  function $(sel, root) { return (root || document).querySelector(sel); }

  var ICON = "assets/parallax-mark.svg";
  // Vela's own docs hold everything; the icon is the shortcut into them.
  var DOCS = "https://github.com/parallax-labs-hq/vela/blob/main/docs/panels/";
  function slug(h) { return h.toLowerCase().replace(/[^a-z0-9 -]/g, "").replace(/ /g, "-"); }
  function docLink(id, h) { return DOCS + id + ".md" + (h ? "#" + slug(h) : ""); }
  var paneOpen = {};
  var fwOn = get(KEY_FW, S.frameworks.map(function (f) { return f.id; }));
  var teacher = Vela.can("admin") && get(KEY_T, false), on = false;
  var FW = {}; S.frameworks.forEach(function (f) { FW[f.id] = f; });
  function title(id) { return Vela.panels[id] ? Vela.panels[id].title : id; }

  // ---------- Standards chips ----------
  function chip(id) {
    var fw = id.split(":")[0], code = id.split(":")[1], f = FW[fw];
    return '<a class="std std-' + fw + '" href="' + f.src + '" target="_blank" rel="noopener" title="' + esc(f.name + " " + f.version) + '">' +
      '<span class="std-fw">' + esc(f.short) + '</span><span class="std-code">' + esc(code.replace("skill-", "Skill ")) + '</span><span class="std-title">' + esc(S.items[id]) + "</span></a>";
  }
  function visible(list) { return (list || []).filter(function (t) { return fwOn.indexOf(t.split(":")[0]) >= 0 && S.items[t]; }); }
  function targetsHTML(list) {
    var html = S.frameworks.filter(function (f) { return fwOn.indexOf(f.id) >= 0; }).map(function (f) {
      var l = visible(list).filter(function (t) { return t.indexOf(f.id + ":") === 0; });
      return l.length ? '<div class="std-group"><div class="std-group-name">' + esc(f.name) + ' <span class="dim">' + esc(f.version) + "</span></div>" + l.map(chip).join("") + "</div>" : "";
    }).join("");
    return html || '<p class="dim">No targets for the frameworks selected.</p>';
  }
  function fwFilter() {
    return '<div class="learn-fw" role="group" aria-label="Frameworks to show">' + S.frameworks.map(function (f) {
      return '<button type="button" class="std-' + f.id + '" data-fw="' + f.id + '" aria-pressed="' + (fwOn.indexOf(f.id) >= 0) + '" title="' + esc(f.name + " " + f.version) + '">' + esc(f.short) + "</button>";
    }).join("") + (Vela.can("admin") ? '<label class="learn-teacher"><input type="checkbox"' + (teacher ? " checked" : "") + "> Instructor notes</label>" : "") + "</div>";
  }
  // Manuals first: link the official docs, grouped the way an analyst's bookmarks would be.
  var KINDS = [["vendor", "Tool manuals"], ["standard", "Standards and references"], ["vela", "Vela runbooks and docs"]];
  function docsHTML(list) {
    return KINDS.map(function (k) {
      var l = (list || []).filter(function (d) { return d[2] === k[0]; }); if (!l.length) return "";
      return '<div class="doc-group"><div class="doc-kind">' + k[1] + "</div>" + l.map(function (d) {
        return '<a class="doc doc-' + k[0] + '" href="' + esc(d[1]) + '" target="_blank" rel="noopener"><span class="doc-ico" aria-hidden="true">▤</span>' + esc(d[0]) + '<span class="doc-host">' + esc(d[1].split("/")[2]) + "</span></a>";
      }).join("") + "</div>";
    }).join("");
  }
  function lookup(label, url) { return '<a class="lookup" href="' + esc(url) + '" target="_blank" rel="noopener">▤ ' + esc(label) + "</a>"; }
  function secD(id, tag, cls, h, body) {
    return '<section class="learn-sec ' + cls + '"><h3><span class="tag ' + cls + '">' + tag + "</span>" + esc(h) +
      '<a class="sec-doc" href="' + esc(docLink(id, h)) + '" target="_blank" rel="noopener" title="This section in the Vela docs">Vela docs ↗</a></h3>' + body + "</section>";
  }
  function sec(tag, cls, h, body) { return '<section class="learn-sec ' + cls + '"><h3><span class="tag ' + cls + '">' + tag + "</span>" + esc(h) + "</h3>" + body + "</section>"; }

  // ---------- Top bar switch ----------
  var btn = document.createElement("button");
  btn.type = "button"; btn.className = "learn-btn"; btn.setAttribute("aria-pressed", "false");
  btn.title = "Learning tooltips for this screen, tied to standards";
  btn.innerHTML = '<img src="' + ICON + '" alt="" width="26" height="26"><span class="learn-btn-label">LEARN</span><span class="learn-btn-state">OFF</span>';
  $(".topbar .brand").appendChild(btn);
  btn.addEventListener("click", function () { setOn(!on); });

  // Standards map button in the rail (learning layer only)
  var rail = document.getElementById("rail"), mapBtn = document.createElement("button");
  mapBtn.type = "button"; mapBtn.className = "learn-map-btn"; mapBtn.innerHTML = '<span class="ico">◎</span><span>Standards map</span>';
  if (rail) rail.insertBefore(mapBtn, rail.querySelector(".rail-head"));
  mapBtn.addEventListener("click", function () { openDialog("Standards map", mapHTML(), "map"); });

  function setOn(v) {
    on = v; put(KEY_ON, on);
    document.body.classList.toggle("learn-on", on);
    btn.setAttribute("aria-pressed", String(on));
    btn.querySelector(".learn-btn-state").textContent = on ? "ON" : "OFF";
    if (!on) hideTip();
  }

  // ---------- 1. Tooltips ----------
  var TIPS = [
    { sel: ".panel-head .title", get: function (el) { var id = el.closest(".panel").dataset.mod; return C[id] && { h: title(id), p: C[id].what, t: C[id].targets.slice(0, 4) }; } },
    { sel: ".rail button[data-mod]", get: function (el) { var id = el.dataset.mod; return C[id] && { h: title(id), p: C[id].what, t: C[id].targets.slice(0, 4) }; } },
    { sel: ".sev", get: function () { return { h: "Severity", p: "How serious the rule's author rates a match: LOW, MED, HIGH, CRIT. It describes the rule, not whether the attack worked.", t: ["apcyb:3.5", "ccna:4.5"] }; } },
    { sel: ".ip", get: function () { return { h: "IP address", p: "The network address of a device. Vela's demo uses documentation ranges (RFC 5737) that never appear on real networks.", t: ["netplus:1.7", "ccna:1.6", "apnet:2.2"] }; } },
    { sel: ".mode-banner", get: function () { return feed.mode === "LIVE"
      ? { h: "LIVE mode", p: "Real sensors watching an authorized network. Read-only: Vela never changes the network it watches.", t: ["netplus:3.2", "apnet:4.5"] }
      : { h: "TEST mode", p: "Sandbox traffic only. A scripted scenario runs through the real sensors; nothing reaches a real network.", t: ["apcyb:3.5"] }; } },
    { sel: ".views a", get: function () { return { h: "View", p: "A screen layout of panels for one job: the wall, the network, the analyst desk. One view per monitor.", t: [] }; } },
    { sel: ".story", get: function () { return { h: "Scenario step", p: "Where the practice attack is right now, and what a defender should look for.", t: ["apcyb:skill-3.D", "netplus:5.1"] }; } }
  ];
  var tip = document.createElement("div"); tip.className = "learn-tip"; tip.hidden = true; tip.setAttribute("role", "tooltip");
  document.body.appendChild(tip);
  var tipFor = null;
  function hideTip() { tip.hidden = true; tipFor = null; }
  document.addEventListener("mouseover", function (e) {
    if (!on) return;
    for (var i = 0; i < TIPS.length; i++) {
      var el = e.target.closest(TIPS[i].sel); if (!el) continue;
      if (el === tipFor) return;
      var d = TIPS[i].get(el); if (!d) return;
      tipFor = el;
      tip.innerHTML = '<div class="learn-tip-h"><img src="' + ICON + '" alt="" width="20" height="20">' + esc(d.h) + "</div><p>" + esc(d.p) + "</p>" +
        (visible(d.t).length ? '<div class="learn-tip-std">' + visible(d.t).map(function (t) {
          return '<span class="std-mini std-' + t.split(":")[0] + '">' + esc(FW[t.split(":")[0]].short) + " " + esc(t.split(":")[1].replace("skill-", "Skill ")) + "</span>"; }).join("") + "</div>" : "");
      tip.hidden = false;
      var r = el.getBoundingClientRect(), w = tip.offsetWidth, h = tip.offsetHeight;
      var x = Math.min(window.innerWidth - w - 8, Math.max(8, r.left)), y = r.bottom + 8;
      if (y + h > window.innerHeight - 8) y = Math.max(8, r.top - h - 8);
      tip.style.left = x + "px"; tip.style.top = y + "px";
      return;
    }
    if (tipFor && !e.target.closest(".learn-tip")) hideTip();
  });
  document.addEventListener("scroll", hideTip, true);

  // ---------- 2. Analysis popup ----------
  var alertsById = {};
  feed.on("alert", function (a) { alertsById[a.event.id] = a; });

  var dlg = document.createElement("div");
  dlg.className = "library learn-dlg"; dlg.hidden = true;
  dlg.innerHTML = '<div class="lib-box" role="dialog" aria-modal="true" aria-labelledby="learn-dlg-h"><div class="learn-dlg-head"><img src="' + ICON + '" alt="" width="40" height="40">' +
    '<div><div class="learn-kicker">LEARN</div><h2 id="learn-dlg-h"></h2></div><button type="button" class="learn-close" aria-label="Close">✕</button></div><div class="learn-dlg-body"></div></div>';
  document.body.appendChild(dlg);
  var dlgKind = null;
  function openDialog(h, html, kind) { dlgKind = kind; $("#learn-dlg-h").textContent = h; $(".learn-dlg-body", dlg).innerHTML = html; dlg.hidden = false; }
  function closeDialog() { dlg.hidden = true; dlgKind = null; }
  dlg.addEventListener("click", function (e) { if (e.target === dlg || e.target.closest(".learn-close")) closeDialog(); });
  document.addEventListener("keydown", function (e) { if (e.key === "Escape") closeDialog(); });

  var PORTS = { 21: "FTP: file transfer, unencrypted", 22: "SSH: remote command line", 23: "Telnet: remote command line, unencrypted", 53: "DNS: name lookups",
    67: "DHCP: hands out addresses", 80: "HTTP: web, unencrypted", 443: "HTTPS: web, encrypted", 445: "SMB: Windows file sharing", 3306: "MySQL database", 8080: "HTTP on an alternate port" };
  var SEVW = { 1: "LOW", 2: "MED", 3: "HIGH", 4: "CRIT" };

  function alertAnalysis() {
    var li = $('#workspace .panel[data-mod="alert-queue"] li[aria-selected="true"]') || $('#workspace .panel[data-mod="alert-queue"] li');
    var a = li && alertsById[li.dataset.id];
    if (!a) return '<p class="dim">Select an alert in the alert queue, then open this again.</p>';
    var tech = a.threat && a.threat.technique, port = a.destination ? a.destination.port : null;
    var reveal = function (html) { return '<details class="learn-answer"><summary>Check against what Vela recorded</summary><div>' + html + "</div></details>"; };
    var attackStep = ["What were they trying to do", lookup("MITRE ATT&CK: browse techniques", "https://attack.mitre.org/techniques/enterprise/") + " Which tactic and technique fit this behavior?" + reveal(tech ? '<a href="https://attack.mitre.org/techniques/' + esc(tech.id) + '/" target="_blank" rel="noopener">' + esc(tech.id) + " " + esc(tech.name) + "</a> in MITRE ATT&amp;CK." : "No ATT&amp;CK technique tagged. What might it be?")];
    var callStep = ["Make the call", lookup("NIST SP 800-61 Rev. 3: incident response", "https://csrc.nist.gov/pubs/sp/800/61/r3/final") + ' <div class="learn-call" role="radiogroup" aria-label="Your decision">' + ["Escalate to a case", "Close as a false positive", "Watch"].map(function (c, i) {
        return '<label><input type="radio" name="learn-call" value="' + i + '"> ' + c + "</label>"; }).join("") + "</div>" +
        '<textarea class="learn-notes" rows="3" placeholder="Why? Write it as you would in a case note."></textarea>'];
    var q = (a.osquery || {}).question;
    var steps = !a.source ? [   // ANIMUS host alert: a change on this computer, not traffic
      ["Read the rule", lookup("Vela ADR 0005: how Animus raises host alerts", "https://github.com/parallax-labs-hq/vela/blob/main/docs/decisions/0005-animus-host-sensor.md") + " What kind of change does this rule watch for?" + reveal("<strong>" + esc(a.rule.name) + "</strong> rated " + SEVW[a.event.severity] + ".")],
      ["What changed", lookup("osquery schema: the " + esc(q || "") + " table", "https://osquery.io/schema/") + " Which columns describe the new row? Read them in the raw event under osquery.row." + reveal(esc(a.message || ""))],
      ["Who made it", "Did you, an update, or an installer make this change just now? Check the program's folder and publisher before you decide." + reveal("Removing a startup item, service, task or account you did not create is a decision for the machine's owner. Animus only watches; it never changes the machine.")],
      attackStep, callStep
    ] : [
      ["Read the rule", lookup("Suricata manual: how a rule is written", "https://docs.suricata.io/en/latest/rules/intro.html") + " Find the rule's action, protocol and message, then compare." + reveal("<strong>" + esc(a.rule.name) + "</strong> rated " + SEVW[a.event.severity] + ". " + esc(a.message || "")) ],
      ["Who talked to whom", lookup("Vela event schema: source and destination fields", "https://github.com/parallax-labs-hq/vela/blob/main/docs/event-schema.md") + " Read source.ip and destination.ip in the raw event." + reveal('<span class="ip">' + esc(a.source.ip) + "</span> → <span class=\"ip\">" + esc(a.destination.ip) + "</span> seen by sensor " + esc(Vela.label(a.vela.sensor)) +
        ". Find both on the network map: are they endpoints or network appliances?")],
      ["Which service", lookup("IANA port registry: look up port " + port, "https://www.iana.org/assignments/service-names-port-numbers/service-names-port-numbers.xhtml?search=" + port) + " What service normally uses it?" + reveal((a.network && a.network.transport ? esc(a.network.transport.toUpperCase()) + " " : "") + "port " + port + (PORTS[port] ? " (" + esc(PORTS[port]) + ")" : "") + ". Is that service expected on the target?")],
      attackStep,
      ["Check the context", lookup("Suricata manual: EVE JSON event types", "https://docs.suricata.io/en/latest/output/eve/eve-json-format.html") + " Open the event stream around " + esc(new Date(a["@timestamp"]).toLocaleTimeString()) + ". What happened just before and after?"],
      callStep
    ];
    return '<p class="learn-ref">' + lookup("Full reference: Vela docs, Alert queue", docLink("alert-queue")) + "</p>" +
      '<p class="dim">Data: ' + esc(a.vela.mode) + " · " + esc(a.vela.source) + ". Look it up in the manual first, then check against what Vela recorded. That is how analysts learn a new tool.</p>" +
      '<ol class="learn-steps">' + steps.map(function (s) { return "<li><h4>" + s[0] + "</h4><div>" + s[1] + "</div></li>"; }).join("") + "</ol>" +
      '<div class="learn-dlg-foot"><button type="button" class="learn-copy">Copy my notes</button><span class="dim learn-copied" hidden>Copied.</span></div>' +
      sec("STANDARDS", "every", "This analysis practices", targetsHTML(C["alert-queue"].targets));
  }
  function practiceSheet(id) {
    var c = C[id];
    return '<p class="learn-ref">' + lookup("Full reference: Vela docs, " + title(id), docLink(id)) + "</p>" +
      '<p class="dim">Answer from what the panel shows right now. Use the manuals below; a real analyst would.</p>' +
      sec("WHERE TO LOOK", "docs", "Manuals and references", docsHTML(c.docs)) + '<ol class="learn-steps">' + c.questions.map(function (q) {
      return "<li><h4>" + esc(q) + '</h4><textarea class="learn-notes" rows="2"></textarea></li>'; }).join("") + "</ol>" +
      '<div class="learn-dlg-foot"><button type="button" class="learn-copy">Copy my answers</button><span class="dim learn-copied" hidden>Copied.</span></div>' +
      sec("STANDARDS", "every", "This sheet practices", targetsHTML(c.targets));
  }
  dlg.addEventListener("click", function (e) {
    if (!e.target.closest(".learn-copy")) return;
    var title = $("#learn-dlg-h").textContent, lines = [title, ""];
    dlg.querySelectorAll(".learn-steps > li").forEach(function (li, i) {
      var q = $("h4", li).textContent, r = $("input[type=radio]:checked", li), t = $("textarea", li);
      if (r || (t && t.value)) lines.push((i + 1) + ". " + q + ": " + (r ? r.parentNode.textContent.trim() + ". " : "") + (t ? t.value : ""));
    });
    try { navigator.clipboard.writeText(lines.join("\n")).then(function () { $(".learn-copied", dlg).hidden = false; }); } catch (err) {}
  });

  // Parallax mark button on every panel title bar
  document.querySelectorAll("#workspace .panel, .panel").forEach(addPanelBtn);
  function addPanelBtn(p) {
    var id = p.dataset.mod, head = $(".panel-head", p);
    if (!C[id] || !head || $(".learn-pbtn", head)) return;
    var b = document.createElement("button");
    b.type = "button"; b.className = "learn-pbtn";
    function label() {
      b.title = p.classList.contains("maxed") ? (paneOpen[id] ? "Close the learning pane" : "Open the learning pane: about this tool, standards, walkthrough")
        : (id === "alert-queue" ? "Learn: analyze the selected alert, step by step" : "Learn: practice questions and standards for this panel");
      b.setAttribute("aria-label", b.title);
    }
    label(); b.addEventListener("mouseenter", label); b.innerHTML = '<img src="' + ICON + '" alt="" width="18" height="18">';
    head.insertBefore(b, $("[data-act=menu]", head));
    b.addEventListener("pointerdown", function (e) { e.stopPropagation(); });
    b.addEventListener("click", function (e) {
      e.stopPropagation();
      if (p.classList.contains("maxed")) { paneOpen[id] = !paneOpen[id]; syncPanes(); label(); return; }
      if (id === "alert-queue") openDialog("Alert analysis", alertAnalysis(), "alert");
      else openDialog(title(id) + ": practice", practiceSheet(id), "practice");
    });
  }

  // ---------- 3. Full-screen pane ----------
  function paneHTML(id) {
    var c = C[id], mode = feed.mode === "LIVE" ? "LIVE" : "TEST", d = c.deep;
    var src = feed.name === "live" ? (mode === "LIVE" ? "Real sensors on an authorized network." : "Scenario traffic through the real sensors.") : "Simulated demo data. No real network.";
    var deep = d.steps ? "<ol>" + d.steps.map(function (s) { return "<li>" + esc(s) + "</li>"; }).join("") + "</ol>"
      : '<dl class="learn-rows">' + d.rows.map(function (r) { return "<dt>" + esc(r[0]) + "</dt><dd>" + esc(r[1]) + "</dd>"; }).join("") + "</dl>";
    return '<div class="learn-head"><img src="' + ICON + '" alt="" width="40" height="40"><div class="learn-title"><div class="learn-kicker">LEARN</div><h2>' + esc(title(id)) + "</h2></div>" +
      '<a class="learn-fulldoc" href="' + esc(docLink(id)) + '" target="_blank" rel="noopener">▤ Full Vela docs page</a></div>' +
      fwFilter() +
      '<div class="learn-body"><div class="learn-cols">' +
        secD(id, "EVERY PANEL", "every", "What this tool is", "<p>" + esc(c.what) + '</p><p class="learn-src"><span class="mode-chip mode-' + mode.toLowerCase() + '">' + mode + "</span>" + esc(src) + "</p>") +
        secD(id, "EVERY PANEL", "docs", "Manuals and references", docsHTML(c.docs)) +
        secD(id, "EVERY PANEL", "every", "Learning targets", targetsHTML(c.targets)) +
        secD(id, "THIS PANEL", "own", d.title, deep) +
        secD(id, "EVERY PANEL", "every", "Key terms", '<dl class="learn-terms">' + c.terms.map(function (t) { return "<dt>" + esc(t[0]) + "</dt><dd>" + esc(t[1]) + "</dd>"; }).join("") + "</dl>") +
        secD(id, "EVERY PANEL", "every", "Questions to ask", "<ul>" + c.questions.map(function (q) { return "<li>" + esc(q) + "</li>"; }).join("") + "</ul>") +
        (teacher ? secD(id, "TEACHER ONLY", "teacher", "Instructor notes", "<p>" + esc(c.notes) + "</p>") : "") +
      "</div></div>";
  }
  function syncPanes() {
    document.querySelectorAll(".panel").forEach(function (p) {
      var id = p.dataset.mod, pane = $(".learn-pane", p), want = paneOpen[id] && p.classList.contains("maxed") && C[id];
      p.classList.toggle("learn-split", !!want);
      if (!want) { if (pane) pane.remove(); var q = $(".learn-pbtn", p); if (q) q.setAttribute("aria-pressed", "false"); return; }
      if (!pane) { pane = document.createElement("aside"); pane.className = "learn-pane"; pane.setAttribute("aria-label", "Learning: " + title(id)); p.insertBefore(pane, p.firstChild); }
      pane.innerHTML = paneHTML(id);
      var pb = $(".learn-pbtn", p); if (pb) pb.setAttribute("aria-pressed", "true");
    });
  }
  // Leaving full screen closes the pane, so expanding again starts without it.
  var mo = new MutationObserver(function (list) {
    var hit = false;
    list.forEach(function (m) {
      var p = m.target; if (!/maxed/.test((m.oldValue || "") + p.className)) return;
      if (!p.classList.contains("maxed")) paneOpen[p.dataset.mod] = false;
      hit = true;
    });
    if (hit) syncPanes();
  });
  document.querySelectorAll(".panel").forEach(function (p) { mo.observe(p, { attributes: true, attributeFilter: ["class"], attributeOldValue: true }); });

  // Framework filter and instructor switch, wherever they appear
  document.addEventListener("click", function (e) {
    var b = e.target.closest("[data-fw]"); if (!b) return;
    var id = b.dataset.fw, i = fwOn.indexOf(id); if (i >= 0) fwOn.splice(i, 1); else fwOn.push(id); put(KEY_FW, fwOn);
    syncPanes(); if (dlgKind === "map") $(".learn-dlg-body", dlg).innerHTML = mapHTML();
  });
  document.addEventListener("change", function (e) { if (e.target.closest(".learn-teacher")) { teacher = e.target.checked; put(KEY_T, teacher); syncPanes(); } });

  // ---------- 4. Standards map ----------
  function mapHTML() {
    var fws = S.frameworks.filter(function (f) { return fwOn.indexOf(f.id) >= 0; }), ids = Object.keys(C);
    var rows = ids.map(function (id) {
      return "<tr><th>" + esc(title(id)) + "</th>" + fws.map(function (f) {
        var codes = C[id].targets.filter(function (t) { return t.indexOf(f.id + ":") === 0; }).map(function (t) {
          return '<span class="code" title="' + esc(S.items[t]) + '">' + esc(t.split(":")[1].replace("skill-", "Skill ")) + "</span>"; });
        return "<td>" + (codes.join(" ") || '<span class="dim">—</span>') + "</td>";
      }).join("") + "</tr>";
    }).join("");
    return fwFilter() + '<p class="dim">Which standards each panel covers. Use it to pick panels for a lesson, or to find standards no panel covers yet. Hover a code for its title.</p>' +
      '<table class="learn-matrix"><thead><tr><th>Panel</th>' + fws.map(function (f) { return "<th>" + esc(f.name) + ' <span class="dim">' + esc(f.version) + "</span></th>"; }).join("") +
      "</tr></thead><tbody>" + rows + "</tbody></table>";
  }

  // ---------- Admin switch: hide every learning icon (assessments) ----------
  // Lives in the Admin view's Action toolkit, "Classroom settings". Later the
  // Teacher/Admin role permission (Phase 6) decides who may flip it.
  function setAllowed(ok) {
    document.body.classList.toggle("learn-hidden", !ok);
    if (!ok) { setOn(false); closeDialog(); for (var k in paneOpen) paneOpen[k] = false; syncPanes(); }
  }
  var tk = {}; try { tk = JSON.parse(localStorage.getItem("vela.toolkit.v0") || "{}"); } catch (e) {}
  feed.on("toolkit", function (c) { if (c.id === "learn-icons") setAllowed(c.on); });
  window.addEventListener("storage", function (e) {
    if (e.key !== "vela.toolkit.v0") return;
    try { setAllowed(JSON.parse(e.newValue || "{}")["learn-icons"] !== false); } catch (err) {}
  });

  setOn(get(KEY_ON, false));
  setAllowed(tk["learn-icons"] !== false);
})();
