<#
.SYNOPSIS
  Generic read-only Android acceptance evidence collector via adb (no device writes).
.DESCRIPTION
  Refuses to run unless a target device is in adb "device" state. Every device
  command is a read-only query: getprop / settings get / dumpsys / wm size /
  wm density / df / service call iphonesubinfo / cat / uname / getenforce.
  It never reboots, unlocks, installs anything, or changes settings.

  -Serial is optional. When omitted, the script auto-selects the device only if
  exactly one adb device is in the "device" state; zero or multiple candidates
  produce a warning and exit code 2. Pass -Serial when several devices are attached.
  Works with Windows PowerShell 5.1+ and PowerShell 7+.

.EXAMPLE
  .\collect_readonly.ps1 -OutDir .\pixel-verification-logs
.EXAMPLE
  .\collect_readonly.ps1 -Serial <serial> -Adb <path-to-adb> -OutDir <logs-dir>
#>
[CmdletBinding()]
param(
    [string]$Serial = '',
    [string]$Adb = 'adb',
    [string]$OutDir = '.\pixel-verification-logs'
)

$ErrorActionPreference = 'Stop'

function Resolve-Adb {
    param([string]$Name)
    if (Test-Path -LiteralPath $Name -PathType Leaf) {
        return (Resolve-Path -LiteralPath $Name).Path
    }
    $cmd = Get-Command -Name $Name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($null -eq $cmd) { throw "adb not found: $Name" }
    return $cmd.Source
}

function Invoke-Capture {
    # Windows PowerShell 5.1 turns native stderr into a terminating error when
    # $ErrorActionPreference is Stop and stderr is merged with 2>&1. Capture
    # native output under Continue, then restore the caller preference.
    param([string]$FilePath, [string[]]$Arguments)
    $previous = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $captured = @(& $FilePath @Arguments 2>&1 | ForEach-Object { [string]$_ })
        $code = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $previous
    }
    return [pscustomobject]@{ ExitCode = $code; Output = $captured }
}

$AdbPath = Resolve-Adb -Name $Adb

# --- Device guard (read-only) -------------------------------------------------
$scan = Invoke-Capture -FilePath $AdbPath -Arguments @('devices', '-l')
$devices = @($scan.Output)
if ($scan.ExitCode -ne 0) {
    Write-Warning "adb devices -l failed (exit $($scan.ExitCode)); refusing to collect."
    $devices | ForEach-Object { Write-Output $_ }
    exit 2
}

$deviceSerials = @()
foreach ($line in $devices) {
    if ($line -match '^(\S+)\s+device(\s|$)') { $deviceSerials += $Matches[1] }
}

if ([string]::IsNullOrWhiteSpace($Serial)) {
    if ($deviceSerials.Count -eq 0) {
        Write-Warning "No adb device is in the 'device' state; refusing to collect. Connect/unlock the phone, authorize USB debugging, then retry."
        $devices | ForEach-Object { Write-Output $_ }
        exit 2
    } elseif ($deviceSerials.Count -gt 1) {
        Write-Warning "Multiple adb devices are in the 'device' state; refusing to auto-select. Pass -Serial explicitly."
        $devices | ForEach-Object { Write-Output $_ }
        exit 2
    }
    $Serial = $deviceSerials[0]
} else {
    $matched = @($deviceSerials | Where-Object { $_ -ceq $Serial })
    if ($matched.Count -eq 0) {
        Write-Warning "Device is not in adb 'device' state; refusing to collect: $Serial"
        $devices | ForEach-Object { Write-Output $_ }
        exit 2
    }
}

# --- Prepare output directory only after the device guard has passed -----------
if (Test-Path -LiteralPath $OutDir -PathType Leaf) { throw "OutDir exists and is not a directory: $OutDir" }
if (-not (Test-Path -LiteralPath $OutDir -PathType Container)) {
    [void](New-Item -ItemType Directory -Path $OutDir -Force)
}
$OutDir = (Resolve-Path -LiteralPath $OutDir).Path

function Invoke-Adb {
    param([Parameter(Mandatory)][string[]]$Arguments, [switch]$AllowFail)
    $nativeArgs = @('-s', $Serial) + $Arguments
    $result = Invoke-Capture -FilePath $AdbPath -Arguments $nativeArgs
    if ($result.ExitCode -ne 0 -and -not $AllowFail) {
        throw "adb failed (exit $($result.ExitCode)): adb -s $Serial $($Arguments -join ' ')"
    }
    return ,@($result.Output)
}

$stamp = Get-Date -Format 'yyyy-MM-dd_HHmmss'
$adbVer = Invoke-Capture -FilePath $AdbPath -Arguments @('version')
$adbVersion = @($adbVer.Output)
$report = [System.Text.StringBuilder]::new()
$facts = [ordered]@{
    captured_at = (Get-Date).ToString('o')
    serial = $Serial
    adb_version = $adbVersion
}

function Add-ReportSection {
    param([string]$Title, [object[]]$Lines)
    [void]$report.AppendLine()
    [void]$report.AppendLine("===== $Title =====")
    foreach ($line in @($Lines)) { [void]$report.AppendLine([string]$line) }
}

[void]$report.AppendLine("Android read-only acceptance snapshot - $stamp")
[void]$report.AppendLine("Serial: $Serial")
Add-ReportSection 'adb version' $adbVersion
Add-ReportSection 'adb devices -l' $devices

# Full getprop dump, then parse into a lookup table.
$getpropRaw = Invoke-Adb @('shell', 'getprop')
$getpropRaw | Set-Content -LiteralPath (Join-Path $OutDir "${stamp}_getprop.txt") -Encoding utf8
$propMap = @{}
foreach ($line in $getpropRaw) {
    if ($line -match '^\[(.+?)\]\s*:\s*\[(.*)\]$') { $propMap[$Matches[1]] = $Matches[2].Trim() }
}
$selectedProps = @(
    'ro.product.model','ro.product.device','ro.product.brand','ro.product.manufacturer',
    'ro.product.name','ro.product.marketname','ro.build.version.release',
    'ro.build.version.release_or_codename','ro.build.version.sdk',
    'ro.build.version.security_patch','ro.build.display.id','ro.build.id',
    'ro.build.fingerprint','ro.boot.flash.locked','ro.boot.verifiedbootstate',
    'ro.boot.vbmeta.digest','ro.boot.vbmeta.device_state','ro.boot.slot_suffix',
    'ro.boot.bootloader','ro.boot.hardware','ro.boot.serialno','ro.serialno',
    'ro.build.type','ro.build.tags','ro.debuggable','ro.adb.secure','ro.secure',
    'ro.crypto.state','ro.crypto.type','ro.oem_unlock_supported',
    'ro.build.date.utc','gsm.version.baseband','ro.boot.baseband',
    'ro.boot.product.hardware.sku','ro.com.google.clientidbase'
)
$props = [ordered]@{}
foreach ($key in $selectedProps) { $props[$key] = if ($propMap.ContainsKey($key)) { $propMap[$key] } else { $null } }
Add-ReportSection 'selected getprop' ($selectedProps | ForEach-Object { "$_ = $($props[$_])" })
$facts.props = $props

# Global / secure / system settings (read-only).
$settingQueries = [ordered]@{
    oem_unlock_allowed = @('settings','get','global','oem_unlock_allowed');
    adb_enabled = @('settings','get','global','adb_enabled');
    development_settings_enabled = @('settings','get','global','development_settings_enabled');
    device_provisioned = @('settings','get','global','device_provisioned');
    user_setup_complete = @('settings','get','secure','user_setup_complete');
    stay_on_while_plugged_in = @('settings','get','global','stay_on_while_plugged_in');
    peak_refresh_rate = @('settings','get','system','peak_refresh_rate');
    min_refresh_rate = @('settings','get','system','min_refresh_rate');
    screen_off_timeout = @('settings','get','system','screen_off_timeout');
    automatic_screen_rotation = @('settings','get','system','accelerometer_rotation');
}
$settings = [ordered]@{}
foreach ($name in $settingQueries.Keys) {
    $value = Invoke-Adb (@('shell') + $settingQueries[$name]) -AllowFail
    $settings[$name] = ($value -join "`n").Trim()
}
Add-ReportSection 'settings (read-only)' ($settings.Keys | ForEach-Object { "$_ = $($settings[$_])" })
$facts.settings = $settings

# Battery sysfs values and battery service summary.
$batteryDir = '/sys/class/power_supply/battery'
$batteryList = Invoke-Adb @('shell', "ls -1 $batteryDir") -AllowFail
Add-ReportSection 'battery sysfs file list' $batteryList
$batteryFiles = @('charge_full','charge_full_design','status','capacity','temp','voltage_now','current_now','cycle_count','health','technology')
$battery = [ordered]@{ health_percent = $null }
foreach ($file in $batteryFiles) {
    $value = Invoke-Adb @('shell', "cat $batteryDir/$file") -AllowFail
    $battery[$file] = ($value -join "`n").Trim()
}
$full = 0.0; $design = 0.0
$fullOk = [double]::TryParse([string]$battery.charge_full, [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$full)
$designOk = [double]::TryParse([string]$battery.charge_full_design, [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$design)
if ($fullOk -and $designOk -and $full -gt 0 -and $design -gt 0) {
    $battery.health_percent = [math]::Round(($full / $design * 100), 2)
}
Add-ReportSection 'battery sysfs values' ($battery.Keys | ForEach-Object { "$_ = $($battery[$_])" })
$batteryDump = Invoke-Adb @('shell', 'dumpsys battery') -AllowFail
Add-ReportSection 'dumpsys battery' $batteryDump
$facts.battery = $battery

# Display and storage basics.
$display = [ordered]@{}
$display.wm_size = ((Invoke-Adb @('shell', 'wm size')) -join ' ').Trim()
$display.wm_density = ((Invoke-Adb @('shell', 'wm density')) -join ' ').Trim()
$display.dumpsys_display = Invoke-Adb @('shell', 'dumpsys display') -AllowFail
$display.dumpsys_display | Set-Content -LiteralPath (Join-Path $OutDir "${stamp}_dumpsys_display.txt") -Encoding utf8
Add-ReportSection 'display basics' @($display.wm_size, $display.wm_density)
$facts.display = [ordered]@{ wm_size = $display.wm_size; wm_density = $display.wm_density; raw_file = "${stamp}_dumpsys_display.txt" }

$df = Invoke-Adb @('shell', 'df -k /data') -AllowFail
Add-ReportSection 'df -k /data' $df
$facts.storage_df = $df

# Sensor service and IMEI-related read-only diagnostics (raw saved; may be partially redacted by Android).
$sensors = Invoke-Adb @('shell', 'dumpsys sensorservice') -AllowFail
$sensors | Set-Content -LiteralPath (Join-Path $OutDir "${stamp}_sensorservice.txt") -Encoding utf8
Add-ReportSection 'sensorservice (first 80 lines)' ($sensors | Select-Object -First 80)

$imeiService = Invoke-Adb @('shell', 'service call iphonesubinfo 1') -AllowFail
$iphoneDump = Invoke-Adb @('shell', 'dumpsys iphonesubinfo') -AllowFail
Add-ReportSection 'service call iphonesubinfo 1' $imeiService
Add-ReportSection 'dumpsys iphonesubinfo' $iphoneDump
$facts.imei_service_call = $imeiService
$facts.iphonesubinfo_dump = $iphoneDump

# Boot / integrity context useful for the report.
$cmdline = Invoke-Adb @('shell', 'cat /proc/cmdline') -AllowFail
$uname = Invoke-Adb @('shell', 'uname -a') -AllowFail
$selinux = Invoke-Adb @('shell', 'getenforce') -AllowFail
Add-ReportSection 'kernel command line' $cmdline
Add-ReportSection 'uname -a' $uname
Add-ReportSection 'getenforce' $selinux
$facts.kernel = [ordered]@{ uname = ($uname -join ' '); selinux = ($selinux -join ' ') }

$reportPath = Join-Path $OutDir "${stamp}_readonly_report.txt"
$jsonPath = Join-Path $OutDir "${stamp}_readonly_facts.json"
$report.ToString() | Set-Content -LiteralPath $reportPath -Encoding utf8
$facts | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $jsonPath -Encoding utf8

Write-Output "READONLY_OK"
Write-Output "REPORT=$reportPath"
Write-Output "FACTS=$jsonPath"
Write-Output "MODEL=$($props['ro.product.model']) DEVICE=$($props['ro.product.device'])"
Write-Output "FLASH_LOCKED=$($props['ro.boot.flash.locked']) VERIFIED_BOOT=$($props['ro.boot.verifiedbootstate'])"
Write-Output "OEM_UNLOCK_ALLOWED=$($settings['oem_unlock_allowed'])"
Write-Output "BATTERY_HEALTH_PERCENT=$($battery.health_percent)"
exit 0
