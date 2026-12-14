/*
 * Module: toolkit panel (the Instruo layer). Admin turns tools on and off.
 * In this demo the switches only change the page. Later they will start and
 * stop the matching containers. RED tools are confined to the sandbox by the
 * network itself (hard rule 2); a switch can never change that.
 */
(function () {
  "use strict";
  var Vela = window.Vela;
  var KEY = "vela.toolkit.v0";

  var ICON = {
    BLUE: '<svg width="11" height="12" viewBox="0 0 11 12" aria-hidden="true"><path d="M5.5 0.5 L10.5 2 V6 C10.5 9 8 11 5.5 11.5 C3 11 0.5 9 0.5 6 V2 Z" fill="none" stroke="currentColor" stroke-width="1.4"/></svg>',
    PURPLE: '<svg width="12" height="12" viewBox="0 0 12 12" aria-hidden="true"><path d="M2 6 A4 4 0 0 1 9.5 4 M10 6 A4 4 0 0 1 2.5 8" fill="none" stroke="currentColor" stroke-width="1.4"/><path d="M9.5 1.5 V4 H7" fill="none" stroke="currentColor" stroke-width="1.4"/><path d="M2.5 10.5 V8 H5" fill="none" stroke="currentColor" stroke-width="1.4"/></svg>',
    RED: '<svg width="12" height="12" viewBox="0 0 12 12" aria-hidden="true"><circle cx="6" cy="6" r="5" fill="none" stroke="currentColor" stroke-width="1.4"/><circle cx="6" cy="6" r="2" fill="currentColor"/></svg>'
  };

  // From docs/tools-inventory.md. ram = GB on the station (0 when it runs elsewhere).
  var GROUPS = [
    { name: "Sensors (Detego)", tools: [
      { id: "suricata", name: "Suricata 8", purpose: "Signature IDS alerts", team: "BLUE", host: "station", ram: 1.25, on: true, core: true },
      { id: "zeek", name: "Zeek", purpose: "Connection and protocol logs", team: "BLUE", host: "station", ram: 0.75, on: false },
      { id: "tcpdump", name: "tcpdump / tshark", purpose: "Short captures for teaching", team: "BLUE", host: "station", ram: 0.05, on: false },
      { id: "opencanary", name: "OpenCanary", purpose: "Light honeypot", team: "BLUE", host: "station", ram: 0.1, on: false }
    ]},
    { name: "Enrichment", tools: [
      { id: "attack", name: "MITRE ATT&CK data", purpose: "Technique lookups, offline", team: "BLUE", host: "station", ram: 0.1, on: true },
      { id: "kev", name: "CISA KEV + EPSS", purpose: "Is this CVE exploited? How likely?", team: "BLUE", host: "station", ram: 0.02, on: false },
      { id: "cve", name: "CVE mirror", purpose: "CVE lookups offline", team: "BLUE", host: "vela-01", ram: 0, on: false }
    ]},
    { name: "Sandbox exercises", tools: [
      { id: "attacker", name: "Attacker container", purpose: "nmap, hydra, sqlmap, curl, netcat", team: "RED", host: "sandbox", ram: 0.4, on: false, red: true },
      { id: "juiceshop", name: "OWASP Juice Shop", purpose: "Vulnerable web target", team: "RED", host: "sandbox", ram: 0.3, on: false, red: true },
      { id: "dvwa", name: "DVWA", purpose: "Vulnerable web target", team: "RED", host: "sandbox", ram: 0.2, on: false, red: true },
      { id: "metasploit", name: "Metasploit", purpose: "Exploitation exercises", team: "RED", host: "vela-01", ram: 0, on: false, red: true },
      { id: "caldera", name: "MITRE Caldera", purpose: "Adversary emulation", team: "PURPLE", host: "vela-01", ram: 0, on: false, red: true }
    ]},
    { name: "Class tools", tools: [
      { id: "cyberchef", name: "CyberChef", purpose: "Decoding and data wrangling", team: "BLUE", host: "station", ram: 0, on: false },
      { id: "ctfd", name: "CTFd", purpose: "Scoreboard and challenges", team: "PURPLE", host: "vela-01", ram: 0, on: false },
      { id: "aggregation", name: "Class aggregation", purpose: "Collects events from every station", team: "PURPLE", host: "vela-01", ram: 0, on: true }
    ]},
    { name: "Classroom settings", tools: [
      { id: "learn-icons", name: "Learning icons", purpose: "Parallax mark shortcuts to the Vela docs on every panel. Turn off for assessments.", team: "BLUE", host: "vela-01", ram: 0, on: true }
    ]}
  ];
  var BASE_RAM = 0.5 + 0.2 + 0.15; // OS + Docker, dashboard, shipper

  Vela.modules["toolkit-panel"] = {
    title: "Action toolkit",
    caption: "Turn tools on or off for the class. RED tools only ever run inside a station's sandbox.",
    mount: function (body, feed, head) {
      body.classList.add("toolkit");
      var state = {};
      try { state = JSON.parse(localStorage.getItem(KEY) || "{}"); } catch (e) { state = {}; }
      var all = [];
      GROUPS.forEach(function (g) { g.tools.forEach(function (t) { if (!(t.id in state)) state[t.id] = t.on; all.push(t); }); });
      var audit = [];

      function ramUsed() {
        return all.reduce(function (s, t) { return s + (state[t.id] ? t.ram : 0); }, BASE_RAM);
      }

      function render() {
        var ram = ramUsed();
        body.innerHTML = '<div class="note">Demo: switches change this page only. RED tools run only inside each station\'s sandbox, ' +
          "which has no route out. That is enforced by the network, not by these switches. In LIVE mode RED switches are locked off.</div>" +
          GROUPS.map(function (g) {
            return '<div class="group"><h3>' + g.name + "</h3>" + g.tools.map(function (t) {
              var lock = (feed.mode === "LIVE" && t.red) || t.core;
              return '<div class="row"><div><div class="name">' + t.name + '</div><div class="purpose">' + t.purpose + "</div></div>" +
                '<span class="team team-' + t.team.toLowerCase() + '">' + ICON[t.team] + " " + t.team + "</span>" +
                '<span class="host">' + t.host.toUpperCase() + (t.ram ? " · " + t.ram + " GB" : "") + "</span>" +
                '<button class="switch" role="switch" aria-label="' + t.name + '" aria-checked="' + !!state[t.id] + '" data-id="' + t.id + '"' + (lock ? " disabled title=\"Required sensor\"" : "") + "></button></div>";
            }).join("") + "</div>";
          }).join("") +
          '<div class="audit">' + (audit.length ? audit.slice(0, 5).join("<br>") : "No changes yet.") + "</div>";
        head.querySelector(".count").textContent = "station RAM ≈ " + ram.toFixed(1) + " / 8 GB";
      }

      body.addEventListener("click", function (e) {
        var b = e.target.closest(".switch"); if (!b || b.disabled) return;
        var id = b.dataset.id; state[id] = !state[id];
        localStorage.setItem(KEY, JSON.stringify(state));
        feed.emit("toolkit", { id: id, on: state[id], at: new Date().toISOString() });
      });
      feed.on("toolkit", function (c) {
        state[c.id] = c.on;
        var t = all.find(function (x) { return x.id === c.id; }), d = new Date(c.at);
        audit.unshift([d.getHours(), d.getMinutes(), d.getSeconds()].map(feed.pad).join(":") + " · admin turned " + (c.on ? "ON " : "OFF ") + (t ? t.name : c.id));
        render();
      });
      render();
    }
  };
})();
