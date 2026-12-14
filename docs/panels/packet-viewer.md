# Packet viewer

> Panel id: packet-viewer. The name is a default a lab can rename in Vela.

## What this tool is

A capture read packet by packet: what each layer says, down to the bytes. The same idea as Wireshark, built into the station.

## Manuals and references

Analysts learn a tool from its manuals. Start here.

**Tool manuals**

- [Wireshark user guide](https://www.wireshark.org/docs/wsug_html_chunked/)

**Standards and references**

- [RFC 791: Internet Protocol (IPv4)](https://www.rfc-editor.org/rfc/rfc791)
- [RFC 9293: Transmission Control Protocol](https://www.rfc-editor.org/rfc/rfc9293)
- [IANA service name and port number registry](https://www.iana.org/assignments/service-names-port-numbers/service-names-port-numbers.xhtml)

## Learning targets

| Framework | Code | Target |
|---|---|---|
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 1.1 | OSI reference model concepts |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 1.4 | Common ports, protocols, services, and traffic types |
| [CompTIA Network+ N10-009](https://www.comptia.org/en-us/certifications/network/) | 5.5 | Using the right tool or protocol to solve networking issues |
| [AP Networking Course framework (pilot)](https://apcentral.collegeboard.org/courses/ap-networking/about) | 4.2 | Protocols and the OSI and TCP/IP models |
| [Cisco CCNA 200-301 v1.1](https://www.cisco.com/site/us/en/learn/training-certifications/exams/ccna.html) | 1.5 | Compare TCP to UDP |
| [AP Cybersecurity Course framework](https://apcentral.collegeboard.org/courses/ap-cybersecurity) | 3.5 | Detecting network attacks |

AP codes are at topic or learning objective level. Check exact Essential Knowledge codes against the current Course and Exam Description before printing them in a syllabus.

## Layers in a packet

| | |
|---|---|
| Ethernet (layer 2) | MAC addresses |
| IP (layer 3) | Source and destination IP, TTL |
| TCP or UDP (layer 4) | Ports, flags, sequence numbers |
| Application (layer 7) | HTTP, DNS, and so on |

## Key terms

| Term | Meaning |
|---|---|
| Packet | One unit of data on the network, wrapped in a header for each layer. |
| Header | The fields a layer adds: addresses, ports, flags. |
| Handshake | TCP's SYN, SYN-ACK, ACK that opens a connection. |
| Payload | The data the packet carries for the application. |

## Questions to ask

- Which layer does each part of the packet belong to?
- Can you find the TCP handshake?
- Is the payload readable, or encrypted?

## Instructor notes

Synthetic captures only (data rule). Have students annotate one packet's layers before opening a full capture.
