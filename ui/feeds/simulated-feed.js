/*
 * Vela simulated feed (TEST mode only).
 * Makes fake events shaped like the Vela event schema (ECS + vela.* fields)
 * so the UI can be built before any Pi is plugged in. A later live feed will
 * emit the same shapes from real sensors, and no panel has to change.
 *
 * Every address here is a documentation range (RFC 5737); domains use .example.
 *   192.0.2.0/24     class lab segment (rtr-01, sw-01, vela-01, ap-01, sen-N1 ...)
 *   203.0.113.0/24   sensor sandboxes (attacker and targets)
 *
 * Multi-monitor: windows of the same browser share one simulator through a
 * BroadcastChannel, so every view shows the same events.
 */
(function () {
  "use strict";
  var Vela = (window.Vela = window.Vela || { panels: {} });

  var SCHEMA = "0.1.0";
  var MODE = "TEST";

  var TOPOLOGY = {
    devices: [
      { id: "rtr-01", role: "router", ip: "192.0.2.1" },
      { id: "sw-01", role: "switch", ip: "192.0.2.2" },
      { id: "vela-01", role: "Vela server (Arx build)", ip: "192.0.2.10" },
      { id: "ap-01", role: "wi-fi ap", ip: "192.0.2.20" }
    ],
    sensors: ["sen-N1", "sen-N2", "sen-N3", "sen-N4", "sen-N5", "sen-N6"].map(function (id, i) {
      return { id: id, role: "sensor", ip: "192.0.2." + (101 + i), sandbox: "203.0.113." + (i * 16) + "/28" };
    })
  };

  // Alert templates. severity: 1 low, 2 medium, 3 high, 4 critical.
  var ALERTS = {
    newDevice:  { name: "New device joined the sandbox network", sev: 1, tech: null, port: 67, proto: "udp", explain: "A machine asked for an address. Normal, unless you did not expect it." },
    scan:       { name: "Port scan: many ports probed in a short time", sev: 3, tech: ["T1046", "Network Service Discovery"], port: 0, proto: "tcp", explain: "One host knocked on many doors to see which services answer. Often the first step of an attack." },
    scanner:    { name: "Web scanner user-agent seen", sev: 2, tech: ["T1595", "Active Scanning"], port: 80, proto: "tcp", explain: "A tool, not a person, is crawling the site looking for weak spots." },
    ssh:        { name: "Repeated SSH login failures", sev: 2, tech: ["T1110", "Brute Force"], port: 22, proto: "tcp", explain: "Someone is guessing passwords over and over." },
    sqli:       { name: "SQL injection attempt on leftcoastboardshop.example", sev: 3, tech: ["T1190", "Exploit Public-Facing Application"], port: 80, proto: "tcp", explain: "The request tried to sneak database commands into a web form." },
    cleartext:  { name: "Password sent over plain HTTP", sev: 2, tech: ["T1552", "Unsecured Credentials"], port: 80, proto: "tcp", explain: "A login travelled without encryption. Anyone on the path could read it." },
    dnsNew:     { name: "DNS lookup of a never-seen domain", sev: 1, tech: ["T1071.004", "Application Layer Protocol: DNS"], port: 53, proto: "udp", explain: "First time this name was looked up. Usually harmless; worth a glance." },
    objective:  { name: "Scenario 001 objective reached", sev: 4, tech: ["T1005", "Data from Local System"], port: 80, proto: "tcp", explain: "The RED team reached its goal in the sandbox. BLUE should have caught the earlier steps." }
  };

  // A looping storyline so the demo has a shape: quiet, recon, attack, objective.
  var STORY = [
    { secs: 20, label: "Quiet", hint: "Learn what normal looks like: a steady event rate and only LOW alerts.", text: "Normal background traffic in every sandbox. A few LOW alerts are expected.", rate: [18, 30], picks: ["dnsNew", "newDevice"] },
    { secs: 25, label: "Recon", hint: "Look for one address touching many ports in a few seconds (ATT&CK T1046).", text: "The RED attacker in {ST}'s sandbox is scanning the targets for open ports.", rate: [40, 70], picks: ["scan", "scanner", "dnsNew"] },
    { secs: 30, label: "Password guessing", hint: "Look for many failed logins from one address (ATT&CK T1110).", text: "The attacker on {ST} is trying logins over and over.", rate: [35, 55], picks: ["ssh", "ssh", "cleartext", "scanner"] },
    { secs: 25, label: "Web attack", hint: "Look for strange characters like ' OR 1=1 in web requests (ATT&CK T1190).", text: "The attacker on {ST} is sending SQL injection to leftcoastboardshop.example.", rate: [45, 80], picks: ["sqli", "sqli", "scanner", "cleartext"] },
    { secs: 6,  label: "Objective reached", hint: "If BLUE spotted steps 2 to 4, this could have been stopped earlier.", text: "RED reached its goal on {ST}. Did BLUE catch the earlier steps?", rate: [30, 40], picks: ["objective"] }
  ];

  var listeners = {};
  function on(type, cb) { (listeners[type] = listeners[type] || []).push(cb); }
  function deliver(type, data) { (listeners[type] || []).forEach(function (cb) { try { cb(data); } catch (e) { console.error(e); } }); }

  var channel = "BroadcastChannel" in window ? new BroadcastChannel("vela-sim") : null;
  var myId = Math.random().toString(36).slice(2);
  var isLeader = false;
  var lastLeaderBeat = 0;

  function emit(type, data) {
    deliver(type, data);
    if (channel) channel.postMessage({ kind: "event", type: type, data: data });
  }
  if (channel) {
    channel.onmessage = function (m) {
      var msg = m.data || {};
      if (msg.kind === "beat" && msg.from !== myId) {
        lastLeaderBeat = Date.now();
        if (isLeader && msg.from < myId) stopLeading(); // lowest id wins a tie
      }
      if (msg.kind === "event" && !isLeader) deliver(msg.type, msg.data);
      if (msg.kind === "hello" && isLeader) { channel.postMessage({ kind: "history", alerts: history.slice(-60) }); channel.postMessage({ kind: "event", type: "story", data: storyNow() }); }
      if (msg.kind === "history" && !isLeader && !gotHistory) { gotHistory = true; msg.alerts.forEach(function (a) { deliver("alert", a); }); }
    };
  }

  function rnd(a, b) { return a + Math.random() * (b - a); }
  function pick(arr) { return arr[Math.floor(Math.random() * arr.length)]; }
  function pad(n) { return String(n).padStart(2, "0"); }

  var seq = 0;
  var history = [];
  var gotHistory = false;

  function makeAlert(key, sensor) {
    var t = ALERTS[key];
    var idx = TOPOLOGY.sensors.indexOf(sensor);
    var base = idx * 16;
    var attacker = "203.0.113." + (base + 2);
    var target = "203.0.113." + (base + pick([5, 6, 7]));
    var dport = t.port || pick([21, 22, 23, 80, 443, 445, 3306, 8080]);
    seq += 1;
    var ev = {
      "@timestamp": new Date().toISOString(),
      event: { id: "sim-" + Date.now().toString(36) + "-" + seq, kind: "alert", category: ["network", "intrusion_detection"], severity: t.sev },
      rule: { name: t.name, id: "sim:" + key },
      source: { ip: attacker, port: Math.floor(rnd(32768, 60999)) },
      destination: { ip: target, port: dport, domain: key === "sqli" ? "leftcoastboardshop.example" : undefined },
      network: { transport: t.proto },
      observer: { hostname: sensor.id, type: "ids" },
      threat: t.tech ? { framework: "MITRE ATT&CK", technique: { id: t.tech[0], name: t.tech[1] } } : undefined,
      message: t.explain,
      vela: { schema_version: SCHEMA, mode: MODE, source: key === "objective" ? "scenario" : "suricata", sensor: sensor.id, scenario_id: "001-left-coast-port-scan" }
    };
    return JSON.parse(JSON.stringify(ev)); // drop undefined fields
  }

  var stage = 0, stageLeft = STORY[0].secs, health = {}, target = TOPOLOGY.sensors[2];
  function storyNow() {
    var st = STORY[stage], name = Vela.label ? Vela.label(target.id) : target.id.toUpperCase();
    return { step: stage + 1, steps: STORY.length, label: st.label, text: st.text.replace("{ST}", name), hint: st.hint,
      all: STORY.map(function (x) { return { label: x.label, hint: x.hint }; }),
      sensor: stage === 0 ? null : target.id, scenario_id: "001-left-coast-port-scan" };
  }
  TOPOLOGY.sensors.forEach(function (s) { health[s.id] = { cpu: rnd(10, 25), ram: rnd(2.6, 3.4), temp: rnd(48, 55) }; });

  // Threat map: a pretend internet attack feed. Places are real cities for the map only;
  // every address is a documentation address and every target is a fictional company.
  var ORIGINS = [
    ["Lagos", 6.5, 3.4], ["São Paulo", -23.5, -46.6], ["Moscow", 55.8, 37.6], ["Beijing", 39.9, 116.4], ["Mumbai", 19.1, 72.9],
    ["Jakarta", -6.2, 106.8], ["Tehran", 35.7, 51.4], ["Bucharest", 44.4, 26.1], ["Seoul", 37.6, 127.0], ["Kyiv", 50.5, 30.5],
    ["Hanoi", 21.0, 105.8], ["Mexico City", 19.4, -99.1], ["Sydney", -33.9, 151.2], ["Amsterdam", 52.4, 4.9], ["Buenos Aires", -34.6, -58.4],
    ["Cairo", 30.0, 31.2], ["Singapore", 1.35, 103.8], ["Toronto", 43.7, -79.4], ["Johannesburg", -26.2, 28.0], ["Istanbul", 41.0, 29.0]
  ].map(function (o, i) { return { city: o[0], lat: o[1], lon: o[2], ip: "198.51.100." + (11 + i * 7) }; });
  var TARGETS = [
    { name: "leftcoastboardshop.example", label: "Left Coast HQ", side: "left", note: "Left Coast HQ (fictional)", lat: 37.4, lon: -122.1, ip: "203.0.113.200" },
    { name: "worstbuy.example", label: "WorstBuy DC", side: "below", note: "WorstBuy data center (fictional)", lat: 39.0, lon: -77.5, ip: "203.0.113.210" },
    { name: "worstbuy.example", label: "WorstBuy EU", side: "right", note: "WorstBuy EU store (fictional)", lat: 53.3, lon: -6.3, ip: "203.0.113.220" }
  ];
  var THREATS = [
    { type: "Port scan", sev: 2, w: 5 }, { type: "Brute force login", sev: 2, w: 4 }, { type: "SQL injection", sev: 3, w: 3 },
    { type: "Malware callback", sev: 3, w: 2 }, { type: "Phishing link", sev: 1, w: 3 }, { type: "DDoS burst", sev: 4, w: 1 }
  ];
  function weighted(list) { var t = list.reduce(function (a, x) { return a + x.w; }, 0), r = Math.random() * t; for (var i = 0; i < list.length; i++) { r -= list[i].w; if (r <= 0) return list[i]; } return list[0]; }
  var threatSeq = 0;
  function makeThreat() {
    var o = pick(ORIGINS), d = pick(TARGETS), k = weighted(THREATS);
    threatSeq += 1;
    return { id: "thr-" + threatSeq, t: Date.now(), type: k.type, severity: k.sev, src: o, dst: d, mode: MODE };
  }
  var VERBS = ["GET /", "GET /login", "POST /login", "GET /search?q=shoes", "GET /api/feed", "GET /static/app.js"];
  function makeFlow() {
    var i = Math.floor(Math.random() * TOPOLOGY.sensors.length), base = i * 16, proto = pick(["tcp", "tcp", "tcp", "udp"]);
    var dport = proto === "udp" ? pick([53, 123, 67]) : pick([80, 80, 443, 22, 8080]);
    var what = dport === 53 ? "DNS A " + pick(["leftcoastboardshop.example", "cdn.leftcoastboardshop.example", "worstbuy.example", "updates.example"])
      : dport === 80 || dport === 8080 ? "HTTP " + pick(VERBS) + " " + pick([200, 200, 200, 302, 404, 500])
      : dport === 22 ? "SSH handshake" : dport === 443 ? "TLS hello leftcoastboardshop.example" : proto.toUpperCase() + " " + dport;
    return { t: Date.now(), sensor: TOPOLOGY.sensors[i].id, proto: proto,
      src: "203.0.113." + (base + pick([2, 3, 4])) + ":" + Math.floor(rnd(32768, 60999)), dst: "203.0.113." + (base + pick([5, 6, 7])) + ":" + dport, what: what };
  }

  var tickCount = 0;
  function tick() {
    tickCount += 1;
    var st = STORY[stage];
    // Event rate (all events, not only alerts), one sample per second.
    emit("rate", { t: Date.now(), count: Math.round(rnd(st.rate[0], st.rate[1])), stage: stage });

    // Threat map feed and a sample of raw flows for the event stream.
    var nThreats = Math.floor(rnd(1, stage === 0 ? 2.6 : 4.2));
    for (var ti = 0; ti < nThreats; ti++) emit("threat", makeThreat());
    var nFlows = Math.floor(rnd(2, 6));
    for (var fi = 0; fi < nFlows; fi++) emit("flow", makeFlow());

    // Alerts: roughly 1 every 2-3 seconds, more in busy stages.
    var chance = stage === 0 ? 0.25 : stage === 4 ? 0.2 : 0.5;
    if (stage === 4 && stageLeft === STORY[4].secs) chance = 1;
    if (Math.random() < chance) {
      // In attack steps most alerts come from the target sensor; the rest is background noise.
      var a = stage > 0 && Math.random() < 0.85 ? makeAlert(pick(st.picks), target) : makeAlert(pick(["dnsNew", "newDevice"]), pick(TOPOLOGY.sensors));
      history.push(a); if (history.length > 200) history.shift();
      emit("alert", a);
    }

    // Sensor health every 2 seconds. Busier stages warm the sensors.
    if (tickCount % 2 === 1) {
      var load = [0.2, 0.55, 0.5, 0.65, 0.45][stage];
      TOPOLOGY.sensors.forEach(function (s) {
        var h = health[s.id];
        h.cpu += (load * 100 - h.cpu) * 0.25 + rnd(-8, 8);
        h.cpu = Math.max(4, Math.min(97, h.cpu));
        h.ram = Math.max(2.4, Math.min(6.2, h.ram + rnd(-0.08, 0.1) + (load - 0.4) * 0.05));
        h.temp += ((45 + h.cpu * 0.32) - h.temp) * 0.15 + rnd(-0.4, 0.4);
      });
      emit("health", TOPOLOGY.sensors.map(function (s) {
        var h = health[s.id];
        return { sensor: s.id, cpu: Math.round(h.cpu), ram_gb: +h.ram.toFixed(1), ram_total_gb: 8, temp_c: +h.temp.toFixed(1), online: true };
      }));
    }

    stageLeft -= 1;
    if (stageLeft <= 0) {
      stage = (stage + 1) % STORY.length; stageLeft = STORY[stage].secs;
      if (stage === 0) target = pick(TOPOLOGY.sensors);
      emit("story", storyNow());
    }
  }

  var timer = null, beatTimer = null;
  function startLeading() {
    if (isLeader) return;
    isLeader = true;
    if (channel) { channel.postMessage({ kind: "beat", from: myId }); beatTimer = setInterval(function () { channel.postMessage({ kind: "beat", from: myId }); }, 1000); }
    // Seed a few alerts so the queue is not empty on load.
    if (!gotHistory) ["newDevice", "dnsNew", "scanner"].forEach(function (k) {
      var a = makeAlert(k, pick(TOPOLOGY.sensors)); history.push(a); emit("alert", a);
    });
    emit("story", storyNow());
    // Made-up hardware checks, so the panel shows what a warning looks like.
    var now = Date.now() / 1000;
    emit("hardware", [
      { device: "vela-01", checked: now - 7200, result: "warn", items: [
        { area: "Space", level: "warn", what: "/srv/vela: 9 of 256 GB free", fix: "See what fills it: sudo du -xhd2 /srv/vela | sort -h | tail" },
        { area: "Drive", level: "ok", what: "nvme0n1 (Example SSD, 256 GB): healthy", fix: "" }, { area: "Memory", level: "ok", what: "16 GB", fix: "" }] },
      { device: "sen-N1", checked: now - 7200, result: "ok", items: [
        { area: "Drive", level: "ok", what: "nvme0n1 (Example SSD, 256 GB): healthy", fix: "" }, { area: "Temperature", level: "ok", what: "Processor: 51 °C", fix: "" }] }
    ]);
    // Made-up practice stores: one team ahead, one stuck, one stopped.
    function demoStore(name, port, state, solved, last, ago, reset) {
      return { name: name, tool: "juice-shop", port: port, state: state, reset: reset ? now - reset : 0, solved: solved, usable: 94,
        recent: last ? [{ name: last, stars: 1, at: now - ago }] : [] };
    }
    var demoTools = [{ device: "ep-10", store: "WorstBuy", now: now, instances: [
      demoStore("store", 3000, "up", 0, "", 0, 0), demoStore("team-1", 3001, "up", 7, "Login Admin", 240, 90000),
      demoStore("team-2", 3002, "up", 2, "Privacy Policy", 2700, 90000), demoStore("team-3", 3003, "up", 0, "", 0, 600),
      { name: "team-4", tool: "juice-shop", port: 3004, state: "stopped", reset: now - 90000 },
      { name: "dvwa", tool: "dvwa", port: 80, state: "up" },
      { name: "null-society", tool: "null-society", title: "The Open Door", port: 2200, state: "up",
        levels: [1, 2, 3, 4, 5, 6, 7, 8].map(function (n) { return { key: "lock-0" + (9 - n), title: "Lock " + (9 - n), points: 5 * n }; }),
        seats: [["student-01", 8], ["student-02", 5], ["student-03", 2], ["student-04", 0]].map(function (s) {
          var done = {}; for (var k = 0; k < s[1]; k++) done["lock-0" + (8 - k)] = now - 5000 + 600 * k;
          return { name: s[0], done: done }; }) }] }];
    emit("instances", demoTools);
    tick();
    timer = setInterval(tick, 1000);
  }
  function stopLeading() {
    isLeader = false; clearInterval(timer); clearInterval(beatTimer);
  }

  function start() {
    if (!channel) { startLeading(); return; }
    channel.postMessage({ kind: "hello" });
    setTimeout(function () { if (Date.now() - lastLeaderBeat > 1500) startLeading(); }, 1200);
    setInterval(function () { if (!isLeader && Date.now() - lastLeaderBeat > 3500) startLeading(); }, 1000);
  }

  Vela.feed = { name: "simulated", mode: MODE, topology: TOPOLOGY, on: on, emit: emit, start: start, pad: pad };
})();
