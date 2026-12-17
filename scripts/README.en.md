# Verification Scripts (scripts)

> **Language:** [中文](README.md) | **English**

This directory contains only helper scripts that can be read offline. It does not include adb / fastboot / drivers / firmware images and does not download anything automatically. Get `adb` and `fastboot` yourself from the official Android platform-tools and put them on `PATH`, or point to their location with a parameter.

> **Privacy warning: collected logs stay local only by default.** `collect_readonly.ps1` records the device serial number, build/baseband information, and saves raw output such as `getprop`, `dumpsys`, and `service call iphonesubinfo`; this content may include device identifiers, SIM/network information, or other personal data. Redact it before any public repository, screenshot, or chat (remove serial numbers, IMEI, phone numbers, Wi‑Fi/account/host names, etc.), and do not directly commit `pixel-verification-logs/` or any raw screenshots. The script itself does not write the host name, and `*_readonly_facts.json` contains no `host` field, but raw collection files must still be treated as sensitive data.

| Script | Purpose | Touches the device by default? |
| --- | --- | --- |
| `collect_readonly.ps1` | One read-only collection pass for acceptance evidence (properties, settings, battery, display, storage, sensor service, IMEI diagnostics, kernel information); writes a report and a facts JSON | Needs one ADB device in `device` state; read-only queries only — no reboot, no data wipe, no settings changes |
| `wait_for_boot.ps1` | Sparse polling until Android boot completes (`sys.boot_completed=1`) | Read-only queries; no reboot, no settings changes; the device disappearing during a reboot is expected |
| `run_official_flash.ps1` | Wraps the **unmodified** official `flash-all.bat` and logs the full run | **Dry-run** by default: starts no process, writes no files; only with `-Execute` does it actually run the official script |
| `analyze_screen_colors.py` | Offline statistics of mean/median RGB and dominant colors in the central region of screenshots | Purely offline; needs Python 3 + Pillow |
| `analyze_touch_trace.py` | Offline summarization of a `getevent` touch trace into per-touch statistics | Purely offline; standard library only |

All examples below are run from the repository root (`scripts` is a directory inside the repository; use your own clone location in practice). Both Windows PowerShell 5.1 and PowerShell 7 can run the `.ps1` files. If the execution policy blocks them, you can bypass it for this process only:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\collect_readonly.ps1
# or: pwsh -File .\scripts\wait_for_boot.ps1
```

Do not disable system security protection for this. Run `.py` files with `python .\scripts\<script-name>.py ...`.

## 1. collect_readonly.ps1 (read-only collection)

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\collect_readonly.ps1 -OutDir .\pixel-verification-logs
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\collect_readonly.ps1 -Serial <serial> -Adb <path-to-adb.exe> -OutDir <logs-dir>
```

| Parameter | Default | Description |
| --- | --- | --- |
| `-Serial` | Empty (auto) | Target device serial number. When empty, it auto-selects only if exactly one device in `adb devices` has `device` status; with 0 or several devices it warns and refuses to collect with exit code 2. An explicitly given serial that is not in `device` state is also refused (exit code 2). |
| `-Adb` | `adb` | adb executable name or path; by default it is found on `PATH`. |
| `-OutDir` | `.\pixel-verification-logs` | Output directory (relative to the current directory). Created only after the device check passes. |

- Only read-only queries are executed throughout: `adb version`, `adb devices -l`, `getprop`, `settings get`, `dumpsys`, `wm size/density`, `df -k /data`, `cat` (sysfs, `/proc/cmdline`), `uname -a`, `getenforce`, `service call iphonesubinfo 1`. No reboot, no install, no put/push, no settings writes.
- The timestamp `stamp` is local time in `yyyy-MM-dd_HHmmss` format. Output files:
  - `${stamp}_getprop.txt`: full raw `getprop`
  - `${stamp}_dumpsys_display.txt`, `${stamp}_sensorservice.txt`: raw dumpsys output
  - `${stamp}_readonly_report.txt`: sectioned text report (selected properties, settings, battery, display, `df`, IMEI diagnostics, kernel information)
  - `${stamp}_readonly_facts.json`: machine-readable facts; top-level keys are `captured_at`, `serial`, `adb_version`, `props`, `settings`, `battery`, `display`, `storage_df`, `imei_service_call`, `iphonesubinfo_dump`, `kernel` (no `host`). `battery.health_percent = round(charge_full / charge_full_design * 100, 2)`; if either value cannot be parsed, it is `null`.
- On success, the end of stdout:

```text
READONLY_OK
REPORT=<report path>
FACTS=<facts json path>
MODEL=<ro.product.model> DEVICE=<ro.product.device>
FLASH_LOCKED=<ro.boot.flash.locked> VERIFIED_BOOT=<ro.boot.verifiedbootstate>
OEM_UNLOCK_ALLOWED=<settings global oem_unlock_allowed>
BATTERY_HEALTH_PERCENT=<number or empty>
```

- Exit codes: `0` success; `2` refused by the device guard (adb list failed, no `device` device, multiple devices cannot be auto-selected, the given serial is not in `device` state); on this path `OutDir` is not created and no device command is sent; a missing `adb` or a failed query other than `AllowFail` ones is a PowerShell terminating error (non-zero).
- Notes: on some systems, queries such as `settings get`, `dumpsys`, and sysfs battery files may return nothing or lack permission (the script continues per `AllowFail`, with the corresponding value empty); `oem_unlock_allowed` reads the current Android global setting, not fastboot OEM unlock eligibility — eligibility still has to be checked in the bootloader per the official flow. Whether battery sysfs values are readable depends on kernel permissions.

## 2. wait_for_boot.ps1 (sparse wait for boot)

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\wait_for_boot.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\wait_for_boot.ps1 -Serial <serial> -TimeoutSeconds 300 -PollSeconds 8
```

| Parameter | Default | Description |
| --- | --- | --- |
| `-Serial` | Empty (auto) | Target serial number. When empty, polling accepts only exactly one device in `device` state; if several appear at the same time it warns immediately and exits 2 (it will not guess). While there is no `device` device yet, it keeps waiting. |
| `-Adb` | `adb` | adb executable name or path. |
| `-TimeoutSeconds` | `300` | Total timeout in seconds (fractions allowed, must be > 0). |
| `-PollSeconds` | `8` | Poll interval in seconds (fractions allowed, must be > 0); each interval actually sleeps — no busy-waiting. |

- Each round runs `adb devices -l`; only when the target is in `device` state does it run `adb -s <serial> shell getprop sys.boot_completed`, requiring the output to be exactly `1`.
- During a reboot the device is absent from the list, or in a non-`device` state such as `offline` / `unauthorized` / `recovery` — all expected; keep waiting. A temporary non-zero `adb devices` (e.g. adbd restarting) is also waited through.
- At most one progress line is printed per poll interval (printed early when the state changes), e.g. `[+0.0s] waiting for boot: device not present in adb; waiting for it to reappear`.
- Success (exit code `0`):

```text
BOOT_OK=1
SERIAL=<serial>
WAITED_SECONDS=<seconds, 0.1s rounded>
```

- Timeout (exit code `2`): first `Write-Warning` reports the timeout, then it outputs `BOOT_OK=0`, `SERIAL=<if known>`, `WAITED_SECONDS=...`.
- If `-Serial` is not given and several `device` devices appear at once (exit code `2`): output `BOOT_OK=0`, `WAITED_SECONDS=...` and exit immediately.
- `adb` not found or invalid parameters are ordinary PowerShell terminating errors (non-zero), not a “timeout”.
- It only waits for `sys.boot_completed=1`; it does not check build number/fingerprint/lock state. After boot, run `collect_readonly.ps1` again or whatever checks the official instructions require.

## 3. run_official_flash.ps1 (official flash-all wrapper)

> **High risk:** `-Execute` runs the official flash script: it requires the bootloader to be **unlocked beforehand by the user**, and it wipes all user data. This wrapper **neither unlocks nor relocks** the bootloader; both unlocking and relocking require explicit user consent and a separate fastboot operation. Whether to flash and whether to relock are up to the user. This wrapper does not download/verify firmware, check the model/serial number, confirm on your behalf, or modify the official script, and it contains no timeout/kill logic. During the run do not touch the phone, unplug the cable, run other adb/fastboot queries, or run a second flash command concurrently; do not relock in the middle of flashing.

```powershell
# Default dry-run: only validates and prints the plan; starts no process and creates no directories/logs
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\run_official_flash.ps1 -OfficialDir <dir-with-unmodified-flash-all.bat> -LogDir <logs-dir> -ToolsDir <platform-tools-dir>
# Add -Execute only after confirming everything is correct and the user has explicitly chosen to flash
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\run_official_flash.ps1 -OfficialDir <dir-with-unmodified-flash-all.bat> -LogDir <logs-dir> -ToolsDir <platform-tools-dir> -Execute
```

| Parameter | Required | Description |
| --- | --- | --- |
| `-OfficialDir` | Yes | Official package directory; must exist, be a directory, and contain `flash-all.bat`. The script only reads it; the child's working directory is this directory. |
| `-LogDir` | Yes | Log directory; if it exists it must not be a file. Dry-run does not create it; `-Execute` creates it as needed. |
| `-ToolsDir` | No | platform-tools directory containing `fastboot.exe`; its existence is checked, and its path is temporarily prepended to the child's `PATH` (affects only this process and its children; does not change user/system environment variables). |
| `-Fastboot` | No, default `fastboot` | Name or path of `fastboot.exe`. When given a path, it must exist and its filename must be `fastboot.exe` (the official batch script calls `fastboot` by name from `PATH`); when given a name, `ToolsDir` is checked first, then `PATH`. Giving only `-ToolsDir` and omitting `-Fastboot` uses the `fastboot.exe` in it. If neither is given, `fastboot.exe` must already be on `PATH`. |
| `-Execute` | No (switch) | Runs only when explicitly given; otherwise dry-run. |

**Dry-run (default)** validates the inputs and then outputs only the following; it does not call `Start-Process`, writes no logs, and exits with code `0`:

```text
DRY_RUN=1
OFFICIAL_DIR=<full path>
FLASH_ALL=<full path to flash-all.bat>
FASTBOOT=<full path to resolved fastboot.exe>
LOG_DIR=<full path; may not exist yet>
COMMAND=cmd.exe /d /c flash-all.bat
NOTE=No process started and no files written. Add -Execute to run the official flash-all.bat.
```

The 7 key-value lines above all use a fixed format, and the `NOTE` wording is fixed.

**Actual `-Execute` execution**:

- Child process: `%ComSpec%` (usually `cmd.exe`) with arguments `/d /c flash-all.bat`, working directory `OfficialDir`, `-NoNewWindow`, and stdin/stdout/stderr all redirected to files in `LogDir`. The official `flash-all.bat` file and directory are not modified; the wrapper itself never calls fastboot directly and does not unlock/relock.
- The stdin file contains only a single CRLF (`0D 0A`), used to get past the official script's trailing `Press any key to exit... / pause >nul`, so it will not block waiting for a keypress. stdout/stderr are redirected as-is (they contain plenty of serial numbers/device information), so treat them as sensitive logs.
- Log filenames: `${stamp}_flash-all_stdin.txt`, `${stamp}_flash-all_stdout.txt`, `${stamp}_flash-all_stderr.txt`, `${stamp}_flash-all_status.txt`. `stamp` is `yyyy-MM-dd_HHmmss`; if a log with the same name already exists within the same second, `stamp` gets `-2`, `-3`… appended to avoid overwriting old evidence.
- When the run ends (normally or abnormally) it always writes `_status.txt` and prints the same key-value lines to stdout:

```text
START_LOCAL=<local ISO-like time>
OFFICIAL_DIR=<...>
FLASH_ALL=<...>
FASTBOOT=<...>
LOG_DIR=<...>
COMMAND=cmd.exe /d /c flash-all.bat
STDIN_FILE=<...>
STDOUT_FILE=<...>
STDERR_FILE=<...>
STATUS_FILE=<...>
END_LOCAL=<...>
EXIT_CODE=<child exit code; blank if launch failed>
DURATION_SECONDS=<wall seconds, 1 decimal>
# Only on launch failure: an additional ERROR=<message>
```

- Exit codes: when `-Execute` launches successfully and finishes, it **returns the child's exit code unchanged** (`EXIT_CODE` has the same value; 0 only means the process exit code is 0 — whether flashing actually succeeded still has to be judged from the official output); launch failure or input validation failure is a terminating error or exits `1` after `ERROR=...`. Dry-run is always `0`.
- Failure/interruption notes: the script sets no timeout — do not kill the process or rerun just because it is taking long; if a tool call times out, first confirm whether the original process is still running and read `_status.txt`, then decide the next step.

## 4. analyze_screen_colors.py (central colors of a screenshot)

```powershell
python .\scripts\analyze_screen_colors.py path\to\shot1.png path\to\shot2.png
python .\scripts\analyze_screen_colors.py --margin 0.25 --top-colors 5 path\to\shot.png
```

- Dependencies: Python 3 + Pillow (`PIL`); no hard-coded paths. stdout is a JSON array with one object per input file, in the same order as the arguments.
- `--margin` (default `0.25`, range `0 <= margin < 0.5`): the fraction to remove from the **height** in total, half from the top and half from the bottom; **full width is kept**. The trimmed row count is `trim = round(height * margin / 2)`, and the box is `(0, trim, width, height - trim)`. The default 0.25 removes 12.5% from top and bottom (300 px each for 1080×2400), equivalent to the old script's `crop((0,300,w,h-300))` on 2400-high screenshots; other heights scale proportionally.
- `--top-colors` (default `5`, range `1..256`): the maximum number of dominant colors to output.
- The image is first converted to RGB (alpha is dropped); `central_region`'s `right`/`bottom` are exclusive bounds (Pillow crop box).

```json
[
  {
    "file": "path/to/shot.png",
    "width": 1080,
    "height": 2400,
    "central_region": {"left": 0, "top": 300, "right": 1080, "bottom": 2100, "margin": 0.25},
    "mean_rgb": [255.0, 0.0, 0.0],
    "median_rgb": [255.0, 0.0, 0.0],
    "dominant_colors": [{"rgb": [255, 0, 0], "share": 1.0}]
  }
]
```

- `mean_rgb`: arithmetic mean of each channel within the central region, rounded to 2 decimal places (list elements are floats). `median_rgb`: per-channel median (for an even number of pixels, the average of the two middle values), rounded to 2 decimal places.
- `dominant_colors`: sorted by pixel count descending, ties by RGB ascending; `rgb` is an integer `[r,g,b]`, and `share` is that color's share of the central-region pixels (rounded to 4 decimal places). When the central region has at most 262,144 distinct RGB values (covering solid-color and ordinary UI screenshots) this is an **exact count**; above that it falls back to Pillow median-cut quantization (at most `--top-colors` colors), giving approximate representative colors, with `share` being the post-quantization share and possibly slightly off.
- Exit codes: `0` on success; a missing/undecodable image gives `1` (stderr gets `error: ...`, stdout emits no partial JSON); invalid arguments (e.g., margin out of range, top-colors out of range, missing input) exit with `2` from argparse.

## 5. analyze_touch_trace.py (touch trace statistics)

```powershell
python .\scripts\analyze_touch_trace.py path\to\getevent-trace.txt
python .\scripts\analyze_touch_trace.py path\to\getevent-trace.txt -o path\to\summary.json
# The old positional-argument style is still accepted (equivalent to -o):
python .\scripts\analyze_touch_trace.py path\to\getevent-trace.txt path\to\summary.json
```

- Standard library only (`re`, `json`, `statistics`, `argparse`, `pathlib`). The input is a text trace from `adb shell getevent -lt ...`; stdout always prints a JSON summary (`ensure_ascii=False, indent=2`).
- `-o/--output OUT.json` can also write the same JSON to that file as UTF-8; without `-o` and without a positional output path **no file is written**. Giving both `-o` and the legacy positional output path exits with an argparse error (`2`).
- Parsing and statistics semantics follow the original script: only lines of the form `[time] EV_ABS|EV_KEY|EV_SYN code hex-value` are matched; `ABS_MT_TRACKING_ID / POSITION_X / POSITION_Y / PRESSURE / TOUCH_MAJOR` update state and illegal hex values are skipped; `BTN_TOUCH DOWN` opens a session, `UP` closes it (if an open session exists) and appends the final UP point; while touching, when a `SYN_REPORT` arrives with tracking id ≥ 0 and X/Y known, a sample point is appended; a session still open at end of file is also recorded; field names, bounds, and rounding digits are the same as in the original script.
- Top-level keys: `source` (input path string), `line_count`, `session_count`, `completed_sessions`, `total_syn_points`, `x_overall`, `y_overall`, `sessions`. Per-session fields: `n`, `t0`, `t1`, `dur_s`, `ended`, `line`, `xmin`, `xmax`, `ymin`, `ymax`, `mean_dt_s`, `max_dt_s`, `max_step_px`, `median_step_px` (with no points only `{"n": 0}`; a single-point session has `null` for step/interval fields).
- The only behavior fix: **an empty trace no longer throws `NameError` because `line_count` was undefined**; it returns an empty summary (`line_count: 0`, `session_count: 0`, `sessions: []`, etc.). Non-empty traces produce output identical field by field to the original script (checked against synthetic traces).
- Exit codes: `0` on success; `2` on argument errors; a missing input file, etc., is an uncaught Python exception (non-zero).

## 6. Old-script correspondence and test scope

- `analyze_screen_captures.py` (old script, hard-coded paths and filenames) has been replaced by the generic `analyze_screen_colors.py`; the old script is no longer provided in this directory.
- None of the scripts contains real device serial numbers, real user directories, or host names; `<serial>`, `<path-to-adb.exe>`, etc. in the examples are placeholders.
- Offline verification covers: PowerShell 5.1 syntax parsing; the collection guard and wait polling with a mock adb; the dry-run and `-Execute` pipeline of the safe wrapper around the official `flash-all.bat` (without touching a real phone); color statistics for solid-color/synthetic images; and field-by-field comparison of synthetic touch traces against the original script. **No flashing or collection was run on a real phone**; real-device behavior, vendor sysfs readability, and the actual `fastboot`/driver environment still need separate confirmation against the acceptance checklist.
