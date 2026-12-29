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
  var Vela = (window.Vela = window.Vela || { panels: {} });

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

    "map-app": {
      docs: [["Vela: show the real cables on the Network Map", "https://github.com/parallax-labs-hq/vela/blob/main/docs/setup/network-map-cables.md", "vela"], ["Vela: monitoring an external network (discover and map)", "https://github.com/parallax-labs-hq/vela/blob/main/docs/external-networks.md", "vela"], ["MikroTik RouterOS documentation", "https://help.mikrotik.com/docs/", "vendor"]],
      targets: ["apnet:2.2", "apnet:3.2", "apnet:3.6", "apcyb:3.3", "netplus:1.2", "netplus:1.6", "netplus:1.7", "ccna:1.1", "ccna:1.2", "ccna:1.6"],
      what: "Every device Vela has found, drawn as a map you can rearrange. The logical view shows how devices connect; the physical view shows which room or rack each one is in. A dashed link is a guess until someone confirms it, or until Vela reads the switches and sees the real cable.",
      terms: [["Logical map", "How devices connect and which network each is on, wherever they are."], ["Physical map", "Where each device really is: the room, desk or rack unit."],
        ["LLDP", "Link Layer Discovery Protocol: network devices announce their name and port to the device at the other end of the cable."], ["MAC address table", "A switch's list of which MAC address it has seen on which port."],
        ["Gateway", "The router a device sends to when the destination is on another network."]],
      questions: ["Is every device on the map supposed to be there?", "Which links are guesses, and how would you confirm one?",
        "Which one device would cut off the most others if it failed?", "Send a test packet to another network: which device routes it?"],
      deep: { title: "How a map gets made", steps: ["Listen: note every address the sensors hear.", "Sort: group addresses by network and guess each device's job from its traffic.",
        "Trace the cables: check which switch port each device is on.", "Walk the room: put each device where it really is.", "Check: anything on the map that nobody can find, or in the room but not on the map?"] },
      notes: "Have students map a small network by hand first, then compare with this map. The differences (guessed links, devices nobody recognizes) are the lesson."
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
      deep: { title: "Reading the chart", rows: [["Flat and low", "A quiet network, or a sensor that stopped sending. Check sensor health."],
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

    "saved-detections": {
      docs: [["Elastic Common Schema field reference", "https://www.elastic.co/guide/en/ecs/current/ecs-field-reference.html", "standard"], ["MITRE ATT&CK: Enterprise techniques", "https://attack.mitre.org/techniques/enterprise/", "standard"]],
      targets: ["apcyb:3.5", "apcyb:5.6", "apcyb:skill-3.D", "secplus:4.4"],
      what: "Searches your team turned into detections. Each one raises an alert when a new event matches, or when one address matches more often than a limit.",
      terms: [["Detection", "A rule that turns matching events into an alert."], ["False positive", "An alert about something harmless."], ["False negative", "An attack that raised no alert."], ["Threshold", "The count above which something normal becomes worth a look."]],
      questions: ["Could a normal customer set this off?", "What would an attacker change to slip past it?", "Which is worse for this company: a missed attack or a false alarm?"],
      deep: { title: "Before you trust it", rows: [["Test it", "Count the hits on stored events."], ["Check the hits", "How many are harmless? Those are false positives."], ["Sharpen it", "Leave out what is normal with a minus sign."], ["Ask what it misses", "Those are false negatives."]] },
      notes: "Have pairs test each other's detections on the stored events and argue over the false positives. A detection is saved for the whole class, so agree on names first."
    },

    "team-score": {
      docs: [["NIST SP 800-115: technical security testing", "https://csrc.nist.gov/pubs/sp/800/115/final", "standard"], ["MITRE ATT&CK: Enterprise techniques", "https://attack.mitre.org/techniques/enterprise/", "standard"]],
      targets: ["apcyb:3.5", "apcyb:2.1.G", "apcyb:skill-3.D", "secplus:4.8"],
      what: "One round at a time: red attacks, blue calls what it sees, and the white team marks both. Vela keeps the score and the detection coverage of each team.",
      terms: [["White team", "The referees. They open and close each round and settle disputes."], ["Objective", "What red tries to reach. It counts only with evidence."], ["Gap", "A red step with no alert and no call."], ["Rules of engagement", "The written limits red signs before a round."]],
      questions: ["Which red step did nobody see, and what would have caught it?", "How long did blue need, and what slowed it down?", "Did a response hurt users more than the attack?"],
      deep: { title: "How points work", rows: [["Red, 3 points", "An objective reached, with evidence"], ["Blue, 1 point", "A red step called within 5 minutes"], ["Blue, 2 points", "An objective red tried and did not reach"], ["Gap", "No points, and it goes in the report"]] },
      notes: "Turn sign-in on first. While a round is open, only admins see red's steps. Log each step as it happens, because the five minutes count from there."
    },

    "ai-helper": {
      docs: [["ADR 0011: the AI triage helper", "https://github.com/parallax-labs-hq/vela/blob/main/docs/decisions/0011-ai-triage-helper.md", "vela"], ["OWASP: prompt injection", "https://genai.owasp.org/llmrisk/llm01-prompt-injection/", "standard"], ["NIST AI Risk Management Framework", "https://www.nist.gov/itl/ai-risk-management-framework", "standard"]],
      targets: ["apcyb:1.5", "apcyb:3.5", "apcyb:skill-3.D", "secplus:4.4"],
      what: "A small AI model on the Vela server reads each group of alerts and suggests a stage, a priority and how sure it is. It never changes an alert. At least one call in every run is wrong: your team finds it.",
      terms: [["Confidence", "How sure the model says it is. It can be very sure and wrong."], ["Evidence", "The alerts the model points to. Open them and check."], ["Triage", "Deciding what each alert is and what to do first."], ["Prompt injection", "Text written to trick an AI into a wrong answer."]],
      questions: ["What in the alerts proves or disproves this call?", "Was it surest when it was wrong?", "Which decisions should this helper never make alone?"],
      deep: { title: "Check a call", rows: [["Open the evidence", "Does it show what the helper says?"], ["Look at the ports and the count", "One port again and again is guessing, many ports is a scan."], ["Ask what is missing", "Is there any sign that someone got in?"], ["Then answer", "Agree, disagree or can't tell, with proof."]] },
      notes: "Sign in as an admin to see which call is wrong and whether Vela planted it. Don't project that view."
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
      what: "The steps of the current practice scenario. In TEST mode Vela replays a scripted attack so every sensor sees the same thing.",
      terms: [["Scenario", "A scripted exercise with a story, steps and objectives."], ["TEST mode", "Sandbox traffic only. Nothing reaches a real network."],
        ["Incident response", "The organization's plan for handling an attack."], ["Objective", "What the team must find or do to complete a step."]],
      questions: ["Which step are we on, and what should the sensors show right now?", "Did your team detect this step, or only see it afterwards?",
        "What would you write in the case for this step?"],
      deep: { title: "Incident response cycle", steps: ["Prepare", "Detect and analyze", "Contain", "Eradicate and recover", "Review the lessons learned"] },
      notes: "Hints are released by the Teacher role (planned). Fictional organizations only: Left Coast Boardshop and WorstBuy."
    },

    "this-machine": {
      docs: [["osquery documentation", "https://osquery.readthedocs.io/en/stable/", "vendor"], ["osquery schema (tables and columns)", "https://osquery.io/schema/", "vendor"], ["MITRE ATT&CK: Persistence tactic", "https://attack.mitre.org/tactics/TA0003/", "standard"], ["Vela ADR 0005: Animus host sensor", "https://github.com/parallax-labs-hq/vela/blob/main/docs/decisions/0005-animus-host-sensor.md", "vela"]],
      targets: ["apcyb:4.1", "apcyb:4.4", "apcyb:skill-3.D", "apcyb:2.1.F"],
      what: "One computer, watched from the inside. Animus takes a baseline of what starts automatically, what runs as a service, which tasks are scheduled, which accounts exist and which ports are open, then shows every change.",
      terms: [["Endpoint", "A computer people use: a laptop, desktop or server, as opposed to network gear."], ["Baseline", "A record of how the machine looked at the start, so changes stand out."],
        ["Persistence", "A trick that keeps an attacker's program running after a restart, such as a startup item or service."], ["Host sensor", "Software on the computer itself that reports what happens there. Animus uses osquery."],
        ["Listening port", "A port a program has opened to accept connections from other computers."]],
      questions: ["Which change on this list would you look at first, and why?", "Could an installer or update explain this change?",
        "Which of these changes would survive a restart?", "Which program owns the new listening port, and should it accept connections from other computers?"],
      deep: { title: "Where persistence hides", rows: [["Startup items", "Run keys and startup folders (Windows), login items (macOS), autostart entries (Linux)"],
        ["Services", "Background programs that start at boot, often with full privileges"], ["Scheduled tasks", "Commands that run on a timer or at logon"], ["Accounts", "An extra local account is a quiet way back in"]] },
      notes: "Animus never captures network traffic: the listening-ports question reads the machine's own socket table. A safe classroom demonstration: add a harmless startup item or scheduled task, wait one minute for the alert, then remove it and watch the GONE line appear."
    },
    "sensor-health": {
      docs: [["Vela runbook: Phase 1 bring-up", "https://github.com/parallax-labs-hq/vela/blob/main/docs/runbooks/phase-1-bring-up.md", "vela"], ["Raspberry Pi documentation", "https://www.raspberrypi.com/documentation/computers/raspberry-pi.html", "vendor"]],
      targets: ["apnet:1.1.B", "apnet:4.5", "netplus:3.2", "netplus:5.4", "ccna:4.4"],
      what: "Whether each sensor is up, and how hard it is working. A sensor that is down cannot raise alerts, so silence is not the same as safety.",
      terms: [["Uptime", "How long the device has run without a restart."], ["CPU load", "How busy the processor is."],
        ["Packet drop", "Traffic the sensor could not keep up with and did not inspect."], ["SNMP", "A standard protocol for reading device health."]],
      questions: ["Is every sensor reporting?", "If a sensor drops packets, which attacks could it miss?", "What would you check first if a sensor goes quiet?"],
      deep: { title: "Health signals", rows: [["Green", "Reporting, normal load (demo threshold)"], ["Amber", "Reporting, high load or some drops"], ["Red", "Not reporting: check power, cable, then the service"]] },
      notes: "Links to the Pi benchmarks: a Raspberry Pi 5 has a ceiling, and students can see it here."
    },

    "hardware-check": {
      docs: [["smartmontools (reads a drive's own health report)", "https://www.smartmontools.org/", "vendor"], ["Vela range tools: vela-hardware", "https://github.com/parallax-labs-hq/vela/blob/main/docs/range-tools.md", "vela"]],
      targets: ["apnet:1.1", "apnet:1.1.B", "netplus:5.1", "netplus:5.2"],
      what: "Whether each device's own parts are healthy: drives, memory, temperature, free space and network ports. Every device checks itself once a day and at every start.",
      terms: [["SMART", "The health report a drive keeps about itself."], ["PCIe slot", "The slot a fast drive or a card plugs into. A drive that sits loose in it drops out and comes back."],
        ["Preventive maintenance", "Fixing a part when it starts to fail, before it stops the work."], ["Link speed", "How fast a network port and the other end agreed to talk. A damaged cable makes them agree on less."]],
      questions: ["Which device needs attention first, and why?", "Is this a part that is broken, or one that may only be loose?", "What would stop working in the lab if this device failed today?"],
      deep: { title: "What the words mean", rows: [["PASS", "Healthy"], ["WARN", "Works today: look at it soon"], ["FAIL", "Fix it before the next class"], ["OLD", "No check for two days: the device is off, or not on the lab network"]] },
      notes: "After a repair, run sudo vela-hardware fixed on the device. It forgets the old errors, checks again and clears the warning."
    },

    "juice-shop": {
      docs: [["OWASP Juice Shop", "https://owasp.org/www-project-juice-shop/", "vendor"], ["Vela range tools: vela-instances", "https://github.com/parallax-labs-hq/vela/blob/main/docs/range-tools.md", "vela"]],
      targets: ["apcyb:5.6", "apcyb:5.2.B", "netplus:4.3"],
      what: "The practice web stores on ep-10: which are running, and how many challenges each team has solved. Each team has a store of its own, so one team's work never changes another's.",
      terms: [["Juice Shop", "A free training store from OWASP, built with security flaws on purpose."], ["Instance", "One running copy of a program. Each team's store is an instance."],
        ["Score Board", "The page inside the store that lists its challenges and marks the solved ones."], ["Reset", "Replace the store with a clean one. The team's progress is saved first."]],
      questions: ["Which team has gone longest without solving anything?", "Why does each team get its own store instead of sharing one?", "What would Vela's sensors show while a team works on its store?"],
      deep: { title: "What the words mean", rows: [["UP", "The store answers"], ["STARTING", "Running, not answering yet: give it a minute"], ["STOPPED", "Turned off on ep-10"], ["NO REPORT", "ep-10 has been silent for over a minute: it is off, or not on the lab network"]] },
      notes: "A signed-in admin gets Reset, Undo, Start and Stop buttons over https. The same works on ep-10 by hand: sudo vela-instances reset team-2. A store counts any solve, whoever made it, so a team that opens another team's address can solve challenges there."
    },

    "dvwa": {
      docs: [["DVWA", "https://github.com/digininja/DVWA", "vendor"], ["Vela range tools: vela-instances", "https://github.com/parallax-labs-hq/vela/blob/main/docs/range-tools.md", "vela"]],
      targets: ["apcyb:5.6", "apcyb:5.2.B", "netplus:4.3"],
      what: "Whether the class's DVWA (Damn Vulnerable Web Application) on ep-10 is running. DVWA keeps no score, so there is no progress to show.",
      terms: [["DVWA", "A free practice site with short exercises, each at four security levels."], ["Security level", "How well DVWA defends itself: low, medium, high or impossible. Each browser picks its own."]],
      questions: ["What changes in the page's code between low and impossible?", "How could you show that you finished an exercise, when the site keeps no score?"],
      deep: { title: "What the words mean", rows: [["UP", "The site answers"], ["STARTING", "Running, not answering yet: give it a minute"], ["STOPPED", "Turned off on ep-10"], ["NO REPORT", "ep-10 has been silent for over a minute: it is off, or not on the lab network"]] },
      notes: "The whole class shares one DVWA. To clean it, open Setup / Reset DB in DVWA and select Create / Reset Database."
    },

    "null-society": {
      docs: [["Vela range tools", "https://github.com/parallax-labs-hq/vela/blob/main/docs/range-tools.md", "vela"], ["GNU Bash manual", "https://www.gnu.org/software/bash/manual/", "vendor"]],
      targets: ["apcyb:5.2.B", "netplus:4.3"],
      what: "Null Society's terminal game on ep-10: every student's seat, and how many of its locks they have opened. Finishing it opens CTFd for that student.",
      terms: [["Seat", "One student's own copy of the game. Its answers fit no other seat."], ["Lock", "One level. Its answer signs in to the next one."]],
      questions: ["Which lock holds the most people up?", "Why does every seat get its own answers?"],
      deep: { title: "What the words mean", rows: [["UP", "The game answers"], ["STARTING", "Running, not answering yet: give it a minute"], ["STOPPED", "Turned off on ep-10"], ["NO REPORT", "ep-10 has been silent for over a minute"]] },
      notes: "Reset gives a seat a new start and new answers. CTFd stays open for a student who already finished; lock it from the CTFd panel."
    },

    "ctfd": {
      docs: [["CTFd documentation", "https://docs.ctfd.io/", "vendor"], ["Vela range tools: vela-ctfd", "https://github.com/parallax-labs-hq/vela/blob/main/docs/range-tools.md", "vela"]],
      targets: ["apcyb:5.2.B", "netplus:4.3"],
      what: "The scoreboard. It shows every team and every student who plays alone, what they solved, and who may sign in to CTFd.",
      terms: [["CTF", "Capture the flag: a contest where solving a challenge gives you a flag, the proof that you did it."], ["Freeze", "Students see the scores as they were. New solves still count, and show when you unfreeze."]],
      questions: ["Is the team in front solving more, or solving harder ones?", "Who has not solved anything in the last lesson?"],
      deep: { title: "How scores work", rows: [["Playing alone", "A student is a team of one"], ["In a team", "Members' solves add up, and each challenge counts once"], ["Changing teams", "Students take what they solved with them"], ["Reset", "Clears scores after saving them. Undo puts them back"]] },
      notes: "Only seat names go in here, such as student-01, never students' own names. Passwords show once, when you make them: print the cards then. New password makes another."
    },

    "challenge-editor": {
      docs: [["CTFd documentation", "https://docs.ctfd.io/", "vendor"], ["Pwning OWASP Juice Shop (the companion guide)", "https://help.owasp-juice.shop/", "vendor"], ["Vela range tools: vela-ctfd", "https://github.com/parallax-labs-hq/vela/blob/main/docs/range-tools.md", "vela"]],
      targets: ["apcyb:5.6", "netplus:4.3"],
      what: "Where you write the challenges students see in CTFd: your own questions, or your own story around a flaw that is already in Juice Shop or DVWA.",
      terms: [["Built-in challenge", "A flaw the tool's makers put there on purpose. You can't add one, but you can pick one and tell your own story."], ["Hidden", "Students can't see it. New challenges start hidden."]],
      questions: ["Does the story say what to find without saying how?", "Would the first hint help someone who is stuck, or give it away?"],
      deep: { title: "Who marks it", rows: [["Question", "CTFd compares it with your answers"], ["Juice Shop", "Vela sees the solve in the team's own store"], ["DVWA", "Ask for something only a student who did it would know"], ["Null Society", "Vela sees the lock open"]] },
      notes: "Save all to a file makes a text file you can share. It never holds answers, so add those again after loading it."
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
    },
    "missions-panel": {
      docs: [["Vela RED sandbox decision (ADR 0006)", "https://github.com/parallax-labs-hq/vela/blob/main/docs/decisions/0006-red-sandbox.md", "vela"], ["Nmap reference guide", "https://nmap.org/book/man.html", "vendor"], ["OWASP: SQL injection", "https://owasp.org/www-community/attacks/SQL_Injection", "standard"], ["MITRE ATT&CK: Enterprise techniques", "https://attack.mitre.org/techniques/enterprise/", "standard"]],
      targets: ["apcyb:4.1", "apcyb:3.1.C", "apcyb:skill-2.B", "netplus:4.3"],
      what: "The RED missions a class can run in the sealed sandbox: a fixed list, each one tool against the practice target. The sandbox has no route out, so the attacks reach nothing but the target.",
      terms: [["Mission", "One listed attack: a named tool run against a listed sandbox target."], ["Sandbox", "A sealed practice network with no way in or out."], ["Scope", "The addresses an attack is allowed to touch. Here, only the sandbox."], ["Objective", "What the attacker is trying to reach, like the user table."]],
      questions: ["What would a sensor see while this mission runs?", "Which mission would an attacker run first, and why?", "What on the target made this mission work, and how would you fix it?"],
      deep: { title: "Why it is safe", steps: ["The sandbox network is internal: no route out.", "Its bridge has no address on the host: no way in.", "A firewall fence drops anything between the sandbox and the rest of the machine.", "The tools run as a normal user with no privileges.", "Missions are a fixed list; there is no free command line, and every run is logged."] },
      notes: "RED runs in TEST only. A teacher starts a mission at the range console (sudo vela-sandbox mission <id>); the dashboard never controls it. Pair with the detection-coverage panel: run a mission, then check which steps BLUE caught."
    },
    "case-board": {
      docs: [["NIST SP 800-61 Rev. 3: incident response", "https://csrc.nist.gov/pubs/sp/800/61/r3/final", "standard"], ["MITRE ATT&CK: Enterprise techniques", "https://attack.mitre.org/techniques/enterprise/", "standard"], ["Vela event schema", "https://github.com/parallax-labs-hq/vela/blob/main/docs/event-schema.md", "vela"]],
      targets: ["apcyb:skill-3.D", "apcyb:2.1.F", "apcyb:3.5", "apnet:4.1", "netplus:3.1", "ccna:5.2"],
      what: "Cases group related alerts into one incident, with a timeline, ATT&CK techniques and the analyst's notes. A case ends as an incident report.",
      terms: [["Case", "One incident and everything gathered about it."], ["Timeline", "The events of an incident in time order."],
        ["Escalate", "Hand an alert or case to someone with more authority or skill."], ["Incident report", "The written record of what happened, what was done and what to change."]],
      questions: ["Which alerts belong to the same incident, and why?", "What is the first event on the timeline?", "What should change so this does not happen again?"],
      deep: { title: "Working a case", steps: ["Open a case from an escalated alert.", "Add related alerts and put the timeline in order.",
        "Tag the ATT&CK techniques.", "Write notes as you go: what you checked and what you found.", "Close the case and export the incident report."] },
      notes: "Grade the notes, not just the verdict. Strong notes say what was checked, what was ruled out and why."
    },

    "discovered-hosts": {
      docs: [["Zeek documentation: logs", "https://docs.zeek.org/en/master/logs/index.html", "vendor"], ["RFC 5737: IPv4 documentation address blocks", "https://www.rfc-editor.org/rfc/rfc5737", "standard"], ["Vela reference lab", "https://github.com/parallax-labs-hq/vela/blob/main/docs/reference-lab.md", "vela"]],
      targets: ["apnet:2.2", "apnet:3.6", "apcyb:3.1.B", "netplus:1.2", "netplus:1.7", "netplus:3.2", "ccna:1.1"],
      what: "Every address the sensors have seen, learned only from traffic (nothing is scanned). Servers answer on services; endpoints only start conversations.",
      terms: [["Passive discovery", "Learning what is on a network by listening, never by probing."], ["Asset inventory", "The list of devices an organization owns and expects."],
        ["Rogue device", "A device on the network that should not be there."], ["Service", "A program answering on a port, like a web server on 443."]],
      questions: ["Which hosts are servers and which are endpoints?", "Is there any host you did not expect?", "Which services does each server offer, and should it?"],
      deep: { title: "Server or endpoint?", rows: [["Answers on a port", "Likely a server or network appliance"], ["Only starts connections", "Likely an endpoint"],
        ["New and unexpected", "Check the asset inventory: could be a rogue device"], ["Many ports open", "Check why: is each service needed?"]] },
      notes: "Pairs with the network map: students match discovered hosts to the role codes, then look for anything not on the map."
    },

    "lookup-panel": {
      docs: [["CVE program: search CVE records", "https://www.cve.org/", "standard"], ["NIST National Vulnerability Database", "https://nvd.nist.gov/", "standard"],
        ["CISA Known Exploited Vulnerabilities catalog", "https://www.cisa.gov/known-exploited-vulnerabilities-catalog", "standard"], ["FIRST EPSS: exploit prediction scores", "https://www.first.org/epss/", "standard"],
        ["MITRE ATT&CK: Enterprise techniques", "https://attack.mitre.org/techniques/enterprise/", "standard"]],
      targets: ["apcyb:3.1.C", "apcyb:4.1", "netplus:4.1", "ccna:5.1"],
      what: "Offline lookups for CVEs, whether a weakness is being exploited in the wild, how likely exploitation is, and ATT&CK techniques.",
      terms: [["CVE", "A public ID for one known weakness, like CVE-2021-44228."], ["CVSS", "A 0 to 10 score of how severe a weakness is."],
        ["KEV", "CISA's list of weaknesses attackers are already using."], ["EPSS", "The estimated chance a weakness is exploited in the next 30 days."]],
      questions: ["How severe is this CVE, and is it already exploited?", "Which should be patched first: a high CVSS score or a KEV listing?", "Which devices in the lab could be affected?"],
      deep: { title: "Deciding what to patch first", steps: ["Is it on the KEV list? Patch first.", "High EPSS? Patch soon.", "High CVSS but low EPSS? Schedule it.", "Record the decision and the date."] },
      notes: "Good debate prompt: severity (CVSS) and likelihood (EPSS, KEV) are different questions. Risk needs both."
    },

    "packet-viewer": {
      docs: [["Wireshark user guide", "https://www.wireshark.org/docs/wsug_html_chunked/", "vendor"], ["RFC 791: Internet Protocol (IPv4)", "https://www.rfc-editor.org/rfc/rfc791", "standard"],
        ["RFC 9293: Transmission Control Protocol", "https://www.rfc-editor.org/rfc/rfc9293", "standard"], ["IANA service name and port number registry", "https://www.iana.org/assignments/service-names-port-numbers/service-names-port-numbers.xhtml", "standard"]],
      targets: ["netplus:1.1", "netplus:1.4", "netplus:5.5", "apnet:4.2", "ccna:1.5", "apcyb:3.5"],
      what: "A capture read packet by packet: what each layer says, down to the bytes. The same idea as Wireshark, built into the sensor.",
      terms: [["Packet", "One unit of data on the network, wrapped in a header for each layer."], ["Header", "The fields a layer adds: addresses, ports, flags."],
        ["Handshake", "TCP's SYN, SYN-ACK, ACK that opens a connection."], ["Payload", "The data the packet carries for the application."]],
      questions: ["Which layer does each part of the packet belong to?", "Can you find the TCP handshake?", "Is the payload readable, or encrypted?"],
      deep: { title: "Layers in a packet", rows: [["Ethernet (layer 2)", "MAC addresses"], ["IP (layer 3)", "Source and destination IP, TTL"], ["TCP or UDP (layer 4)", "Ports, flags, sequence numbers"], ["Application (layer 7)", "HTTP, DNS, and so on"]] },
      notes: "Synthetic captures only (data rule). Have students annotate one packet's layers before opening a full capture."
    },

    "detection-coverage": {
      docs: [["Suricata user guide: rules", "https://docs.suricata.io/en/latest/rules/index.html", "vendor"], ["MITRE ATT&CK: Enterprise techniques", "https://attack.mitre.org/techniques/enterprise/", "standard"],
        ["Vela scenario 001: Left Coast Boardshop port scan", "https://github.com/parallax-labs-hq/vela/blob/main/scenarios/001-left-coast-port-scan.yaml", "vela"]],
      targets: ["apcyb:3.5", "apcyb:skill-3.D", "netplus:4.3", "ccna:5.1"],
      what: "The PURPLE check: did each attack step raise the alert it should have? A gap is a step with no matching alert.",
      terms: [["Detection gap", "An attack step that raised no alert."], ["Rule tuning", "Changing a rule so it catches the attack without flooding false positives."],
        ["PURPLE team", "RED and BLUE working together to find and close gaps."], ["Coverage", "The share of attack steps that were detected."]],
      questions: ["Which step has a gap, and why might the rule have missed it?", "What would you change in the rule?", "Did the change cause new false positives?"],
      deep: { title: "Closing a gap", steps: ["Find the step with no matching alert.", "Read the rule that should have fired, in the Suricata manual's terms.", "Tune the rule.", "Run the scenario again.", "Confirm the gap closed and nothing else broke."] },
      notes: "The loop (attack, detect, tune, repeat) is the core PURPLE lesson. Time-box it: one gap per class period."
    }

  };
})();
