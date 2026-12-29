# RED missions

> Panel id: missions-panel. The name is a default a lab can rename in Vela.

## What this tool is

The RED missions a class can run inside the sealed sandbox (ADR 0006): a fixed
list, each one tool run against the practice target. The panel shows what the
missions are, what each one teaches, and the log of recent runs. It does not
launch them: a teacher starts a mission at the range console. RED runs in TEST
mode only, inside a sandbox that has no route out.

## The missions

| Mission | Tool | What students learn |
|---|---|---|
| Find the machines | Nmap | Which addresses are alive on the network |
| Find the open doors | Nmap | Which services a machine is running (ordinary connections only) |
| Name the services | Nmap | What software answers on each port, and its version |
| Read the site by hand | curl | What a web request and its answer really look like |
| Find pages nobody linked to | ffuf | Pages a site never links to are still there |
| Guess an SSH password | Hydra | Why weak passwords fail |
| Guess a web login | Hydra | The same guessing, against a sign-in form |
| Read the database through the search box | sqlmap | What SQL injection exposes |

The list on screen matches `sandbox/missions.json`, which is what the runner
uses. Adding or changing a mission is a decision (CLAUDE.md section 1).

## How a mission runs

On the Vela box, once its [isolation test](../range-tools.md#vela-sandbox-the-red-sandbox-adr-0006) has passed:

```
sudo vela-sandbox on
vela-sandbox missions
sudo vela-sandbox mission scan-ports
```

`vela-sandbox` runs only a mission's listed command, against a listed target
inside the sandbox range (203.0.113.0/28), and logs every run. There is no free
command line, and the dashboard never controls Docker (ADR 0006).

## Manuals and references

- [Nmap reference guide](https://nmap.org/book/man.html)
- [OWASP: SQL injection](https://owasp.org/www-community/attacks/SQL_Injection)
- [Vela RED sandbox decision (ADR 0006)](../decisions/0006-red-sandbox.md)
- [Vela classroom use and acceptable use](../classroom-use.md)

## Why it is safe

1. The sandbox network is internal: no route out.
2. Its bridge (vela-sbx0) has no address on the host: no way in.
3. A firewall fence drops anything between the sandbox and the rest of the
   machine, in both directions.
4. The tools run as a normal user with no Linux capabilities and a read-only
   disk.
5. Missions are a fixed list; every run is logged.

`sudo vela-sandbox check` confirms the seal; `sudo vela-sandbox isolation` runs
the full isolation test. Hard rule 2 is kept by this architecture, not by any
switch on screen.

## Questions to ask

- What would a sensor see while this mission runs?
- Which mission would an attacker run first, and why?
- What on the target made this mission work, and how would you fix it?

## Instructor notes

Pair with the detection-coverage panel: run a mission, then check which steps
BLUE caught. Ties to the acceptable-use agreement: RED only inside the sandbox
or on a Volenti-marked network, under the teacher's supervision.
