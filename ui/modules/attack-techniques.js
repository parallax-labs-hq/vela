/* Module: attack techniques. Alerts grouped by MITRE ATT&CK technique. */
(function () {
  "use strict";
  var Vela = window.Vela;
  Vela.modules["attack-techniques"] = {
    title: "ATT&CK techniques",
    caption: "Alerts grouped by the attacker move they match in MITRE ATT&CK, the industry's shared list.",
    mount: function (body, feed, head) {
      body.classList.add("bars");
      var counts = {}, names = {}, seen = {};
      function render() {
        var list = Object.keys(counts).sort(function (a, b) { return counts[b] - counts[a]; });
        var max = list.length ? counts[list[0]] : 1;
        body.innerHTML = list.length ? list.map(function (id) {
          return '<div class="bar-row tech"><span class="mono">' + id + "</span><span>" + names[id] + '</span><span class="bar"><span style="width:' + Math.round(counts[id] / max * 100) + '%"></span></span><b>' + counts[id] + "</b></div>";
        }).join("") : '<p class="dim">No mapped alerts yet.</p>';
        head.querySelector(".count").textContent = list.length + " techniques";
      }
      feed.on("alert", function (a) {
        if (!a.threat || seen[a.event.id]) return; seen[a.event.id] = 1;
        var id = a.threat.technique.id; counts[id] = (counts[id] || 0) + 1; names[id] = a.threat.technique.name; render();
      });
      render();
    }
  };
})();
