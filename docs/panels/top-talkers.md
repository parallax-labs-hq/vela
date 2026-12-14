# Top talkers

> Panel id: top-talkers. The name is a default a lab can rename in Vela.

## What this tool is

The devices sending and receiving the most traffic, with the ports and protocols they use.

## Manuals and references

Analysts learn a tool from its manuals. Start here.

**Tool manuals**

- [Wireshark user guide](https://www.wireshark.org/docs/wsug_html_chunked/)
- [Zeek documentation: logs](https://docs.zeek.org/en/master/logs/index.html)

**Standards and references**

- [IANA service name and port number registry](https://www.iana.org/assignments/service-names-port-numbers/service-names-port-numbers.xhtml)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 1.4 | Common ports, protocols, services, and traffic types |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 3.2 | Network monitoring technologies |
| [AP Networking Course framework (pilot)](https://apcentral.collegeboard.org/courses/ap-networking/about) | 4.2 | Protocols and the OSI and TCP/IP models |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 3.5 | Detecting network attacks |
| [Cisco CCNA 200-301 v1.1](https://www.cisco.com/site/us/en/learn/training-certifications/exams/ccna.html) | 1.5 | Compare TCP to UDP |

AP codes are at topic or learning objective level. Check exact Essential Knowledge codes against the current Course and Exam Description before printing them in a syllabus.

## Ports you will see in the lab

| | |
|---|---|
| 22 | SSH: remote command line |
| 53 | DNS: name lookups |
| 80 | HTTP: web, unencrypted |
| 443 | HTTPS: web, encrypted |
| 123 | NTP: time sync |
| 3389 | RDP: remote desktop |

## Key terms

| Term | Meaning |
|---|---|
| Port | A number that tells a device which service the traffic is for. |
| Protocol | The agreed rules for a kind of traffic (DNS, HTTP, SSH). |
| TCP | Connection-based: checks that data arrived. |
| UDP | Connectionless: faster, no delivery check. |
| Flow | All the packets of one conversation between two devices. |

## Questions to ask

- Is the top talker a server, or an endpoint that should be quiet?
- Which ports are in use, and are they expected?
- Is one device talking to many others? What could that mean?

## Instructor notes

Ports here match the ports named in AP Networking unit 3 filtering topics. Quiz: which of these should never be open from outside the lab?
