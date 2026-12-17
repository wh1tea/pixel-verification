# 排障手册：症状 → 怎么做

> **语言 / Language：** **中文** | [English](troubleshooting.en.md)

> 配套 [新手指南](beginner-guide.md)、[检查清单](checklists.md)、[隐私与清理](privacy-and-cleanup.md)、[GrapheneOS 指南](grapheneos.md)。这里记的是本次真实流程里踩过或碰到的坑；先看现象、先收集证据，再决定动作。
>
> **先记三句话**：① 拿不准就停，**不要反复试破坏性命令**；② `IN_SERVICE` 不等于能打电话，**实际拨通才算**；③ 超时只记“受阻/等待”，不要凭感觉判“硬件坏了”。

## 快速索引

| 编号 | 典型症状 | 先做什么 |
| --- | --- | --- |
| [T1](#t1-症状连着电脑却看不到-adb-设备先查-usb-模式与网络共享ncm) | 插了线，`adb devices` 空；电脑多了个网络连接 | 关 USB 网络共享/NCM，改用文件传输，检查线材/直连 |
| [T2](#t2-症状adb-devices-显示-unauthorized--授权弹窗不出现或点不动) | `unauthorized`、弹窗不出 | 解锁屏幕、重新授权、重启 adb server |
| [T3](#t3-症状重启进-bootloader清数据后-adb-devices-是空的) | 重启/刷后/重启向导期间 `adb devices` 空 | 分清是正常等待、bootloader 还是需要重新授权 |
| [T4](#t4-症状powershell-报命令找不到引号路径或除法被当成文件名) | `adb` 不识别、`abd` 拼错、引号/路径/除法报错 | `.adb` 或 PATH，分步读值再算，复杂命令用脚本 |
| [T5](#t5-症状oem-解锁开关是灰的--oem_unlock_allowed-返回-null) | `oem_unlock_allowed` 为 `null`、开关灰 | 以 `fastboot flashing get_unlock_ability` 为决定性读数 |
| [T6](#t6-症状清数据后的设置向导卡住或过不了-google-登录) | 清空后卡在 Welcome/Google 设置 | 先不登录、不插卡；由你处理网络/代理；重开 USB 调试 |
| [T7](#t7-解锁回锁会清数据green-与-yellow-什么时候是预期) | 解锁 orange？回锁不是 green？GrapheneOS 是 yellow？ | 按阶段对照预期；只做官方流程；异常立即停 |
| [T8](#t8-症状ota-后访问不了-google代理显示已停止wifi-自己连到计费网络) | 升级后 Google 不通、Clash 已停止、Wi‑Fi 自动连到计量网络 | 网络/代理环境问题；由你恢复代理或切网；不改你的配置 |
| [T9](#t9-症状ota-下载安装很慢像卡住) | OTA 很慢/长时间没动静 | 保持接电，别切网/重启；本次 3.18 GB 用了 22 分 49 秒 |
| [T10](#t10-症状有信号数据正常甚至-in_service但拨号一直-dialing-不接通含刷-grapheneos-后) | 拨号卡 Calling/DIALING 不接通（原厂初期、刷 GrapheneOS 后） | 查 SIM/VoLTE/运营商覆盖设置；实际拨通才算 |
| [T11](#t11-症状在-sim-设置里翻不到-volte运营商开关carrier-settings-overrides藏在搜索里) | SIM 页找不到 VoLTE/运营商增强开关 | 设置搜索 `carrier` → `Carrier settings overrides` |
| [T12](#t12-症状要不要装-shizuku--ims--pixelvolte5g-等第三方通话辅助) | 想装第三方工具修通话 | 先native 设置；只在你明确同意后；记录风险/残留 |
| [T13](#t13-红线速查这些情况立刻停手) | 任何异常/不确定/越界操作 | 停、留证、问人、写报告 |

> 索引里的锚点只是方便定位；点不动时直接搜索 `T1`…`T13`。

---

### T1 症状：连着电脑却看不到 adb 设备——先查 USB 模式与网络共享（NCM）

**你会看到**

- `adb devices` 下面空的；或手机只显示在充电，Windows 设备管理器却多出一个 NCM/RNDIS 之类的“网络适配器”。
- 手机能上网/能共享网络给电脑，但 adb 根本看不到手机，或连接时好时坏。

**为什么**：USB 网络共享（USB tethering）在 Windows 上常表现为 NCM/RNDIS 网卡，它是“让电脑借手机网络”，和 adb 调试通道不是一回事；开了共享或选了不对的 USB 模式，可能干扰 adb 枚举。本次环境里就遇到过 NCM/USB 网络共享与 adb 打架的情况。

**怎么做**

1. 在手机通知栏点“USB 已连接/正在通过 USB 充电”这条通知，把 USB 用途改成 **文件传输（File transfer / Android Auto）** 之类可传数据的模式；**关闭“USB 网络共享”**。
2. 换一根确认能传数据、不是“仅充电”的线；直连电脑 USB 口，尽量不经过扩展坞/ hub。
3. Windows 设备管理器里若看到 NCM/RNDIS 虚拟网卡或未知设备：先确认 USB 网络共享已关；不要一上来乱卸驱动、装来源不明的“一键驱动”。确需官方驱动时，用 Google 官方 Android USB Driver 并只在必要时安装。
4. 再看 `adb devices`：显示 `unauthorized` → 转 [T2](#t2-症状adb-devices-显示-unauthorized--授权弹窗不出现或点不动)；仍为空 → 检查“开发者选项 > USB 调试”是否真的开着、弹窗是否被忽略、屏幕是否解锁。

**不要做**：不要为了找设备去改 Wi‑Fi/代理/VPN；不要点来源不明的“USB 网络共享修复工具”。
**留证**：保存 `adb devices` 原文、设备管理器截图（遮掉电脑名/用户名/其他设备）。

---

### T2 症状：adb devices 显示 unauthorized / 授权弹窗不出现或点不动

**你会看到**：`adb devices` 显示 `<序列号> unauthorized` 或 `offline`；电脑上命令报 `device unauthorized`；手机插拔后没有“允许 USB 调试吗？”弹窗。

**为什么会这样**：这台电脑的 RSA 调试授权还没被手机接受；**解锁/回锁/清数据后授权必然消失**，必须重新打开 USB 调试并点允许。本次清空后的 13:16 就遇到 `unauthorized`，13:17 执行 `adb kill-server`/`start-server` 并点允许后恢复为 `device`。

**怎么做**

1. **先解锁手机屏幕**，保持在桌面/设置页；USB 线重新插一次；USB 模式设为文件传输。
2. 下拉通知，点“正在通过 USB 充电/调试”通知，确认没有停在“仅充电”；看屏幕有没有“允许 USB 调试吗？”弹窗 → 勾选“始终允许使用这台计算机进行调试” → 点**允许**。弹窗由你本人点，Agent 不代点。
3. 弹窗一直不出现：进入 设置 > 系统 > 开发者选项 → **撤销 USB 调试授权**（这会清掉旧电脑的授权；做完重新插拔）→ 重新插线 → 等弹窗。必要时先在开发者选项里关一下 USB 调试再开。
4. 仍在 `unauthorized`/`offline`：在电脑上执行 `adb kill-server`，再 `adb start-server`，再 `adb devices`；确认 `adb` 版本不过旧；只连一台设备，避免多设备干扰。
5. 若 `adb devices` 直接为空（不是 unauthorized）→ 回 [T1](#t1-症状连着电脑却看不到-adb-设备先查-usb-模式与网络共享ncm)。

**不要做**：不要在未看手机屏幕时反复执行 `adb shell`；不要把别的电脑上的 `adbkey` 拷来“跳过授权”。
**留证**：修正前后的 `adb devices` 输出、时间戳（不要公开完整序列号，公开时打码）。

---

### T3 症状：重启、进 bootloader、清数据后 adb devices 是空的

**先判断现在处于哪个阶段**——不同阶段“看不到 adb”有不同含义：

| 现在的情况 | adb 空正常吗 | 该怎么办 |
| --- | --- | --- |
| 刚 `adb reboot` / `fastboot reboot` / OTA 重启，屏幕在开机动画 | **正常**。本次 OTA 后重启 19:01:40 → 19:03:05 完成（约 85 秒）；刚解锁/回锁/首次开机可能更久 | 等；不要反复插拔或每隔几秒刷命令。Agent 用稀疏等待（如 `scripts/wait_for_boot.ps1`，默认 8 秒轮询、300 秒超时；退出码 0＝已开机，2＝超时；详见 [scripts/README.md](../scripts/README.md)） |
| 手机停在 bootloader / FASTBOOT MODE 界面 | **正常**，这时本就不用 adb | 用 `fastboot devices` 看；`fastboot getvar ...`/`flashing` 命令都在这里执行；若 fastboot 也看不到 → 查线/模式/驱动，见 T1 |
| 刚清数据，手机在 Welcome/设置向导 | 没有 adb 授权，需要先完成向导并重开 USB 调试 | 按 [T6](#t6-症状清数据后的设置向导卡住或过不了-google-登录) 过向导 → 开发者选项 → USB 调试 → 点允许（[T2](#t2-症状adb-devices-显示-unauthorized--授权弹窗不出现或点不动)） |
| 系统已进桌面，但还是 `unauthorized` | 不算空，是授权问题 | 回 [T2](#t2-症状adb-devices-显示-unauthorized--授权弹窗不出现或点不动) |
| 屏幕长时间黑屏/反复重启/超过预期好几分钟毫无进展 | **不正常信号** | 先停，不要再刷/再锁；记录现象和时间，问人；见 [T7](#t7-解锁回锁会清数据green-与-yellow-什么时候是预期)、[T13](#t13-红线速查这些情况立刻停手) |

**Agent 等待纪律**：长操作前先告诉用户大概等多久、什么现象正常；用低频轮询（15–30 秒级汇总，不刷屏、不每秒 `adb devices`、不循环截图）；长输出落盘只回摘要。**超时是 `blocked` 或仍等待，不是 `fail`**。详见 [agent-wait-and-token.md](agent-wait-and-token.md)。
**不要做**：OTA 安装/重启、刷机、首次开机期间拔线、拔电池（不可拆）或强制重启除非人明确要求；不要把“adb 空”当成设备变砖。

---

### T4 症状：PowerShell 报命令找不到、引号/路径或“除法”被当成文件名

**你会看到**

- `adb : 无法将“adb”项识别为 cmdlet...`，或把 `adb` 打成 `abd` 后同样报错。
- 带空格的路径没加引号直接报错；命令里的 `>`、`|` 被 PowerShell 抢先解释；
- 看到 `cat: ...: No such file or directory`，原因却是把 `a ÷ b`（除法算式）当成了一个文件路径。

**为什么**：PowerShell 不会自动从当前目录加载 `adb.exe`；它和 cmd 的引号/转义规则也不一样；`adb shell cat` 后面只能接**手机里的文件路径**，不是算术表达式。

**怎么做**

1. **确认用的是哪个 adb**：在 platform-tools 解压目录里运行要加 `.\` 前缀，或者把该目录加入 PATH 后直接用 `adb`。注意拼写（本次真实笔误 `abd`）：

```powershell
.\adb version
.\adb devices
& "<platform-tools 解压目录>\adb.exe" devices
```

1. **路径有空格**：用引号包住可执行文件完整路径，并以 `&` 调用（见上）；手机内部路径在 `adb shell` 后不要加 Windows 盘符。
2. **不要写 `cat a ÷ b`**：电池健康要**分别**读出两个文件再在电脑上算，例如：

```powershell
$full = [int](adb shell cat /sys/class/power_supply/battery/charge_full)
$design = [int](adb shell cat /sys/class/power_supply/battery/charge_full_design)
[math]::Round(100 * $full / $design, 2)
```

1. **少写复杂单行命令**：需要引号/管道/重定向时，优先用仓库脚本（`scripts/collect_readonly.ps1` 等）并在 [scripts/README.md](../scripts/README.md) 查参数；脚本默认输出目录、`-OutDir`、`-Serial` 等以该 README 为准。若 `.ps1` 被执行策略拦住，按 README 的运行方式或请 Agent 说明，不要为跑一个脚本就关闭系统安全防护。
2. 保存输出时用 UTF‑8（例如 `| Tee-Object -FilePath <日志文件>` 或 `Out-File -Encoding utf8`），长日志只读摘要；**原始日志可能含序列号和原始 dumpsys，公开前必须脱敏**。

**不要做**：不要把 PowerShell 报错全归咎于手机；不要复制网上带奇怪引号/转义符的整段命令直接跑；不要改 `ExecutionPolicy` 来路不明的脚本。
**留证**：完整命令（脱敏路径/用户名）+ 原始错误行；并记下退出码。

---

### T5 症状：OEM 解锁开关是灰的 / oem_unlock_allowed 返回 null

**你会看到**：

- `adb shell settings get global oem_unlock_allowed` 返回 **`null`**；
- 或“开发者选项”里的“OEM 解锁”是灰的、点不了。

**先别误解 `null`**：`null` 表示这个设置键不存在/未赋值，**不是“off/关闭”**。本次原厂 Android 15 上它一直是 `null`，但用户表示 OEM 开关一直开着，且 bootloader 里 `fastboot flashing get_unlock_ability` 为 `1`；**决定性的检查在 bootloader，不在这个设置键**。真正执行解锁后它被重置为 `null` 也正常。

**开关是灰的怎么办**：常见原因是手机还没联网/未登录 Google 账号并保持一段时间，或者没设置锁屏 PIN。是否登录账号、设什么 PIN 都由**你**决定和操作；Agent 不碰密码、验证码、账号。某些运营商定制机可能限制解锁——本次未覆盖其它机型/运营商，若最终读数为 `0`，不要尝试绕过。

**正确读法（只读，不清数据）**：

```text
adb reboot bootloader
fastboot devices
fastboot flashing get_unlock_ability
fastboot getvar unlocked
fastboot reboot
```

- 返回 **`1`** → 具备解锁资格（本次实测）；返回 `0`、空、读不到 → **不要解锁**，停下来记录、问人（见 [T13](#t13-红线速查这些情况立刻停手)）。
- 正常未解锁原厂机 `unlocked` 应为 `no`。如果已是 `yes`，说明之前解锁过，别按“全新未动过”的假设继续，先告诉用户/核实来源。
- 想了解完整解锁→回锁流程与预期状态见 [T7](#t7-解锁回锁会清数据green-与-yellow-什么时候是预期) 和 [检查清单 C 组](checklists.md#c-解锁回锁可选破坏性仅明确同意)。

---

### T6 症状：清数据后的设置向导卡住，或过不了 Google 登录

**你会看到**：解锁或回锁清空后，手机回到 Welcome 欢迎页；选完语言/Wi‑Fi 后卡在“正在检查更新/登录 Google/从旧手机拷贝”之类步骤，或提示无法连接；同时发现 USB 调试授权、Wi‑Fi、开发者选项都没了。

**为什么**：清数据会清掉账号、Wi‑Fi/代理、开发者选项和 USB 调试授权；部分设置步骤需要访问 Google/网络，如果你的网络环境访问 Google 需要代理，向导就可能卡住。本次解锁后重做向导时就借助了用户手动配置的代理才通过，随后在 13:16 重新开启 USB 调试和 USB 用途设置。

**怎么做**

1. **先不登录 Google 账号、不恢复备份、不插 SIM**：验机不需要账号；登录后以后恢复出厂可能触发 FRP 账号锁。向导里能跳过/稍后设置的先跳过。
2. 连一个可用的 Wi‑Fi（由你选择）；如果你的环境需要代理才能过 Google 向导，**由你配置手机代理**，Agent 不代改代理/VPN/Wi‑Fi；也可以先试不联网/离线继续（不同系统版本选项不同，能继续就继续）。
3. 通过向导进桌面后：设置 > 关于手机 > 连点版本号 7 次开开发者选项 → 开 USB 调试 → 插线、解锁屏幕、点“允许”（见 [T2](#t2-症状adb-devices-显示-unauthorized--授权弹窗不出现或点不动)）。
4. 需要 `adb` 时把 USB 用途设为文件传输、关 USB 网络共享（[T1](#t1-症状连着电脑却看不到-adb-设备先查-usb-模式与网络共享ncm)）。
5. 若向导提供“跳过/稍后”，优先跳过；若确实卡死，重启一次再试并在报告中记为等待/受阻；仍不行就停下来问人，记录卡在哪一步的截图（遮账号/号码）。

**不要做**：不要为了过向导去乱装来源不明工具；不要把 Google 密码/验证码发到聊天；不要反复恢复出厂/解锁尝试。

---

### T7 解锁/回锁会清数据；green 与 yellow 什么时候是预期

**你会看到**

- 解锁后开机，屏幕出现警告（orange 状态），担心“是不是坏了/不安全”；
- 回锁原厂系统后，`verifiedbootstate` 不是 `green`；
- 刷了官方 GrapheneOS 并回锁后，看到 **`yellow`**，吓一跳。

**先看对照表**（本次 Pixel 8 实测）：

| 阶段 / 系统 | `ro.boot.flash.locked` 等 | `verifiedbootstate` | `vbmeta.device_state` | 是否预期 |
| --- | --- | --- | --- | --- |
| 原厂系统、未解锁（B 组基线） | `locked=1` / `unlocked:no` | **green** | `locked` | ✅ 预期 |
| 已解锁（原厂解锁后，或刷机解锁态） | `locked=0` | **orange** | `unlocked` | ✅ 预期（解锁态；orange 警告正常） |
| 原厂系统回锁成功（C 组目标） | `locked=1` / `unlocked:no` | **green** | `locked` | ✅ 唯一预期：回锁原厂必须回到 green |
| 官方 GrapheneOS 刷入并回锁（J 组） | `locked=1` / `unlocked:no` | **yellow** | `locked` | ✅ 预期（GrapheneOS 用自定义 AVB 公钥；**不是失败、不是没锁**） |
| `red`、回锁后仍 `orange`/`unlocked`、无法启动等 | — | — | — | ❌ 异常：停、留证、问人 |

**关键规则**

- **解锁和回锁各会清空数据一次**（C 组两次）。回锁**只允许**：完整、未修改的原厂系统（预期 green），或按官方流程刷入的 GrapheneOS（预期 yellow）。
- **绝不要在刷了非官方镜像、改过系统分区/root 后回锁**；不要用 `fastboot flashing unlock_critical`、`fastboot oem ...`、`fastboot erase ...`、手敲零散 `fastboot flash ...`；不要用第三方镜像。
- 手机上的警告页确认（Yes/No）必须由**你本人按音量键**；Agent 只发命令、记输出。
- **不要为了让 yellow 变 green 反复解锁/回锁/刷机**。yellow 是 GrapheneOS 锁定态的正常结果；强行追求 green 只会增加变砖/丢数据风险。
- 万一回锁后状态不对或无法启动：**立即停下**，保存屏幕照片、命令输出和时间；不要连续尝试第二次、第三次回锁/刷写。官方 Android Flash Tool 只作为最后恢复手段，并且要你明确同意后按官方文档做。

**本次实测**：C 组用户明确同意后 `fastboot flashing unlock` → `OKAY [0.014s]` → 清空 → `locked=0/orange/unlocked` → 回锁 `OKAY [0.194s]` → 再次清空 → `locked=1/green/locked`，能正常开机。J 组用户单独明确选择后，官方包 `flash-all` 退出码 0（158.9 秒）→ 回锁 → 最终 `locked=1` / **yellow** / `locked` / SELinux Enforcing，能正常开机。

**留证**：`getprop ro.boot.flash.locked`、`ro.boot.verifiedbootstate`、`ro.boot.vbmeta.device_state`、`fastboot getvar unlocked` 的日志与截图（遮序列号）。完整步骤、验签与风险见 [grapheneos.md](grapheneos.md)。

---

### T8 症状：OTA 后访问不了 Google，代理显示“已停止”，Wi‑Fi 自己连到计费网络

**你会看到**：系统更新并重启后，浏览器打不开 Google/Play 等；你的代理 App（本次是 Clash Meta for Android）显示“**已停止**”“配置 **未选择**”；手机自动连到了另一个 Wi‑Fi，而那个网络被标为**计费网络（metered）**，随后弹出“Using metered Wi‑Fi / Continue / Switch network”对话框；直连 Google 不通。

**为什么**：升级重启后，代理 App 可能没有自动启动/配置丢失；系统又自动连到了被标记为计费网络的 Wi‑Fi。这属于**网络/代理环境变化**，不是手机硬件故障的证据。本次升级前代理是开着的、Wi‑Fi 连着；升级后代理停了、自动连到了计费网络，于是直连 Google 失败。

**怎么做**

1. 先确认“网络本身是否通”：切到移动数据或另一个可信 Wi‑Fi，访问一个普通网站/看默认网络是否 VALIDATED（本次移动数据 LTE 实测可上网）；区分“完全没网”与“只是访问 Google/Play 不通”。
2. 如果你的环境访问 Google 需要代理：**由你**打开代理 App、选对配置/节点并确认已连接；需要改 Wi‑Fi/代理/VPN 设置时由你操作（Agent 不碰这些配置，也不查看/上传订阅链接）。
3. 弹出计费 Wi‑Fi 提示时，“继续使用 / 切换网络”由**你**根据流量费用决定；Agent 不替你点“继续”，也不擅自切网。
4. 恢复网络后回到系统更新页再确认状态，并重新做一次实际通话/联网复查（见 [检查清单 I 组](checklists.md#i-系统更新-ota推荐首次)、H 组）。
5. 记录“升级前代理开着 → 升级后代理已停止/未选配置、自动连到计费 Wi‑Fi”的现象与时间；报告里只写频段/网络类型，**不要把真实 SSID、IP、MAC、代理订阅地址/密码写进公开材料**。

**不要做**：不要因为升级后 Google 不通就判定手机被改机/硬件坏；不要擅自重置用户的代理/VPN/Wi‑Fi 配置；不要为了绕过网络问题从不明来源下载安装包。

---

### T9 症状：OTA 下载/安装很慢，像卡住

**你会看到**：更新页显示 3.18 GB，进度长时间不动或很慢；手机发热/耗电；开始下载后过了二十多分钟还没完成。

**本次实测参考**：3.18 GB 在 2.4 GHz Wi‑Fi（链路约 57 Mbps）下载+安装共 **22 分 49 秒**，约 2.3 MB/s；完成后重启到开机约 85 秒。22:49 只是本次网速下的实测，不是承诺；网络差会更久。

**怎么做**

1. 查看 Wi‑Fi 频段/信号（本次用的 2.4 GHz 频段，5 GHz 通常更快但看环境）；保持手机接电，尽量息屏别操作；
2. 不要为了“试试”反复断开重连/切 Wi‑Fi/重启手机——下载可能从头来或中断安装；
3. 用稀疏观察：看系统更新页进度或 `update_engine` 日志摘要；只在阶段变化时汇报；
4. 本次用户曾在 14:22 看到更新但先跳过下载，18:37 再查仍有更新后才开始下载。**可以暂缓/稍后再更新**，由用户决定；弹“计费 Wi‑Fi”提示时由用户决定是否继续；
5. 如果出现明确失败提示/错误码，记录时间与原文，停下来问人，不要无脑反复重试；不要中断正在安装的阶段。

**不要做**：安装中途强制关机/拔线；网络差时反复重启；把“慢”当成故障去刷机。
**留证**：开始/结束时间（本次 18:38:20 → 19:01:09 安装完成，19:01:40 重启，19:03:05 开机完成）；错误原文（如有）；截图 `stock-system-update-progress.png` 可作参考。

---

### T10 症状：有信号、数据正常甚至 IN_SERVICE，但拨号一直 DIALING 不接通（含刷 GrapheneOS 后）

**你会看到**：

- 拨号后界面停在 Calling/DIALING，响很久（本次约 30–40 秒）也不接通，挂断回空闲；
- 移动数据正常（`MOBILE[LTE] CONNECTED`、能上网），甚至状态里出现 `IN_SERVICE`；但 voice 状态是 `OUT_OF_SERVICE`/`voice RAT Unknown`，通话中 `mCallState=2`、`mForegroundCallState=3`（DIALING），始终没 `ACTIVE`；
- `carrier_volte_available_bool=false` 等字段看着可疑；
- **刷完 GrapheneOS 后**，原厂阶段能用，现在又打不通——原厂时装的 VoLTE 辅助 App/配置已被清空。

**先记住**：`IN_SERVICE` 只是网络注册成功，**不等于能拨通**；网络数据正常也不等于语音通了。反过来说，一次 DIALING 不接通也**不能直接判硬件坏了**。本次原厂初期和刷后初期都出现过，后来通过配置打通。

**安全排查顺序**：

1. **别连续重拨**。先停止，记录 SIM/网络状态、时间、是否漫游、信号强度；问用户 SIM 卡是否插好、运营商是否开通 VoLTE/是否支持该机。SIM 与套餐由用户/运营商确认，Agent 不代联系。
2. **最基本的复位**：确认 SIM 到位；开关一次飞行模式或重启——本次原厂初期这样做**没有解决**，所以它只是排除法，不是万能。
3. **打开原生 VoLTE**：设置 > 网络和互联网 > SIM 卡 > 你的 SIM > VoLTE（路径随系统版本略有不同）。本次刷 GrapheneOS 后最初两通一直 DIALING；打开原生 SIM 设置里的 VoLTE 后，语音 RAT 从 LTE 变成 `NR_SA`（band 78）。原厂阶段的修复也包含开启 VoLTE。
4. **查隐藏的运营商覆盖设置**：见 [T11](#t11-症状在-sim-设置里翻不到-volte运营商开关carrier-settings-overrides藏在搜索里)。本次最终在 `Carrier settings overrides` 里把 VoLTE/VoNR/Wi‑Fi 通话等设为强制可用、启用覆盖（状态 “Overrides active”）并实际拨通。**改运营商配置可能影响通话/紧急呼叫，只有你理解并明确同意后才改，改了什么要记录。**
5. **原厂阶段本次怎么解决的**：用户自行/经同意安装了 Shizuku + Ims，用无线调试授权，并开启 VoLTE；用户随后报告“电话、语音、VoLTE 全部通过”。OTA 之后 Agent 独立实拨 10010 接通、计时 00:26、通话中 voice RAT=LTE，挂断回 idle——这是原厂阶段通话通过的直接证据。虽然 `carrier_volte_available_bool` 仍显示 `false`，实际通话成功，说明**不能只看这个标志下结论**。
6. **GrapheneOS 后本次怎么解决的**：原厂阶段的 VoLTE 辅助配置被清空，前两通卡 DIALING。用户先后安装了 Ims、官方 Shizuku 13.6（在 Android 17 上列表为空、未能授权 Ims）→ 换成 Cinnazuku v0.1（同包名 `moe.shizuku.privileged.api` 的分支，debug 签名）→ 又装 PixelVolte5G v1.6（`com.zt.volte5g`，debug 签名）→ 最终在**原生 VoLTE 开关 + Carrier settings overrides** 开启后，实际拨打测试号接通（计时 00:12）。**这是观察到的步骤叠加，不能简单断言“就是某一个 App 修好的”**。完整时间线和工具风险见 [grapheneos.md](grapheneos.md) 与 [T12](#t12-症状要不要装-shizuku--ims--pixelvolte5g-等第三方通话辅助)。
7. **重启/OTA/恢复出厂后必须再测**：本次重启并自动更新后，`dumpsys` 显示 `mPersistentOverrideConfigs=null`、`mOverrideConfigs=null`、`shizuku_server` 没在运行，但原生 VoLTE 开关仍为开；Agent 再次实际拨号接通（计时 00:12）。**不要向用户保证覆盖配置或第三方工具会持久生效**；每次重启/OTA/恢复出厂后都按 H2 重测，不通过就重新检查步骤 3–6。
8. **仍然失败**：停下来，保存日志、截图、已做步骤，按“通话未通过/受阻”报告；不要反复刷机、root、安装来源不明工具。是否联系运营商/售后/退换，由用户决定。

**怎么才算通过**：实际拨出后 UI/日志到达 `ACTIVE` 且计时在走（本次成功通话 00:26、00:12、高于几秒的短暂接通不算稳定），你确认双方听清，挂断后回到 idle。只看到 `IN_SERVICE`、能上网、装了工具、拨号界面“看起来拨出去了”都不算。**刷完 GrapheneOS 后必须重新测一次真实通话**，不能沿用原厂结果。

**不要做**：不要在卡 DIALING 时连续拨 5 次、10 次；不要把通话失败当成“必须刷机/回锁”的理由；不要在没有备份/未确认的情况下改运营商覆盖设置；不要公开真实手机号或通话录音。

---

### T11 症状：在 SIM 设置里翻不到 VoLTE/运营商开关——“Carrier settings overrides”藏在搜索里

**你会看到**：进入设置 > 网络 > SIM 卡页面，逐项翻找只看到 VoLTE 开关或很少的选项，找不到运营商增强/5G 模式等设置；但别人说有一个“Carrier settings overrides”页面。

**本次实测路径**：设置 App 顶部**搜索栏输入 `carrier`** → 结果里出现 **`Carrier settings overrides`**（它不是靠滚动 SIM 卡页面就能看到的常规入口）。点进去后可设置 VoLTE/VoNR/Wi‑Fi 通话可用性、5G 模式（Force NSA / SA 等），勾选启用覆盖后显示 **“Overrides active”**；`dumpsys` 可见 `overrideConfig type=2` 一类记录。

**怎么做**

1. 先确认是否真的需要动它：先试 [T10](#t10-症状有信号数据正常甚至-in_service但拨号一直-dialing-不接通含刷-grapheneos-后) 的原生 VoLTE 开关和实际拨号。只把覆盖设置当排障手段，不是默认必做。
2. 由**你**知情同意后修改；改前记录原来的值（截图），改后记录新值和状态；不要照搬网上针对别的运营商/机型的值。
3. 本次试过把 VoLTE/VoNR/Wi‑Fi calling 设为 Forced available、5G 设 Force NSA/SA 并启用覆盖，状态变为 Overrides active；最终实际拨通。
4. 重启/OTA 后重新进来确认是否还生效：本次重启更新后 `mPersistentOverrideConfigs`/`mOverrideConfigs` 变为 `null`，不能假定持久；若你希望恢复默认，把记录的原值改回或按系统设置恢复。
5. 不同系统版本/机型可能没有这个入口、名称或选项不同——以你手机实际为准，不要硬套。

**风险提醒**：强制运营商配置属于进阶改动，可能影响正常通话、来电、紧急呼叫或耗电；不熟悉运营商要求时先别动，或问运营商。Agent 不应擅自修改，也不能保证对紧急呼叫的影响。
**不要做**：不要把运营商覆盖配置当“刷机后必须一键照做”的步骤；不要公开你的 SIM 信息/号码/运营商账号。

---

### T12 症状：要不要装 Shizuku / Ims / PixelVolte5G 等第三方通话辅助？

**背景**：本次原厂初期通话卡 DIALING，用户通过 Shizuku + Ims + VoLTE 修好；刷 GrapheneOS 后又用到了 Ims、官方 Shizuku、Cinnazuku（Shizuku 同名分支）、PixelVolte5G 等工具。**它们不是 Google 或 GrapheneOS 官方组件，仓库也不附带任何 APK。**

**风险要知道**

- 这类工具通常需要 ADB/无线调试/Shizuku 级高权限，能改通话/网络相关行为；debug 签名的分支/个人项目可能更新不及时、来源单一，有安全与隐私风险（与 root 类似的风险面，虽然本次没有 root）。
- 兼容性脆弱：本次官方 Shizuku 13.6 在 Android 17 上未能授权 Ims，只好换 Cinnazuku；PixelVolte5G 自述不保证持久化。重启/OTA/恢复出厂后 `shizuku_server` 未运行、覆盖配置清空（见 T10）。
- 部分银行/支付/企业 App 可能不喜欢这类调试组件；移除工具后通话可能再次失败（因为靠它做的配置消失）。

**怎么做（仅在你明确同意后）**

1. 先走原生设置：VoLTE 开关、Carrier settings overrides（[T10](#t10-症状有信号数据正常甚至-in_service但拨号一直-dialing-不接通含刷-grapheneos-后)、[T11](#t11-症状在-sim-设置里翻不到-volte运营商开关carrier-settings-overrides藏在搜索里)），很多时候不用第三方工具。
2. 你确实想尝试：只从你信任的来源获取 APK，自己决定安装；Agent 不发送、不打包、不推荐不明下载链接，不承诺效果。安装前后记录包名、版本、用途；无线调试/授权由你确认。
3. 装完后**仍然只以实际拨通（ACTIVE+计时+双向听清）判定**；不要因为“Shizuku 在运行/授权成功/覆盖 active”就写通话通过。
4. 重启/OTA/恢复出厂后复测；不通过就按 T10 再排查。工具是否保留由你决定：保留可能维持通话配置；退换/交付时移除可能让通话恢复原状（可能需要重新配置）。Agent 不擅自卸/装。
5. 在报告的“边界/遗留”里写清装过什么、是否保留、哪些项没重测；公开材料不写账号/设备标识/工具授权信息。

**不要做**：不要从聊天群/网盘随意下载“通话修复神器”；不要把别人的 APK 直接安装给用户；不要承诺“重启后自动生效/永久有效”；不要用第三方工具替代官方解锁/回锁流程。

---

### T13 红线速查：这些情况立刻停手

**一、出现这些现象就停，先记录再问人**

- `fastboot flashing get_unlock_ability` 不是 `1`（`0`/空/读不到）→ **不要解锁**；
- 解锁/回锁屏幕确认页面看不懂，或出现意外选项 → 先拍照问人，别乱按音量键；
- 回锁后状态不符合预期：原厂应为 `locked=1/green/locked`；GrapheneOS 应为 `locked=1/yellow/locked`；若出现 `red`、仍 `orange/unlocked`、无法开机、反复重启、黑屏无反应 → 立即停，保存现场，不要连续刷/锁；
- 手机要求 PIN、密码、Google 账号、短信验证码 → 由你本人处理；Agent 不猜、不记录、不索取；
- OTA 报错/安装失败/明显异常发热或提示过热 → 停，记录错误与时间，不要反复重试；
- 拨号持续 DIALING、通话失败 → 停止连续重拨，按 [T10](#t10-症状有信号数据正常甚至-in_service但拨号一直-dialing-不接通含刷-grapheneos-后) 查；不能仅凭一次失败判硬件；
- 证据里看到序列号、IMEI、手机号、账号、人脸、Wi‑Fi 名、IP 等 → 暂停分享，按 [隐私与清理](privacy-and-cleanup.md) 脱敏；
- 用户说想停、想退换、时间不够、或对某步骤不舒服 → 立刻停，写清已完成/未测项即可。

**二、绝对不要执行的命令/动作（本次项目红线）**

- ❌ `fastboot flashing unlock_critical`；
- ❌ `fastboot oem ...`、`fastboot erase ...`、手敲零散 `fastboot flash ...`、刷第三方/来源不明镜像；
- ❌ 在非完整原厂系统（改过分区、root、装了非官方系统）上回锁；
- ❌ 回锁失败后反复解锁/回锁/刷写“试到变绿”；
- ❌ 未经你明确同意：解锁、回锁、刷机、恢复出厂、清数据、卸载可能影响通话的辅助 App；
- ❌ 把用户密码、验证码、账号、代理订阅、原始日志/截图/人脸/序列号发到公开仓库或聊天；
- ❌ Agent 擅自改 Wi‑Fi/VPN/代理配置，或替用户决定计费网络继续下载；
- ❌ 删除用户的个人照片、未知文件、系统包；
- ❌ 用“非官方捷径/解锁工具/破解”替代官方 platform‑tools 与官方镜像。

**三、遇到问题时的报告写法**

- 先写现状：哪一步、什么时候、看到什么原文/状态、已做过什么；
- 状态用 `fail` / `blocked` / `not_tested` 分开：设备有明确失败证据才 `fail`；环境/信息不足是 `blocked`；没做是 `not_tested`，**都不要写成 pass**；
- 需要用户决策的（是否继续、是否刷机、是否安装辅助工具、是否恢复出厂）在报告里单列“待用户决定”，不要替用户决定。

---

## 附：常见问题速答

**Q：重启后 `adb devices` 是空的，要不要重启 adb server/换线？**
先看屏幕在哪个阶段：开机动画/向导期间正常，等就行；bootloader 里用 `fastboot devices`；进桌面还空才查线/USB 模式/授权。

**Q：`oem_unlock_allowed` 是 null，是不是不能解锁？**
不是。以 bootloader 里 `fastboot flashing get_unlock_ability` 是否 `1` 为准（T5）。

**Q：原厂回锁后是 green，为什么刷 GrapheneOS 回锁后是 yellow？**
两者 AVB 公钥不同；green/yellow 都表示已锁定且校验通过，只是信任根不同。GrapheneOS 的 yellow 是预期，不要为了变绿乱刷（T7）。

**Q：显示 IN_SERVICE、能上网，为什么不能打电话？**
注册/数据与语音通话不是一回事。是否开通 VoLTE、运营商配置、辅助工具都会影响；以实际拨通 ACTIVE 并听清为准（T10）。

**Q：OTA 升级后 Google 打不开，是手机坏了吗？**
先查代理是否被停、Wi‑Fi 是否自动连到了计费网络；本次是网络/代理环境问题（T8）。

**Q：C 组（解锁→回锁）和 J 组（刷 GrapheneOS）是什么关系？**
没有先后依赖。C 是可选“能解锁也能回锁原厂”的验证；J 是断点后单独选择的高级刷机，官方流程自带解锁/回锁。两者默认都不做、各需明确同意；J 还需要二次确认清数据。
