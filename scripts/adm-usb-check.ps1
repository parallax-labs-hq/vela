# adm-usb-check.ps1
# Checks the admin console's backup and extras USB drive. Read-only: it
# changes nothing. Guide: docs/setup/provision-adm-01.md, section
# "The admin console's backup and extras USB".
#
# Run it from the drive itself (it checks the drive it sits on), or name the
# drive or folder:
#   powershell -ExecutionPolicy Bypass -File .\adm-usb-check.ps1
#   powershell -ExecutionPolicy Bypass -File .\adm-usb-check.ps1 -Path E:\
#
# Options:
#   -Path      drive or folder to check (default: the drive holding this script)
#   -Hash      also check the Debian DVD against its SHA256SUMS (about a minute)
#
# Each line reads PASS, WARN (works, but look at it) or FAIL (fix it):
#   FAIL  a required file is missing, or an installer that needs internet
#         to install (a small "online" installer) is the only copy
#   WARN  a recommended file is missing, a duplicate, a file the lab never
#         uses, or a file that looks like a plain-text password
# The last line is READY or NOT READY. The exit code is the number of FAILs.
[CmdletBinding()]
param(
  [string]$Path = "",
  [switch]$Hash
)
$ErrorActionPreference = "Continue"
# Version: change it in adm-setup.ps1, adm-check.ps1 and adm-usb-check.ps1
# together on every change (tests/test_ps1_ascii.py checks they match).
$VelaVersion = "2026-12-22.4"
Write-Host "adm-usb-check.ps1 version $VelaVersion" -ForegroundColor DarkGray
if (-not $Path) {
  $here = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
  $Path = [System.IO.Path]::GetPathRoot($here)
}
if (-not (Test-Path -LiteralPath $Path -PathType Container)) { Write-Host "No folder or drive at '$Path'." -ForegroundColor Red; exit 1 }
$Path = (Resolve-Path -LiteralPath $Path).Path

$script:fails = 0
$script:warns = 0
function Pass($t) { Write-Host "PASS  $t" -ForegroundColor Green }
function Warn($t) { $script:warns++; Write-Host "WARN  $t" -ForegroundColor Yellow }
function Fail($t) { $script:fails++; Write-Host "FAIL  $t" -ForegroundColor Red }
function Section($t) { Write-Host ""; Write-Host "== $t" -ForegroundColor Cyan }

Write-Host "Checking the admin USB at $Path" -ForegroundColor Cyan
$all = @(Get-ChildItem -LiteralPath $Path -Recurse -File -Force -ErrorAction SilentlyContinue |
  Where-Object { $_.FullName -notmatch '[\\/](\$RECYCLE\.BIN|System Volume Information)[\\/]' })
Write-Host "$($all.Count) files found."

# Files whose name matches any of the wildcard patterns (case-insensitive).
function Find([string[]]$patterns) {
  @($all | Where-Object { $n = $_.Name; @($patterns | Where-Object { $n -like $_ }).Count -gt 0 })
}
function Size($f) { "{0:N1} MB" -f ($f.Length / 1MB) }
function Show($files) { ($files | Select-Object -First 3 | ForEach-Object { $_.Name }) -join ", " }

# Required ($true) items FAIL when missing; recommended ones WARN.
# Online = small installers that download the real program during setup.
function Item($label, [string[]]$patterns, [bool]$required, $link, [string[]]$online = @(), $onlineFix = "") {
  $hit = Find $patterns
  $stub = if ($online.Count) { Find $online } else { @() }
  if ($hit.Count) { Pass "$label ($(Show $hit))" }
  elseif ($stub.Count) { Fail "$label is only an online installer ($(Show $stub)): it needs internet to install. $onlineFix" }
  elseif ($required) { Fail "$label missing. Download: $link" }
  else { Warn "$label missing (recommended). Download: $link" }
  if ($hit.Count -and $stub.Count) { Warn "Online installer $(Show $stub) can go: the offline one is here" }
}

Section "Console apps"
Item "Brave standalone installer" @("BraveBrowserStandaloneSetup*.exe", "BraveBrowserStandaloneSilentSetup*.exe") $true `
  "https://github.com/brave/brave-browser/releases" @("BraveBrowserSetup*.exe") "Get BraveBrowserStandaloneSetup.exe from https://github.com/brave/brave-browser/releases"
Item "WinBox" @("WinBox*.zip", "winbox*.exe") $true "https://mikrotik.com/download/winbox"
Item "Wireshark" @("Wireshark-*.exe", "Wireshark-*.msi") $true "https://www.wireshark.org/download.html"
Item "PuTTY" @("putty*.msi", "putty*.exe") $true "https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html"
Item "7-Zip" @("7z*.exe", "7z*.msi") $true "https://www.7-zip.org"
Item "Git for Windows" @("Git-*.exe") $true "https://git-scm.com/download/win"
$editors = Find @("VSCode*Setup*.exe", "npp.*.exe", "geany*.exe")
if ($editors.Count) { Pass "Text editors ($(Show $editors))" } else { Fail "No text editor installer (VS Code, Notepad++ or Geany). Download: https://code.visualstudio.com" }
Item "Python full installer" @("python-3*.exe") $false "https://www.python.org/downloads/windows/" `
  @("python-manager*.msi", "python-manager*.exe") "The Python install manager downloads Python when it runs. Get the full 64-bit installer from https://www.python.org/downloads/windows/"
Item "GIMP" @("gimp-*.exe") $false "https://www.gimp.org/downloads/"
Item "Inkscape" @("inkscape-*.msi", "inkscape-*.exe") $false "https://inkscape.org/release/"
Item "nmap" @("nmap-*setup.exe") $false "https://nmap.org/download"
Item "iperf3 for Windows" @("iperf3*.zip", "iperf3*.exe", "iperf-3*.zip") $false "https://iperf.fr/iperf-download.php"
Item "Geany color schemes (Vela Dark, Vela Light)" @("vela-dark.conf", "vela-light.conf") $false "vela repo docs/brand/geany"

Section "Windows"
Item "Microsoft Defender offline definitions" @("mpam-fe*.exe") $false "https://www.microsoft.com/wdsi/defenderupdates"
Item "PC maker's driver tool (Dell Command | Update)" @("Dell-Command-Update*.exe", "*Dell*Command*Update*.exe") $false "https://www.dell.com/support/kbdoc/000177325/dell-command-update"

Section "MikroTik"
$arm = Find @("routeros-*-arm64.npk")
# hEX S: the 2025 model (E60iUGS) takes arm, the earlier one (RB760iGS) mmips
$mm = Find @("routeros-*-mmips.npk", "routeros-*-arm.npk")
$qcom = Find @("wifi-qcom-*-arm64.npk")
if ($arm.Count) { Pass "RouterOS arm64 for RB5009 and cAP ax ($(Show $arm))" } else { Fail "RouterOS arm64 Main package missing. Download: https://mikrotik.com/download" }
if ($mm.Count) { Pass "RouterOS for hEX S ($(Show $mm)). E60iUGS on the sticker takes arm, RB760iGS takes mmips" } else { Fail "RouterOS Main package for hEX S missing: arm if the sticker says E60iUGS, mmips if it says RB760iGS. Download: https://mikrotik.com/download" }
if ($qcom.Count) { Pass "wifi-qcom for cAP ax ($(Show $qcom))" } else { Fail "wifi-qcom arm64 package missing (in the arm64 Extra packages zip). Download: https://mikrotik.com/download" }
function Ver($f, $prefix) { if ($f.Name -match ("^" + [regex]::Escape($prefix) + "-(\d+(\.\d+)+)-")) { $Matches[1] } }
$vers = @(@($arm | ForEach-Object { Ver $_ "routeros" }) + @($mm | ForEach-Object { Ver $_ "routeros" }) + @($qcom | ForEach-Object { Ver $_ "wifi-qcom" }) | Where-Object { $_ } | Sort-Object -Unique)
if ($vers.Count -gt 1) { Fail "RouterOS packages are different versions ($($vers -join ', ')). Keep one version: wifi-qcom must match RouterOS exactly" }
elseif ($vers.Count -eq 1) { Pass "All RouterOS packages are version $($vers[0])" }
Item "SwOS for CSS106" @("swos-css106-*.bin") $true "https://mikrotik.com/download"
Item "Netinstall for Windows" @("netinstall*.zip", "netinstall*.exe") $true "https://mikrotik.com/download"
$old = Find @("wireless-*.npk")
if ($old.Count) { Warn "$(Show $old) is the old Wi-Fi driver. The cAP ax uses wifi-qcom; never install both. Delete it" }
$chr = Find @("mikrotik-*.iso", "chr-*.iso")
if ($chr.Count) { Warn "$(Show $chr) installs RouterOS on a server or virtual machine; no lab device needs it" }

Section "Linux devices"
$dvd = Find @("debian-13*-amd64-DVD-1.iso")
if ($dvd.Count) { Pass "Debian 13 DVD-1 ($(Show $dvd), $(Size $dvd[0]))" } else { Fail "Debian 13 amd64 DVD-1 ISO missing. Download: https://www.debian.org/CD/http-ftp/" }
$sums = Find @("SHA256SUMS")
if (-not $sums.Count) { Warn "SHA256SUMS for the Debian DVD missing (same folder as the ISO on the download site)" }
elseif ($dvd.Count) {
  $line = Get-Content -LiteralPath $sums[0].FullName | Where-Object { $_ -match ("\s" + [regex]::Escape($dvd[0].Name) + "$") } | Select-Object -First 1
  if (-not $line) { Warn "SHA256SUMS does not list $($dvd[0].Name) (from another release?)" }
  elseif ($Hash) {
    Write-Host "      Hashing $($dvd[0].Name)..."
    $want = ($line -split '\s+')[0].ToLower()
    $got = (Get-FileHash -LiteralPath $dvd[0].FullName -Algorithm SHA256).Hash.ToLower()
    if ($got -eq $want) { Pass "Debian DVD matches SHA256SUMS" } else { Fail "Debian DVD does NOT match SHA256SUMS: download it again" }
  } else { Pass "SHA256SUMS lists the DVD (run with -Hash to check the file)" }
}
Item "Rufus" @("rufus*.exe") $true "https://rufus.ie"
Item "Raspberry Pi Imager" @("imager*.exe") $true "https://www.raspberrypi.com/software/"
Item "Raspberry Pi OS Lite (64-bit)" @("*raspios*arm64-lite*.img.xz", "*raspios*arm64-lite*.zip") $true "https://www.raspberrypi.com/software/operating-systems/"
$wslMsi = Find @("wsl*.x64.msi")
$wslDeb = Find @("Debian_WSL_AMD64*.wsl", "*Debian*.AppxBundle")
if ($wslMsi.Count -and $wslDeb.Count) { Pass "WSL and Debian for WSL ($(Show $wslMsi), $(Show $wslDeb))" }
elseif ($wslMsi.Count -or $wslDeb.Count) { Warn "WSL needs both files: wsl....x64.msi (https://github.com/microsoft/WSL/releases) and Debian_WSL_AMD64_....wsl" }
else { Warn "WSL and Debian for WSL missing (only needed to build the auto-install USB). See the guide" }

Section "Vela"
$setup = Find @("adm-setup.ps1"); $check = Find @("adm-check.ps1")
if ($setup.Count -and $check.Count) { Pass "adm-setup.ps1 and adm-check.ps1" } else { Fail "adm-setup.ps1 or adm-check.ps1 missing (vela scripts folder)" }
$vela = Find @("vela-setup.sh")
$velaZip = Find @("vela-main.zip", "vela*.zip")
if ($vela.Count -or $velaZip.Count) { Pass "Vela scripts for the Linux devices ($(Show (@($vela) + @($velaZip))))" }
else { Warn "No copy of Vela (vela-setup.sh or vela.zip). Download: https://parallax-labs.org/get/vela.zip" }
Item "Offline guides" @("offline-guides*.html") $false "the offline guides file (one HTML page)"

Section "Housekeeping"
$dups = @($all | Where-Object { $_.BaseName -match ' \(\d+\)$' })
foreach ($d in $dups) {
  $orig = Join-Path $d.DirectoryName (($d.BaseName -replace ' \(\d+\)$', '') + $d.Extension)
  if ((Test-Path -LiteralPath $orig) -and (Get-Item -LiteralPath $orig).Length -eq $d.Length) { Warn "$($d.Name) looks like a second copy of $(Split-Path $orig -Leaf): delete it" }
  else { Warn "$($d.Name) has a browser's (1) in its name: rename it" }
}
if (-not $dups.Count) { Pass "No duplicate downloads" }
$secrets = @($all | Where-Object { $_.Name -match '(?i)(password|passwd|secret|wifi[-_ ]?key|credentials)' -and $_.Extension -match '(?i)^\.(txt|csv|md|docx?|xlsx?|json|ini)$' })
if ($secrets.Count) { Warn "$(Show $secrets) may hold passwords in plain text. Keep them in the password manager or sealed record, not on this drive" }
else { Pass "No plain-text password files" }
$drive = [System.IO.DriveInfo]::new($Path)
if ($drive.IsReady) { Pass ("Free space {0:N1} GB of {1:N1} GB" -f ($drive.AvailableFreeSpace / 1GB), ($drive.TotalSize / 1GB)) }

Write-Host ""
if ($script:fails -eq 0) { Write-Host "READY: the admin USB passed with $($script:warns) warning(s)." -ForegroundColor Green }
else { Write-Host "NOT READY: $($script:fails) FAIL line(s), $($script:warns) warning(s). Fix the FAIL lines and run again." -ForegroundColor Red }
exit $script:fails
