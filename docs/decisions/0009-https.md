# 0009. Https for the dashboard, and buttons that need it

- **Status:** parallax asked for https (2026-12-26). Built the same day; the choices below are Claude's and open to change. Not run on real gear yet
- **Date:** 2026-12-26
- **Phase:** 6 (classroom tools)
- **Decided by:** parallax
- **Drafted with:** Claude (Anthropic), AI assistant

> **In short.** vela-01 now also answers over https, so nobody on the lab
> network can read a password. Once people sign in, browsers are sent there by
> themselves. Admins get Reset, Undo, Start and Stop buttons for the practice
> stores. Browsers show a warning the first time, because a closed lab has no
> public authority to vouch for vela-01.

## Context

- Students learn to capture traffic on the same network the dashboard uses.
  Over http, a sign-in can be read from a capture (ADR 0007).
- ADR 0008 allows no buttons until the dashboard has https.
- The lab has no internet, so a public certificate is not possible.
- Labs, sensors and guides use http://10.44.0.10:8040 today.

## Options considered

### The certificate

| Option | Good | Bad |
|---|---|---|
| **vela-01's own certificate (chosen)** | Works offline. Can't vouch for any other site, so trusting it risks nothing else | Each computer shows a warning until it is told to trust it |
| A lab certificate authority | Can sign for more servers later | Every computer that trusts it is at risk if its key is stolen: the thief could fake any website |
| A public certificate | No warning | Needs internet and a public name |

### Who answers https

| Option | Good | Bad |
|---|---|---|
| **vela-store itself (chosen)** | Nothing new to install, 25 MB of memory as before | Our own few lines to look after |
| A proxy in front (Caddy, nginx) | Well-known software | One more container to update on a closed network |

### How a button reaches ep-10

| Option | Good | Bad |
|---|---|---|
| **ep-10 asks vela-01 for orders (chosen)** | Nothing new listens on the machine students attack | ep-10 must be on for a button to work |
| vela-01 connects to ep-10 | Simple to picture | Opens a control port on the practice target |

## Decision

1. **Https on port 8443, on by default** on vela-01. http on 8040 stays for
   the sensors and for labs where nobody signs in.
2. **Once sign-in is on, browsers are sent to https.** Plain http takes no
   password and accepts no signed-in browser. The one exception is a browser on
   vela-01 itself, whose traffic never touches the network.
3. **Buttons need all three:** https, a signed-in admin, and a paired ep-10. The
   server checks each one again for every order.
4. **Pairing uses a one-time code.** It proves vela-01 to ep-10 and ep-10 to
   vela-01, and works once, within 10 minutes. After that ep-10 trusts only
   vela-01's certificate and has a key of its own.
5. **Few orders, fixed names:** reset, undo, start and stop, for the targets on
   ep-10's own list. ep-10 checks the list again itself. Resetting every team
   asks again. ep-10 logs who ordered what.
6. **No late surprises.** An order that ep-10 does not pick up in 30 seconds is
   dropped.

## Consequences

- **The warning is a teaching risk.** Clicking past warnings is what we teach
  students not to do. The guide shows how to trust the certificate properly on
  our own computers. On school computers, compare the fingerprint first.
- A restored backup brings the same certificate, so trust and pairing survive a
  rebuild. A new certificate means trusting it and pairing again.
- **Not covered:** sensors still send events to vela-01 over http, and anyone on
  the lab network can still send made-up events, including made-up store
  progress. They can't send orders.
- A sensor's own dashboard stays on http unless you turn https on there too.

## Hard-rule check

- [x] LIVE monitors only authorized networks: unchanged.
- [x] RED tooling cannot reach outside the sandbox: unchanged. The orders cover
      practice targets only, never the RED sandbox.
- [x] No LIVE data ends up in the repo: the key and certificate stay on vela-01.
- [ ] Fits within Pi 5 resource limits: 25 MB for the whole dashboard in a cloud
      test; not measured on a Pi.

## Sources

- Python [ssl](https://docs.python.org/3/library/ssl.html)
- OpenSSL [req](https://docs.openssl.org/master/man1/openssl-req/)
- Microsoft [Import-Certificate](https://learn.microsoft.com/en-us/powershell/module/pki/import-certificate)
