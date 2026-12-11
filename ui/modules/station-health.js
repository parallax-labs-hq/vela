/* Module: station health. CPU, RAM and temperature for each vigil station (8 GB Pi 5). */
(function () {
  "use strict";
  var Vela = window.Vela;

  Vela.modules["station-health"] = {
    title: "Station health",
    caption: "Each Raspberry Pi's CPU, memory and temperature. WARM means 70 °C or hotter.",
    mount: function (body, feed, head) {
      body.classList.add("health");
      body.innerHTML = '<table><thead><tr><th>Station</th><th>CPU</th><th>RAM</th><th>Temp</th><th>State</th></tr></thead><tbody></tbody></table>';
      var tbody = body.querySelector("tbody");
      feed.on("health", function (list) {
        tbody.innerHTML = list.map(function (h) {
          var warm = h.temp_c >= 70;
          return "<tr><td>" + Vela.label(h.station) + "</td>" +
            '<td><span class="meter' + (h.cpu >= 85 ? " warn" : "") + '"><span style="width:' + h.cpu + '%"></span></span>' + h.cpu + "%</td>" +
            "<td>" + h.ram_gb + " / " + h.ram_total_gb + " GB</td>" +
            "<td>" + (h.temp_c == null ? "n/a" : h.temp_c + " °C") + "</td>" +
            '<td class="state ' + (warm ? "warm" : "ok") + '">' + (warm ? "WARM" : "OK") + "</td></tr>";
        }).join("");
        head.querySelector(".count").textContent = list.filter(function (h) { return h.online; }).length + " online";
      });
    }
  };
})();
