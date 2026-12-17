# 验证脚本（scripts）

> **语言 / Language：** **中文** | [English](README.en.md)

本目录只放离线可读的辅助脚本，不包含 adb / fastboot / 驱动 / 固件镜像，也不会自动下载任何东西。`adb` 与 `fastboot` 需自行从 Android 官方 platform-tools 获取并放到 `PATH`，或用参数指向其位置。

> **隐私警告：采集日志默认只留本机。** `collect_readonly.ps1` 会记录设备序列号、构建/基带信息，并保存 `getprop`、`dumpsys`、`service call iphonesubinfo` 等原始输出；这些内容可能包含设备标识、SIM/网络信息或其他个人数据。公开仓库、截图或聊天前请先脱敏（删除序列号、IMEI、手机号、Wi‑Fi/账号/主机名等），不要直接提交 `pixel-verification-logs/` 或任何原始截图。脚本本身不写主机名，`*_readonly_facts.json` 不含 `host` 字段，但原始采集文件仍按敏感数据对待。

| 脚本 | 用途 | 默认是否碰设备 |
| --- | --- | --- |
| `collect_readonly.ps1` | 一次只读采集验收证据（属性、设置、电池、显示、存储、传感器服务、IMEI 诊断、内核信息），写出报告和 facts JSON | 需要一台处于 `device` 状态的 ADB 设备；只读查询，不重启、不清数据、不改设置 |
| `wait_for_boot.ps1` | 稀疏轮询等待 Android 开机完成（`sys.boot_completed=1`） | 只读查询；不重启、不改设置；重启期间设备消失属预期 |
| `run_official_flash.ps1` | 包装**未修改**的官方 `flash-all.bat` 并完整记日志 | 默认 **dry-run**：不启动进程、不写文件；只有加 `-Execute` 才真正运行官方脚本 |
| `analyze_screen_colors.py` | 离线统计截图中部区域的平均/中位 RGB 与主色 | 纯离线；需要 Python 3 + Pillow |
| `analyze_touch_trace.py` | 离线汇总 `getevent` 触控轨迹为每段触摸的统计 | 纯离线；仅标准库 |

以下示例均从仓库根目录运行（`scripts` 是仓库内目录；实际以你的 clone 位置为准）。Windows PowerShell 5.1 与 PowerShell 7 均可运行 `.ps1`。若执行策略拦截，可只对本次进程使用：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\collect_readonly.ps1
# 或：pwsh -File .\scripts\wait_for_boot.ps1
```

不要为此关闭系统安全防护。`.py` 用 `python .\scripts\<脚本名>.py ...` 运行。

## 1. collect_readonly.ps1（只读采集）

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\collect_readonly.ps1 -OutDir .\pixel-verification-logs
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\collect_readonly.ps1 -Serial <serial> -Adb <path-to-adb.exe> -OutDir <logs-dir>
```

| 参数 | 默认 | 说明 |
| --- | --- | --- |
| `-Serial` | 空（自动） | 目标设备序列号。为空时只有恰好一台 `adb devices` 状态为 `device` 的设备才自动选择；0 台或多台都会警告并以退出码 2 拒绝采集。显式给出但不在 `device` 状态也拒绝（退出码 2）。 |
| `-Adb` | `adb` | adb 可执行文件名或路径；默认从 `PATH` 找。 |
| `-OutDir` | `.\pixel-verification-logs` | 输出目录（相对当前目录）。只有在设备检查通过后才会创建。 |

- 全程只执行只读查询：`adb version`、`adb devices -l`、`getprop`、`settings get`、`dumpsys`、`wm size/density`、`df -k /data`、`cat`（sysfs、`/proc/cmdline`）、`uname -a`、`getenforce`、`service call iphonesubinfo 1`。不 reboot、不 install、不 put/push、不写设置。
- 时间戳 `stamp` 为本地时间 `yyyy-MM-dd_HHmmss`。输出文件：
  - `${stamp}_getprop.txt`：完整原始 `getprop`
  - `${stamp}_dumpsys_display.txt`、`${stamp}_sensorservice.txt`：原始 dumpsys
  - `${stamp}_readonly_report.txt`：分节文本报告（含所选属性、设置、电池、显示、`df`、IMEI 诊断、内核信息）
  - `${stamp}_readonly_facts.json`：机器可读事实，顶层键为 `captured_at`、`serial`、`adb_version`、`props`、`settings`、`battery`、`display`、`storage_df`、`imei_service_call`、`iphonesubinfo_dump`、`kernel`（无 `host`）。`battery.health_percent = round(charge_full / charge_full_design * 100, 2)`；任一值不可解析时为 `null`。
- 成功时 stdout 末尾：

```text
READONLY_OK
REPORT=<report path>
FACTS=<facts json path>
MODEL=<ro.product.model> DEVICE=<ro.product.device>
FLASH_LOCKED=<ro.boot.flash.locked> VERIFIED_BOOT=<ro.boot.verifiedbootstate>
OEM_UNLOCK_ALLOWED=<settings global oem_unlock_allowed>
BATTERY_HEALTH_PERCENT=<number or empty>
```

- 退出码：`0` 成功；`2` 设备守卫拒绝（adb 列表失败、无 `device` 设备、多台设备不能自动选择、指定序列号不在 `device` 状态），此路径不创建 `OutDir` 也不发设备命令；`adb` 不存在或非 `AllowFail` 查询失败时为 PowerShell 终止错误（非 0）。
- 说明：`settings get`、`dumpsys`、sysfs 电池文件等查询在部分系统上可能无输出或无权限（脚本按 `AllowFail` 继续，对应值为空）；`oem_unlock_allowed` 读的是当前 Android 的全局设置，不是 fastboot OEM 解锁资格，解锁资格仍需按官方流程进 bootloader 查。电池 sysfs 数值是否可读取决于内核权限。

## 2. wait_for_boot.ps1（稀疏等待开机）

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\wait_for_boot.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\wait_for_boot.ps1 -Serial <serial> -TimeoutSeconds 300 -PollSeconds 8
```

| 参数 | 默认 | 说明 |
| --- | --- | --- |
| `-Serial` | 空（自动） | 目标序列号。为空时在轮询中只认恰好一台 `device` 状态设备；若同时出现多台，立即警告并退出 2（不会猜）。还没有任何 `device` 设备时继续等。 |
| `-Adb` | `adb` | adb 可执行文件名或路径。 |
| `-TimeoutSeconds` | `300` | 总超时秒数（可小数，必须 > 0）。 |
| `-PollSeconds` | `8` | 轮询间隔秒数（可小数，必须 > 0）；每次实际 sleep，不忙等。 |

- 每轮执行 `adb devices -l`；只有在目标处于 `device` 状态时才执行 `adb -s <serial> shell getprop sys.boot_completed`，要求输出恰为 `1`。
- 重启动期间设备不在列表、或处于 `offline` / `unauthorized` / `recovery` 等非 `device` 状态，都是预期情况，继续等；`adb devices` 临时非 0（如 adbd 重启）也继续等。
- 每个轮询间隔最多打印一行进度（状态变化时会提前打印），例如 `[+0.0s] waiting for boot: device not present in adb; waiting for it to reappear`。
- 成功（退出码 `0`）：

```text
BOOT_OK=1
SERIAL=<serial>
WAITED_SECONDS=<seconds, 0.1s rounded>
```

- 超时（退出码 `2`）：先 `Write-Warning` 报超时，再输出 `BOOT_OK=0`、`SERIAL=<若已知>`、`WAITED_SECONDS=...`。
- 未指定 `-Serial` 且同时有多台 `device` 设备（退出码 `2`）：输出 `BOOT_OK=0`、`WAITED_SECONDS=...` 并立即退出。
- `adb` 找不到或参数非法是正常的 PowerShell 终止错误（非 0），不是“超时”。
- 它只等待 `sys.boot_completed=1`，不校验构建号/指纹/锁状态；开机后请再运行 `collect_readonly.ps1` 或官方要求的检查。

## 3. run_official_flash.ps1（官方 flash-all 包装器）

 > **高风险：** `-Execute` 会运行官方刷机脚本：它要求引导加载程序**已由用户事先解锁**，且会清空全部用户数据。本包装器**既不解锁也不回锁**引导加载程序；解锁与回锁均需用户明确同意后另行用 fastboot 操作。是否刷机、是否回锁由用户决定。此包装器不下载/校验固件、不核对机型/序列号、不代你确认、不改写官方脚本，也不包含任何超时强杀逻辑。运行期间不要碰手机、拔线、开其他 adb/fastboot 查询或并发运行第二个刷机命令；刷机中途不要回锁。

```powershell
# 默认 dry-run：只检查与打印计划，不启动进程、不创建目录/日志
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\run_official_flash.ps1 -OfficialDir <dir-with-unmodified-flash-all.bat> -LogDir <logs-dir> -ToolsDir <platform-tools-dir>
# 确认无误且用户已明确选择刷机后，才加 -Execute
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\run_official_flash.ps1 -OfficialDir <dir-with-unmodified-flash-all.bat> -LogDir <logs-dir> -ToolsDir <platform-tools-dir> -Execute
```

| 参数 | 必需 | 说明 |
| --- | --- | --- |
| `-OfficialDir` | 是 | 官方包目录，必须存在、是目录，且含 `flash-all.bat`。脚本只读取它；child 的工作目录就是此目录。 |
| `-LogDir` | 是 | 日志目录；存在时不能是文件。dry-run 不创建；`-Execute` 时按需创建。 |
| `-ToolsDir` | 否 | 含 `fastboot.exe` 的 platform-tools 目录；存在性会校验，其路径会临时前置到 child 的 `PATH`（只影响本进程与其子进程，不改用户/系统环境变量）。 |
| `-Fastboot` | 否，默认 `fastboot` | `fastboot.exe` 的名字或路径。给路径时必须存在且文件名必须是 `fastboot.exe`（官方批处理按名字 `fastboot` 从 `PATH` 调用）；给名字时先查 `ToolsDir`，再查 `PATH`。只给 `-ToolsDir` 并省略 `-Fastboot` 即用其中的 `fastboot.exe`。两者都不给时要求 `PATH` 上已有 `fastboot.exe`。 |
| `-Execute` | 否（开关） | 只有显式给出才运行；否则 dry-run。 |

**Dry-run（默认）** 校验输入后只输出以下内容，不调用 `Start-Process`、不写日志、退出码 `0`：

```text
DRY_RUN=1
OFFICIAL_DIR=<full path>
FLASH_ALL=<full path to flash-all.bat>
FASTBOOT=<full path to resolved fastboot.exe>
LOG_DIR=<full path; may not exist yet>
COMMAND=cmd.exe /d /c flash-all.bat
NOTE=No process started and no files written. Add -Execute to run the official flash-all.bat.
```

以上 7 行键值均为固定格式，`NOTE` 文案固定。

**`-Execute` 实际执行**：

- 子进程：`%ComSpec%`（通常即 `cmd.exe`）参数 `/d /c flash-all.bat`，工作目录 `OfficialDir`，`-NoNewWindow`，stdin/stdout/stderr 全部重定向到 `LogDir` 中的文件。官方 `flash-all.bat` 文件与目录不被修改；包装器自身不直接调用 fastboot、不解锁/不回锁。
- stdin 文件只写入一个 CRLF（`0D 0A`），用于通过官方脚本末尾的 `Press any key to exit... / pause >nul`，不会阻塞等待按键。stdout/stderr 原样重定向（其中不乏序列号/设备信息），请按敏感日志处理。
- 日志文件名：`${stamp}_flash-all_stdin.txt`、`${stamp}_flash-all_stdout.txt`、`${stamp}_flash-all_stderr.txt`、`${stamp}_flash-all_status.txt`。`stamp` 为 `yyyy-MM-dd_HHmmss`；若同一秒内已有同名日志，`stamp` 追加 `-2`、`-3`… 避免覆盖旧证据。
- 运行结束（正常或异常）都会写 `_status.txt`，并把同样的键值行打印到 stdout：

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
# 仅启动失败时另有 ERROR=<message>
```

- 退出码：`-Execute` 成功启动并结束时**原样返回 child 的退出码**（`EXIT_CODE` 同值；0 仅表示进程退出码为 0，是否刷写成功仍需看官方输出）；启动失败/输入校验失败为终止错误或 `ERROR=...` 后退出 `1`。dry-run 固定 `0`。
- 失败/中断提示：脚本不设超时，不要因耗时长就杀进程或重跑；若工具调用超时，先确认原进程是否仍在运行并读取 `_status.txt`，再决定下一步。

## 4. analyze_screen_colors.py（截图中部颜色）

```powershell
python .\scripts\analyze_screen_colors.py path\to\shot1.png path\to\shot2.png
python .\scripts\analyze_screen_colors.py --margin 0.25 --top-colors 5 path\to\shot.png
```

- 依赖：Python 3 + Pillow（`PIL`）；无硬编码路径。stdout 为 JSON 数组，每个输入文件一个对象，顺序与参数一致。
- `--margin`（默认 `0.25`，范围 `0 <= margin < 0.5`）：要从**高度**上总共去掉的比例，上下各一半；**保留整宽**。裁剪行数 `trim = round(height * margin / 2)`，盒为 `(0, trim, width, height - trim)`。默认 0.25 即上下各去掉 12.5%（1080×2400 时为各 300 px），与旧脚本 `crop((0,300,w,h-300))` 对 2400 高截图等效；其他高度按比例缩放。
- `--top-colors`（默认 `5`，范围 `1..256`）：最多输出多少种主色。
- 图像会先转成 RGB（alpha 被丢弃）；`central_region` 的 `right`/`bottom` 为不包含的边界（Pillow crop 盒）。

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

- `mean_rgb`：中部区域内每个通道的算术平均，保留 2 位小数（列表元素为浮点数）。`median_rgb`：每通道中位数（偶数像素取中间两值的平均），保留 2 位小数。
- `dominant_colors`：按像素数降序、数量相同按 RGB 升序；`rgb` 为 `[r,g,b]` 整数，`share` 为该颜色占中部区域像素的比例（四舍五入到 4 位小数）。中部区域不同 RGB 值不超过 262,144 个时（覆盖纯色与普通 UI 截图）为**精确计数**；超过时退化为 Pillow median-cut 量化（最多 `--top-colors` 色），给的是近似代表色，`share` 为量化后比例，可能略有出入。
- 退出码：成功 `0`；图片不存在/无法解码为 `1`（stderr 写 `error: ...`，stdout 不输出半截 JSON）；参数非法（如 margin 越界、top-colors 越界、缺少输入）由 argparse 以 `2` 退出。

## 5. analyze_touch_trace.py（触控轨迹统计）

```powershell
python .\scripts\analyze_touch_trace.py path\to\getevent-trace.txt
python .\scripts\analyze_touch_trace.py path\to\getevent-trace.txt -o path\to\summary.json
# 旧版位置参数写法仍兼容（等价于 -o）：
python .\scripts\analyze_touch_trace.py path\to\getevent-trace.txt path\to\summary.json
```

- 仅用标准库（`re`、`json`、`statistics`、`argparse`、`pathlib`）。输入是 `adb shell getevent -lt ...` 的文本轨迹；stdout 始终打印 JSON 摘要（`ensure_ascii=False, indent=2`）。
- `-o/--output OUT.json` 可同时把同一份 JSON 以 UTF-8 写入文件；不写 `-o` 且无位置输出路径时**不写文件**。`-o` 与旧版位置输出路径同时给出会以 argparse 错误退出（`2`）。
- 解析与统计语义沿用原脚本：只匹配 `[时间] EV_ABS|EV_KEY|EV_SYN 代码 十六进制值` 行；`ABS_MT_TRACKING_ID / POSITION_X / POSITION_Y / PRESSURE / TOUCH_MAJOR` 更新状态，非法十六进制值跳过；`BTN_TOUCH DOWN` 开启一段、`UP` 结束（若存在打开段）并追加最后 UP 点；触摸中遇 `SYN_REPORT` 且 tracking id ≥ 0 且 X/Y 已知时追加采样点；文件结束时仍未闭合的段也记录；字段名、边界和舍入位数与原脚本相同。
- 顶层键：`source`（输入路径字符串）、`line_count`、`session_count`、`completed_sessions`、`total_syn_points`、`x_overall`、`y_overall`、`sessions`。每段字段：`n`、`t0`、`t1`、`dur_s`、`ended`、`line`、`xmin`、`xmax`、`ymin`、`ymax`、`mean_dt_s`、`max_dt_s`、`max_step_px`、`median_step_px`（无点时只有 `{"n": 0}`；单点段步长/间隔字段为 `null`）。
- 唯一行为修正：**空轨迹不再因 `line_count` 未定义而抛 `NameError`**，返回空摘要（`line_count: 0`、`session_count: 0`、`sessions: []` 等）。非空轨迹输出与原脚本逐字段一致（已用合成轨迹对照）。
- 退出码：成功 `0`；参数错误 `2`；输入文件不存在等为 Python 未捕获异常（非 0）。

## 6. 旧脚本对应与测试范围

- `analyze_screen_captures.py`（旧脚本，硬编码路径与文件名）由通用 `analyze_screen_colors.py` 取代；本目录不再提供旧脚本。
- 所有脚本均不含真实设备序列号、真实用户目录或主机名；示例中的 `<serial>`、`<path-to-adb.exe>` 等为占位符。
- 离线验证覆盖：PowerShell 5.1 语法解析、mock adb 下的采集守卫/等待轮询、官方 `flash-all.bat` 安全替代脚本的 dry-run 与 `-Execute` 管道（不接触真实手机）、纯色/合成图片的颜色统计、合成触控轨迹与原脚本逐字段对照。**未在真实手机上执行刷机或采集**；真机行为、厂商 sysfs 可读性和实际 `fastboot`/驱动环境需按验收清单另行确认。
