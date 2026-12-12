/* Tour: slides for showing Vela to an admin. Styled like parallax-labs.org (SOC wall look). */
(function () {
  "use strict";
  var Vela = window.Vela;

  var SHIELD = '<svg width="16" height="18" viewBox="0 0 11 12" aria-hidden="true"><path d="M5.5 0.5 L10.5 2 V6 C10.5 9 8 11 5.5 11.5 C3 11 0.5 9 0.5 6 V2 Z" fill="none" stroke="currentColor" stroke-width="1.2"/></svg>';
  var LOOP = '<svg width="18" height="18" viewBox="0 0 12 12" aria-hidden="true"><path d="M2 6 A4 4 0 0 1 9.5 4 M10 6 A4 4 0 0 1 2.5 8" fill="none" stroke="currentColor" stroke-width="1.2"/><path d="M9.5 1.5 V4 H7 M2.5 10.5 V8 H5" fill="none" stroke="currentColor" stroke-width="1.2"/></svg>';
  var TARGET = '<svg width="18" height="18" viewBox="0 0 12 12" aria-hidden="true"><circle cx="6" cy="6" r="5" fill="none" stroke="currentColor" stroke-width="1.2"/><circle cx="6" cy="6" r="2" fill="currentColor"/></svg>';

  var SLIDES = [
    { eyebrow: "Parallax Labs · an independent project", hero: true, html:
      '<div class="hero"><div><h1>Watch a network<br><span class="grad">from both sides.</span></h1>' +
      '<p class="lede">Vela is a security operations center (SOC) for the classroom. Students watch a network, catch attacks, and practice defending, using the same workflow real analysts use.</p>' +
      '<p class="lede dim">This tour takes about two minutes. Use the arrow keys or the buttons below.</p></div>' +
      '<div class="hero-card"><div class="hc-head"><span>VELA · LIVE PREVIEW</span><span class="chip chip-test">TEST · SANDBOX</span></div>' +
      '<div class="hc-sub"><span>ALERT QUEUE</span><span class="hc-count">0 OPEN</span></div><ul class="hc-list"></ul>' +
      '<div class="hc-foot">Running on simulated data right now.</div></div></div>' },
    { eyebrow: "What students do", html:
      "<h2>Three teams, one dashboard</h2>" +
      '<div class="cards three">' +
      '<div class="card"><div class="team team-blue">' + SHIELD + " BLUE</div><h3>Defend</h3><p>Watch alerts, figure out what happened, open a case and respond.</p></div>" +
      '<div class="card"><div class="team team-purple">' + LOOP + " PURPLE</div><h3>Improve</h3><p>Compare what RED did with what BLUE caught, then tune the detections.</p></div>" +
      '<div class="card"><div class="team team-red">' + TARGET + " RED</div><h3>Attack, safely</h3><p>Run practice attacks inside a sandbox that cannot reach anything else, or on a network whose owner approved a pen test in writing.</p></div></div>" },
    { eyebrow: "Safe by design", html:
      "<h2>Two modes, and hard walls</h2>" +
      '<div class="cards two">' +
      '<div class="card test"><span class="chip chip-test">TEST · SANDBOX</span><h3>Break things safely</h3><p>A practice network on each station with recorded traffic and scenarios. It has no route out, by design of the network, not a setting.</p></div>' +
      '<div class="card live"><span class="chip chip-live">● LIVE</span><h3>A real network</h3><p>The lab network Parallax Labs controls, or a network whose owner said yes in writing. Never a school or district network without district IT\'s written permission.</p></div></div>' +
      '<div class="callout"><b>Authorized educational use only.</b> No student data and no real network data ever go in the code. Classroom use needs admin sign-off for LIVE monitoring and a student acceptable-use agreement.</div>' },
    { eyebrow: "How it's built", html:
      "<h2>Three layers</h2>" +
      '<div class="cards three">' +
      '<div class="card"><div class="num">01</div><h3>Revelo</h3><p class="latin">Latin for "I unveil", the root of "reveal".</p><p>The dashboard you are looking at. Views hold modules you can dock, resize, add and remove. One view per monitor.</p></div>' +
      '<div class="card"><div class="num">02</div><h3>Detego</h3><p class="latin">Latin for "I uncover", the root of "detect".</p><p>Proven open-source sensors (Suricata, later Zeek) on each station turn network traffic into events and alerts.</p></div>' +
      '<div class="card"><div class="num">03</div><h3>Instruo</h3><p class="latin">Latin for "I equip", the root of "instrument".</p><p>Practice targets, attack tools, lookups and a scoreboard. An admin switches each one on or off.</p></div></div>' +
      '<p class="dim small">Revelo shows, Detego watches, Instruo acts. These three names and Vela are fixed; every other name is a default a lab can rename.</p>' },
    { eyebrow: "The lab", html:
      "<h2>Small, cheap, and rebuildable</h2>" +
      '<div class="cards two">' +
      '<div class="card"><h3>Stations: VIGIL-01, 02, …</h3><p>A Raspberry Pi 5 per lab team, each a complete small SOC. About <b>$290 to $315</b> per station with storage and cooling.</p></div>' +
      '<div class="card"><h3>Class server: ARX</h3><p>A spare desktop PC that gathers every station\'s events and runs the heavier tools.</p></div>' +
      '<div class="card"><h3>Network: CASTOR + POLLUX</h3><p>MikroTik router and switch for a separate lab network. <b>SPECULA</b> is the Wi-Fi access point.</p></div>' +
      '<div class="card"><h3>Open source</h3><p>Everything is documented so other teachers can rebuild the same lab.</p></div></div>' },
    { eyebrow: "Try it", html:
      "<h2>What you'll see next</h2>" +
      '<div class="cards two jump">' +
      '<a class="card" href="#wall"><h3>Wall →</h3><p>A world threat map, the practice attack step by step, and the alert queue.</p></a>' +
      '<a class="card" href="#network"><h3>Network →</h3><p>The class network, station health, top talkers and the raw event stream.</p></a>' +
      '<a class="card" href="#analyst"><h3>Analyst →</h3><p>Alerts explained in plain words, grouped by attacker technique.</p></a>' +
      '<a class="card" href="#admin"><h3>Admin →</h3><p>Switch tools on and off for the class.</p></a></div>' +
      '<p class="dim small">Drag a module by its title to move it. ⤢ expands it. "+ Add module" adds more, ✕ removes one, "+ New view" builds your own screen, and "✎ Rename things" renames views, modules and devices for your lab. All data is simulated.</p>' },
    { eyebrow: "Roadmap", html:
      "<h2>What's next</h2>" +
      '<ol class="road"><li class="now"><b>Foundations</b><span>Repo, rules, hardware and network design.</span><em>DONE</em></li>' +
      "<li><b>First station</b><span>One Pi in LIVE mode on the lab network, alerts flowing to this dashboard.</span><em>NEXT</em></li>" +
      "<li><b>BLUE core</b><span>Alert queue, triage, cases and plain-language explanations.</span><em>QUEUED</em></li>" +
      "<li><b>TEST sandbox</b><span>Isolated network, traffic replay and the first scenarios.</span><em>QUEUED</em></li>" +
      "<li><b>RED, PURPLE, classroom</b><span>Attack scenarios, joint exercises and a teacher console.</span><em>QUEUED</em></li></ol>" +
      '<p class="lede">Learn more at <span class="ip">parallax-labs.org</span></p>' }
  ];

  var SEVL = { 1: "LOW", 2: "MED", 3: "HIGH", 4: "CRIT" };
  Vela.tour = function (host, feed) {
    host.classList.add("tour");
    host.innerHTML = '<div class="slides">' + SLIDES.map(function (s, i) {
      return '<section class="slide" aria-roledescription="slide" aria-label="' + (i + 1) + " of " + SLIDES.length + '"><div class="eyebrow">' + s.eyebrow + "</div>" + s.html + "</section>";
    }).join("") + '</div><div class="tour-nav"><button type="button" data-go="-1" aria-label="Previous slide">←</button>' +
      '<div class="dots">' + SLIDES.map(function (s, i) { return '<button type="button" data-i="' + i + '" aria-label="Slide ' + (i + 1) + '"></button>'; }).join("") + "</div>" +
      '<span class="counter mono"></span><button type="button" data-go="1" aria-label="Next slide">→</button></div>';
    var slides = host.querySelectorAll(".slide"), dots = host.querySelectorAll(".dots button"), counter = host.querySelector(".counter"), i = 0;
    function show(n) {
      i = Math.max(0, Math.min(SLIDES.length - 1, n));
      slides.forEach(function (s, k) { s.classList.toggle("on", k === i); });
      dots.forEach(function (d, k) { d.setAttribute("aria-current", String(k === i)); });
      counter.textContent = (i + 1) + " / " + SLIDES.length;
    }
    host.querySelector("[data-go='-1']").addEventListener("click", function () { show(i - 1); });
    host.querySelector("[data-go='1']").addEventListener("click", function () { show(i + 1); });
    dots.forEach(function (d) { d.addEventListener("click", function () { show(+d.dataset.i); }); });
    document.addEventListener("keydown", function (e) {
      if (e.key === "ArrowRight" || e.key === "PageDown" || e.key === " ") { e.preventDefault(); show(i + 1); }
      if (e.key === "ArrowLeft" || e.key === "PageUp") { e.preventDefault(); show(i - 1); }
    });
    show(0);

    // Live preview card on the first slide
    var hcList = host.querySelector(".hc-list"), hcCount = host.querySelector(".hc-count"), n = 0, seen = {};
    if (feed && hcList) feed.on("alert", function (a) {
      if (seen[a.event.id]) return; seen[a.event.id] = 1; n += 1;
      var li = document.createElement("li");
      li.innerHTML = '<span class="sev sev-' + a.event.severity + '">' + SEVL[a.event.severity] + "</span><span></span>";
      li.lastChild.textContent = a.rule.name;
      hcList.insertBefore(li, hcList.firstChild);
      while (hcList.children.length > 5) hcList.removeChild(hcList.lastChild);
      hcCount.textContent = n + " OPEN";
    });
  };
})();
