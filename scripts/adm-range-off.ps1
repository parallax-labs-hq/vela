# adm-range-off.ps1
# Turns off the lab computers from adm-01, one at a time, in a safe order:
# everything else first, vela-01 last because the others report to it. Then it
# says what to unplug. Guide: docs/setup/bring-up-order.md, "Turn the range off".
#
#   powershell -ExecutionPolicy Bypass -File .\adm-range-off.ps1
#
# Or run it once with -Setup. From then on this is enough, in any PowerShell or
# Command Prompt window:
#   lab-off          turn everything off
#   lab-off -List    only look
#   lab-check        run every device's own check; READY or what is wrong
#
# Each computer asks for its password twice: once to sign in, once for sudo.
# With -Same you type one password at the start and it is used everywhere. It
# stays in this window's memory: never in a file, a command line or the output.
# ssh gets it through an environment variable that exists only while that ssh
# runs. It goes only to devices whose ssh key this PC already knows, and a
# device that does not take it asks for its own.
#
# A computer that is off or missing is skipped. A computer whose name is not
# the one that belongs to its address, or that is in the middle of a Vela
# setup, backup or restore, is left on. If one stays on, vela-01 stays on too.
#
# lab-check is this script with -Check. It turns nothing off. It runs
# vela-check on each computer and the matching .rsc check on the MikroTik gear,
# shows only the FAIL and WARN lines, and ends with one line per device. It
# remembers every device it has checked, so one that is missing later shows as
# NO ANSWER instead of being skipped.
#
# Options:
#   -Check     check instead of turning off (this is lab-check)
#   -Forget    lab-check stops expecting this device: lab-check -Forget ep-10
#   -List      only show which lab computers are on; turns nothing off
#   -Same      type one password once, for every device (admin on MikroTik too)
#   -Only      just these, by role: -Only ep-10   or   -Only ep-10,vela-01
#   -Setup     make the short commands lab-off and lab-check for this Windows account.
#              They remember -Name and -Account, and run this file where it is now,
#              so a newer copy in the same place needs no new setup
#   -Account   the account on the lab computers (default: the local account
#              you are signed in to this PC as, or labadmin)
#   -Name      this console's name (default: this PC's name). Its lab prefix
#              is used for every computer; px- also adds 100 to the addresses
[CmdletBinding()]
param(
  [switch]$List,
  [switch]$Same,
  [switch]$Setup,
  [switch]$Check,
  [string]$Forget = "",
  [string[]]$Only = @(),
  [string]$Account = "",
  [string]$Name = ""
)
$ErrorActionPreference = "Continue"
Write-Host "adm-range-off.ps1 version 2027-01-01.1" -ForegroundColor DarkGray

if (-not $Account) {
  $Account = "labadmin"
  if (Get-Command Get-LocalUser -ErrorAction SilentlyContinue) {
    $me = Get-LocalUser -Name $env:USERNAME -ErrorAction SilentlyContinue
    if ($me -and "$($me.PrincipalSource)" -eq "Local" -and $env:USERNAME -ne "Administrator") { $Account = $env:USERNAME }
  }
}
if ($Account -notmatch '^[a-z_][a-z0-9_-]*$') { Write-Host "'$Account' is not a Linux account name. Add -Account and the right one." -ForegroundColor Red; exit 1 }
if (-not $Name) { $Name = [Environment]::MachineName }
if ($Name -notmatch '^(?:([a-z0-9]{1,8})-)?adm-0[1-9]$') {
  Write-Host "This PC is called $Name, not adm-01. Add -Name and the console's name, such as -Name adm-01." -ForegroundColor Red; exit 1
}
$prefix = if ($Matches[1]) { $Matches[1].ToLower() + "-" } else { "" }
$add = if ($prefix -eq "px-") { 100 } else { 0 }
if (-not (Get-Command ssh -ErrorAction SilentlyContinue)) { Write-Host "ssh is missing on this PC. Run adm-check.ps1." -ForegroundColor Red; exit 1 }

if ($Setup) {
  # Windows keeps this folder on every account's PATH, so nothing else changes.
  $dir = Join-Path $env:LOCALAPPDATA "Microsoft\WindowsApps"
  try {
    if (-not (Test-Path -LiteralPath $dir)) { [void](New-Item -ItemType Directory -Path $dir -Force -ErrorAction Stop) }
    foreach ($c in @(@("lab-off", ""), @("lab-check", " -Check"))) {
      $line = '@powershell -NoProfile -ExecutionPolicy Bypass -File "' + $PSCommandPath + '"' + $c[1] + ' -Name ' + $Name.ToLower() + ' -Account ' + $Account + ' %*'
      Set-Content -LiteralPath (Join-Path $dir ($c[0] + ".cmd")) -Value $line -Encoding Default -ErrorAction Stop
    }
  } catch { Write-Host "Could not write in ${dir}: $_" -ForegroundColor Red; exit 1 }
  if (@($env:PATH -split ";" | ForEach-Object { $_.TrimEnd("\") }) -notcontains $dir) {
    Write-Host "Saved lab-off and lab-check in $dir, but Windows does not look in that folder on this PC. Add it to PATH." -ForegroundColor Yellow; exit 1
  }
  Write-Host "READY  Type lab-check to check every device, or lab-off to turn the lab computers off." -ForegroundColor Green
  Write-Host "They sign in as $Account and run $PSCommandPath"
  exit 0
}

# Every computer role, in the order they turn off. vela-01 is always last.
$all = @()
function Add-Role($role, $last, $port, $rsc = "") {
  $script:all += New-Object PSObject -Property @{ Role = $role; Name = "$prefix$role"; Address = "10.44.0.$($last + $add)"; Port = $port; Rsc = $rsc }
}
if ($Check) {
  # A check starts with what everything else needs: network gear, then vela-01.
  Add-Role "rsw-01" 1 22 "rsw-check.rsc"
  Add-Role "sw-01" 2 22 "sw-check.rsc"
  Add-Role "ap-01" 3 22 "ap-check.rsc"
  Add-Role "vela-01" 10 22
}
Add-Role "srv-01" 11 22
1..2 | ForEach-Object { Add-Role "sen-RT$_" (47 + $_) 22 }
1..29 | ForEach-Object { Add-Role ("ep-{0:00}" -f $_) (60 + $_) 22 }
1..9 | ForEach-Object { Add-Role ("ops-{0:00}" -f $_) (90 + $_) 22 }
1..12 | ForEach-Object { Add-Role "sen-N$_" (20 + $_) 22 }
1..2 | ForEach-Object { Add-Role "sen-S$_" (40 + $_) 22 }
# A honeypot's port 22 is the fake one that records passwords. Never use it.
1..2 | ForEach-Object { Add-Role "sen-H$_" (44 + $_) 2222 }
if (-not $Check) { Add-Role "vela-01" 10 22 }

# Devices lab-check has checked before, one name per line.
$knownFile = Join-Path $env:LOCALAPPDATA "Vela\lab-devices.txt"
$known = @()
if ($Check -and (Test-Path -LiteralPath $knownFile)) { $known = @(Get-Content -LiteralPath $knownFile | Where-Object { $_ }) }
function Save-Known($names) {
  $dir = Split-Path -Parent $knownFile
  if (-not (Test-Path -LiteralPath $dir)) { [void](New-Item -ItemType Directory -Path $dir -Force) }
  Set-Content -LiteralPath $knownFile -Value @($names | Sort-Object -Unique) -Encoding ASCII
}
if ($Forget) {
  if (-not $Check) { Write-Host "-Forget belongs to lab-check." -ForegroundColor Red; exit 1 }
  $keep = @($known | Where-Object { $_ -ne $Forget -and $_ -ne "$prefix$Forget" })
  if ($keep.Count -eq $known.Count) { Write-Host "lab-check does not know a device called $Forget."; exit 1 }
  Save-Known $keep
  Write-Host "lab-check no longer expects $Forget. It comes back the next time it is on and checked."
  exit 0
}

# "powershell -File" hands over a,b as one piece of text, so split it here.
$want = @($Only | ForEach-Object { $_ -split "," } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
foreach ($w in $want) {
  if (-not @($all | Where-Object { $_.Role -eq $w -or $_.Name -eq $w }).Count) { Write-Host "No lab device is called $w." -ForegroundColor Red; exit 1 }
}
if ($want.Count) { $all = @($all | Where-Object { $want -contains $_.Role -or $want -contains $_.Name }) }

# Asks many computers at once whether their ssh port and ping answer.
function Look($devices, $ms) {
  $tries = @(foreach ($d in $devices) {
    $c = New-Object System.Net.Sockets.TcpClient
    $p = New-Object System.Net.NetworkInformation.Ping
    $ct = $null; $pt = $null
    try { $ct = $c.ConnectAsync($d.Address, $d.Port) } catch { }
    try { $pt = $p.SendPingAsync($d.Address, $ms) } catch { }
    New-Object PSObject -Property @{ Device = $d; Client = $c; Connect = $ct; Ping = $pt }
  })
  Start-Sleep -Milliseconds $ms
  foreach ($t in $tries) {
    $ssh = $t.Connect -and "$($t.Connect.Status)" -eq "RanToCompletion"
    $ping = $t.Ping -and "$($t.Ping.Status)" -eq "RanToCompletion" -and "$($t.Ping.Result.Status)" -eq "Success"
    try { $t.Client.Close() } catch { }
    New-Object PSObject -Property @{ Device = $t.Device; Ssh = [bool]$ssh; On = [bool]($ssh -or $ping) }
  }
}

# ---------- Signing in ----------
$script:pw = ""
function Read-Same {
  $sec = Read-Host "One password for every device" -AsSecureString
  $script:pw = (New-Object System.Net.NetworkCredential("", $sec)).Password
  if (-not $script:pw) { Write-Host "No password typed, so each device asks for its own."; return }
  if ($script:pw -match '[^\x20-\x7E]') {
    $script:pw = ""
    Write-Host "That password has a character this cannot pass on safely, so each device asks for its own." -ForegroundColor Yellow; return
  }
  # ssh asks this little helper for the password. The file holds no password:
  # it only reads the variable that Invoke-Same sets for a moment.
  $dir = Join-Path $env:LOCALAPPDATA "Vela"
  if (-not (Test-Path -LiteralPath $dir)) { [void](New-Item -ItemType Directory -Path $dir -Force) }
  if ($env:OS -eq "Windows_NT") {
    $script:helper = Join-Path $dir "ask-password.cmd"
    Set-Content -LiteralPath $script:helper -Encoding ASCII -Value '@powershell -NoProfile -Command "[Console]::Out.Write($env:VELA_LAB_PASSWORD)" <nul'
  } else {
    $script:helper = Join-Path $dir "ask-password.sh"
    Set-Content -LiteralPath $script:helper -Encoding ASCII -Value "#!/bin/sh`nprintf %s `"`$VELA_LAB_PASSWORD`""
    & chmod 700 $script:helper
  }
}
# Runs one command with the shared password and gives back its code and output.
function Invoke-Same($target, $port, $remote, $forSudo) {
  $o = @("-p", $port, "-o", "ConnectTimeout=10", "-o", "StrictHostKeyChecking=yes", "-o", "NumberOfPasswordPrompts=1",
    "-o", "PubkeyAuthentication=no", $target, $remote)
  try {
    $env:VELA_LAB_PASSWORD = $script:pw; $env:SSH_ASKPASS = $script:helper; $env:SSH_ASKPASS_REQUIRE = "force"
    if ($forSudo) { $out = @($script:pw | & ssh $o 2>&1 | ForEach-Object { "$_".Trim() }) }
    else { $out = @(& ssh $o 2>&1 | ForEach-Object { "$_".Trim() }) }
    $code = $LASTEXITCODE
  } finally {
    Remove-Item Env:VELA_LAB_PASSWORD, Env:SSH_ASKPASS, Env:SSH_ASKPASS_REQUIRE -ErrorAction SilentlyContinue
  }
  # Say in plain words why ssh stopped. 47: never offer a password to it.
  $why = "The shared password did not work here. Type this device's own:"
  if ($code -eq 255 -and "$out" -match "IDENTIFICATION HAS CHANGED") { $code = 47; $out = @(); $why = "" }
  elseif ($code -eq 255 -and "$out" -match "host key is known") { $out = @(); $why = "First sign-in to it from this PC, so type its password this time:" }
  New-Object PSObject -Property @{ Code = $code; Out = $out; Why = $why }
}
# Runs $work on a computer, after the checks that protect it. Leaves the exit
# code in $script:code: 42 wrong name, 43 busy, 44 sudo refused, 255 no sign-in
# or cut off. Never catch what this prints: the password questions are in it.
function Invoke-Computer($d, $work) {
  # No double quotes in here: Windows PowerShell 5.1 loses them on the way to ssh.
  # [v]ela keeps the search from finding this very line.
  $guard = 'hostname -s | grep -qix ' + $d.Name + ' || exit 42; ' +
    'pgrep -f ''[v]ela-(setup|backup|restore)|[a]pt-get|[d]pkg '' >/dev/null && exit 43; '
  $target = "$Account@$($d.Address)"
  if ($script:pw) {
    $r = Invoke-Same $target $d.Port ('echo vela-signed-in; ' + $guard +
      'tr -d ''\r'' | sudo -S -p '''' -v 2>/dev/null || exit 44; ' + $work.Replace('sudo ', 'sudo -n ')) $true
    $r.Out | Where-Object { $_ -and $_ -ne "vela-signed-in" } | ForEach-Object { Write-Host $_ }
    $script:code = $r.Code
    if ($r.Out -contains "vela-signed-in" -and $r.Code -ne 44 -or $r.Code -eq 47) { return }
    Write-Host $r.Why -ForegroundColor Yellow
  }
  foreach ($try in 1, 2) {
    $start = Get-Date
    & ssh -t -p $d.Port -o ConnectTimeout=10 $target ($guard + 'sudo -v || exit 44; ' + $work)
    $script:code = $LASTEXITCODE
    # A computer hangs up when its password question waits 2 minutes.
    if ($try -eq 2 -or $script:code -ne 255 -or ((Get-Date) - $start).TotalSeconds -lt 100) { return }
    if (-not @(Look @($d) 1500)[0].Ssh) { return }
    Write-Host "Its password question waited too long, so it hung up. Once more:" -ForegroundColor Yellow
  }
}
$newKey = "Its ssh key has changed, so no password was sent. Normal after a rebuild: run ssh-keygen -R"

if ($Check) {
  Write-Host "Looking for lab devices..."
  $seen = @(Look $all 2500 | Where-Object { $_.On -or $known -contains $_.Device.Name })
  if (-not @($seen | Where-Object { $_.On }).Count) {
    Write-Host "NOT READY  No lab device answers. Is this PC's lab cable in, and is the router on?" -ForegroundColor Red
    exit 1
  }
  if ($List) {
    $seen | ForEach-Object { Write-Host ("  {0,-14} {1,-13} {2}" -f $_.Device.Name, $_.Device.Address, $(if ($_.On) { "on" } else { "no answer" })) }
    exit 0
  }
  if ($Same) { Read-Same }
  if (-not $script:pw) {
    Write-Host "Each computer asks for its password twice, and MikroTik gear once, for admin."
    if (-not $Same) { Write-Host "To type one password once: lab-check -Same" }
  }
  $sum = @()
  foreach ($f in $seen) {
    $d = $f.Device; $ok = $false
    if (-not $f.On) { $sum += ,@($d, $false, "NO ANSWER  Is it on, and is its lab cable in?"); continue }
    Write-Host ""
    Write-Host "== $($d.Name) ($($d.Address))" -ForegroundColor Cyan
    if (-not $f.Ssh) {
      $say = "NOT CHECKED  It is on, but ssh does not answer. If it just started, wait 1 minute."
    } elseif ($d.Rsc) {
      # RouterOS shows no second password question, so its answer can be read here.
      $target = "admin@$($d.Address)"; $read = "/import file-name=$($d.Rsc)"; $code = 255
      if ($script:pw) {
        $r = Invoke-Same $target $d.Port $read $false
        $out = $r.Out; $code = $r.Code
        if ($code -eq 255) { Write-Host $r.Why -ForegroundColor Yellow }
      }
      if ($code -eq 255) {
        $out = @(& ssh -p $d.Port -o ConnectTimeout=10 $target $read | ForEach-Object { "$_".Trim() })
        $code = $LASTEXITCODE
      }
      $end = @($out | Where-Object { $_ -match '^(NOT )?READY:' }) | Select-Object -Last 1
      $out | Where-Object { $_ -match '^(FAIL|WARN)' } | ForEach-Object { Write-Host $_ -ForegroundColor Yellow }
      if ($end) { Write-Host $end }
      if ($end -and $end -notmatch "READY: $([regex]::Escape($d.Name)) |^NOT") { $say = "NOT CHECKED  The device at this address calls itself something else." }
      elseif ($end -match '^READY:') { $ok = $true; $say = "READY" }
      elseif ($end) { $say = "NOT READY  See its FAIL lines above." }
      elseif ($code -eq 47) { $say = "NOT CHECKED  $newKey $($d.Address)" }
      elseif ($code -eq 255) { $say = "NOT CHECKED  The sign-in did not work." }
      elseif (@($out | Where-Object { $_ -match '^(PASS|FAIL|WARN) ' }).Count) {
        Write-Host $out[-1]; $say = "NOT READY  Its check stopped early. Run its setup script again."
      }
      else { $out | ForEach-Object { Write-Host $_ }; $say = "NOT CHECKED  Is $($d.Rsc) still on it? Its build guide shows how to upload it." }
    } else {
      # Filtered over there, not here: the password question has to reach the screen.
      $work = 'sudo test -x /usr/local/bin/vela-check || exit 45; ' +
        'echo Checking, up to 2 minutes...; set -o pipefail; ' +
        'sudo /usr/local/bin/vela-check | sed -n ''/^FAIL/p;/^WARN/p;/READY:/p'' || exit 46'
      Invoke-Computer $d $work
      $ok = $code -eq 0
      $say = switch ($code) {
        0 { "READY" }
        42 { "NOT CHECKED  The computer at this address is not $($d.Name)." }
        43 { "NOT CHECKED  It is busy with an update, a backup or a restore." }
        44 { "NOT CHECKED  It did not accept the second password." }
        45 { "NOT CHECKED  vela-check is not on it. Run its build guide's setup step again." }
        47 { "NOT CHECKED  $newKey $($d.Address)" }
        46 { "NOT READY  See its FAIL lines above." }
        default { "NOT CHECKED  The sign-in did not work, or the connection dropped." }
      }
    }
    if ($say -match '^(NOT )?READY') { $known += $d.Name }
    $sum += ,@($d, $ok, $say)
  }
  if ($known.Count) { Save-Known $known }
  Write-Host ""
  Write-Host "Summary" -ForegroundColor Cyan
  foreach ($x in $sum) { Write-Host ("  {0,-14} {1}" -f $x[0].Name, $x[2]) -ForegroundColor $(if ($x[1]) { "Green" } else { "Yellow" }) }
  $bad = @($sum | Where-Object { -not $_[1] }).Count
  Write-Host ""
  if ($bad) { Write-Host "NOT READY  $bad of $($sum.Count) need attention." -ForegroundColor Yellow }
  else { Write-Host "READY  All $($sum.Count) devices passed." -ForegroundColor Green }
  exit $bad
}

Write-Host "Looking for lab computers..."
$found = @(Look $all 2500 | Where-Object { $_.On })
if (-not $found.Count) {
  Write-Host "No lab computer answers. They are off, or this PC's lab cable is out." -ForegroundColor Yellow
  exit 0
}
Write-Host ""
Write-Host "On now, in the order they turn off:" -ForegroundColor Cyan
$found | ForEach-Object { Write-Host ("  {0,-14} {1}" -f $_.Device.Name, $_.Device.Address) }
if ($want.Count -eq 0) { Write-Host "Any other lab computer is off or not plugged in, and is skipped." }
if ($List) { exit 0 }

Write-Host ""
if ($Same) { Read-Same }
if ($script:pw) { Write-Host "Signing in as $Account with that password." }
else {
  Write-Host "Signing in as $Account. Each one asks for its password twice, and stays on until you type it."
  if (-not $Same) { Write-Host "To type one password once: lab-off -Same" }
}
Write-Host "To stop here, press Ctrl+C."

$left = @()
foreach ($f in $found) {
  $d = $f.Device
  Write-Host ""
  Write-Host "== $($d.Name) ($($d.Address))" -ForegroundColor Cyan
  if ($d.Role -eq "vela-01" -and $left.Count) {
    Write-Host "LEFT ON  vela-01 goes last, and $($left -join ', ') is still on." -ForegroundColor Yellow
    $left += $d.Name; continue
  }
  if (-not $f.Ssh) {
    Write-Host "LEFT ON  It is on, but ssh does not answer. If it just started, wait 1 minute and run this again." -ForegroundColor Yellow
    $left += $d.Name; continue
  }
  Invoke-Computer $d 'sudo systemctl poweroff || exit 44'
  $why = switch ($code) {
    42 { "The computer at this address is not $($d.Name). It was not touched." }
    43 { "It is busy with an update, a backup or a restore. Let it finish, then run this again." }
    44 { "It did not accept the password for turning off." }
    47 { "$newKey $($d.Address)" }
    default { "" }
  }
  if (-not $why) {
    # 255 is either a failed sign-in or ssh cut off by the shutdown: only a
    # computer that stops answering counts as off.
    $end = (Get-Date).AddSeconds($(if ($code -eq 0) { 150 } else { 12 }))
    $quiet = 0
    Write-Host "Waiting for it to go off..."
    while ((Get-Date) -lt $end -and $quiet -lt 3) {
      $now = @(Look @($d) 1000)[0]
      if ($now.On) { $quiet = 0 } else { $quiet++ }
      # Shutting down closes ssh first: once that is seen, give it the full time.
      if ($code -ne 0 -and -not $now.Ssh) { $code = 0; $end = (Get-Date).AddSeconds(150) }
    }
    if ($quiet -lt 3) {
      if ($code -eq 0) { $why = "It was told to turn off but still answers. Listen for its fan." }
      else { $why = "The sign-in did not work. Read the ssh message above." }
    }
  }
  if ($why) { Write-Host "LEFT ON  $why" -ForegroundColor Yellow; $left += $d.Name; continue }
  Write-Host "OFF      It no longer answers." -ForegroundColor Green
  # The network stops a little before the computer does, and many mini PCs
  # have no clear power light, so give it time instead of asking about one.
  Write-Host "Giving it 30 seconds to finish..."
  Start-Sleep -Seconds 30
}

Write-Host ""
if ($left.Count) {
  Write-Host "NOT DONE  Still on: $($left -join ', '). Don't pull any plug yet. Fix it, then run this again." -ForegroundColor Yellow
  exit $left.Count
}
Write-Host "DONE  Every lab computer in the list is off." -ForegroundColor Green
if (-not $want.Count) {
  Write-Host "Check each one: the fan is quiet and the drive light has stopped blinking."
  Write-Host "A network port can stay lit on a computer that is off. That is normal."
  Write-Host "Now:"
  Write-Host "  1. Unplug the power of the switch (${prefix}sw-01), then the router (${prefix}rsw-01)."
  Write-Host "  2. Leave the lab cables where they are."
  Write-Host "  3. Shut this PC down from the Start menu."
  Write-Host "Next time, start in the reverse order: router, switch, vela-01, then the rest."
}
exit 0
