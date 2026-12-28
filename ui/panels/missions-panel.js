/*
 * Panel: RED missions (the sandbox, ADR 0006). Shows the fixed list of missions
 * a class can run in the sealed sandbox, each with its tool, its target and
 * what it teaches, plus the log of recent runs.
 *
 * The dashboard never controls Docker (ADR 0006). A teacher starts a mission at
 * the range console with:  sudo vela-sandbox mission <id>
 * This panel shows what the missions are and what has run; it does not launch
 * them. RED runs in TEST only, inside the sandbox that has no route out.
 *
 * The list below must match sandbox/missions.json (tests/test_sandbox.py checks
 * it). Change missions there; this is only how they look on screen.
 */
(function () {
  "use strict";
  var Vela = window.Vela;

  // Mirror of sandbox/missions.json (the runner's catalog). id/title/tool/target/learn/technique.
  var MISSIONS = [
    { id: "scan-hosts",    title: "Find the machines",                 tool: "nmap",   target: "203.0.113.0/28", technique: "T1018", learn: "Which addresses are alive on the network. The first thing an attacker does." },
    { id: "scan-ports",    title: "Find the open doors",               tool: "nmap",   target: "leftcoastboardshop.example", technique: "T1046", learn: "Which services a machine is running. Nmap makes ordinary connections only (no half-open scan)." },
    { id: "scan-versions", title: "Name the services",                 tool: "nmap",   target: "leftcoastboardshop.example", technique: "T1046", learn: "What software answers on each open port, and its version." },
    { id: "read-site",     title: "Read the site by hand",             tool: "curl",   target: "leftcoastboardshop.example", technique: "T1592", learn: "What a web request and its answer really look like, one at a time." },
    { id: "find-pages",    title: "Find pages nobody linked to",       tool: "ffuf",   target: "leftcoastboardshop.example", technique: "T1595", learn: "Pages a site never links to are still there. A short word list finds them." },
    { id: "guess-ssh",     title: "Guess an SSH password",             tool: "hydra",  target: "203.0.113.5", technique: "T1110", learn: "Why weak passwords fail. A short made-up list, against the practice SSH server." },
    { id: "guess-web",     title: "Guess a web login",                 tool: "hydra",  target: "leftcoastboardshop.example", technique: "T1110", learn: "The same guessing, against a web sign-in form instead of SSH." },
    { id: "inject-web",    title: "Read the database through the search box", tool: "sqlmap", target: "leftcoastboardshop.example", technique: "T1190", learn: "What SQL injection exposes: the search box builds a query out of raw text, so it can be made to return the user table." }
  ];
  var TOOLS = { nmap: "Nmap", hydra: "Hydra", sqlmap: "sqlmap", ffuf: "ffuf", curl: "curl" };

  Vela.panels["missions-panel"] = {
    title: "RED missions",
    caption: "The attacks a class can run in the sealed sandbox. A teacher starts one from the range console; this panel shows what they are.",
    mount: function (body, feed, head) {
      body.classList.add("missions");
      var locked = feed.mode === "LIVE";
      var rows = MISSIONS.map(function (m) {
        return '<li><div class="m-top"><span class="m-title">' + m.title + '</span>' +
          '<span class="m-tool mono">' + (TOOLS[m.tool] || m.tool) + '</span>' +
          '<span class="m-tech mono">' + m.technique + '</span></div>' +
          '<div class="m-learn">' + m.learn + '</div>' +
          '<div class="m-run mono">sudo vela-sandbox mission ' + m.id + '  <span class="m-target">→ ' + m.target + '</span></div></li>';
      }).join("");
      body.innerHTML =
        '<div class="note">' + (locked
          ? "RED missions run in TEST only. In LIVE mode the sandbox is off."
          : "TEST · sealed sandbox. These run against the practice target only; the sandbox has no route out (hard rule 2). A teacher starts a mission at the range console; the dashboard never controls it.") +
        '</div><ol class="m-list">' + rows + "</ol>" +
        '<div class="m-log"><h3>Recent runs</h3><div class="m-log-body dim">No runs recorded in this view.</div></div>';
      head.querySelector(".count").textContent = MISSIONS.length + " missions";

      // If the store streams sandbox run lines (vela.sandbox events), show them. Demo: nothing arrives.
      var logBody = body.querySelector(".m-log-body"), seen = [];
      feed.on("sandbox", function (ev) {
        if (!ev || !ev.line) return;
        seen.unshift(ev.line);
        logBody.classList.remove("dim");
        logBody.innerHTML = seen.slice(0, 8).map(function (l) { return '<div class="mono">' + String(l).replace(/</g, "&lt;") + "</div>"; }).join("");
      });
    }
  };
})();
