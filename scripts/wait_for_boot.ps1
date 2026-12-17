<#
.SYNOPSIS
  Wait for an Android device to finish booting (adb sys.boot_completed = 1).
.DESCRIPTION
  Polls "adb devices -l" and "adb -s <serial> shell getprop sys.boot_completed".
  While the phone is rebooting, the device disappearing from adb is expected and
  is not treated as an error. Only read-only queries are issued.

  -Serial is optional. When omitted, the one device currently in the "device"
  state is used. If several devices are in that state, the script warns and
  exits 2 because auto-selection is ambiguous.

  Exit codes:
    0  sys.boot_completed=1 was observed
    2  timed out before boot completed, or multiple candidate devices (ambiguous)

  This only waits for the Android boot-complete property. It is not a substitute
  for verifying a specific build/fingerprint after flashing.

.EXAMPLE
  .\wait_for_boot.ps1
.EXAMPLE
  .\wait_for_boot.ps1 -Serial <serial> -TimeoutSeconds 300 -PollSeconds 8
#>
[CmdletBinding()]
param(
    [string]$Serial = '',
    [string]$Adb = 'adb',
    [double]$TimeoutSeconds = 300,
    [double]$PollSeconds = 8
)

$ErrorActionPreference = 'Stop'

if ($TimeoutSeconds -le 0) { throw "TimeoutSeconds must be greater than 0" }
if ($PollSeconds -le 0) { throw "PollSeconds must be greater than 0" }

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
    # PS 5.1 promotes native stderr to a terminating error while
    # $ErrorActionPreference is Stop, so relax it only around native calls.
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
$clock = [System.Diagnostics.Stopwatch]::StartNew()
$nextProgressAt = 0.0
$lastNote = ''
$targetSerial = $Serial
$booted = $false
$ambiguous = $false

while ($true) {
    $elapsed = $clock.Elapsed.TotalSeconds
    $note = ''
    $scan = Invoke-Capture -FilePath $AdbPath -Arguments @('devices', '-l')
    $deviceSerials = @()
    foreach ($line in @($scan.Output)) {
        if ($line -match '^(\S+)\s+device(\s|$)') { $deviceSerials += $Matches[1] }
    }

    if ($scan.ExitCode -ne 0) {
        # adb server may be restarting; device absence during reboot is expected.
        $note = "adb devices not ready (exit $($scan.ExitCode)); still waiting"
    } elseif ([string]::IsNullOrEmpty($targetSerial)) {
        if ($deviceSerials.Count -eq 1) {
            $targetSerial = $deviceSerials[0]
        } elseif ($deviceSerials.Count -gt 1) {
            $ambiguous = $true
            Write-Warning "Multiple adb devices are in the 'device' state; pass -Serial explicitly to avoid waiting on the wrong phone."
            break
        } else {
            $note = 'device not present in adb; waiting for it to reappear'
        }
    } else {
        $present = @($deviceSerials | Where-Object { $_ -ceq $targetSerial }).Count -gt 0
        if (-not $present) { $note = "device $targetSerial not in 'device' state yet" }
    }

    if ($null -ne $targetSerial -and $note -eq '') {
        $prop = Invoke-Capture -FilePath $AdbPath -Arguments @('-s', $targetSerial, 'shell', 'getprop', 'sys.boot_completed')
        $value = (@($prop.Output) -join '').Trim()
        if ($prop.ExitCode -eq 0 -and $value -eq '1') {
            $booted = $true
            break
        }
        if ($prop.ExitCode -ne 0) {
            $note = "getprop sys.boot_completed unavailable (exit $($prop.ExitCode)); still booting"
        } else {
            $note = "sys.boot_completed=[$value]; still booting"
        }
    }

    if ($elapsed -ge $TimeoutSeconds) { break }

    # Print at most one progress line per poll interval (keeps logs readable).
    if ($elapsed -ge $nextProgressAt -or $note -ne $lastNote) {
        Write-Output ("[+{0:N1}s] waiting for boot: {1}" -f $elapsed, $note)
        $nextProgressAt = $elapsed + $PollSeconds
        $lastNote = $note
    }

    $remainingMs = [math]::Max(0.0, ($TimeoutSeconds - $clock.Elapsed.TotalSeconds) * 1000.0)
    $sleepMs = [int][math]::Min($PollSeconds * 1000.0, $remainingMs)
    if ($sleepMs -gt 0) { Start-Sleep -Milliseconds $sleepMs }
}

$clock.Stop()
$waited = [math]::Round($clock.Elapsed.TotalSeconds, 1)

if ($booted) {
    Write-Output "BOOT_OK=1"
    Write-Output "SERIAL=$targetSerial"
    Write-Output "WAITED_SECONDS=$waited"
    exit 0
}

if ($ambiguous) {
    Write-Output "BOOT_OK=0"
    Write-Output "WAITED_SECONDS=$waited"
    exit 2
}

Write-Warning "Timed out after $waited s waiting for sys.boot_completed=1."
Write-Output "BOOT_OK=0"
if (-not [string]::IsNullOrEmpty($targetSerial)) { Write-Output "SERIAL=$targetSerial" }
Write-Output "WAITED_SECONDS=$waited"
exit 2
