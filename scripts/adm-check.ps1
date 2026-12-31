# adm-check.ps1
# Confirms a Windows admin console (adm-01) is ready for Vela labs.
# Read-only: it changes nothing. Guide: docs/setup/provision-adm-01.md
#
# Run in PowerShell. A normal window is enough for everything but one check
# (the Private-profile task), which it skips and says so. An administrator
# window checks that too:
#   powershell -ExecutionPolicy Bypass -File .\adm-check.ps1 -Name px-adm-01
#
# Options: -Name, -Address, -Adapter, -Account and -Browser as in adm-setup.ps1.
# Each line reads PASS, WARN (works, but look at it), FAIL (fix it) or SKIP
# (this window is not allowed to look, so it is neither good nor bad).
# The exit code is the number of FAIL lines (0 = ready).
[CmdletBinding()]
param(
  [string]$Name = "",
  [string]$Address = "",
  [string]$Adapter = "",
  [string]$Account = "",
  [ValidateSet("Brave", "Firefox", "None")][string]$Browser = "Brave"
)
$ErrorActionPreference = "Continue"
# Account: -Account, else the local account you are signed in as, else labadmin.
if (-not $Account) {
  $me = Get-LocalUser -Name $env:USERNAME -ErrorAction SilentlyContinue
  if ($me -and "$($me.PrincipalSource)" -eq "Local" -and $env:USERNAME -ne "Administrator") { $Account = $env:USERNAME } else { $Account = "labadmin" }
}
# Version: change it in adm-setup.ps1, adm-check.ps1 and adm-usb-check.ps1
# together on every change (tests/test_ps1_ascii.py checks they match).
$VelaVersion = "2026-12-30.1"
Write-Host "adm-check.ps1 version $VelaVersion" -ForegroundColor DarkGray
$script:fails = 0
$script:warns = 0
$script:skips = 0
function Pass($t) { Write-Host "PASS  $t" -ForegroundColor Green }
function Warn($t) { $script:warns++; Write-Host "WARN  $t" -ForegroundColor Yellow }
function Skip($t) { $script:skips++; Write-Host "SKIP  $t" -ForegroundColor Cyan }
function Fail($t) { $script:fails++; Write-Host "FAIL  $t" -ForegroundColor Red }

# No -Name: use this PC's own name when it is an admin console name
# (px-adm-01, smith-adm-02), else adm-01.
if (-not $Name) {
  if ($env:COMPUTERNAME -match '^(([a-zA-Z][a-zA-Z0-9]{0,7})-)?adm-0[1-9]$') { $Name = $env:COMPUTERNAME.ToLower() }
  else { $Name = "adm-01" }
}
if (-not $Address -and $Name -match '^(([a-zA-Z][a-zA-Z0-9]{0,7})-)?adm-0([1-9])$') {
  $last = 50 + [int]$Matches[3]
  if ($Name -like "px-*") { $last += 100 }   # only px- moves the address
  $Address = "10.44.0.$last"
}
$server = "10.44.0.10"
if ($Name -like "px-*") { $server = "10.44.0.110" }
Write-Host "Checking $Name (lab address $Address)" -ForegroundColor Cyan
# The setup script beside this one should be the same version (both come
# from step 4 of the guide); an older copy means step 4 was not redone.
$setupFile = Join-Path $PSScriptRoot "adm-setup.ps1"
if (Test-Path $setupFile) {
  $sv = Select-String -Path $setupFile -Pattern '^\$VelaVersion = "([^"]+)"' | Select-Object -First 1
  $sv = if ($sv) { $sv.Matches[0].Groups[1].Value } else { "none" }
  if ($sv -ne $VelaVersion) { Write-Host "WARN  adm-setup.ps1 beside this check is version $sv, this check is $VelaVersion. Redo step 4 (get the scripts), then run setup again." -ForegroundColor Yellow; $script:warns++ }
}
Write-Host ""

# Windows
$os = Get-CimInstance Win32_OperatingSystem
if ($os.Caption -match "Windows 11") { Pass "$($os.Caption), build $($os.BuildNumber)" }
else { Fail "Expected Windows 11, found $($os.Caption)" }

$rebootKeys = @(
  "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired",
  "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending")
if ($rebootKeys | Where-Object { Test-Path $_ }) { Warn "A restart is pending (updates or a rename). Restart, then check again." }
else { Pass "No restart pending" }

# Name and account
$pendingName = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\ComputerName\ComputerName").ComputerName
if ($env:COMPUTERNAME -ieq $Name -and $pendingName -ieq $Name) { Pass "Computer name is $Name" }
elseif ($pendingName -ieq $Name) { Warn "Computer becomes $Name after a restart (now $($env:COMPUTERNAME)). Restart, then check again." }
else { Fail "Computer name is $($env:COMPUTERNAME), expected $Name (run adm-setup.ps1 -Name $Name, then restart)" }

$acct = Get-LocalUser -Name $Account -ErrorAction SilentlyContinue
if ($acct -and $acct.Enabled) { Pass "Local account $Account exists" }
else { Fail "Local account $Account is missing or disabled" }
$me = Get-LocalUser -Name $env:USERNAME -ErrorAction SilentlyContinue
if ($me -and $me.PrincipalSource -eq "Local") { Pass "Signed in with a local account ($env:USERNAME)" }
else { Warn "Signed in as $env:USERNAME, which is not a local account. Sign in as $Account and remove the Microsoft account." }

# Lab adapter
# With the lab cable out, Windows may list the address only in the saved
# (persistent) configuration, so look there too.
if (-not $Adapter) {
  $hit = Get-NetIPAddress -AddressFamily IPv4 -IPAddress $Address -ErrorAction SilentlyContinue | Select-Object -First 1
  if (-not $hit) { $hit = Get-NetIPAddress -AddressFamily IPv4 -IPAddress $Address -PolicyStore PersistentStore -ErrorAction SilentlyContinue | Select-Object -First 1 }
  if ($hit) { $Adapter = $hit.InterfaceAlias }
  if (-not $Adapter -and $hit) { $Adapter = (Get-NetAdapter -InterfaceIndex $hit.InterfaceIndex -ErrorAction SilentlyContinue).Name }
}
$nic = $null
if ($Adapter) { $nic = Get-NetAdapter -Name $Adapter -ErrorAction SilentlyContinue }
if (-not $nic) {
  Fail "No adapter has the lab address $Address (run adm-setup.ps1)"
} else {
  $idx = $nic.ifIndex
  Pass "Lab adapter: '$Adapter' ($($nic.InterfaceDescription))"
  if ($nic.NdisPhysicalMedium -eq 14) { Pass "Lab adapter is wired Ethernet" } else { Fail "Lab adapter '$Adapter' is not wired Ethernet" }
  # Windows keeps two copies of the settings: live (what runs now) and saved
  # (what it applies at start-up and when the cable connects). With the cable
  # out, the live copy can lag behind, so read both and say which is which.
  $cableIn = $nic.Status -eq "Up"
  $liveIp = @(Get-NetIPAddress -InterfaceIndex $idx -AddressFamily IPv4 -ErrorAction SilentlyContinue)
  $savedIp = @(Get-NetIPAddress -InterfaceIndex $idx -AddressFamily IPv4 -PolicyStore PersistentStore -ErrorAction SilentlyContinue)
  $liveDhcp = (Get-NetIPInterface -InterfaceIndex $idx -AddressFamily IPv4 -ErrorAction SilentlyContinue).Dhcp
  # The registry holds the saved settings Windows applies at start-up and
  # when the cable connects; it is the final word on DHCP.
  $reg = Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$($nic.InterfaceGuid)" -ErrorAction SilentlyContinue
  $savedDhcp = if ($null -eq $reg -or $null -eq $reg.EnableDHCP) { "" } elseif ($reg.EnableDHCP -eq 0) { "Disabled" } else { "Enabled" }
  if (-not $savedDhcp) { $savedDhcp = (Get-NetIPInterface -InterfaceIndex $idx -AddressFamily IPv4 -PolicyStore PersistentStore -ErrorAction SilentlyContinue).Dhcp }
  $found = "live: $(if ($liveIp) { ($liveIp | ForEach-Object { "$($_.IPAddress)/$($_.PrefixLength)" }) -join ', ' } else { 'no address' }), DHCP $liveDhcp; " +
    "saved: $(if ($savedIp) { ($savedIp | ForEach-Object { "$($_.IPAddress)/$($_.PrefixLength)" }) -join ', ' } else { 'no address' }), DHCP $(if ($savedDhcp) { $savedDhcp } else { 'not set' }); " +
    "cable $(if ($cableIn) { 'in' } else { 'out' }); registry EnableDHCP $(if ($reg) { $reg.EnableDHCP } else { 'none' }), IPAddress $(if ($reg) { @($reg.IPAddress) -join ',' })"
  $showFound = $false
  $good = @($liveIp + $savedIp) | Where-Object { $_.IPAddress -eq $Address -and $_.PrefixLength -eq 24 }
  if ($good) { Pass "IPv4 $Address, subnet mask 255.255.255.0" } else { Fail "IPv4 is not $Address/24"; $showFound = $true }
  # 169.254.x.x is the address Windows makes up for itself on an adapter that
  # asked for DHCP and got no answer; with the cable out it means nothing yet.
  $extra = @($liveIp + $savedIp | Where-Object { $_.IPAddress -ne $Address } | ForEach-Object IPAddress | Sort-Object -Unique)
  $apipa = @($extra | Where-Object { $_ -like "169.254.*" })
  $other = @($extra | Where-Object { $_ -notlike "169.254.*" })
  if ($other) { Fail "Lab adapter has other IPv4 addresses: $($other -join ', ') (run adm-setup.ps1 again; it removes them)"; $showFound = $true }
  elseif ($apipa -and $cableIn) { Warn "Lab adapter also has $($apipa -join ', ') (Windows' own fallback address): run adm-setup.ps1 again"; $showFound = $true }
  else { Pass "No other IPv4 addresses on the lab adapter" }
  if ($savedDhcp -eq "Disabled" -and $liveDhcp -eq "Disabled") { Pass "DHCP off on the lab adapter" }
  elseif ($savedDhcp -eq "Disabled" -and -not $cableIn) { Pass "DHCP off in the saved settings (Windows applies them when the lab cable goes in)" }
  else { Fail "DHCP is on for the lab adapter (run adm-setup.ps1 again; IP assignment must be Manual)"; $showFound = $true }
  if ($showFound) { Write-Host "      found $found" }
  if (Get-NetRoute -InterfaceIndex $idx -DestinationPrefix "0.0.0.0/0" -ErrorAction SilentlyContinue) { Fail "Lab adapter has a gateway (it must be empty)" }
  else { Pass "No gateway on the lab adapter" }
  $dns = (Get-DnsClientServerAddress -InterfaceIndex $idx -AddressFamily IPv4).ServerAddresses
  if ($dns) { Fail "Lab adapter has DNS servers: $($dns -join ', ') (they must be empty)" } else { Pass "No DNS servers on the lab adapter" }

  if ($cableIn) {
    Pass "Lab cable connected"
    $p = Get-NetConnectionProfile -InterfaceIndex $idx -ErrorAction SilentlyContinue
    if ($p -and $p.NetworkCategory -eq "Private") { Pass "Lab network profile is Private" }
    else { Fail "Lab network profile is $($p.NetworkCategory), expected Private" }
    if (Test-Connection -ComputerName $server -Count 1 -Quiet) { Pass "Vela server $server answers ping" }
    else { Warn "Vela server $server does not answer ping (fine if it is not on yet)" }
  } else {
    Pass "Lab cable not plugged in yet: fine until the first lab device is ready (guide: Join the lab). Profile and server checks skipped"
  }
}

$task = Get-ScheduledTask -TaskName "Vela lab - keep lab network Private" -ErrorAction SilentlyContinue
# The task runs as SYSTEM, and Windows hides such a task from a window that is
# not an administrator's: there, "not found" does not mean it is missing.
$elevated = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($task -and $task.State -ne "Disabled") { Pass "Private-profile task is installed" }
elseif ($task) { Fail "Private-profile task is turned off (run adm-setup.ps1)" }
elseif ($elevated) { Fail "Private-profile task is missing (run adm-setup.ps1)" }
else { Skip "Private-profile task: only an administrator window can see it" }

# Other networks
$wifiUp = Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.NdisPhysicalMedium -eq 9 -and $_.Status -eq "Up" }
if ($wifiUp -and $nic -and $nic.Status -eq "Up") { Warn "Wi-Fi is connected while the lab cable is in. Turn Wi-Fi off once the lab's update path is closed." }
elseif ($wifiUp) { Pass "Wi-Fi connected and lab cable out (update network use)" }
else { Pass "Wi-Fi not connected" }
if (Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object InterfaceDescription -match "Bridge") { Fail "A network bridge exists. Delete it: never bridge into the lab." }
else { Pass "No network bridge" }
$ics = Get-Service -Name SharedAccess -ErrorAction SilentlyContinue
$icsOn = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\SharedAccess\Parameters" -Name ScopeAddress -ErrorAction SilentlyContinue
if ($ics -and $ics.Status -eq "Running" -and $icsOn) { Warn "Internet Connection Sharing may be on. Check no adapter shares its connection." }
else { Pass "Internet Connection Sharing not in use" }

# Firewall
$fw = Get-NetFirewallProfile -Profile Domain, Private, Public
foreach ($f in $fw) {
  if ($f.Enabled -eq $true -and $f.DefaultInboundAction -ne "Allow") { Pass "Firewall $($f.Name): on, inbound blocked by default" }
  else { Fail "Firewall $($f.Name): must be on with inbound blocked by default" }
}
$rules = @(Get-NetFirewallRule -DisplayName "Vela lab - *" -ErrorAction SilentlyContinue | Where-Object Enabled -eq "True")
if ($rules.Count -ge 3) { Pass "Lab firewall rules present ($($rules.Count))" } else { Fail "Lab firewall rules missing (run adm-setup.ps1)" }
$share = @(Get-NetFirewallRule -Group "@FirewallAPI.dll,-32752", "@FirewallAPI.dll,-28502" -ErrorAction SilentlyContinue |
  Where-Object { $_.Enabled -eq "True" -and $_.Direction -eq "Inbound" })
if ($share.Count -eq 0) { Pass "Network discovery and file sharing off" } else { Warn "Network discovery or file sharing rules are on ($($share.Count))" }

# Power
# powercfg prints the plugged-in (AC) value, then the battery (DC) value, as
# the last two 0x numbers; reading them that way works in any Windows language.
function PowerAc($sub, $setting) {
  $hex = @(powercfg /qh SCHEME_CURRENT $sub $setting 2>$null | Select-String -AllMatches '0x[0-9a-fA-F]{8}' |
    ForEach-Object { $_.Matches } | ForEach-Object { $_.Value })
  if ($hex.Count -ge 2) { return [Convert]::ToInt32($hex[$hex.Count - 2], 16) }
  return $null
}
$lidNames = @{ 0 = "Do nothing"; 1 = "Sleep"; 2 = "Hibernate"; 3 = "Shut down" }
$lid = PowerAc SUB_BUTTONS LIDACTION
if ($lid -eq 0) { Pass "Closing the lid on power does nothing" }
elseif ($null -eq $lid) { Warn "Could not read the lid setting. Check Settings > System > Power & battery > Lid, power & sleep button controls" }
else {
  Fail "Closing the lid on power is '$($lidNames[$lid])'; it must be Do nothing (run adm-setup.ps1 again, or Settings > System > Power & battery > Lid, power & sleep button controls)"
  Write-Host "      found $((powercfg /getactivescheme) -join ' ') ; lid values (plugged in, battery): $((@(powercfg /qh SCHEME_CURRENT SUB_BUTTONS LIDACTION 2>$null | Select-String -AllMatches '0x[0-9a-fA-F]{8}' | ForEach-Object { $_.Matches } | ForEach-Object { $_.Value }) | Select-Object -Last 2) -join ', ')"
}
$sl = PowerAc SUB_SLEEP STANDBYIDLE
if ($sl -eq 0) { Pass "Never sleeps on power" }
elseif ($null -eq $sl) { Warn "Could not read the sleep setting" }
else { Fail "Sleeps after $([int]($sl / 60)) minutes on power; it must be Never" }

# Tools
if (Get-Command ssh.exe -ErrorAction SilentlyContinue) { Pass "ssh client available" } else { Fail "ssh client missing" }
$uninstall = @("HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
  "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
  "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*")
$installed = Get-ItemProperty $uninstall -ErrorAction SilentlyContinue | Where-Object DisplayName | ForEach-Object DisplayName
function HasApp($pattern, $wingetId) {
  if ($installed -match $pattern) { return $true }
  if (Get-Command winget -ErrorAction SilentlyContinue) {
    winget list --id $wingetId -e --accept-source-agreements | Out-Null
    return ($LASTEXITCODE -eq 0)
  }
  return $false
}
if (Test-Path "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe") { Pass "Microsoft Edge installed" } else { Warn "Microsoft Edge not found" }
if ($Browser -eq "Brave") { if (HasApp "^Brave" "Brave.Brave") { Pass "Brave installed" } else { Fail "Brave missing" } }
elseif ($Browser -eq "Firefox") { if (HasApp "Mozilla Firefox" "Mozilla.Firefox") { Pass "Firefox installed" } else { Fail "Firefox missing" } }
# WinBox is one program file: accept it anywhere sensible (any folder or
# name under Program Files, or a winget copy for this account).
$winboxFiles = @(@($env:ProgramFiles, ${env:ProgramFiles(x86)}, (Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Packages"), (Join-Path $env:LOCALAPPDATA "Programs")) |
  Where-Object { $_ -and (Test-Path $_) } |
  ForEach-Object { Get-ChildItem -Path $_ -Filter "winbox*.exe" -File -Recurse -Depth 3 -ErrorAction SilentlyContinue })
if ($winboxFiles -or (HasApp "WinBox" "Mikrotik.Winbox")) { Pass "WinBox installed$(if ($winboxFiles) { " ($($winboxFiles[0].FullName))" })" }
else { Fail "WinBox missing: no winbox*.exe under Program Files (run adm-setup.ps1 again; it uses a WinBox_Windows.zip on the USB or MikroTik's download)" }
if (HasApp "Wireshark" "WiresharkFoundation.Wireshark") { Pass "Wireshark installed" } else { Fail "Wireshark missing" }

# Protection
try {
  $mp = Get-MpComputerStatus -ErrorAction Stop
  if ($mp.RealTimeProtectionEnabled) { Pass "Microsoft Defender real-time protection on" } else { Fail "Microsoft Defender real-time protection is off" }
} catch { Warn "Could not read Microsoft Defender status" }

Write-Host ""
$skipped = if ($script:skips) { " $($script:skips) check(s) skipped: run this in PowerShell as administrator to include them." } else { "" }
if ($script:fails -eq 0) { Write-Host "READY: $Name passed with $($script:warns) warning(s).$skipped" -ForegroundColor Green }
else { Write-Host "NOT READY: $($script:fails) FAIL line(s), $($script:warns) warning(s). Fix the FAIL lines and run again.$skipped" -ForegroundColor Red }
exit $script:fails
