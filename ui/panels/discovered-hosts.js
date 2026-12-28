/* Panel: discovered hosts. Passive discovery: every address the sensors have seen,
   grouped by network, with the services something answered on. Nothing is scanned:
   the list is learned from traffic that already passes the sensor. */
(function () {
  "use strict";
  var Vela = window.Vela;
  var SEV = { 1: "LOW", 2: "MED", 3: "HIGH", 4: "CRIT" };
  function esc(s) { return String(s == null ? "" : s).replace(/[&<>"]/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]; }); }
  function net24(ip) { var p = ip.split("."); return p.length === 4 ? p.slice(0, 3).join(".") + ".0/24" : "other"; }
  function ago(t) { var s = Math.max(0, Math.round(Date.now() / 1000 - t)); return s < 60 ? s + " s" : s < 3600 ? Math.round(s / 60) + " min" : Math.round(s / 3600) + " h"; }

  // Demo data (file://): a small synthetic network in documentation ranges.
  function demoAssets() {
    var now = Date.now() / 1000;
    function a(ip, role, svcs, names, talked, alerts, worst) {
      var s = {}; (svcs || []).forEach(function (x) { s[x[0]] = { name: x[1], seen: 10 }; });
      return { ip: ip, role: role, services: s, names: names || [], talked_to: talked || 0, alerts: alerts || 0, worst: worst || 0,
        first_seen: now - 900, last_seen: now - Math.random() * 30, sensors: ["sen-N1"], events: 50 };
    }
    return [a("203.0.113.2", "endpoint", [], [], 120, 14, 3), a("203.0.113.3", "endpoint", [], [], 30), a("203.0.113.4", "endpoint", [], [], 25),
      a("203.0.113.5", "server", [["tcp/80", "http"], ["tcp/443", "tls"]], ["leftcoastboardshop.example"], 0, 9, 4),
      a("203.0.113.6", "server", [["tcp/22", "ssh"]], [], 0, 6, 2), a("203.0.113.7", "dns server", [["udp/53", "dns"]])];
  }

  Vela.panels["discovered-hosts"] = {
    title: "Discovered hosts",
    caption: "Every address the sensors have seen, learned from traffic only (nothing is scanned). Servers answer on services; endpoints only start conversations.",
    mount: function (body, feed, head) {
      body.classList.add("hosts");
      body.innerHTML = '<div class="hosts-tools"><input type="search" placeholder="Filter by address, service or name" aria-label="Filter hosts">' +
        '<span class="dim legend"><span class="role-key server">server</span><span class="role-key endpoint">endpoint</span> role is a guess from traffic</span></div><div class="hosts-body"></div>';
      var box = body.querySelector(".hosts-body"), q = body.querySelector("input"), data = [];
      function render() {
        var f = q.value.trim().toLowerCase();
        var list = data.filter(function (a) {
          if (!f) return true;
          return (a.ip + " " + a.role + " " + Object.keys(a.services).join(" ") + " " + Object.keys(a.services).map(function (k) { return a.services[k].name; }).join(" ") + " " + a.names.join(" ")).toLowerCase().indexOf(f) >= 0;
        });
        var groups = {};
        list.forEach(function (a) { (groups[net24(a.ip)] = groups[net24(a.ip)] || []).push(a); });
        box.innerHTML = Object.keys(groups).sort().map(function (g) {
          return '<section class="subnet"><h4>' + esc(g) + ' <span class="dim">' + groups[g].length + " hosts</span></h4><div class=\"host-grid\">" +
            groups[g].map(function (a) {
              var svcs = Object.keys(a.services).sort().map(function (k) { return '<span class="svc">' + esc(k) + (a.services[k].name ? " " + esc(a.services[k].name) : "") + "</span>"; }).join("");
              return '<div class="host role-' + esc(a.role.replace(" ", "-")) + '"><div class="host-top"><span class="ip">' + esc(a.ip) + "</span>" +
                (a.worst ? '<span class="sev sev-' + a.worst + '">' + a.alerts + " · " + SEV[a.worst] + "</span>" : "") + "</div>" +
                '<div class="role">' + esc(a.role) + (a.names.length ? " · " + esc(a.names.join(", ")) : "") + "</div>" +
                '<div class="svcs">' + (svcs || '<span class="dim">no services seen</span>') + "</div>" +
                '<div class="seen dim">last seen ' + ago(a.last_seen) + " ago</div></div>";
            }).join("") + "</div></section>";
        }).join("") || '<p class="dim">No hosts seen yet. Hosts appear as traffic passes the sensor.</p>';
        head.querySelector(".count").textContent = data.length + " hosts";
      }
      function load() {
        if (!window.VELA_CONFIG) { data = demoAssets(); render(); return; }
        fetch("api/assets").then(function (r) { return r.json(); }).then(function (j) { data = j.assets || []; render(); }).catch(function () {});
      }
      q.addEventListener("input", render);
      load();
      setInterval(load, 10000);
    }
  };
})();
