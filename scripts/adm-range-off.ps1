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
#
# Each computer asks for its password twice: once to sign in, once to turn it
# off. This script never sees, keeps or sends a password itself.
#
# A computer that is off or missing is skipped. A computer whose name is not
# the one that belongs to its address, or that is in the middle of a Vela
# setup, backup or restore, is left on. If one stays on, vela-01 stays on too.
#
# Options:
#   -List      only show which lab computers are on; turns nothing off
#   -Only      just these, by role: -Only ep-10   or   -Only ep-10,vela-01
#   -Setup     make the short command lab-off for this Windows account, which
#              remembers -Name and -Account. It runs this file where it is now,
#              so a newer copy in the same place needs no new setup
#   -Account   the account on the lab computers (default: the local account
#              you are signed in to this PC as, or labadmin)
#   -Name      this console's name (default: this PC's name). Its lab prefix
#              is used for every computer; px- also adds 100 to the addresses
[CmdletBinding()]
param(
  [switch]$List,
  [switch]$Setup,
  [string[]]$Only = @(),
  [string]$Account = "",
  [string]$Name = ""
)
$ErrorActionPreference = "Continue"
Write-Host "adm-range-off.ps1 version 2026-12-31.3" -ForegroundColor DarkGray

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
  $cmd = Join-Path $dir "lab-off.cmd"
  $line = '@powershell -NoProfile -ExecutionPolicy Bypass -File "' + $PSCommandPath + '" -Name ' + $Name.ToLower() + ' -Account ' + $Account + ' %*'
  try {
    if (-not (Test-Path -LiteralPath $dir)) { [void](New-Item -ItemType Directory -Path $dir -Force -ErrorAction Stop) }
    Set-Content -LiteralPath $cmd -Value $line -Encoding Default -ErrorAction Stop
  } catch { Write-Host "Could not write ${cmd}: $_" -ForegroundColor Red; exit 1 }
  if (@($env:PATH -split ";" | ForEach-Object { $_.TrimEnd("\") }) -notcontains $dir) {
    Write-Host "Saved $cmd, but Windows does not look in that folder on this PC. Add it to PATH." -ForegroundColor Yellow; exit 1
  }
  Write-Host "READY  Type lab-off to turn the lab computers off, or lab-off -List to only look." -ForegroundColor Green
  Write-Host "It signs in as $Account and runs $PSCommandPath"
  exit 0
}

# Every computer role, in the order they turn off. vela-01 is always last.
$all = @()
function Add-Role($role, $last, $port) {
  $script:all += New-Object PSObject -Property @{ Role = $role; Name = "$prefix$role"; Address = "10.44.0.$($last + $add)"; Port = $port }
}
Add-Role "srv-01" 11 22
1..2 | ForEach-Object { Add-Role "sen-RT$_" (47 + $_) 22 }
1..29 | ForEach-Object { Add-Role ("ep-{0:00}" -f $_) (60 + $_) 22 }
1..9 | ForEach-Object { Add-Role ("ops-{0:00}" -f $_) (90 + $_) 22 }
1..12 | ForEach-Object { Add-Role "sen-N$_" (20 + $_) 22 }
1..2 | ForEach-Object { Add-Role "sen-S$_" (40 + $_) 22 }
# A honeypot's port 22 is the fake one that records passwords. Never use it.
1..2 | ForEach-Object { Add-Role "sen-H$_" (44 + $_) 2222 }
Add-Role "vela-01" 10 22

# "powershell -File" hands over a,b as one piece of text, so split it here.
$want = @($Only | ForEach-Object { $_ -split "," } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
foreach ($w in $want) {
  if (-not @($all | Where-Object { $_.Role -eq $w -or $_.Name -eq $w }).Count) { Write-Host "No lab computer is called $w." -ForegroundColor Red; exit 1 }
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
Write-Host "Signing in as $Account. Each one asks for its password twice, and stays on until you type it."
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
  # No double quotes in here: Windows PowerShell 5.1 loses them on the way to ssh.
  # [v]ela keeps the search from finding this very line.
  $remote = 'hostname -s | grep -qix ' + $d.Name + ' || exit 42; ' +
    'pgrep -f ''[v]ela-(setup|backup|restore)|[a]pt-get|[d]pkg '' >/dev/null && exit 43; ' +
    'sudo systemctl poweroff || exit 44'
  & ssh -t -p $d.Port -o ConnectTimeout=10 "$Account@$($d.Address)" $remote
  $code = $LASTEXITCODE
  $why = switch ($code) {
    42 { "The computer at this address is not $($d.Name). It was not touched." }
    43 { "It is busy with an update, a backup or a restore. Let it finish, then run this again." }
    44 { "It did not accept the password for turning off." }
    default { "" }
  }
  if (-not $why) {
    # 255 is either a failed sign-in or ssh cut off by the shutdown: only a
    # computer that stops answering counts as off.
    $end = (Get-Date).AddSeconds($(if ($code -eq 0) { 150 } else { 20 }))
    $quiet = 0
    Write-Host "Waiting for it to go off..."
    while ((Get-Date) -lt $end -and $quiet -lt 3) {
      $now = @(Look @($d) 1000)[0]
      if ($now.On) { $quiet = 0 } else { $quiet++ }
      # Shutting down closes ssh first: once that is seen, give it the full time.
      if ($code -ne 0 -and -not $now.Ssh) { $code = 0; $end = (Get-Date).AddSeconds(150) }
    }
    if ($quiet -lt 3) {
      if ($code -eq 0) { $why = "It was told to turn off but still answers. Look at its power light." }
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
