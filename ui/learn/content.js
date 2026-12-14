/*
 * Teaching content for each panel (the dashboard box that shows one tool). Data only; the learning layer (learn.js) draws it.
 *
 * EVERY panel fills the same fields, shown in the same order:
 *   targets    learning standards (ids from learn/standards.js)
 *   what       what the panel shows, in plain words
 *   terms      key terms: [term, short definition]
 *   questions  questions an analyst asks while reading the panel
 *   notes      instructor notes (shown only to the Teacher role)
 *   docs       manuals and references: [title, official URL, kind]
 *              kind: vendor (the tool's own manual), standard (RFC, NIST,
 *              ATT&CK, schemas), vela (Vela's own runbooks and docs).
 *              Official sources only. Analysts in a real SOC learn from the
 *              manuals, so the learning layer points there first.
 * EACH panel also has one section of its own:
 *   deep       { title, rows: [[label, text]] } or { title, steps: [text] }
 *
 * The data source line (TEST or LIVE, which sensor) is added by learn.js
 * from the feed, so it is never written here.
 */
(function () {
  "use strict";
  var Vela = (window.Vela = window.Vela || { modules: {} });

  Vela.learn = {
    "alert-queue": {
      docs: [["Suricata user guide: rules", "https://docs.suricata.io/en/latest/rules/index.html", "vendor"], ["Suricata user guide: EVE JSON output", "https://docs.suricata.io/en/latest/output/eve/eve-json-format.html", "vendor"], ["MITRE ATT&CK: Enterprise techniques", "https://attack.mitre.org/techniques/enterprise/", "standard"], ["NIST SP 800-61 Rev. 3: incident response", "https://csrc.nist.gov/pubs/sp/800/61/r3/final", "standard"]],
      targets: ["apcyb:3.5", "apcyb:2.1.F", "apcyb:skill-3.D", "apnet:4.5", "netplus:3.2", "netplus:4.2", "ccna:1.1", "ccna:5.1"],
      what: "Every alert a sensor raised, newest first. An alert is a rule match, not proof of an attack. The analyst's job is to decide which alerts matter.",
      terms: [["Alert", "A sensor rule matched some traffic."], ["Triage", "Sorting alerts by how much they matter, then working the top ones first."],
        ["False positive", "An alert on traffic that was actually harmless."], ["IDS", "Intrusion detection system: watches traffic and raises alerts. Vela uses Suricata."],
        ["Severity", "How bad the rule's author thinks a match is: LOW, MED, HIGH, CRIT."]],
      questions: ["Which device is the source, and which is the target?", "Has this source triggered other alerts in the last ten minutes?",
        "Is this traffic expected on this network?", "Would you escalate this alert, close it, or watch it? Why?"],
      deep: { title: "Triage in five steps", steps: [
        "Read the rule name and severity.", "Find the source and destination on the network map.",
        "Check the event stream for what happened just before and after.", "Look up the ATT&CK technique if one is tagged.",
        "Decide: escalate to a case, close as a false positive, or watch."] },
      notes: "Common misconception: HIGH severity means the attack worked. Severity describes the rule, not the outcome. Pair with the attack techniques panel for the 'what were they trying to do' discussion."
    },

    "network-map": {
      docs: [["Vela reference lab", "https://github.com/parallax-labs-hq/vela/blob/main/docs/reference-lab.md", "vela"], ["MikroTik RouterOS documentation", "https://help.mikrotik.com/docs/", "vendor"], ["RFC 5737: IPv4 documentation address blocks", "https://www.rfc-editor.org/rfc/rfc5737", "standard"]],
      targets: ["apnet:2.2", "apnet:3.2", "apnet:3.6", "apcyb:3.3", "netplus:1.2", "netplus:1.6", "netplus:1.7", "ccna:1.1", "ccna:1.2", "ccna:1.6"],
      what: "The devices on the lab network and how they connect. Each box is a role (router, switch, sensor, endpoint), not a hardware model. Any computer can fill a role if it is set up for it.",
      terms: [["Endpoint", "A device people use: a laptop, desktop or phone."], ["Network appliance", "A device that runs the network: router, switch, access point, sensor."],
        ["Topology", "The shape of the connections: star, mesh, and so on."], ["Mirror port", "A switch port that copies traffic to a sensor so it can watch without being in the path."],
        ["Subnet", "A group of addresses that can reach each other without a router."]],
      questions: ["Which devices are endpoints and which are network appliances?", "What topology is this network?",
        "Where does the sensor sit, and what traffic can it see?", "Which device would an attacker want to reach first?"],
      deep: { title: "Reading the role codes", rows: [["RTR", "Router: connects networks and picks paths."], ["SW", "Switch: connects devices on one network."],
        ["RSW", "Router and switch in one box (like most home routers)."], ["AP", "Access point: adds Wi-Fi."], ["SEN", "Sensor: watches traffic. N network, S scanner, H honeypot."],
        ["EP", "Endpoint: a device people use."], ["ADM", "Admin console: manages the lab, never watched."]] },
      notes: "Ask students to redraw the map with the home router split into its parts (router, switch, access point). This is the endpoint versus appliance distinction the lab series builds on."
    },

    "threat-map": {
      docs: [["RFC 5737: IPv4 documentation address blocks", "https://www.rfc-editor.org/rfc/rfc5737", "standard"], ["MITRE ATT&CK: Enterprise techniques", "https://attack.mitre.org/techniques/enterprise/", "standard"]],
      targets: ["apcyb:3.1", "apcyb:3.1.A", "apcyb:3.5", "apnet:4.5", "netplus:4.2", "ccna:5.1"],
      what: "Where alerted traffic appears to come from. The location comes from a lookup of the source address, so it is a guess, not a fact.",
      terms: [["Source address", "The address the traffic says it came from."], ["Geolocation", "Matching an address to a country or city using a lookup table."],
        ["Spoofing", "Faking the source address."], ["Proxy or VPN", "A middle server that hides where traffic really started."]],
      questions: ["Why might an attacker's traffic appear to come from a country they are not in?", "Does blocking a whole country stop an attack? What does it cost?",
        "Which arcs are attacks, and which are normal traffic?"],
      deep: { title: "Why the map can mislead", rows: [["Proxies and VPNs", "Traffic shows the proxy's location, not the attacker's."],
        ["Cloud hosting", "Many attacks run from rented cloud servers in ordinary data centers."], ["Lookup tables", "Address-to-location tables are often out of date or only country-level."],
        ["This demo", "Uses documentation address ranges (RFC 5737) and made-up locations."]] },
      notes: "Good opener for attribution: the map is the most dramatic panel and the least reliable. Pair with the alert queue to show that the analyst works from evidence, not the map."
    },

    "event-rate": {
      docs: [["Suricata user guide: EVE JSON output", "https://docs.suricata.io/en/latest/output/eve/eve-json-format.html", "vendor"], ["Zeek documentation: logs", "https://docs.zeek.org/en/master/logs/index.html", "vendor"]],
      targets: ["apnet:4.5", "apnet:4.1", "apcyb:3.5", "netplus:3.2", "netplus:5.4", "ccna:4.5"],
      what: "How many events and alerts the sensors record each second. The useful skill is knowing what normal looks like, so a change stands out.",
      terms: [["Baseline", "What normal activity looks like over time."], ["Anomaly", "Activity that breaks from the baseline."],
        ["Spike", "A short, sharp jump in the rate."], ["Event", "Anything a sensor logged: a connection, a DNS lookup, an alert."]],
      questions: ["What is the normal rate on this network?", "What could cause a spike that is not an attack?",
        "Did the alert rate rise at the same time as the event rate?"],
      deep: { title: "Reading the chart", rows: [["Flat and low", "A quiet network, or a sensor that stopped sending. Check station health."],
        ["Regular waves", "Scheduled jobs, class periods, backups."], ["Sudden spike", "A scan, a flood, or a big download. Check top talkers."],
        ["Events up, alerts flat", "Busy but not suspicious."]] },
      notes: "Have students sketch a baseline before the scenario starts, then compare during the scenario."
    },

    "top-talkers": {
      docs: [["IANA service name and port number registry", "https://www.iana.org/assignments/service-names-port-numbers/service-names-port-numbers.xhtml", "standard"], ["Wireshark user guide", "https://www.wireshark.org/docs/wsug_html_chunked/", "vendor"], ["Zeek documentation: logs", "https://docs.zeek.org/en/master/logs/index.html", "vendor"]],
      targets: ["netplus:1.4", "netplus:3.2", "apnet:4.2", "apcyb:3.5", "ccna:1.5"],
      what: "The devices sending and receiving the most traffic, with the ports and protocols they use.",
      terms: [["Port", "A number that tells a device which service the traffic is for."], ["Protocol", "The agreed rules for a kind of traffic (DNS, HTTP, SSH)."],
        ["TCP", "Connection-based: checks that data arrived."], ["UDP", "Connectionless: faster, no delivery check."], ["Flow", "All the packets of one conversation between two devices."]],
      questions: ["Is the top talker a server, or an endpoint that should be quiet?", "Which ports are in use, and are they expected?",
        "Is one device talking to many others? What could that mean?"],
      deep: { title: "Ports you will see in the lab", rows: [["22", "SSH: remote command line"], ["53", "DNS: name lookups"], ["80", "HTTP: web, unencrypted"],
        ["443", "HTTPS: web, encrypted"], ["123", "NTP: time sync"], ["3389", "RDP: remote desktop"]] },
      notes: "Ports here match the ports named in AP Networking unit 3 filtering topics. Quiz: which of these should never be open from outside the lab?"
    },

    "event-stream": {
      docs: [["Vela event schema", "https://github.com/parallax-labs-hq/vela/blob/main/docs/event-schema.md", "vela"], ["Elastic Common Schema field reference", "https://www.elastic.co/guide/en/ecs/current/ecs-field-reference.html", "standard"], ["Suricata user guide: EVE JSON output", "https://docs.suricata.io/en/latest/output/eve/eve-json-format.html", "vendor"], ["RFC 5424: the Syslog protocol", "https://www.rfc-editor.org/rfc/rfc5424", "standard"]],
      targets: ["apnet:4.2", "netplus:1.1", "netplus:3.2", "ccna:4.5", "apcyb:3.5"],
      what: "Every event as it arrives, one line each. Every Vela event uses the same fields (based on the Elastic Common Schema) and carries its mode and source.",
      terms: [["Log", "A record of something that happened."], ["Field", "One named piece of an event, like source.ip."],
        ["Syslog", "A standard way devices send log messages, with a facility and a severity level."], ["Schema", "The agreed list of fields every event uses."]],
      questions: ["Which OSI layer does this event describe?", "What happened just before the alert?", "Which fields would you search to find every event from one device?"],
      deep: { title: "Anatomy of an event", rows: [["@timestamp", "When it happened"], ["event.kind", "event or alert"], ["source.ip / destination.ip", "Who talked to whom"],
        ["network.protocol", "Which protocol"], ["vela.mode", "TEST or LIVE"], ["vela.source", "Which sensor saw it"]] },
      notes: "Map fields to OSI layers on the board: IP addresses at layer 3, ports at layer 4, protocol names at layer 7."
    },

    "attack-techniques": {
      docs: [["MITRE ATT&CK: Enterprise techniques", "https://attack.mitre.org/techniques/enterprise/", "standard"]],
      targets: ["apcyb:3.1.A", "apcyb:4.1", "apcyb:skill-3.D", "netplus:4.2", "ccna:5.1"],
      what: "Alerts grouped by MITRE ATT&CK technique: what the attacker was trying to do, not just what traffic was seen.",
      terms: [["Tactic", "The attacker's goal at a step (for example, Discovery)."], ["Technique", "How they reach that goal (for example, Network Service Discovery)."],
        ["MITRE ATT&CK", "A public catalog of real attacker tactics and techniques."], ["Kill chain", "The ordered steps of an attack."]],
      questions: ["Which tactic comes first in this scenario?", "Which technique would you most want to detect earlier?", "Which control from the course would stop this technique?"],
      deep: { title: "Tactics in order", steps: ["Reconnaissance", "Initial Access", "Execution", "Persistence", "Privilege Escalation",
        "Defense Evasion", "Credential Access", "Discovery", "Lateral Movement", "Collection", "Exfiltration", "Impact"] },
      notes: "ATT&CK is a reference, not a course standard, so it sits in this section rather than in the learning targets. Official site: attack.mitre.org."
    },

    "scenario-steps": {
      docs: [["NIST SP 800-61 Rev. 3: incident response", "https://csrc.nist.gov/pubs/sp/800/61/r3/final", "standard"], ["MITRE ATT&CK: Enterprise techniques", "https://attack.mitre.org/techniques/enterprise/", "standard"]],
      targets: ["apcyb:3.5", "apcyb:skill-3.D", "netplus:3.1", "netplus:5.1", "ccna:5.2"],
      what: "The steps of the current practice scenario. In TEST mode Vela replays a scripted attack so every station sees the same thing.",
      terms: [["Scenario", "A scripted exercise with a story, steps and objectives."], ["TEST mode", "Sandbox traffic only. Nothing reaches a real network."],
        ["Incident response", "The organization's plan for handling an attack."], ["Objective", "What the team must find or do to complete a step."]],
      questions: ["Which step are we on, and what should the sensors show right now?", "Did your team detect this step, or only see it afterwards?",
        "What would you write in the case for this step?"],
      deep: { title: "Incident response cycle", steps: ["Prepare", "Detect and analyze", "Contain", "Eradicate and recover", "Review the lessons learned"] },
      notes: "Hints are released by the Teacher role (planned). Fictional organizations only: Snapgram and WorstBuy."
    },

    "station-health": {
      docs: [["Vela runbook: Phase 1 bring-up", "https://github.com/parallax-labs-hq/vela/blob/main/docs/runbooks/phase-1-bring-up.md", "vela"], ["Raspberry Pi documentation", "https://www.raspberrypi.com/documentation/computers/raspberry-pi.html", "vendor"]],
      targets: ["apnet:1.1.B", "apnet:4.5", "netplus:3.2", "netplus:5.4", "ccna:4.4"],
      what: "Whether each sensor is up, and how hard it is working. A sensor that is down cannot raise alerts, so silence is not the same as safety.",
      terms: [["Uptime", "How long the device has run without a restart."], ["CPU load", "How busy the processor is."],
        ["Packet drop", "Traffic the sensor could not keep up with and did not inspect."], ["SNMP", "A standard protocol for reading device health."]],
      questions: ["Is every sensor reporting?", "If a sensor drops packets, which attacks could it miss?", "What would you check first if a sensor goes quiet?"],
      deep: { title: "Health signals", rows: [["Green", "Reporting, normal load (demo threshold)"], ["Amber", "Reporting, high load or some drops"], ["Red", "Not reporting: check power, cable, then the service"]] },
      notes: "Links to the Pi benchmarks: a Raspberry Pi 5 has a ceiling, and students can see it here."
    },

    "toolkit-panel": {
      docs: [["Vela tools inventory", "https://github.com/parallax-labs-hq/vela/blob/main/docs/tools-inventory.md", "vela"], ["Nmap reference guide", "https://nmap.org/book/man.html", "vendor"], ["Wireshark user guide", "https://www.wireshark.org/docs/wsug_html_chunked/", "vendor"], ["Vela classroom use and acceptable use", "https://github.com/parallax-labs-hq/vela/blob/main/docs/classroom-use.md", "vela"]],
      targets: ["apnet:4.3", "apcyb:3.1.C", "netplus:5.5", "netplus:4.3"],
      what: "The Instruo toolkit: tools the class can switch on, each with its purpose and the network it is allowed to touch.",
      terms: [["Scanner", "A tool that checks devices for open ports or known weaknesses."], ["Packet capture", "Saving traffic to study it later."],
        ["Honeypot", "A decoy device that exists to be attacked and watched."], ["Authorized use", "Only on networks you own or have written permission to test."]],
      questions: ["What does this tool do, and what network may it touch?", "What would the sensors see when this tool runs?", "Who must approve this tool before it is used?"],
      deep: { title: "Before you switch a tool on", steps: ["Confirm the mode: RED tools run in TEST only.", "Confirm the target is inside the sandbox.",
        "Note the time, so you can find the traffic in the event stream.", "Switch it off when the exercise ends."] },
      notes: "Ties to the acceptable-use agreement. RED tooling never leaves the sandbox, enforced by the network design, not by this switch."
    }
  };
})();
