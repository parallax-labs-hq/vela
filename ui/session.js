/*
 * Who is signed in, and what they may do. Levels (vela_accounts.py): viewer
 * looks, analyst also triages and works cases, admin does everything. While
 * sign-in is off, and in the demo, everyone may do everything.
 * Hiding a button here is a courtesy: vela-store refuses the change itself.
 */
(function () {
  "use strict";
  var Vela = window.Vela, cfg = window.VELA_CONFIG, LEVELS = ["viewer", "analyst", "admin"];
  var user = (cfg && cfg.user) || null;
  Vela.user = user;
  Vela.can = function (level) { return !user || LEVELS.indexOf(user.level) >= LEVELS.indexOf(level); };
  if (!user) return;

  document.body.classList.toggle("view-only", !Vela.can("analyst"));
  var box = document.createElement("span");
  box.className = "who-box";
  box.innerHTML = '<span class="who-name"></span><button type="button">Sign out</button>';
  box.querySelector(".who-name").textContent = user.name + (Vela.can("analyst") ? "" : " · view only");
  box.querySelector("button").addEventListener("click", function () {
    fetch("api/logout", { method: "POST" }).then(function () { location.replace("login.html"); });
  });
  document.querySelector(".topbar .status").insertBefore(box, document.getElementById("clock"));
})();
