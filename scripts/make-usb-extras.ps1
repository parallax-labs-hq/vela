# make-usb-extras.ps1
# Fills the EXTRAS partition of an offline Debian 13 install USB with the
# packages the Debian DVD does not carry, so a new Debian box needs no
# network at all. Run it on a Windows PC that has internet.
#
#   docker\    Docker Engine for Debian 13 (trixie), amd64, from download.docker.com
#   firmware\  every firmware package in Debian 13's non-free-firmware section,
#              plus bluez-firmware, from deb.debian.org (newest point release)
#   SHA256SUMS checksums of every file, checked on Linux with sha256sum -c
#
# Every file is checked against the SHA256 that the official package index
# lists for it before it is kept. Downloads that are already present and
# correct are skipped, so the script is safe to run again to refresh.
#
# Usage (PowerShell, from your copy of the vela repository):
#   powershell -ExecutionPolicy Bypass -File scripts\make-usb-extras.ps1 -Out E:\
param(
  [Parameter(Mandatory = $true)][string]$Out,
  [string]$Suite = "trixie",
  [string]$Arch = "amd64",
  [string]$DebianMirror = "https://deb.debian.org/debian",
  [string]$DockerRepo = "https://download.docker.com/linux/debian"
)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

$DockerPackages = @("containerd.io", "docker-ce", "docker-ce-cli", "docker-buildx-plugin", "docker-compose-plugin")
# Firmware we leave out: NVIDIA data-center (Tesla) GSP firmware, which
# conflicts between driver series and is never needed for USB devices.
$FirmwareSkip = "tesla|gsp"

function Say($m) { Write-Host "==> $m" -ForegroundColor Cyan }

function Fetch($url, $file) {
  & curl.exe -fsSL --retry 3 -o $file $url
  if ($LASTEXITCODE -ne 0) { throw "Download failed: $url" }
}

function Sha256($file) { (Get-FileHash -Algorithm SHA256 -LiteralPath $file).Hash.ToLower() }

# Parse a Debian Packages index into a list of hashtables (one per stanza).
function Parse-Packages([string]$text) {
  $list = @()
  foreach ($block in ($text -replace "`r", "") -split "`n`n") {
    if (-not $block.Trim()) { continue }
    $h = @{}
    foreach ($line in $block -split "`n") {
      if ($line -match '^([A-Za-z0-9-]+):\s*(.*)$') { $h[$Matches[1]] = $Matches[2] }
    }
    if ($h.Package) { $list += $h }
  }
  return $list
}

# dpkg version comparison (epoch:upstream-revision, with ~ sorting first).
function Order([char]$c) {
  if ($c -eq '~') { return -1 }
  if ([char]::IsDigit($c)) { return 0 }
  if ([char]::IsLetter($c)) { return [int]$c }
  return [int]$c + 256
}
function Cmp-Part([string]$a, [string]$b) {
  $i = 0; $j = 0
  while ($i -lt $a.Length -or $j -lt $b.Length) {
    $diff = 0
    while (($i -lt $a.Length -and -not [char]::IsDigit($a[$i])) -or ($j -lt $b.Length -and -not [char]::IsDigit($b[$j]))) {
      $ac = if ($i -lt $a.Length) { Order $a[$i] } else { 0 }
      $bc = if ($j -lt $b.Length) { Order $b[$j] } else { 0 }
      if ($ac -ne $bc) { return $ac - $bc }
      $i++; $j++
    }
    while ($i -lt $a.Length -and $a[$i] -eq '0') { $i++ }
    while ($j -lt $b.Length -and $b[$j] -eq '0') { $j++ }
    while ($i -lt $a.Length -and [char]::IsDigit($a[$i]) -and $j -lt $b.Length -and [char]::IsDigit($b[$j])) {
      if ($diff -eq 0) { $diff = [int]$a[$i] - [int]$b[$j] }
      $i++; $j++
    }
    if ($i -lt $a.Length -and [char]::IsDigit($a[$i])) { return 1 }
    if ($j -lt $b.Length -and [char]::IsDigit($b[$j])) { return -1 }
    if ($diff -ne 0) { return $diff }
  }
  return 0
}
function Split-Version([string]$v) {
  $epoch = 0
  if ($v -match '^(\d+):(.*)$') { $epoch = [int]$Matches[1]; $v = $Matches[2] }
  $rev = ""
  $k = $v.LastIndexOf('-')
  if ($k -ge 0) { $rev = $v.Substring($k + 1); $v = $v.Substring(0, $k) }
  return @($epoch, $v, $rev)
}
function Compare-DebVersion([string]$a, [string]$b) {
  $x = Split-Version $a; $y = Split-Version $b
  if ($x[0] -ne $y[0]) { return $x[0] - $y[0] }
  $r = Cmp-Part $x[1] $y[1]
  if ($r -ne 0) { return $r }
  return Cmp-Part $x[2] $y[2]
}

# Download one package listed in an index, check its SHA256, keep it in $dir.
function Get-Deb($base, $pkg, $dir) {
  $name = Split-Path -Leaf $pkg.Filename
  $dest = Join-Path $dir $name
  $want = $pkg.SHA256.ToLower()
  if ((Test-Path -LiteralPath $dest) -and ((Sha256 $dest) -eq $want)) {
    Write-Host "    ok (already here) $name"; return
  }
  Fetch "$base/$($pkg.Filename)" $dest
  if ((Sha256 $dest) -ne $want) { Remove-Item -LiteralPath $dest; throw "SHA256 mismatch: $name" }
  Write-Host "    ok $name"
}

if (-not (Test-Path -LiteralPath $Out)) { throw "Output folder not found: $Out" }
$dockerDir = Join-Path $Out "docker"
$fwDir = Join-Path $Out "firmware"
New-Item -ItemType Directory -Force -Path $dockerDir, $fwDir | Out-Null
$tmp = Join-Path ([IO.Path]::GetTempPath()) ("usb-extras-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $tmp | Out-Null

try {
  # ---- 1. Docker Engine ------------------------------------------------------
  Say "1/3 Docker Engine for Debian $Suite ($Arch)"
  $idx = Join-Path $tmp "docker-Packages"
  Fetch "$DockerRepo/dists/$Suite/stable/binary-$Arch/Packages" $idx
  $all = Parse-Packages (Get-Content -Raw -LiteralPath $idx)
  $keep = @()
  foreach ($n in $DockerPackages) {
    $best = $null
    foreach ($p in ($all | Where-Object { $_.Package -eq $n })) {
      if ($null -eq $best -or (Compare-DebVersion $p.Version $best.Version) -gt 0) { $best = $p }
    }
    if ($null -eq $best) { throw "Docker package not found in index: $n" }
    Write-Host "    $n $($best.Version)"
    Get-Deb $DockerRepo $best $dockerDir
    $keep += (Split-Path -Leaf $best.Filename)
  }
  # Remove older Docker downloads so apt never sees two versions.
  Get-ChildItem -LiteralPath $dockerDir -Filter *.deb | Where-Object { $keep -notcontains $_.Name } | Remove-Item

  # ---- 2. Firmware -----------------------------------------------------------
  Say "2/3 Debian $Suite non-free firmware (every package)"
  $rel = Join-Path $tmp "InRelease"
  Fetch "$DebianMirror/dists/$Suite/InRelease" $rel
  $gz = Join-Path $tmp "Packages.gz"
  $comp = "non-free-firmware/binary-$Arch/Packages.gz"
  Fetch "$DebianMirror/dists/$Suite/$comp" $gz
  # The index must match the hash in the release file.
  $relText = Get-Content -Raw -LiteralPath $rel
  $sec = $relText.Substring($relText.IndexOf("SHA256:"))
  $m = [regex]::Match($sec, "(?m)^\s*([0-9a-f]{64})\s+\d+\s+" + [regex]::Escape($comp) + "\s*$")
  if (-not $m.Success) { throw "Release file does not list $comp" }
  if ((Sha256 $gz) -ne $m.Groups[1].Value) { throw "SHA256 mismatch: $comp" }
  $fs = [IO.File]::OpenRead($gz)
  $zs = New-Object IO.Compression.GZipStream($fs, [IO.Compression.CompressionMode]::Decompress)
  $text = (New-Object IO.StreamReader($zs)).ReadToEnd()
  $zs.Close(); $fs.Close()
  $fw = Parse-Packages $text | Where-Object {
    ($_.Package -like "firmware-*" -or $_.Package -eq "bluez-firmware") -and $_.Package -notmatch $FirmwareSkip
  } | Sort-Object { $_.Package }
  $keep = @()
  foreach ($p in $fw) {
    Get-Deb $DebianMirror $p $fwDir
    $keep += (Split-Path -Leaf $p.Filename)
  }
  Get-ChildItem -LiteralPath $fwDir -Filter *.deb | Where-Object { $keep -notcontains $_.Name } | Remove-Item
  Write-Host "    $($keep.Count) firmware packages"

  # ---- 3. Checksums ----------------------------------------------------------
  Say "3/3 SHA256SUMS"
  $lines = foreach ($d in "docker", "firmware") {
    Get-ChildItem -LiteralPath (Join-Path $Out $d) -Filter *.deb | Sort-Object Name | ForEach-Object {
      "{0}  {1}/{2}" -f (Sha256 $_.FullName), $d, $_.Name
    }
  }
  # Unix line endings and no BOM, so sha256sum -c reads it on Debian.
  [IO.File]::WriteAllText((Join-Path $Out "SHA256SUMS"), (($lines -join "`n") + "`n"))
  $mb = [math]::Round(((Get-ChildItem -Recurse -File -LiteralPath $dockerDir, $fwDir | Measure-Object Length -Sum).Sum) / 1MB)
  Say "Done: $($lines.Count) packages, $mb MB, in $Out"
}
finally {
  Remove-Item -Recurse -Force -LiteralPath $tmp -ErrorAction SilentlyContinue
}
