# vela-animus.ps1: run Vela in ANIMUS mode on this Windows computer (Lab 0C, ADR 0005).
# ANIMUS watches ONE computer from the inside with osquery. It never captures
# network traffic and never changes the machine. No Docker, no lab gear.
#
# Run in PowerShell as Administrator, from your clone of the vela repository:
#
#   cd C:\Users\<you>\dev\vela
#   powershell -ExecutionPolicy Bypass -File scripts\vela-animus.ps1 install
#   powershell -ExecutionPolicy Bypass -File scripts\vela-animus.ps1 start -Ack owner-or-consent
#   powershell -ExecutionPolicy Bypass -File scripts\vela-animus.ps1 status
#   powershell -ExecutionPolicy Bypass -File scripts\vela-animus.ps1 stop
#
# install  Installs osquery and Python with winget (official packages
#          osquery.osquery and Python.Python.3.13) if they are missing.
# start    Starts vela-store (dashboard at http://127.0.0.1:8040, this computer
#          only) and vela-host (the osquery host sensor), then opens the dashboard.
#          -Ack owner-or-consent is required: give it only on a computer you own
#          or whose owner gave written consent (docs/classroom-use.md).
# status   Shows whether both parts are running and where the data is.
# stop     Stops both parts. The baseline stays, so the next start compares
#          against it. Use "reset" to delete the data and take a new baseline.
# reset    Stops Vela and deletes ProgramData\Vela (data, baseline, logs).
#
# Data and logs live in C:\ProgramData\Vela on this computer only (hard rule 3:
# never copy them into a repository).
param(
  [Parameter(Position = 0)][ValidateSet("install", "start", "status", "stop", "reset")][string]$Action = "status",
  [string]$Ack = "",
  [string]$Name = "ep-01",
  [int]$Port = 8040,
  [int]$Interval = 60
)
$ErrorActionPreference = "Stop"
$Repo = Split-Path -Parent $PSScriptRoot
$Data = Join-Path $env:ProgramData "Vela"
$Logs = Join-Path $Data "logs"
$PidFile = Join-Path $Data "animus.pids"
$Osqueryi = Join-Path $env:ProgramFiles "osquery\osqueryi.exe"
function Say($m) { Write-Host "== $m" -ForegroundColor Cyan }
function Fail($m) { Write-Host "vela-animus: $m" -ForegroundColor Red; exit 2 }

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin -and $Action -ne "status") { Fail "open PowerShell with 'Run as administrator' and try again. osquery needs it to read services and scheduled tasks." }

function Find-Python {
  foreach ($c in @("py", "python")) {
    $cmd = Get-Command $c -ErrorAction SilentlyContinue
    if ($cmd) {
      $args0 = if ($c -eq "py") { @("-3", "-c", "import sys; print(sys.executable)") } else { @("-c", "import sys; print(sys.executable)") }
      $exe = & $cmd.Source @args0 2>$null
      if ($LASTEXITCODE -eq 0 -and $exe -and ($exe -notmatch "WindowsApps")) { return $exe.Trim() }
    }
  }
  return $null
}

function Read-Pids { if (Test-Path $PidFile) { Get-Content $PidFile | Where-Object { $_ -match "^\d+$" } | ForEach-Object { [int]$_ } } }
function Running { Read-Pids | Where-Object { Get-Process -Id $_ -ErrorAction SilentlyContinue } }
function Stop-Vela {
  foreach ($p in Running) { Stop-Process -Id $p -Force -ErrorAction SilentlyContinue }
  Remove-Item $PidFile -ErrorAction SilentlyContinue
}

switch ($Action) {
  "install" {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { Fail "winget is missing. Install 'App Installer' from the Microsoft Store, then run this again." }
    if (Test-Path $Osqueryi) { Say "osquery already installed: $Osqueryi" }
    else {
      Say "Installing osquery (winget package osquery.osquery, from https://osquery.io)"
      winget install --id osquery.osquery --exact --source winget --accept-package-agreements --accept-source-agreements
      if (-not (Test-Path $Osqueryi)) { Fail "osquery did not install. Download the MSI from https://osquery.io/downloads/official and run it, then run this again." }
    }
    $py = Find-Python
    if ($py) { Say "Python already installed: $py" }
    else {
      Say "Installing Python 3.13 (winget package Python.Python.3.13, from https://www.python.org)"
      winget install --id Python.Python.3.13 --exact --source winget --accept-package-agreements --accept-source-agreements
      Say "Close this PowerShell window, open a new one as administrator, and run: scripts\vela-animus.ps1 start -Ack owner-or-consent"
    }
    Say "Install step done."
  }
  "start" {
    if ($Ack -ne "owner-or-consent") { Fail "start needs -Ack owner-or-consent. Give it only on a computer you own, or whose owner gave written consent." }
    if (-not (Test-Path $Osqueryi)) { Fail "osquery is not installed. Run: scripts\vela-animus.ps1 install" }
    $py = Find-Python
    if (-not $py) { Fail "Python is not installed. Run: scripts\vela-animus.ps1 install" }
    if (Running) { Fail "Vela is already running. Run: scripts\vela-animus.ps1 stop" }
    New-Item -ItemType Directory -Force -Path $Data, $Logs | Out-Null
    # Settings for both programs. Set in this process only; nothing is written to the registry.
    $env:VELA_MODE = "ANIMUS"
    $env:VELA_ANIMUS_ACK = $Ack
    $env:VELA_ROLE = "station"
    $env:VELA_STATION = $Name
    $env:VELA_STORE_PORT = "$Port"
    $env:VELA_STORE_BIND = "127.0.0.1"
    $env:VELA_STORE_URL = "http://127.0.0.1:$Port/api/ingest"
    $env:VELA_DATA_DIR = $Data
    $env:VELA_UI_DIR = Join-Path $Repo "ui"
    $env:VELA_OSQUERYI = $Osqueryi
    $env:VELA_HOST_INTERVAL = "$Interval"
    $env:PYTHONUNBUFFERED = "1"
    Say "Starting vela-store (dashboard, this computer only)"
    $store = Start-Process -FilePath $py -ArgumentList "`"$(Join-Path $Repo 'detego\store\vela_store.py')`"" -WindowStyle Hidden -PassThru `
      -RedirectStandardOutput (Join-Path $Logs "vela-store.out.txt") -RedirectStandardError (Join-Path $Logs "vela-store.err.txt")
    Start-Sleep -Seconds 3
    Say "Checking osquery"
    & $py (Join-Path $Repo "detego\host\vela_host.py") --check
    if ($LASTEXITCODE -ne 0) { Stop-Process -Id $store.Id -Force; Fail "the host sensor check failed (see the message above)." }
    Say "Starting vela-host (osquery questions every $Interval seconds)"
    $hostp = Start-Process -FilePath $py -ArgumentList "`"$(Join-Path $Repo 'detego\host\vela_host.py')`"" -WindowStyle Hidden -PassThru `
      -RedirectStandardOutput (Join-Path $Logs "vela-host.out.txt") -RedirectStandardError (Join-Path $Logs "vela-host.err.txt")
    Set-Content -Path $PidFile -Value @($store.Id, $hostp.Id)
    Say "Vela ANIMUS is running as $Name. Dashboard: http://127.0.0.1:$Port/#machine"
    Start-Process "http://127.0.0.1:$Port/#machine"
  }
  "status" {
    $r = @(Running)
    if ($r.Count -eq 2) { Say "Running (process ids $($r -join ', ')). Dashboard: http://127.0.0.1:$Port/#machine" }
    elseif ($r.Count -eq 1) { Say "Only one part is running (process id $($r[0])). Run stop, then start." }
    else { Say "Not running." }
    Say "osquery: $(if (Test-Path $Osqueryi) { $Osqueryi } else { 'not installed' })"
    Say "Data and logs: $Data"
  }
  "stop" { Stop-Vela; Say "Stopped. The baseline is kept in $Data\host." }
  "reset" { Stop-Vela; if (Test-Path $Data) { Remove-Item -Recurse -Force $Data }; Say "Stopped and deleted $Data. The next start takes a new baseline." }
}
