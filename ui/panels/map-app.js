/* Panel: network map. Shows the Network Map app (ui/map/), which has its own releases and also opens on its own. */
(function () {
  "use strict";
  var Vela = window.Vela;
  Vela.panels["map-app"] = {
    title: "Network Map",
    caption: "Every device found, arranged for you. Drag devices to change the logical or physical layout.",
    mount: function (body, feed, head) {
      body.classList.add("map-app");
      var a = document.createElement("a");
      a.href = "map/index.html"; a.target = "_blank"; a.rel = "noopener"; a.textContent = "Open in its own window";
      head.querySelector(".count").appendChild(a);
      // Panels mount even when hidden, so load the app only once the panel is on screen.
      var seen = new IntersectionObserver(function (list) {
        if (!list.some(function (x) { return x.isIntersecting; })) return;
        seen.disconnect();
        var f = document.createElement("iframe");
        f.src = "map/index.html#panel"; f.title = "Network Map";
        body.appendChild(f);
      });
      seen.observe(body);
    }
  };
})();
