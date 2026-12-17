<#
.SYNOPSIS
  Run an existing official GrapheneOS flash-all.bat with full local logging.
.DESCRIPTION
  Dry run is the default: the script validates inputs, prints the plan, starts
  no process, and writes no files. Pass -Execute to actually run the official
  flash-all.bat that already exists in -OfficialDir.

  The official script and its directory are never modified. The child process is
  cmd.exe /d /c flash-all.bat with working directory OfficialDir, stdin from a
  CRLF file, and stdout/stderr redirected into timestamped files in -LogDir.
  GrapheneOS flash-all.bat may stop at "Press any key to exit..." (pause), which
  the CRLF stdin satisfies. -ToolsDir (containing fastboot.exe) and/or -Fastboot
  (path to fastboot.exe) are optional; if omitted, fastboot is looked up on PATH.

  Exit code: the child exit code in -Execute mode; 0 for dry-run; 1 if inputs are
  invalid or the child could not be launched (PowerShell terminating error).

  THE OFFICIAL FLASH IS HIGH RISK: it requires the bootloader to be ALREADY
  UNLOCKED by the user and erases all user data. This wrapper neither unlocks nor
  relocks the bootloader; the user separately performs unlock/lock via fastboot
  only after explicit consent. The wrapper does not choose, download, or validate
  the firmware image and does not verify the device model. Confirm the phone
  serial, firmware directory, and your backup before using -Execute.

.EXAMPLE
  .\run_official_flash.ps1 -OfficialDir .\grapheneos\shiba-install-YYYYMMDDHH -LogDir .\logs -ToolsDir .\platform-tools
.EXAMPLE
  .\run_official_flash.ps1 -OfficialDir .\grapheneos\shiba-install-YYYYMMDDHH -LogDir .\logs -ToolsDir .\platform-tools -Fastboot .\platform-tools\fastboot.exe -Execute
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$OfficialDir,
    [Parameter(Mandatory = $true)][string]$LogDir,
    [string]$ToolsDir = '',
    [string]$Fastboot = 'fastboot',
    [switch]$Execute
)

$ErrorActionPreference = 'Stop'

# --- Validate official script (read-only checks; never edit these files) -----
if (-not (Test-Path -LiteralPath $OfficialDir -PathType Container)) {
    throw "OfficialDir not found or not a directory: $OfficialDir"
}
$officialFull = (Resolve-Path -LiteralPath $OfficialDir).Path
$flashAll = Join-Path $officialFull 'flash-all.bat'
if (-not (Test-Path -LiteralPath $flashAll -PathType Leaf)) {
    throw "flash-all.bat not found in OfficialDir: $flashAll"
}

# --- Resolve fastboot; flash-all.bat calls it by name from PATH --------------
function Resolve-FastbootInfo {
    param([string]$ToolsDir, [string]$Fastboot)
    $dirs = New-Object System.Collections.Generic.List[string]
    $toolsFull = ''
    if ($ToolsDir -ne '') {
        if (-not (Test-Path -LiteralPath $ToolsDir -PathType Container)) { throw "ToolsDir not found or not a directory: $ToolsDir" }
        $toolsFull = (Resolve-Path -LiteralPath $ToolsDir).Path
        $dirs.Add($toolsFull)
    }
    $name = if ([string]::IsNullOrWhiteSpace($Fastboot)) { 'fastboot' } else { $Fastboot }
    $resolved = $null
    if ($name -match '[\\/]' -or (Test-Path -LiteralPath $name -PathType Leaf)) {
        if (-not (Test-Path -LiteralPath $name -PathType Leaf)) { throw "fastboot executable not found: $name" }
        $candidate = (Resolve-Path -LiteralPath $name).Path
        if ((Split-Path -Leaf $candidate) -ine 'fastboot.exe') {
            throw "-Fastboot must point to fastboot.exe because flash-all.bat resolves the name 'fastboot' from PATH: $candidate"
        }
        $resolved = $candidate
        $parent = Split-Path -Parent $resolved
        if (-not $dirs.Contains($parent)) { $dirs.Insert(0, $parent) }
    } else {
        $exeName = if ($name -match '\.exe$') { $name } else { "$name.exe" }
        foreach ($dir in @($dirs)) {
            $candidate = Join-Path $dir $exeName
            if (Test-Path -LiteralPath $candidate -PathType Leaf) {
                $resolved = (Resolve-Path -LiteralPath $candidate).Path
                break
            }
        }
        if ($null -eq $resolved) {
            $cmd = Get-Command -Name $exeName -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($null -ne $cmd -and (Test-Path -LiteralPath $cmd.Source -PathType Leaf)) {
                $resolved = $cmd.Source
                $parent = Split-Path -Parent $resolved
                if (-not $dirs.Contains($parent)) { $dirs.Insert(0, $parent) }
            }
        }
    }
    if ($null -eq $resolved) {
        throw "fastboot not found. Provide -ToolsDir <directory containing fastboot.exe>, -Fastboot <path to fastboot.exe>, or add fastboot to PATH."
    }
    return [pscustomobject]@{ FastbootPath = $resolved; ToolsDir = $toolsFull; PathDirs = $dirs.ToArray() }
}

$fb = Resolve-FastbootInfo -ToolsDir $ToolsDir -Fastboot $Fastboot
$fastbootPath = $fb.FastbootPath

# --- Validate log directory path (creation happens only with -Execute) -------
if ([string]::IsNullOrWhiteSpace($LogDir)) { throw 'LogDir must not be empty.' }
$logDirFull = [System.IO.Path]::GetFullPath($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($LogDir))
if (Test-Path -LiteralPath $logDirFull -PathType Leaf) { throw "LogDir exists and is a file, not a directory: $logDirFull" }

# --- Dry run (default) -------------------------------------------------------
if (-not $Execute) {
    Write-Output 'DRY_RUN=1'
    Write-Output "OFFICIAL_DIR=$officialFull"
    Write-Output "FLASH_ALL=$flashAll"
    Write-Output "FASTBOOT=$fastbootPath"
    Write-Output "LOG_DIR=$logDirFull"
    Write-Output 'COMMAND=cmd.exe /d /c flash-all.bat'
    Write-Output 'NOTE=No process started and no files written. Add -Execute to run the official flash-all.bat.'
    exit 0
}

# --- Execute (explicit opt-in only) ------------------------------------------
if (-not (Test-Path -LiteralPath $logDirFull -PathType Container)) {
    [void](New-Item -ItemType Directory -Path $logDirFull -Force)
}

# Avoid overwriting an earlier run's evidence if invoked twice in the same second.
$stamp = Get-Date -Format 'yyyy-MM-dd_HHmmss'
$suffix = ''
$n = 1
while ($true) {
    $collision = $false
    foreach ($kind in @('stdin', 'stdout', 'stderr', 'status')) {
        if (Test-Path -LiteralPath (Join-Path $logDirFull "${stamp}${suffix}_flash-all_${kind}.txt")) { $collision = $true }
    }
    if (-not $collision) { break }
    $n++
    $suffix = "-$n"
}

$stdinPath = Join-Path $logDirFull "${stamp}${suffix}_flash-all_stdin.txt"
$stdoutPath = Join-Path $logDirFull "${stamp}${suffix}_flash-all_stdout.txt"
$stderrPath = Join-Path $logDirFull "${stamp}${suffix}_flash-all_stderr.txt"
$statusPath = Join-Path $logDirFull "${stamp}${suffix}_flash-all_status.txt"

# The batch ends with "pause >nul"; feed a single CRLF so it does not block.
[System.IO.File]::WriteAllBytes($stdinPath, [byte[]](0x0D, 0x0A))

$commandText = 'cmd.exe /d /c flash-all.bat'
$statusLines = @()
$statusLines += "START_LOCAL=$((Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK'))"
$statusLines += "OFFICIAL_DIR=$officialFull"
$statusLines += "FLASH_ALL=$flashAll"
$statusLines += "FASTBOOT=$fastbootPath"
$statusLines += "LOG_DIR=$logDirFull"
$statusLines += "COMMAND=$commandText"
$statusLines += "STDIN_FILE=$stdinPath"
$statusLines += "STDOUT_FILE=$stdoutPath"
$statusLines += "STDERR_FILE=$stderrPath"
$statusLines += "STATUS_FILE=$statusPath"

# Make fastboot.exe discoverable inside the official batch (child process only;
# the persistent user/machine PATH is untouched).
$pathPrefix = @($fb.PathDirs | Where-Object { $_ }) -join ';'
if ($pathPrefix -ne '') { $env:PATH = "$pathPrefix;$env:PATH" }

$exitCode = $null
$failure = $null
$proc = $null
$clock = [System.Diagnostics.Stopwatch]::StartNew()
try {
    $proc = Start-Process -FilePath $env:ComSpec -ArgumentList @('/d', '/c', 'flash-all.bat') -WorkingDirectory $officialFull -RedirectStandardInput $stdinPath -RedirectStandardOutput $stdoutPath -RedirectStandardError $stderrPath -PassThru -NoNewWindow -ErrorAction Stop
    $null = $proc.Handle
    $proc.WaitForExit()
    $exitCode = $proc.ExitCode
    if ($null -eq $exitCode) { $proc.WaitForExit(); $exitCode = $proc.ExitCode }
} catch {
    $failure = $_.Exception.Message
    if ($null -ne $proc) {
        try { if (-not $proc.HasExited) { $proc.Kill() } } catch { }
    }
} finally {
    $clock.Stop()
    $statusLines += "END_LOCAL=$((Get-Date).ToString('yyyy-MM-ddTHH:mm:ssK'))"
    if ($null -ne $exitCode) { $statusLines += "EXIT_CODE=$exitCode" } else { $statusLines += 'EXIT_CODE=' }
    $statusLines += "DURATION_SECONDS=$([math]::Round($clock.Elapsed.TotalSeconds, 1))"
    if ($null -ne $failure) { $statusLines += "ERROR=$failure" }
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllLines($statusPath, [string[]]$statusLines, $utf8NoBom)
    if ($null -ne $proc) { $proc.Dispose() }
}

$statusLines | ForEach-Object { Write-Output $_ }
if ($null -ne $failure) {
    Write-Warning "Could not run flash-all.bat: $failure"
    exit 1
}
exit ([int]$exitCode)
