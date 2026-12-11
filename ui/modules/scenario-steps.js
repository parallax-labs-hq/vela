/* Module: scenario steps. Where the practice attack is, and what BLUE should look for at each step. */
(function () {
  "use strict";
  var Vela = window.Vela;
  Vela.modules["scenario-steps"] = {
    title: "Scenario steps",
    caption: "The practice attack runs in steps. Each step says what a defender should look for.",
    mount: function (body, feed, head) {
      body.classList.add("steps");
      body.innerHTML = '<p class="dim">Waiting for the scenario to start…</p>';
      feed.on("story", function (st) {
        body.innerHTML = '<div class="steps-id mono">Scenario ' + st.scenario_id + "</div><ol>" + st.all.map(function (x, i) {
          var state = i + 1 < st.step ? "done" : i + 1 === st.step ? "now" : "next";
          var mark = state === "done" ? "✓" : state === "now" ? "▶" : String(i + 1);
          return '<li class="' + state + '"><span class="mark" aria-hidden="true">' + mark + '</span><div><div class="lbl">' + x.label +
            (state === "now" ? ' <span class="now-tag">NOW</span>' : "") + '</div><div class="hint">' + x.hint + "</div></div></li>";
        }).join("") + "</ol>";
        var p = body.querySelector("li.now .hint"); if (p) p.insertAdjacentHTML("beforebegin", '<div class="what">' + st.text.replace(/</g, "&lt;") + "</div>");
        head.querySelector(".count").textContent = "step " + st.step + " of " + st.steps;
      });
    }
  };
})();
