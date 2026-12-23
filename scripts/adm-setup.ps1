# adm-setup.ps1
# Provisions a Windows 11 (Home or Pro) laptop as an admin console (adm-01)
# for Vela labs. Guide: docs/setup/provision-adm-01.md
#
# What it does (each step is safe to run again):
#   1. Names the PC (adm-01, or px-adm-01 for a demo device).
#   2. Creates a local administrator account (labadmin) if it is missing.
#   3. Gives the wired lab adapter its fixed lab address: no gateway, no DNS.
#   4. Keeps the lab network on the Private profile (scheduled task).
#   5. Firewall: all profiles on, inbound blocked by default, sharing off,
#      and three narrow allow rules on the lab adapter only.
#   6. Power: closing the lid on power does nothing; no sleep on power.
#   7. Makes sure the built-in OpenSSH client is present.
#   8. Installs Brave (the Parallax Labs standard browser), WinBox and
#      Wireshark with winget (official packages).
#
# Run in PowerShell as Administrator, from the folder holding the script:
#   powershell -ExecutionPolicy Bypass -File .\adm-setup.ps1 -Name px-adm-01
#
# Options:
#   -Name        adm-01 ... adm-09 (default: this PC's name if it is one, else adm-01), or with a lab prefix: px-adm-01, smith-adm-01
#   -Address     lab address; worked out from -Name when left out
#                (adm-01 = 10.44.0.51, px-adm-01 = 10.44.0.151)
#   -Adapter     name of the wired lab adapter, as Get-NetAdapter lists it;
#                found automatically when the PC has exactly one wired adapter
#   -Account     local administrator account name (default: the local account you are signed in as, or labadmin)
#   -Browser     Brave (default, the Parallax Labs standard), Firefox or None
#   -SkipApps    skip step 8 (no internet needed)
#   -WinBoxZip   path to WinBox_Windows.zip, used when winget cannot install
#                WinBox (it also looks in this folder, Downloads and drive roots)
#   -AssetName   optional asset name (the name on the device's sticker or
#                asset tag, such as Juno). Stored as the Computer
#                description; the computer name stays the role name
[CmdletBinding()]
param(
  [string]$Name = "",
  [string]$Address = "",
  [string]$Adapter = "",
  [string]$Account = "",
  [ValidateSet("Brave", "Firefox", "None")][string]$Browser = "Brave",
  [switch]$SkipApps,
  [string]$AssetName = "",
  [string]$WinBoxZip = ""
)
$ErrorActionPreference = "Stop"
# Account: -Account, else the local account you are signed in as, else labadmin.
if (-not $Account) {
  $me = Get-LocalUser -Name $env:USERNAME -ErrorAction SilentlyContinue
  if ($me -and "$($me.PrincipalSource)" -eq "Local" -and $env:USERNAME -ne "Administrator") { $Account = $env:USERNAME } else { $Account = "labadmin" }
}
# Version: change it in adm-setup.ps1, adm-check.ps1 and adm-usb-check.ps1
# together on every change (tests/test_ps1_ascii.py checks they match).
$VelaVersion = "2026-12-22.4"
Write-Host "adm-setup.ps1 version $VelaVersion" -ForegroundColor DarkGray
$LabPrefix = "10.44.0"
$LabCidr = "10.44.0.0/24"
$TaskName = "Vela lab - keep lab network Private"
$RulePrefix = "Vela lab - "

function Step($n, $text) { Write-Host ""; Write-Host "== $n/8 $text" -ForegroundColor Cyan }
function Ok($text) { Write-Host "   OK    $text" -ForegroundColor Green }
function Note($text) { Write-Host "   NOTE  $text" -ForegroundColor Yellow }
# Runs a Windows command-line tool (netsh, powercfg, winget) without letting
# its error text stop the script; the caller checks $LASTEXITCODE.
function Native([scriptblock]$Block) {
  $old = $ErrorActionPreference
  $ErrorActionPreference = "Continue"
  try { & $Block 2>&1 | ForEach-Object { "$_" } } finally { $ErrorActionPreference = $old }
}

# ---------- Checks before changing anything ----------
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  throw "Run PowerShell as Administrator (right-click Windows PowerShell > Run as administrator)."
}
# A lab prefix in front (smith-adm-01, 1-8 letters and digits): px- is Parallax
# Labs' demo prefix and adds 100 to the address; any other prefix only changes
# the name. Windows names stop at 15 characters, hence the 8.
# No -Name: keep this PC's own name when it already is an admin console
# name (a rerun on px-adm-01 stays px-adm-01), else adm-01.
if (-not $Name) {
  if ($env:COMPUTERNAME -match '^(([a-zA-Z][a-zA-Z0-9]{0,7})-)?adm-0[1-9]$') { $Name = $env:COMPUTERNAME.ToLower() }
  else { $Name = "adm-01" }
}
if ($Name -notmatch '^(([a-zA-Z][a-zA-Z0-9]{0,7})-)?adm-0[1-9]$') {
  throw "Name must be adm-01 ... adm-09, optionally with a lab prefix of up to 8 letters and digits: px-adm-01, smith-adm-01 (got '$Name')."
}
if (-not $Address) {
  $n = [int]$Name.Substring($Name.Length - 1)
  $last = 50 + $n
  if ($Name -like "px-*") { $last += 100 }
  $Address = "$LabPrefix.$last"
}
if ($Address -notmatch '^10\.44\.0\.(\d{1,3})$' -or [int]$Matches[1] -lt 1 -or [int]$Matches[1] -gt 254) {
  throw "Address must be in 10.44.0.1 ... 10.44.0.254 (got '$Address')."
}

if (-not $Adapter) {
  $wired = @(Get-NetAdapter -Physical | Where-Object {
      $_.NdisPhysicalMedium -eq 14 -and $_.InterfaceDescription -notmatch 'Bluetooth|Wi-?Fi|Wireless|WLAN|802\.11' })
  if ($wired.Count -eq 1) { $Adapter = $wired[0].Name }
  elseif ($wired.Count -eq 0) {
    throw "No wired Ethernet adapter found. Plug in the USB Ethernet adapter and run again."
  } else {
    $list = ($wired | ForEach-Object { "'" + $_.Name + "' (" + $_.InterfaceDescription + ")" }) -join ", "
    throw "More than one wired adapter: $list. Run again with -Adapter and the lab one's name."
  }
}
$nic = Get-NetAdapter -Name $Adapter -ErrorAction SilentlyContinue
if (-not $nic) { throw "No adapter named '$Adapter'. Get-NetAdapter lists the names." }

Write-Host "Provisioning $Name with lab address $Address/24 on adapter '$Adapter' ($($nic.InterfaceDescription))."

# ---------- 1. Computer name ----------
Step 1 "Computer name"
# Compare with the name Windows will use after the next restart, so running
# again with a different -Name (adm-01, then px-adm-01) renames cleanly.
$restartNeeded = $false
$pending = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\ComputerName\ComputerName").ComputerName
if ($pending -ieq $Name -and $env:COMPUTERNAME -ieq $Name) { Ok "Already named $Name" }
elseif ($pending -ieq $Name) { $restartNeeded = $true; Ok "Will be named $Name after a restart" }
else {
  $r = Get-CimInstance Win32_ComputerSystem | Invoke-CimMethod -MethodName Rename -Arguments @{ Name = $Name }
  if ($r.ReturnValue -ne 0) { throw "Windows refused the name $Name (error $($r.ReturnValue))." }
  $restartNeeded = $true
  Ok "Renamed to $Name (takes effect after a restart)"
}
if ($AssetName) {
  $os = Get-CimInstance Win32_OperatingSystem
  if ($os.Description -ceq $AssetName) { Ok "Asset name already $AssetName (Computer description)" }
  else { Set-CimInstance -InputObject $os -Property @{ Description = $AssetName }; Ok "Asset name $AssetName set as the Computer description" }
}

# ---------- 2. Local administrator account ----------
Step 2 "Local administrator account"
$user = Get-LocalUser -Name $Account -ErrorAction SilentlyContinue
if ($user) { Ok "Local account $Account exists" }
else {
  $pw = Read-Host "   Choose a password for the local account $Account" -AsSecureString
  $pw2 = Read-Host "   Type it again" -AsSecureString
  $a = [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($pw))
  $b = [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($pw2))
  if ($a -ne $b -or $a.Length -lt 8) { throw "Passwords did not match or are shorter than 8 characters. Run again." }
  $a = $null; $b = $null
  New-LocalUser -Name $Account -Password $pw -FullName $Account -Description "adm-01 local administrator" -PasswordNeverExpires | Out-Null
  Ok "Created local account $Account"
}
$adminSid = "S-1-5-32-544"
try {
  Add-LocalGroupMember -SID $adminSid -Member $Account -ErrorAction Stop
  Ok "Added $Account to Administrators"
} catch {
  if ($_.FullyQualifiedErrorId -match "MemberExists") { Ok "$Account is an administrator" } else { throw }
}

# ---------- 3. Lab address on the wired adapter ----------
Step 3 "Lab address on '$Adapter'"
if ($nic.Status -eq "Disabled") { Enable-NetAdapter -Name $Adapter -Confirm:$false; Start-Sleep -Seconds 3 }
$idx = $nic.ifIndex
# netsh sets the address in both the running and the saved configuration and
# turns DHCP off in one go, even with no cable plugged in (New-NetIPAddress
# refuses while the saved configuration still says DHCP).
$out = Native { netsh interface ipv4 set address name="$Adapter" source=static address=$Address mask=255.255.255.0 gateway=none }
if ($LASTEXITCODE -ne 0 -and -not (Get-NetIPAddress -InterfaceIndex $idx -AddressFamily IPv4 -IPAddress $Address -PolicyStore PersistentStore -ErrorAction SilentlyContinue)) {
  throw "Could not set $Address on '$Adapter': $out"
}
foreach ($store in "ActiveStore", "PersistentStore") {
  Get-NetIPAddress -InterfaceIndex $idx -AddressFamily IPv4 -PolicyStore $store -ErrorAction SilentlyContinue |
    Where-Object { $_.IPAddress -ne $Address } | Remove-NetIPAddress -Confirm:$false -ErrorAction SilentlyContinue
  Get-NetRoute -InterfaceIndex $idx -DestinationPrefix "0.0.0.0/0" -PolicyStore $store -ErrorAction SilentlyContinue |
    Remove-NetRoute -Confirm:$false -ErrorAction SilentlyContinue
}
# Make sure DHCP is off and the address is there in BOTH the live and the
# saved settings (with the cable out, netsh can update only one of them).
foreach ($store in "ActiveStore", "PersistentStore") {
  Set-NetIPInterface -InterfaceIndex $idx -AddressFamily IPv4 -Dhcp Disabled -PolicyStore $store -ErrorAction SilentlyContinue
  if (-not (Get-NetIPAddress -InterfaceIndex $idx -AddressFamily IPv4 -IPAddress $Address -PolicyStore $store -ErrorAction SilentlyContinue)) {
    New-NetIPAddress -InterfaceIndex $idx -AddressFamily IPv4 -IPAddress $Address -PrefixLength 24 -PolicyStore $store -ErrorAction SilentlyContinue | Out-Null
  }
  Get-NetIPAddress -InterfaceIndex $idx -AddressFamily IPv4 -PolicyStore $store -ErrorAction SilentlyContinue |
    Where-Object { $_.IPAddress -ne $Address } | Remove-NetIPAddress -Confirm:$false -ErrorAction SilentlyContinue
}
# The adapter's saved IPv4 settings live in the registry. With the cable
# out, the commands above can leave DHCP on there; write the static settings
# directly, then restart the adapter so the live settings match.
$tcpKey = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$($nic.InterfaceGuid)"
function RegIp { Get-ItemProperty -Path $tcpKey -ErrorAction SilentlyContinue }
$reg = RegIp
if (-not $reg -or $reg.EnableDHCP -ne 0 -or @($reg.IPAddress) -notcontains $Address) {
  $rk = "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$($nic.InterfaceGuid)"
  $multi = [Microsoft.Win32.RegistryValueKind]::MultiString
  [Microsoft.Win32.Registry]::SetValue($rk, "EnableDHCP", 0, [Microsoft.Win32.RegistryValueKind]::DWord)
  [Microsoft.Win32.Registry]::SetValue($rk, "IPAddress", [string[]]@($Address), $multi)
  [Microsoft.Win32.Registry]::SetValue($rk, "SubnetMask", [string[]]@("255.255.255.0"), $multi)
  [Microsoft.Win32.Registry]::SetValue($rk, "DefaultGateway", [string[]]@(), $multi)
  [Microsoft.Win32.Registry]::SetValue($rk, "DefaultGatewayMetric", [string[]]@(), $multi)
  [Microsoft.Win32.Registry]::SetValue($rk, "NameServer", "", [Microsoft.Win32.RegistryValueKind]::String)
  Restart-NetAdapter -Name $Adapter -Confirm:$false -ErrorAction SilentlyContinue
  Start-Sleep -Seconds 5
  $reg = RegIp
}
if ($reg -and $reg.EnableDHCP -eq 0 -and @($reg.IPAddress) -contains $Address) { Ok "Saved settings (registry): DHCP off, $Address" }
else {
  Note "Windows did not keep the lab address (registry EnableDHCP $($reg.EnableDHCP), IPAddress $(@($reg.IPAddress) -join ', ')). Set it by hand: Settings > Network & internet > Ethernet > IP assignment > Edit > Manual, IPv4 On, $Address, 255.255.255.0, gateway and DNS empty"
}
Native { netsh interface ipv4 set dnsservers name="$Adapter" source=static address=none register=none validate=no } | Out-Null
Set-DnsClientServerAddress -InterfaceIndex $idx -ResetServerAddresses -ErrorAction SilentlyContinue
Set-DnsClient -InterfaceIndex $idx -RegisterThisConnectionsAddress $false -ErrorAction SilentlyContinue
Ok "IPv4 $Address, subnet mask 255.255.255.0, no gateway, no DNS"

# ---------- 4. Private network profile ----------
Step 4 "Private network profile for the lab network"
# A network with no gateway shows as "Unidentified network", which Windows
# treats as Public and resets on every reconnect. This task sets the lab
# adapter's network back to Private at startup, at sign-in and whenever a
# network connects.
$fix = "Get-NetConnectionProfile -InterfaceIndex $idx -ErrorAction SilentlyContinue | Where-Object NetworkCategory -eq 'Public' | Set-NetConnectionProfile -NetworkCategory Private"
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -NonInteractive -WindowStyle Hidden -Command `"$fix`""
$triggers = @((New-ScheduledTaskTrigger -AtStartup), (New-ScheduledTaskTrigger -AtLogOn))
try {
  $cls = Get-CimClass -ClassName MSFT_TaskEventTrigger -Namespace Root/Microsoft/Windows/TaskScheduler
  $onConnect = New-CimInstance -CimClass $cls -ClientOnly
  $onConnect.Enabled = $true
  $onConnect.Subscription = '<QueryList><Query Id="0" Path="Microsoft-Windows-NetworkProfile/Operational"><Select Path="Microsoft-Windows-NetworkProfile/Operational">*[System[(EventID=10000)]]</Select></Query></QueryList>'
  $triggers += $onConnect
} catch { Note "Network-connect trigger unavailable; the task runs at startup and sign-in" }
$taskPrincipal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $triggers -Principal $taskPrincipal `
  -Description "Keeps the Vela lab adapter's network on the Private profile." -Force | Out-Null
try { Invoke-Expression $fix } catch { }
Ok "Scheduled task '$TaskName' registered"
$prof = Get-NetConnectionProfile -InterfaceIndex $idx -ErrorAction SilentlyContinue
if ($prof) { Ok "Lab network profile now: $($prof.NetworkCategory)" }
else { Note "Lab cable not connected yet; the task sets Private when it connects" }

# ---------- 5. Windows Firewall ----------
Step 5 "Windows Firewall"
Set-NetFirewallProfile -Profile Domain, Private, Public -Enabled True -DefaultInboundAction Block -DefaultOutboundAction Allow
# adm-01 shares nothing: network discovery and file and printer sharing off.
Get-NetFirewallRule -Group "@FirewallAPI.dll,-32752", "@FirewallAPI.dll,-28502" -ErrorAction SilentlyContinue |
  Where-Object { $_.Enabled -eq "True" } | Disable-NetFirewallRule
Get-NetFirewallRule -DisplayName "$RulePrefix*" -ErrorAction SilentlyContinue | Remove-NetFirewallRule
New-NetFirewallRule -DisplayName "${RulePrefix}ping (ICMPv4-In)" -Direction Inbound -Protocol ICMPv4 -IcmpType 8 `
  -InterfaceAlias $Adapter -Profile Private -RemoteAddress $LabCidr -Action Allow | Out-Null
New-NetFirewallRule -DisplayName "${RulePrefix}WinBox discovery (UDP 5678-In)" -Direction Inbound -Protocol UDP -LocalPort 5678 `
  -InterfaceAlias $Adapter -Profile Private -Action Allow | Out-Null
New-NetFirewallRule -DisplayName "${RulePrefix}WinBox MAC connect (UDP 20561-In)" -Direction Inbound -Protocol UDP -LocalPort 20561 `
  -InterfaceAlias $Adapter -Profile Private -Action Allow | Out-Null
Ok "Firewall on for Domain, Private and Public; inbound blocked by default"
Ok "Allowed on the lab adapter only: ping from $LabCidr, WinBox discovery and MAC connect"

# ---------- 6. Power ----------
Step 6 "Power and lid"
$usbGroup = "2a737441-1930-4402-8d77-b2bebba308a3"
$usbSuspend = "48e6b7a6-50f5-4782-a5d4-53bb8f07e226"
Native { powercfg /setacvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 0 } | Out-Null   # lid, plugged in: Do nothing
Native { powercfg /setdcvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 1 } | Out-Null   # lid, on battery: Sleep
Native { powercfg /change standby-timeout-ac 0 } | Out-Null                               # sleep, plugged in: Never
Native { powercfg /change hibernate-timeout-ac 0 } | Out-Null                             # hibernate, plugged in: Never
Native { powercfg /change monitor-timeout-ac 30 } | Out-Null                              # screen off, plugged in: 30 minutes
Native { powercfg /change standby-timeout-dc 30 } | Out-Null                              # sleep, on battery: 30 minutes
Native { powercfg /setacvalueindex SCHEME_CURRENT $usbGroup $usbSuspend 0 } | Out-Null    # USB selective suspend, plugged in: Off
Native { powercfg /setactive SCHEME_CURRENT } | Out-Null
$hex = @(powercfg /qh SCHEME_CURRENT SUB_BUTTONS LIDACTION 2>$null | Select-String -AllMatches '0x[0-9a-fA-F]{8}' |
  ForEach-Object { $_.Matches } | ForEach-Object { $_.Value })
# /qh also lists settings the PC maker hid (some Dell laptops hide the lid).
if ($hex.Count -lt 2) {
  Note "Could not read the lid setting back. Check it by hand: Settings > System > Power & battery > Lid, power & sleep button controls > Plugged in: Do nothing"
} elseif ([Convert]::ToInt32($hex[$hex.Count - 2], 16) -ne 0) {
  Note "Windows kept a different lid setting. Set it by hand: Settings > System > Power & battery > Lid, power & sleep button controls > Plugged in: Do nothing"
} else { Ok "Plugged in: lid does nothing (read back), never sleeps, screen off after 30 minutes" }
Ok "On battery: lid sleeps, sleeps after 30 minutes"

# ---------- 7. SSH client ----------
Step 7 "OpenSSH client (built into Windows)"
if (Get-Command ssh.exe -ErrorAction SilentlyContinue) { Ok "ssh is available" }
else {
  try {
    Get-WindowsCapability -Online -Name "OpenSSH.Client*" | Where-Object State -ne "Installed" | Add-WindowsCapability -Online | Out-Null
    Ok "OpenSSH client added"
  } catch { Note "Could not add the OpenSSH client (needs the update network). Run the script again once online." }
}

# ---------- 8. Apps ----------
# WinBox is one program in a zip (no installer). When winget cannot install
# it, this puts it in Program Files with a Start menu shortcut, from a
# WinBox_Windows.zip already on this PC or USB (-WinBoxZip, the script's
# folder, Downloads, the root of any drive), or else from MikroTik's own
# download page.
$WinBoxDir = Join-Path $env:ProgramFiles "WinBox"
$WinBoxExe = Join-Path $WinBoxDir "WinBox.exe"
# A winget "portable" WinBox installed per user lives in that user's
# AppData\Local\Microsoft\WinGet\Packages\Mikrotik.Winbox_*.
function Get-UserWinBox([switch]$AllUsers) {
  $roots = @((Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Packages"), (Join-Path $env:ProgramFiles "WinGet\Packages"))
  if ($AllUsers) { $roots += @(Get-ChildItem -Path (Join-Path $env:SystemDrive "Users") -Directory -ErrorAction SilentlyContinue |
      ForEach-Object { Join-Path $_.FullName "AppData\Local\Microsoft\WinGet\Packages" }) }
  $roots | Where-Object { $_ -and (Test-Path -LiteralPath $_) } |
    ForEach-Object { Get-ChildItem -LiteralPath $_ -Directory -Filter "Mikrotik.Winbox_*" -ErrorAction SilentlyContinue } |
    ForEach-Object { Get-ChildItem -LiteralPath $_.FullName -Filter "WinBox.exe" -File -Recurse -ErrorAction SilentlyContinue } |
    Select-Object -First 1 -ExpandProperty FullName
}
function Install-WinBoxZip {
  $zip = $null
  if ($WinBoxZip) {
    if (Test-Path -LiteralPath $WinBoxZip) { $zip = (Resolve-Path -LiteralPath $WinBoxZip).Path } else { Note "No file at -WinBoxZip '$WinBoxZip'" }
  }
  if (-not $zip) {
    $places = @($PSScriptRoot, (Join-Path $env:USERPROFILE "Downloads")) +
      @(Get-PSDrive -PSProvider FileSystem -ErrorAction SilentlyContinue | ForEach-Object { $_.Root })
    $zip = $places | Where-Object { $_ -and (Test-Path -LiteralPath $_) } |
      ForEach-Object { Get-ChildItem -LiteralPath $_ -Filter "WinBox_Windows*.zip" -File -ErrorAction SilentlyContinue } |
      Where-Object { $_.Name -notmatch 'arm64' } | Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
    if ($zip) { Ok "Using $zip" }
  }
  if (-not $zip) {
    $url = "https://download.mikrotik.com/routeros/winbox/4.5/WinBox_Windows.zip"
    try {
      $page = Invoke-WebRequest -Uri "https://mikrotik.com/download/winbox" -UseBasicParsing -TimeoutSec 20
      $m = [regex]::Match($page.Content, 'https://download\.mikrotik\.com/routeros/winbox/[0-9][0-9.]*/WinBox_Windows\.zip')
      if ($m.Success) { $url = $m.Value }
    } catch { }
    $zip = Join-Path $env:TEMP "WinBox_Windows.zip"
    try { Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing -TimeoutSec 120; Ok "Downloaded $url" }
    catch { Note "Could not download WinBox from $url. Copy WinBox_Windows.zip to this folder and run the script again."; return }
  }
  $tmp = Join-Path $env:TEMP "vela-winbox"
  Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
  try { Expand-Archive -LiteralPath $zip -DestinationPath $tmp -Force } catch { Note "Could not open $zip ($($_.Exception.Message))."; return }
  $exe = Get-ChildItem -LiteralPath $tmp -Recurse -Filter "WinBox*.exe" -File | Select-Object -First 1
  if (-not $exe) { Note "No WinBox.exe inside $zip."; return }
  New-Item -ItemType Directory -Path $WinBoxDir -Force | Out-Null
  Copy-Item -Path (Join-Path $exe.DirectoryName "*") -Destination $WinBoxDir -Recurse -Force
  if ($exe.Name -ne "WinBox.exe") { Move-Item -LiteralPath (Join-Path $WinBoxDir $exe.Name) -Destination $WinBoxExe -Force }
  $lnk = Join-Path $env:ProgramData "Microsoft\Windows\Start Menu\Programs\WinBox.lnk"
  try {
    $sc = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
    $sc.TargetPath = $WinBoxExe; $sc.WorkingDirectory = $WinBoxDir; $sc.Save()
    Ok "WinBox installed in $WinBoxDir (Start menu: WinBox)"
  } catch { Ok "WinBox installed in $WinBoxDir (no Start menu shortcut: $($_.Exception.Message))" }
}
Step 8 "Apps ($Browser browser, WinBox, Wireshark)"
if ($SkipApps) { Note "Skipped (-SkipApps)" }
else {
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe -ErrorAction SilentlyContinue
  }
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Note "winget is not ready yet. Open Microsoft Store > Downloads (or Library) > Get updates, then run this script again."
  } else {
    $browsers = @{ Brave = "Brave.Brave"; Firefox = "Mozilla.Firefox" }
    $apps = @()
    if ($Browser -ne "None") { $apps += @{ Id = $browsers[$Browser]; Label = $Browser } }
    $apps += @(
      @{ Id = "Mikrotik.Winbox"; Label = "WinBox" },
      @{ Id = "WiresharkFoundation.Wireshark"; Label = "Wireshark" }
    )
    foreach ($app in $apps) {
      if ($app.Label -eq "WinBox") {
        $anyWinBox = @($env:ProgramFiles, ${env:ProgramFiles(x86)}) | Where-Object { $_ -and (Test-Path $_) } |
          ForEach-Object { Get-ChildItem -Path $_ -Filter "winbox*.exe" -File -Recurse -Depth 3 -ErrorAction SilentlyContinue } | Select-Object -First 1
        if ($anyWinBox) { Ok "WinBox already installed ($($anyWinBox.FullName))"; continue }
        $mine = Get-UserWinBox
        if ($mine) { Ok "WinBox already installed for $env:USERNAME by winget ($mine)"; continue }
      }
      Native { winget list --id $app.Id -e --accept-source-agreements } | Out-Null
      if ($LASTEXITCODE -eq 0) { Ok "$($app.Label) already installed"; continue }
      $out = Native { winget install --id $app.Id -e --source winget --silent --accept-package-agreements --accept-source-agreements }
      $code = $LASTEXITCODE
      if ($code -eq 0) { Ok "$($app.Label) installed"; continue }
      $why = ($out | Where-Object { $_ -match '\S' -and $_ -notmatch '^[\s\-\\|/]+$|[\u2580-\u259F]' } | Select-Object -Last 1)
      if ($app.Label -eq "WinBox") {
        if ($code -eq -1978335107) {
          # 0x8A15007D ADMIN_CONTEXT_ACTION_PROHIBITED: winget installed WinBox
          # for one user and will not touch it from an admin window. Keep it
          # if this account has it; otherwise add one shared copy.
          $mine = Get-UserWinBox
          if ($mine) { Ok "WinBox already installed for $env:USERNAME ($mine)"; continue }
          $other = Get-UserWinBox -AllUsers
          Note "winget installed WinBox for another account only$(if ($other) { " ($other)" }). Adding a copy every account can use in $WinBoxDir."
          Install-WinBoxZip
          continue
        }
        Note "winget could not install WinBox (exit code $code$(if ($why) { ": $why" })). Trying a WinBox zip or MikroTik's own download."
        Install-WinBoxZip
      } else {
        Note "$($app.Label) did not install (winget exit code $code$(if ($why) { ": $why" })). Use the official link in the guide."
      }
    }
  }
}

Write-Host ""
if ($restartNeeded) {
  Write-Host "Done. Restart now (the new name needs it), then run adm-check.ps1." -ForegroundColor Cyan
} else {
  Write-Host "Done. Run adm-check.ps1 to confirm." -ForegroundColor Cyan
}
