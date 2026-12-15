/*
 * Learning standards catalog for the learning layer and the student labs
 * manifest (docs/labs/labs.json). Data only. One source of truth: lab tags
 * are keys of `items`.
 *
 * Each framework is versioned. When a framework publishes a new version
 * (Cisco has published CCNA v2.0 exam topics), add a new framework entry and
 * remap panels; old entries stay so past lessons keep their links.
 *
 * Codes and titles are short forms of the official documents linked in `src`.
 * AP codes are topic level (unit.topic) or learning objective level
 * (unit.topic.letter). Check them against the current Course and Exam
 * Description before printing them in a syllabus.
 */
(function () {
  "use strict";
  var Vela = (window.Vela = window.Vela || { modules: {} });

  Vela.standards = {
    frameworks: [
      { id: "apcsp", short: "AP CSP", name: "AP Computer Science Principles", version: "Course and Exam Description",
        src: "https://apcentral.collegeboard.org/courses/ap-computer-science-principles" },
      { id: "apnet", short: "AP NET", name: "AP Networking", version: "Course framework (pilot)",
        src: "https://apcentral.collegeboard.org/courses/ap-networking/about" },
      { id: "apcyb", short: "AP CYBER", name: "AP Cybersecurity", version: "Course framework",
        src: "https://apcentral.collegeboard.org/courses/ap-cybersecurity" },
      { id: "netplus", short: "NET+", name: "CompTIA Network+", version: "N10-009",
        src: "https://www.comptia.org/en-us/certifications/network/" },
      { id: "ccna", short: "CCNA", name: "Cisco CCNA", version: "200-301 v1.1",
        src: "https://www.cisco.com/site/us/en/learn/training-certifications/exams/ccna.html" },
      { id: "secplus", short: "SEC+", name: "CompTIA Security+", version: "SY0-701",
        src: "https://www.comptia.org/en-us/certifications/security/" }
    ],

    items: {
      // AP Computer Science Principles: Topic (Big Idea.Topic)
      "apcsp:4.1": "The Internet",
      "apcsp:4.2": "Fault tolerance",
      "apcsp:5.6": "Safe computing",

      // AP Networking: Unit.Topic
      "apnet:1.1": "Troubleshooting issues on my device",
      "apnet:1.1.B": "Device performance (CPU and memory use)",
      "apnet:1.2": "Getting the most out of my network connection",
      "apnet:1.3": "What could go wrong: device security needs",
      "apnet:1.4": "Locking down my device",
      "apnet:2.1": "Troubleshooting my SOHO network",
      "apnet:2.2": "Documenting my network",
      "apnet:2.3": "Upgrading my network",
      "apnet:2.4": "Advanced features on my network",
      "apnet:2.5": "Guarding my network",
      "apnet:2.6": "Securing my network: firewalls and segmentation",
      "apnet:3.1": "Planning a network",
      "apnet:3.2": "Switching and topologies",
      "apnet:3.3": "Configuring and verifying a network",
      "apnet:3.4": "Identifying segmentation security",
      "apnet:3.5": "Firewalls and filtering",
      "apnet:3.6": "Documenting, diagnosing, and fixing a segmented LAN",
      "apnet:4.1": "What happens when networks break or fail?",
      "apnet:4.2": "Protocols and the OSI and TCP/IP models",
      "apnet:4.3": "Using the CLI",
      "apnet:4.4": "How data travel the Internet: routing and paths",
      "apnet:4.5": "Monitoring and defending a large network",
      "apnet:4.6": "Designing for reliability and growth",

      // AP Cybersecurity: Unit.Topic or Unit.Topic.LO
      "apcyb:1.5": "Leveraging AI in cyber defense",
      "apcyb:2.1.F": "Security controls, including detective controls (IDS, SIEM)",
      "apcyb:3.1": "Network vulnerabilities and attacks",
      "apcyb:3.1.A": "Identify common network attacks",
      "apcyb:3.1.B": "How adversaries exploit network vulnerabilities (rogue devices, open ports)",
      "apcyb:3.1.C": "Assess and document risks from network vulnerabilities",
      "apcyb:3.3": "Protecting networks: segmentation",
      "apcyb:3.5": "Detecting network attacks",
      "apcyb:4.1": "Device vulnerabilities and attacks",
      "apcyb:4.4": "Detecting attacks on devices",
      "apcyb:5.6": "Detecting attacks on data and applications",
      "apcyb:skill-3.D": "Detect and classify cyberattacks by analyzing digital evidence",

      // CompTIA Network+ N10-009
      "netplus:1.1": "OSI reference model concepts",
      "netplus:1.2": "Networking appliances, applications, and functions",
      "netplus:1.4": "Common ports, protocols, services, and traffic types",
      "netplus:1.6": "Network topologies, architectures, and types",
      "netplus:1.7": "IPv4 network addressing",
      "netplus:2.1": "Routing technologies and bandwidth management",
      "netplus:2.2": "Switching technologies and features (VLANs, trunks)",
      "netplus:2.3": "Wireless devices and technologies",
      "netplus:3.1": "Organizational processes and procedures",
      "netplus:3.2": "Network monitoring technologies",
      "netplus:3.3": "Disaster recovery and high availability",
      "netplus:3.4": "IPv4 and IPv6 network services (DHCP, DNS)",
      "netplus:4.1": "Basic network security concepts",
      "netplus:4.2": "Types of attacks and their impact on the network",
      "netplus:4.3": "Network security features, defense techniques, and solutions",
      "netplus:5.1": "Troubleshooting methodology",
      "netplus:5.2": "Troubleshooting cabling and physical interface issues",
      "netplus:5.3": "Troubleshooting network services issues",
      "netplus:5.4": "Troubleshooting common performance issues",
      "netplus:5.5": "Using the right tool or protocol to solve networking issues",

      // Cisco CCNA 200-301 v1.1
      "ccna:1.1": "Role and function of network components",
      "ccna:1.2": "Network topology architectures",
      "ccna:1.4": "Interface and cable issues (collisions, errors, duplex, speed)",
      "ccna:1.5": "Compare TCP to UDP",
      "ccna:1.6": "IPv4 addressing and subnetting",
      "ccna:1.10": "Verify IP parameters for client operating systems",
      "ccna:1.11": "Wireless principles (channels, SSID, RF)",
      "ccna:1.13": "Switching concepts (MAC learning, frame flooding, MAC table)",
      "ccna:2.1": "Configure and verify VLANs",
      "ccna:2.2": "Configure and verify interswitch connectivity (trunk ports)",
      "ccna:2.3": "Layer 2 discovery protocols (CDP, LLDP)",
      "ccna:3.1": "Interpret the components of the routing table",
      "ccna:3.3": "Configure and verify IPv4 static routing",
      "ccna:4.3": "Role of DHCP and DNS within the network",
      "ccna:4.4": "Function of SNMP in network operations",
      "ccna:4.5": "Syslog features, facilities, and levels",
      "ccna:5.1": "Key security concepts: threats, vulnerabilities, exploits, mitigation",
      "ccna:5.2": "Security program elements: awareness, training, physical access",
      "ccna:5.6": "Access control lists",
      "ccna:5.7": "Layer 2 security features (port security, DHCP snooping)",

      // CompTIA Security+ SY0-701
      "secplus:2.4": "Analyze indicators of malicious activity",
      "secplus:4.4": "Security alerting and monitoring concepts and tools",
      "secplus:4.9": "Use data sources to support an investigation"
    }
  };
})();
