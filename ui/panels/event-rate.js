/* Panel: event rate. Events per second across all sensors, last 90 seconds. */
(function () {
  "use strict";
  var Vela = window.Vela;

  Vela.panels["event-rate"] = {
    title: "Event rate",
    caption: "How many network events all sensors see each second. Spikes usually mean an attack step. Set the anomaly threshold to get an alert when one address opens too many connections.",
    mount: function (body, feed, head) {
      body.classList.add("rate");
      body.innerHTML = '<div class="plot"><canvas aria-label="Events per second, last 90 seconds"></canvas><div class="tip"></div></div>' +
        '<div class="readout"><span class="now"></span><span class="stats"></span></div>' +
        '<details class="ctf er-limit"><summary>Anomaly threshold: <b>OFF</b></summary><form class="cf-bar"><label>Alert when one address opens more than <input type="number" name="n" min="1" max="100000" value="100"> connections a minute</label>' +
        '<button type="submit">Turn on</button><button type="button" data-act="off" hidden>Turn off</button><span class="cf-say" role="status"></span></form></details>';
      var canvas = body.querySelector("canvas"), tip = body.querySelector(".tip");
      var now = body.querySelector(".now"), stats = body.querySelector(".stats");
      var N = 90, data = [], hover = -1;
      var cyan = getComputedStyle(document.documentElement).getPropertyValue("--vela-cyan").trim();

      function draw() {
        var dpr = window.devicePixelRatio || 1, w = canvas.clientWidth, h = canvas.clientHeight;
        if (!w) return;
        canvas.width = w * dpr; canvas.height = h * dpr;
        var c = canvas.getContext("2d"); c.setTransform(dpr, 0, 0, dpr, 0, 0); c.clearRect(0, 0, w, h);
        var max = 100, padL = 30, padB = 4, plotH = h - padB - 6, bw = (w - padL) / N;
        c.strokeStyle = "#2a2d4a"; c.lineWidth = 1; c.fillStyle = "#64678a"; c.font = "10px monospace";
        [0, 50, 100].forEach(function (v) {
          var y = 6 + plotH - (v / max) * plotH; c.beginPath(); c.moveTo(padL, y + 0.5); c.lineTo(w, y + 0.5); c.stroke(); c.fillText(v, 2, y + 3);
        });
        var off = N - data.length;
        data.forEach(function (d, i) {
          var x = padL + (off + i) * bw + 1, bh = Math.max(2, (d.count / max) * plotH), y = 6 + plotH - bh;
          c.fillStyle = cyan; c.globalAlpha = (hover === -1 || hover === i) ? 1 : 0.45;
          c.beginPath(); if (c.roundRect) c.roundRect(x, y, Math.max(1, bw - 2), bh, [2, 2, 0, 0]); else c.rect(x, y, Math.max(1, bw - 2), bh); c.fill();
        });
        c.globalAlpha = 1;
        // Mark where each scenario step began.
        c.font = "12px sans-serif";
        data.forEach(function (d, i) {
          if (!d.mark) return;
          var x = Math.round(padL + (off + i) * bw) + 0.5;
          c.strokeStyle = "#a78bfa"; c.setLineDash([3, 3]); c.beginPath(); c.moveTo(x, 6); c.lineTo(x, 6 + plotH); c.stroke(); c.setLineDash([]);
          c.fillStyle = "#e6e7f2"; c.fillText(d.mark, Math.min(x + 4, w - c.measureText(d.mark).width - 2), 16);
        });
      }

      canvas.addEventListener("mousemove", function (e) {
        var r = canvas.getBoundingClientRect(), bw = (r.width - 30) / N, i = Math.floor((e.clientX - r.left - 30) / bw) - (N - data.length);
        if (i < 0 || i >= data.length) { hover = -1; tip.style.display = "none"; draw(); return; }
        hover = i; var d = data[i], t = new Date(d.t);
        tip.textContent = [t.getHours(), t.getMinutes(), t.getSeconds()].map(feed.pad).join(":") + " · " + d.count + " events/s";
        tip.style.display = "block"; tip.style.left = Math.min(e.clientX - r.left + 10, r.width - 150) + "px"; tip.style.top = "4px";
        draw();
      });
      canvas.addEventListener("mouseleave", function () { hover = -1; tip.style.display = "none"; draw(); });
      window.addEventListener("resize", draw);
      if (window.ResizeObserver) new ResizeObserver(draw).observe(canvas.parentNode);

      var storyLabel = "", lastStage = null;
      feed.on("story", function (st) { storyLabel = st.label; });
      feed.on("rate", function (d) {
        if (lastStage !== null && d.stage !== lastStage) d.mark = storyLabel;
        lastStage = d.stage;
        data.push(d); if (data.length > N) data.shift();
        var vals = data.map(function (x) { return x.count; });
        var avg = Math.round(vals.reduce(function (a, b) { return a + b; }, 0) / vals.length);
        now.textContent = "now " + d.count + "/s";
        stats.textContent = "avg " + avg + " · peak " + Math.max.apply(null, vals) + " · last 90 s";
        draw();
      });
      head.querySelector(".count").textContent = "per second";

      // The anomaly threshold: detection 1 on the server (vela_detect.py).
      var box = Vela.detections(feed), limit = body.querySelector(".er-limit"), form = limit.querySelector("form"), num = form.elements.namedItem("n"), say = form.querySelector(".cf-say"), off = form.querySelector("[data-act=off]");
      form.hidden = !Vela.can("analyst");
      function set(change, word) { box.post(Object.assign({ id: 1 }, change)).then(function () { say.textContent = word; say.className = "cf-say"; num.blur(); }, function (x) { say.textContent = Vela.desk.words(x); say.className = "cf-say bad"; }); }
      form.addEventListener("submit", function (e) { e.preventDefault(); set({ enabled: true, per_minute: +num.value }, "On."); });
      off.addEventListener("click", function () { set({ enabled: false }, "Off."); });
      box.watch(function () {
        var d = box.state && box.state.detections[0]; if (!d) return;
        limit.querySelector("summary b").textContent = d.enabled ? "over " + d.per_minute + " a minute from one address" : "OFF";
        off.hidden = !d.enabled; form.querySelector("[type=submit]").textContent = d.enabled ? "Save" : "Turn on";
        if (document.activeElement !== num) num.value = d.per_minute;
      });
    }
  };
})();
