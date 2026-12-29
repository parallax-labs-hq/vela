# make-offline-bundle.ps1: build the USB bundle at home on Windows.
# Needs: Docker Desktop running (it can build Pi images through emulation)
# and internet. Run in PowerShell from your clone:
#
#   cd C:\Users\tuttl\dev\vela
#   powershell -ExecutionPolicy Bypass -File scripts\make-offline-bundle.ps1 -Out E:\vela-bundle
#
# (E: is your USB drive. Format it exFAT, not FAT32: the image files are big.)
# The bundle holds Docker for the Pi and for arx, the Vela images, ET Open
# rules and a copy of this repo. See scripts/make-offline-bundle.sh for the list.
param(
  [Parameter(Mandatory = $true)][string]$Out,
  [string]$DockerVersion = "29.10.2",
  [string]$ComposeUrlBase = "https://github.com/docker/compose/releases/latest/download"
)
$ErrorActionPreference = "Stop"
$Repo = Split-Path -Parent $PSScriptRoot
foreach ($d in "docker", "images", "rules", "vela") { New-Item -ItemType Directory -Force -Path (Join-Path $Out $d) | Out-Null }
$Out = (Resolve-Path $Out).Path
function Say($m) { Write-Host "`n== $m" -ForegroundColor Cyan }
function Run { & $args[0] $args[1..($args.Count - 1)]; if ($LASTEXITCODE -ne 0) { throw "Failed: $($args -join ' ')" } }

Say "1/5 Docker static binaries $DockerVersion and Compose"
foreach ($a in "aarch64", "x86_64") {
  $f = Join-Path $Out "docker\docker-$DockerVersion-$a.tgz"
  if (-not (Test-Path $f)) { Run curl.exe -fL -o $f "https://download.docker.com/linux/static/stable/$a/docker-$DockerVersion.tgz" }
  $c = Join-Path $Out "docker\docker-compose-linux-$a"
  if (-not (Test-Path $c)) { Run curl.exe -fL -o $c "$ComposeUrlBase/docker-compose-linux-$a" }
}

Say "2/5 ET Open rules (suricata-update inside the Suricata image)"
Run docker pull jasonish/suricata:8.0
Run docker run --rm -v "$(Join-Path $Out 'rules'):/out" --entrypoint suricata-update jasonish/suricata:8.0 --no-test --no-reload -o /out
Get-ChildItem (Join-Path $Out "rules")

Say "3/5 Sensor images for the Pi (linux/arm64). The first build takes a while."
Push-Location $Repo
try {
  Run docker buildx build --platform linux/arm64 -t vela-store:0.1 -f detego/store/Dockerfile --load .
  Run docker buildx build --platform linux/arm64 -t vela-replay:0.1 --load detego/replay
  Run docker pull --platform linux/arm64 jasonish/suricata:8.0
  Run docker pull --platform linux/arm64 timberio/vector:0.54.0-debian
  $st = Join-Path $Out "images\vela-sensor-arm64.tar"
  & docker save --platform linux/arm64 -o $st vela-store:0.1 vela-replay:0.1 jasonish/suricata:8.0 timberio/vector:0.54.0-debian
  if ($LASTEXITCODE -ne 0) { Run docker save -o $st vela-store:0.1 vela-replay:0.1 jasonish/suricata:8.0 timberio/vector:0.54.0-debian }

  Say "4/5 Server image for arx (linux/amd64)"
  Run docker buildx build --platform linux/amd64 -t vela-store:0.1 -f detego/store/Dockerfile --load .
  Run docker save -o (Join-Path $Out "images\vela-server-amd64.tar") vela-store:0.1

  # The RED sandbox (ADR 0006): its two images, for sensors on a Pi or a PC.
  foreach ($a in "arm64", "amd64") {
    Run docker buildx build --platform "linux/$a" -t vela-target:0.2 --load sandbox/target
    Run docker buildx build --platform "linux/$a" -t vela-attacker:0.2 --load sandbox/attacker
    Run docker save -o (Join-Path $Out "images\vela-sandbox-$a.tar") vela-target:0.2 vela-attacker:0.2
  }
} finally { Pop-Location }

Say "5/5 Repo copy and checksums"
$dest = Join-Path $Out "vela"
robocopy $Repo $dest /MIR /XD .git /NFL /NDL /NJH /NJS | Out-Null
if ($LASTEXITCODE -ge 8) { throw "robocopy failed" }
$sums = Get-ChildItem -Recurse -File (Join-Path $Out "docker"), (Join-Path $Out "images"), (Join-Path $Out "rules") |
  ForEach-Object { "{0}  {1}" -f (Get-FileHash $_.FullName -Algorithm SHA256).Hash.ToLower(), ($_.FullName.Substring($Out.Length + 1) -replace '\\', '/') }
# Unix line endings so sha256sum -c works on the Pi
[IO.File]::WriteAllText((Join-Path $Out "SHA256SUMS"), (($sums -join "`n") + "`n"))
Write-Host "`nBundle ready in $Out"
Write-Host "On the Pi:  sudo bash /media/<you>/<usb>/vela-bundle/vela/scripts/vela-install.sh --role sensor --name sen-N1 --bundle /media/<you>/<usb>/vela-bundle"
