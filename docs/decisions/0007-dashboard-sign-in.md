# 0007. Dashboard sign-in: three levels, off until an admin turns it on

- **Status:** Accepted by parallax 2026-12-25 (built 2026-12-24, off by default; not run on real gear yet)
- **Date:** 2026-12-24
- **Phase:** 6 (started early)
- **Decided by:** parallax
- **Drafted with:** Claude (Anthropic), AI assistant

> **In short.** Anyone on the lab network could open the dashboard and change
> alerts and cases. An admin can now make Vela ask for a sign-in. Viewers
> look, analysts also work alerts and cases, admins do everything. Sensors
> are not affected.

## Context

parallax wants newer students to sign in and look around without being able
to change anything, and AP Networking Campaign 1 lists a read-only Vela
account for each student. SPEC section 4 already says roles are permissions
within one app. A Vela server is already running, so an update must not lock
anyone out or stop the sensors.

## Options considered

### Option A: sign-in inside vela-store (chosen)
- Python standard library only, one small file of accounts, no new container.
- Pros: works offline; the server checks every change; one command to manage it.
- Cons: our own sign-in code to look after.

### Option B: a sign-in proxy in front of Vela
- Pros: well-known software.
- Cons: another container on a Pi, and it cannot tell viewing from triage
  without knowing Vela's API.

### Option C: Google sign-in
- Cons: a closed lab has no internet. Not possible.

## Decision

Option A, with these rules:

1. **Off until the first admin is added.** Updating changes nothing by itself.
2. **Levels are what an account may do**, not teams. RED, BLUE and PURPLE in
   SPEC section 4 stay as they are; BLUE work needs analyst or admin.
3. **Sensors send events without a sign-in**, as before. The health check
   answers without one too, but says only that Vela is up, and its mode.
4. **If the accounts file is damaged, Vela refuses** instead of opening up.
   The command on the server (sudo vela-accounts) always works.
5. Passwords are stored as scrypt hashes, readable by root only. Five wrong
   tries for a name from one address mean a minute's wait. Analysts and
   admins sign in again after 12 hours; a viewer's open screen (the class
   wall) stays signed in.

## Consequences

- Labs with triage or cases need analyst sign-ins, not viewer.
- Backups carry the sign-ins; restoring one brings its sign-ins back.
- Each sensor's own dashboard has its own sign-ins.
- **Not covered: http is not encrypted.** Someone capturing traffic on the
  path between a browser and vela-01 could read a password. Until Vela has
  https, use a password you use nowhere else, or sign in as admin on the
  server's own screen.
- **Not covered: anyone on the lab network can still send made-up events** to
  the server, as before. A key per sensor would close that.
- Today only the Admin view and the instructor notes separate admin from
  analyst, and only on screen: the Admin view's switches do not control
  anything on the server yet.

## Hard-rule check

- [x] LIVE monitors only authorized networks: unchanged.
- [x] RED tooling cannot reach outside the sandbox: unchanged.
- [x] No LIVE data ends up in the repo: accounts stay on the server, and seat
      names (student-01) replace students' names.
- [ ] Fits within Pi 5 resource limits: one password check at a time, 16 MB
      for a moment; estimated, not measured on a Pi.
