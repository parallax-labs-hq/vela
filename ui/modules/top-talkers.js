/* Module: top talkers. Which addresses set off the most alerts. */
(function () {
  "use strict";
  var Vela = window.Vela;
  Vela.modules["top-talkers"] = {
    title: "Top talkers",
    caption: "The addresses that set off the most alerts. An attacker usually rises to the top fast.",
    mount: function (body, feed, head) {
      body.classList.add("bars");
      var counts = {}, station = {}, seen = {};
      function render() {
        var list = Object.keys(counts).sort(function (a, b) { return counts[b] - counts[a]; }).slice(0, 8);
        var max = list.length ? counts[list[0]] : 1;
        body.innerHTML = list.length ? list.map(function (ip) {
          return '<div class="bar-row"><span class="ip">' + ip + '</span><span class="dim">' + Vela.label(station[ip]) + '</span><span class="bar"><span style="width:' + Math.round(counts[ip] / max * 100) + '%"></span></span><b>' + counts[ip] + "</b></div>";
        }).join("") : '<p class="dim">No alerts yet.</p>';
        head.querySelector(".count").textContent = Object.keys(counts).length + " sources";
      }
      feed.on("alert", function (a) {
        if (seen[a.event.id]) return; seen[a.event.id] = 1;
        counts[a.source.ip] = (counts[a.source.ip] || 0) + 1; station[a.source.ip] = a.vela.station; render();
      });
      render();
    }
  };
})();
