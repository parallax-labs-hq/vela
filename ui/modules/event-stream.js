/* Module: event stream. A sample of raw connections the sensors see, newest on top. */
(function () {
  "use strict";
  var Vela = window.Vela;
  Vela.modules["event-stream"] = {
    title: "Event stream",
    caption: "A sample of raw connections the sensors log, newest on top. This is what alerts are found in.",
    mount: function (body, feed, head) {
      body.classList.add("stream");
      var ul = document.createElement("ul"); body.appendChild(ul);
      var paused = false, n = 0;
      body.addEventListener("mouseenter", function () { paused = true; head.querySelector(".count").textContent = "paused (hover)"; });
      body.addEventListener("mouseleave", function () { paused = false; });
      feed.on("flow", function (f) {
        n += 1; if (paused) return;
        var t = new Date(f.t), li = document.createElement("li");
        li.textContent = [t.getHours(), t.getMinutes(), t.getSeconds()].map(feed.pad).join(":") + "  " + Vela.label(f.station) + "  " + f.proto.toUpperCase() + "  " + f.src + " → " + f.dst + "  " + f.what;
        ul.insertBefore(li, ul.firstChild);
        while (ul.children.length > 120) ul.removeChild(ul.lastChild);
        head.querySelector(".count").textContent = n + " events";
      });
    }
  };
})();
