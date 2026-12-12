/* Module: lookups (Instruo). Search CVEs, the CISA known-exploited list and MITRE ATT&CK
   offline, from the database on the station. Click a technique anywhere to look it up. */
(function () {
  "use strict";
  var Vela = window.Vela;
  function esc(s) { return String(s == null ? "" : s).replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }

  // Opened as a file (demo): a few built-in entries so the panel can be tried offline.
  var DEMO = {
    T1046: { type: "technique", id: "T1046", record: { name: "Network Service Discovery", tactics: ["discovery"], url: "https://attack.mitre.org/techniques/T1046",
      description: "Adversaries may attempt to get a listing of services running on remote hosts, for example with a port scan." } },
    T1110: { type: "technique", id: "T1110", record: { name: "Brute Force", tactics: ["credential-access"], url: "https://attack.mitre.org/techniques/T1110",
      description: "Adversaries may use brute force techniques to gain access to accounts when passwords are unknown." } },
    T1190: { type: "technique", id: "T1190", record: { name: "Exploit Public-Facing Application", tactics: ["initial-access"], url: "https://attack.mitre.org/techniques/T1190",
      description: "Adversaries may attempt to exploit a weakness in an Internet-facing host or program, such as a web site." } },
    "CVE-2021-44228": { type: "cve", id: "CVE-2021-44228", exploited: true,
      plain: "Apache Log4j2 Remote Code Execution Vulnerability. Severity score 10.0 out of 10 (critical). Attackers are known to use it: CISA added it to the Known Exploited Vulnerabilities list on 2021-12-10. It has been used in ransomware campaigns.",
      record: { title: "Apache Log4j2 JNDI features do not protect against attacker controlled LDAP and other JNDI related endpoints", cvss: 10, severity: "CRITICAL", published: "2021-12-10" },
      kev: { vendor: "Apache", product: "Log4j2", added: "2021-12-10" } }
  };

  function card(h) {
    if (h.type === "technique" && h.record) {
      var t = h.record;
      return '<article class="lk"><h3><span class="tech">' + esc(h.id) + "</span> " + esc(t.name) + "</h3>" +
        '<p class="dim">Tactic: ' + esc((t.tactics || []).join(", ")) + (t.platforms ? " · Platforms: " + esc(t.platforms) : "") + "</p>" +
        "<p>" + esc(t.description) + "</p>" + (t.detection ? "<p><b>Detection.</b> " + esc(t.detection) + "</p>" : "") +
        '<p><a target="_blank" rel="noopener" href="' + esc(t.url) + '">Open on attack.mitre.org</a></p></article>';
    }
    if (h.type === "cve" && (h.record || h.kev)) {
      var c = h.record || {}, k = h.kev || {};
      return '<article class="lk"><h3>' + esc(h.id) + (h.exploited ? ' <span class="kev">KNOWN EXPLOITED</span>' : "") + "</h3>" +
        "<p>" + esc(h.plain || "") + "</p>" +
        (c.description ? '<details><summary>Full description</summary><p>' + esc(c.description) + "</p></details>" : "") +
        '<p class="dim">' + [c.published ? "Published " + esc(c.published) : "", c.cwe ? esc(c.cwe) : "", k.vendor ? esc(k.vendor + " " + k.product) : ""].filter(Boolean).join(" · ") + "</p>" +
        '<p><a target="_blank" rel="noopener" href="https://www.cve.org/CVERecord?id=' + esc(h.id) + '">Open on cve.org</a></p></article>';
    }
    return '<button type="button" class="lk-row" data-q="' + esc(h.id) + '"><span class="' + (h.type === "technique" ? "tech" : "cve") + '">' + esc(h.id) + "</span> " +
      esc(h.title || "") + (h.exploited ? ' <span class="kev">KEV</span>' : "") + "</button>";
  }

  Vela.modules["lookup-panel"] = {
    title: "Lookups",
    caption: "Look up a CVE, a product, or an ATT&CK technique. Works offline from the database on the station. KEV = on CISA's list of vulnerabilities attackers are using.",
    mount: function (body, feed, head) {
      body.classList.add("lookup");
      body.innerHTML = '<form class="lk-form"><input type="search" placeholder="CVE-2021-44228, T1046, or a product name such as log4j" aria-label="Lookup"><button type="submit">Look up</button></form><div class="lk-out"></div>';
      var form = body.querySelector("form"), inp = body.querySelector("input"), out = body.querySelector(".lk-out");
      function show(list, note) {
        out.innerHTML = (note ? '<p class="dim">' + esc(note) + "</p>" : "") + (list.length ? list.map(card).join("") : '<p class="dim">Nothing found.</p>');
      }
      function run(q) {
        q = q.trim(); if (!q) return;
        inp.value = q;
        if (!window.VELA_CONFIG) {
          var hit = DEMO[q.toUpperCase()];
          show(hit ? [hit] : [], "Demo: a few built-in entries (T1046, T1110, T1190, CVE-2021-44228). On a station the full database answers.");
          return;
        }
        fetch("api/lookup?q=" + encodeURIComponent(q)).then(function (r) { return r.json(); }).then(function (j) {
          if (!j.ready) { out.innerHTML = '<p class="dim">The lookup database is not on this station yet. ' + esc(j.how) + "</p>"; return; }
          show(j.results);
        }).catch(function () { out.innerHTML = '<p class="dim">Lookup failed.</p>'; });
      }
      form.addEventListener("submit", function (e) { e.preventDefault(); run(inp.value); });
      out.addEventListener("click", function (e) { var b = e.target.closest(".lk-row"); if (b) run(b.dataset.q); });
      Vela.lookup = run;   // other modules can send a technique or CVE here
      if (window.VELA_CONFIG) fetch("api/lookup").then(function (r) { return r.json(); }).then(function (j) {
        head.querySelector(".count").textContent = j.ready ? (j.meta.kev + " KEV · " + j.meta.techniques + " techniques · " + j.meta.cves + " CVEs") : "no database";
      }).catch(function () {});
      else head.querySelector(".count").textContent = "demo";
    }
  };
})();
