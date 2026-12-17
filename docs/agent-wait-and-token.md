# Agent 等待与省 token 协议

> **语言 / Language：** **中文** | [English](agent-wait-and-token.en.md)

> 适用：用 Agent（或 AI 助手）做 Pixel 验机、OTA、GrapheneOS 进阶操作时的人机协作。
> 目标：**把等待、日志和截图留在本机，把 token 用在判断、异常和需要人决定的地方。** 省 token 不等于省步骤，更不能省安全确认。
> 文中所有耗时、百分比都是 2026-12-17 对一台 Pixel 8 的实测参考，**不是保证或超时标准**。

## 0. 一页规则

1. **开工一次问清**：一组问题 + 可选矩阵（A–K），别挤牙膏式反复追问。
2. **`verification/state.json` 是唯一进度源**：不靠聊天记忆；每过一个阶段就更新。
3. **原厂报告后必须停在“是否刷 GrapheneOS”的人工断点**；J 不是默认下一步，等用户不是超时任务，没有“到点自动继续”。
4. **长操作前先告知**：大概等多久、哪些“没反应”是正常的、什么时候该找人；先说明能减少焦虑和无用轮询。
5. **稀疏轮询，不忙等**：重启用 `wait_for_boot.ps1`（超时 300–600 秒、每 5–10 秒轮询）；OTA 看 `update_engine` 进度；不要每秒查询或刷新截图。
6. **有阈值才叫停**：5–10 分钟没有任何新进展，再检查充电/网络/屏幕；超时通常只说明“未知/受阻”，不是失败证明，更不要反复重启/重试。
7. **官方 `flash-all` 运行期间绝不碰手机、不并发 adb/fastboot、不重复启动、不中途回锁**；即使本次实测 158.9 秒，也不能到点打断。
8. **截图只留里程碑**；原始日志/大图留本机，Agent 只看关键行或用脚本算出的摘要。
9. **保留证据状态**：`skipped` 不倒回去重做，`pass_user_confirmed` 不冒充实测；失败记录也不因后来成功而删除。
10. **密码、验证码、2FA 不通过聊天传输**；由用户自己在手机上输入，不写日志。

## 1. 开工一次问清：可选检查矩阵

Agent 用一条消息给出可选矩阵；用户只问一个单项就只做那一项，别强推全套。若做整机验机：**A、B 是全体最低必做，K 是收尾必做**（与[检查清单](checklists.md)一致）；第一次推荐 A、B、D–I，再加收尾 K；**C、J 默认不选**。用户说“全测”时要复述：C 解锁/回锁（会清数据）和 J 刷 GrapheneOS 属于破坏性/刷机，是否明确包含？**“全测”不等于同意 C 或 J。**

| 组 | 做什么 | 定位与建议 | 谁做 |
| --- | --- | --- | --- |
| A 开箱与外观 | 包装、机身、屏幕划痕、配件 | 必做（全体最低） | **人**看、拍照 |
| B 只读身份与基线 | 型号/代号、系统、锁状态、电池读数等 | 必做（全体最低，最便宜） | **Agent** 只读采集 |
| C 解锁 → 回锁 | 解锁、清空、重开调试、回锁验证；可选破坏性 | **默认不做**，仅明确需要 | 人按音量键 + Agent 指挥 |
| D 屏幕显示 | 纯色、网格、刷新率、最低亮度观感 | 推荐（首次；PWM 敏感可跳过） | Agent 准备 + **人**看 |
| E 相机与录像 | 各镜头、近摄对焦、4K 录像 | 推荐（首次） | **人**拍 + Agent 查文件 |
| F 充电与电池 | 电量/健康读数、充一段、配件项 | 推荐（首次；配件缺就未测） | **人**插电观察 + Agent 记录 |
| G 传感器/触控/音频/振动/指纹 | 逐项试 | 推荐（首次） | 人试 + Agent 读记录 |
| H 通话/移动网络/Wi‑Fi/蓝牙 | 实际拨号、网络、蓝牙 | 推荐（首次） | **人**插卡/拨号/联网 + Agent 查状态 |
| I 系统更新 OTA | 检查、下载、安装、重启、确认最新 | 推荐（首次；要网络和时间） | Agent 指挥/观察，**人**点按钮 |
| J GrapheneOS 刷机 | 解锁→官方验签/flash‑all→回锁→复测 | **默认不做**；仅原厂报告后断点明确选择 | 人按音量键 + Agent；见 [指南](grapheneos.md) |
| K 收尾清理与交付 | 卸测试应用、删测试文件、恢复设置、隐私审查 | 收尾必做 | 列清单，**人**同意后做 |

**一条消息问完的模板**（改写成你自己的语气，别逐项连发）：

```text
我可以按这些项目来验，先不碰手机设置：A、B 是最低必做，K 是最后收尾，其余按需选：
A 开箱外观；B 只读基线与身份；C 解锁→回锁（会清空数据，默认不做）；
D 屏幕显示；E 相机/录像；F 充电/电池；G 传感器/触控/音频/振动/指纹；
H 通话/移动网络/Wi‑Fi/蓝牙；I 系统更新 OTA；J GrapheneOS（默认不做，需之后单独选择）；K 收尾清理。
第一次推荐 A、B、D–I，再加收尾 K；C/J 默认不做。
请一次告诉我：
1) 型号/代号（不确定可只读探测）；买来做什么（留用 / 7 天退货 / 二手 / 排查问题）；
2) 选哪些组？没特别说就按推荐集（A、B、D–I，加收尾 K）；说“全测”也不会默认包含 C、J；
3) 现在你方便在手机旁吗？有没有 USB 线、Wi‑Fi、SIM 卡、蓝牙耳机、充电器等；
4) 哪些已经测过、不想重复？
5) 能接受大概多久？（OTA 下载安装可能 20–40 分钟甚至更久，不一定要一直盯着。）
```

把答案记进 [templates/state.json](../templates/state.json) 的 `intake` 与对应 `checks`；不要替用户编造“都已确认”。

## 2. `verification/state.json`：唯一进度源

在**用户当前工作目录**（不是本仓库）从模板复制出 `verification/state.json`；原始证据放 `verification/logs/`（图片可放 `verification/test-assets/`），报告放 `verification/report.md`。不把用户证据写回仓库。模板顶层字段（`schema_version: 1`）如下，**不要另造一套状态文件或改字段名**：

| 字段 | 用途 / 写法 |
| --- | --- |
| `created_at` / `updated_at` | ISO 8601 带时区，如 `2026-12-17T18:37:49+08:00` |
| `user_goal` | 用户目的（留用 / 退货窗口 / 二手等），一句即可 |
| `artifacts_dir` | 默认 `verification` |
| `device` | 别名、型号、代号、SKU、系统版本、build、补丁；`serial_local_only` 平时留 `null`，要留也只放本机状态，不公开；`transport` 初值 `none` |
| `intake` | `chosen_groups`、`skipped_groups`、`human_available_now`、已测过的事项、备注 |
| `current_step` | 当前阶段（如 `intake`、`B.readonly`、`I.ota_downloading`、`awaiting_grapheneos_decision`）；自由文本 |
| `breakpoint` | `name: "grapheneos_decision"`、`status`、`prompted_at`、`decision`、`backup_and_wipe_confirmed`、`confirmed_at`、`note` |
| `destructive_consents` | 每次解锁/回锁/清数据/恢复出厂等单独确认的留痕（不把 C/J 与别的同意打包） |
| `checks.A`–`checks.K` | 每项 `title`、`status`、`mode`（`human`/`agent`/`mixed`）、`summary`、`evidence`（相对路径数组）、`notes` |
| `next_human_action` | 现在卡在等用户的哪一件事；没有就 `null`。要写成一个具体动作 |
| `timeline` | 追加式时间线，如 `{"at": "<ISO 时间>", "event": "<一句事实>"}`；保留失败/回退 |
| `cleanup` | `planned`、`done`、`items`；清理的是测试产物/权限，不是用户数据 |
| `privacy` | 默认 `raw_artifacts_local_only: true`、`shared_after_redaction: false` |

**状态词只用这些**（来自 SKILL）：`pending` 未开始、`in_progress` 进行中、`pass_observed` 本次实测通过、`pass_user_confirmed` 用户确认（非独立验证）、`fail`、`blocked`、`not_tested`、`skipped`、`not_applicable`。不要把 `skipped`/`not_tested` 写成 pass。

**每次更新做什么**：读当前 state → 改 `updated_at` → 更新 `current_step`、对应 `checks` 的 `status/summary/evidence/notes` → 向 `timeline` 追加一条 → 是否需要人？需要就填 `next_human_action`，否则 `null` → 保存。摘要只写结论和数字，长日志留本地并在 `evidence` 记相对路径。

### 2.1 示例 update：原厂报告已给用户看，停在 GrapheneOS 断点

下面只是节选；未列出的字段保持原值。`breakpoint.status` 模板只给了初值 `pending`；这里的约定是尚未决定用 `pending`、明确决定后写 `decided`（字段名不动，事实以 `decision`/`confirmed_at` 为准）。`timeline` 元素模板未固定结构，全文统一用示例的 `at`/`event` 即可。

```json
{
  "updated_at": "2026-12-17T16:10:00+08:00",
  "current_step": "awaiting_grapheneos_decision",
  "breakpoint": {
    "name": "grapheneos_decision",
    "status": "pending",
    "prompted_at": "2026-12-17T16:10:00+08:00",
    "decision": null,
    "backup_and_wipe_confirmed": false,
    "confirmed_at": null,
    "note": "原厂报告已展示；等用户三选一。J 未授权：未下载、未解锁。"
  },
  "checks": {
    "J": {
      "title": "GrapheneOS 刷机（可选进阶）",
      "status": "pending",
      "mode": "mixed",
      "summary": "",
      "evidence": [],
      "notes": "强制断点等待用户单独明确选择；不是默认下一步"
    }
  },
  "next_human_action": "读原厂报告后选择：① 保留原厂 ② 退货/换机 ③ 明确选择刷 GrapheneOS（另需确认已备份/同意清空）",
  "timeline": [
    {"at": "2026-12-17T16:10:00+08:00", "event": "原厂报告已展示；进入强制断点；未开始 J"}
  ]
}
```

用户回复后的处理：

- 选 ① 保留原厂：`breakpoint.status` 改 `decided`，`decision` 写清“保留原厂（不刷）”，`checks.J.status` 改 `skipped`，进入 K；不再劝。
- 选 ② 退货/换机：`breakpoint.status` 改 `decided`，`decision` 写清选择；不进入 J；`checks.J.status` 改 `skipped` 并说明用户未选择，保持原厂未解锁。
- 选 ③：先记录明确选择并把 `breakpoint.status` 改 `decided`；**再**问清是否已备份、是否同意清空。此时若尚未再次确认，`backup_and_wipe_confirmed` 仍为 `false`，`checks.J` 保持 `pending`，不得开刷。得到再次确认后才把 `backup_and_wipe_confirmed` 置 `true`、填 `confirmed_at`，`checks.J` 进 `in_progress`，然后按[指南](grapheneos.md)进行。
- 没有回复或含糊：保持 `pending`；用户改口/反悔时按新选择更新 `decision` 与相关状态，不要按旧选择继续；**任何情况下都不要因时间过了自动继续**。

### 2.2 示例 update：OTA 下载中（等机器，不催人）

```json
{
  "updated_at": "2026-12-17T18:42:14+08:00",
  "current_step": "I.ota_downloading",
  "checks": {
    "I": {
      "title": "系统更新 OTA",
      "status": "in_progress",
      "mode": "mixed",
      "summary": "已开始下载并安装约 3.18 GB 更新；update_engine 约 16%（约 0.52 GB），未完成",
      "evidence": ["logs/ota-progress-summary.txt"],
      "notes": "只读观察；页面文案不代表下载完成；继续低频看进度"
    }
  },
  "next_human_action": null,
  "timeline": [
    {"at": "2026-12-17T18:37:49+08:00", "event": "系统更新页显示有 3.18 GB 更新"},
    {"at": "2026-12-17T18:38:20+08:00", "event": "用户点下载并安装"},
    {"at": "2026-12-17T18:42:14+08:00", "event": "update_engine 约 16%，下载继续"}
  ]
}
```

## 3. 长操作前：先告知预期等待

**模板**：

```text
接下来做 <操作>。参考这次实测约 <x；若是区间写范围>，实际可能更快或更慢，不能保证。
期间你可能看到 <正常现象，例如没反应/重启中 adb 看不到设备>，这是正常的。
<需要你现在做什么 / 不需要你一直盯着>。
我会 <每 N 分钟看一次 / 用脚本等 / 只在阶段变化时汇报>；如果 <阈值> 还没好，我会先检查再决定，不会反复重启或重试。
```

| 场景 | 本次实测参考（仅一次） | 正常现象 / 不要做 |
| --- | --- | --- |
| 原厂 OTA（约 3.18 GB） | 下载+安装 **22 分 49 秒**（约 2.3 MB/s）；点重启到 `boot_completed=1` 约 **1 分 25 秒** | 受网络影响很大；先按 20–40 分钟甚至更久预期。保持充电、别频繁切网；不要每几秒点检查更新/截图。 |
| GrapheneOS 官方 `flash-all` | **158.9 秒**，退出码 0 | 不是超时标准；**运行期间不要碰手机/拔线/并发查询，不要因超过 158 秒就杀进程**。 |
| 解锁 / 回锁与首次向导 | 解锁到开好 USB 调试约十几分钟（含用户向导）；回锁后还要等首次开机 | 多数字时间花在用户操作/联网；不要代按音量键、不要催。 |
| 重启/OTA 后等开机 | 几次实测约 1 分钟到 1 分 25 秒 | 重启期间 `adb devices` 为空是正常的；用 `wait_for_boot.ps1`，超时设 300–600 秒。 |

## 4. 稀疏轮询：等脚本，不忙等

### 4.1 `scripts/wait_for_boot.ps1`（等重启/OTA 后开机）

接口以 [scripts/README.md](../scripts/README.md) 为准：

- 参数：`-Serial`（可省；只在自动看到恰好一台 `device` 状态设备时自动选它）、`-Adb`、`-TimeoutSeconds`（默认 300）、`-PollSeconds`（默认 8）。
- 等的是 `adb shell getprop sys.boot_completed` 的值为 `1`；重启中的无设备/offline/unauthorized/recovery 状态会被轮询忽略。
- 退出码 `0`：已开机，输出 `BOOT_OK=1` 等；`2`：超时（同样 `BOOT_OK=0`），或自动选择时同时有多台设备；`adb` 不存在/参数错误等非 0。
- 它**不重启、不改设置**；每轮 sleep 到间隔，只读查询。

示例（PowerShell；`scripts` 是仓库自带路径，实际用你 clone 的位置）：

```powershell
pwsh -File .\scripts\wait_for_boot.ps1 -TimeoutSeconds 300 -PollSeconds 8
```

**给 Agent 的用法**：把轮询放后台/让脚本自己跑，**不要把每 8 秒的输出都灌进上下文**；等进程结束或阶段变化时读结果（`BOOT_OK=...`、`WAITED_SECONDS=...` 或超时提示）。建议超时 300–600 秒、轮询 5–10 秒；超时不等于“变砖”，先看手机屏幕、电量、线缆、驱动，再决定下一步，别立刻换脚本重来。

### 4.2 OTA 下载/安装看 `update_engine`，不要盯截图

可以低频读 `update_engine` 的日志（`logcat -d -s update_engine`），关键看类似：

```text
Completed 804/878 operations (91%), 3000226987/3183774722 bytes downloaded (94%), overall progress 92%
```

本次就是靠这些百分比和字节数判断进度。**每 2–3 分钟或阶段变化时看一次**即可；正常时只汇报“约 x%，还在下载/安装，无异常”，不要刷屏贴日志。

### 4.3 什么时候算“可能卡住”

- **5–10 分钟没有任何新进展**再检查（不是 30 秒没变化就慌）。先看：充电/电量、网络是否还连着、屏幕是否亮/停住、日志时间戳是否更新；把屏幕报错原文留给用户看。
- 不要因为等待超时就偷偷杀 update_engine、重启到恢复、强制重启、重刷或换网络。OTA 等待结果交给用户决定；仍不明确就标 `blocked` 并报告已知信息。
- `blocked` 是“当前不能继续/未知”，不要写成 `fail`；更不要把没验证写成通过。

## 5. OTA：等到哪一行才算完成

本次实测时间线（仅作参考）：

1. 18:37:49 更新页显示约 **3.18 GB** 更新；18:38:20 用户点下载并安装。
2. 18:38:29 页面出现“正在安装系统更新/正在下载和安装更新”——**这不代表已下载完**，它把下载和安装合在一起显示。
3. 18:59:54 `update_engine` 显示下载 100%（3,183,774,722 字节）——**仍不等于完成**。
4. 19:01:09 看到 `PostinstallRunnerAction ErrorCode::kSuccess`、`Processing Done`、`Update successfully applied, waiting to reboot` / 写好更新完成标记——这才说明系统端已完成，等待重启。
5. 19:01:40 用户点“立即重启”；19:01:53 adb 暂时为空；19:03:05 `boot_completed=1`（约 1 分 25 秒）。
6. 19:05 更新页显示“系统已是最新版本”；再复采 build / 安全补丁 / 槽位 / 锁状态，并按需要实际拨号复核通话。

**给 Agent 的规则**：

- 说清“下载+安装可能 20–40 分钟甚至更久”，本次 22 分 49 秒只是参考；别按固定倒计时催。
- **不要把“正在安装系统更新”页面或下载 100% 当成“更新完成”。** 以 `update_engine` 的 Success/完成标记 + 重启后版本、补丁、槽位 + 更新页“已是最新”一起确认；只看到“发现更新”不算。
- 需要点“下载并安装”“立即重启”等按钮时，先告诉用户并等用户操作（或按用户明确授权）；不要擅自重启。
- OTA 后（以及重启后）要实际拨号复核通话；注册/信号不等于能通话。若 OTA 是重启时自动完成、没抓到下载日志（如本次 GrapheneOS 重启后自动更新），如实写“下载时点未抓 log”，不要编时长。
- 页面/界面文字和百分比来自当时版本；不同版本可能措辞不同，用日志/最终状态交叉确认。

## 6. 官方 `flash-all`：不要轮询、不要中途打扰

- 官方 `flash-all` 是连续刷写过程；**运行期间不要动手机、拔线、按音量键、开 adb/fastboot 查询、截图、跑 `wait_for_boot`，也不要中途回锁。** 只等官方脚本结束。
- 如果想用仓库包装器：先读 [scripts/README.md](../scripts/README.md)；[scripts/run_official_flash.ps1](../scripts/run_official_flash.ps1) 默认 dry-run，只有加 `-Execute` 才运行**未修改**的官方 `flash-all.bat`，只重定向输入输出并记录退出码/DURATION；它不解锁、不回锁。实测 158.9 秒 / 退出码 0 仅作参考，**不是超时阈值**。
- 若工具调用超时/命令被转后台，先确认原来那个进程是否仍在运行；**绝不能在未确认时再启动一次 `flash-all`**。等它结束、拿到真实退出码后再按官方指南进行下一步（含回锁决策）。
- 进程结束前不要以任何“看看进度”为由并发 adb/fastboot；结束后再看日志中的关键行（如 `Flashing super .../17`、退出码）和失败信息。

## 7. 截图、日志与脚本：只把摘要带进对话

- **原始日志留本机**：`verification/logs/`；报告/聊天只写关键数字、结论、相对路径。几十行以上的输出落盘后，只抽取关键行（成功标记、错误、百分比、版本）。
- **截图只留里程碑**：例如“发现更新 / 更新完成待重启 / 更新后最新版本 / 回锁后关键页面 / 失败现场”。不要每 10% 截一张，也不要同一页面既截屏又贴 UI XML 又整段 dumpsys 三份都进对话；一份主证据 + 必要补充即可。进度优先用 `update_engine` 文本。
- **敏感截图不进公开聊天**：SIM 页/通话记录可能含个人手机号，相机预览可能含人脸，关于手机/状态页可能含 IMEI/序列号、Wi‑Fi 名/IP；公开前按[隐私与清理](privacy-and-cleanup.md)处理，默认原始文件只留本机。
- **让脚本算**：[analyze_screen_colors.py](../scripts/analyze_screen_colors.py) 给屏幕纯色截图算中心区域 RGB/主色；[analyze_touch_trace.py](../scripts/analyze_touch_trace.py) 给触控轨迹统计；[collect_readonly.ps1](../scripts/collect_readonly.ps1) 一次采集并输出 `READONLY_OK`/`REPORT=`/`FACTS=` 等摘要行。**不要把整张截图、整份 dumpsys 交给模型肉眼读**；脚本给的是辅助数值，不是最终判断。
- 同一事实已由一次只读采集证实，就不要不必要地重复采集；需要引用时引摘要 + 证据路径。

**汇报示例（好 vs 差）**：

- 差：每 20 秒发“还在下载吗？”+ 贴 80 行 logcat + 进度截图五张。
- 好：开工前说清预期（第 3 节模板）；中途只在阶段变化说一句：“OTA：18:42 `update_engine` 约 16%，仍在下载，无异常，继续等。”完成时说：“已 Success 并写好更新完成标记；请你点‘立即重启’，开机约 1–2 分钟。”

## 8. 断点等待示例：是否刷 GrapheneOS

原厂验机完成并把原厂报告展示给用户后：先把 `state.json` 更新为第 2.1 节的示例（`current_step: awaiting_grapheneos_decision`、`breakpoint.status: pending`、`checks.J: pending`、`next_human_action` 填三选一），再发下面这条消息：

```text
原厂验机阶段已完成，报告在 <报告位置>（摘要见上）。下一步完全由你选，不是默认刷机：
① 保留原厂，不刷机，继续收尾/交付；
② 退货或换机：保持原厂未解锁、未清空，按购买渠道处理；
③ 在了解风险后，按官方文档协助刷 GrapheneOS。
若选 ③：解锁会清空全部数据、回锁会再次清空；需要你本人按音量键并完成可能要求联网的初始化向导；只用官方发布包。
请告诉我选哪一个。若选 ③，请再确认：是否已备份、是否同意清空数据。现在先不开始。
```

**之后**：用户回复前保持暂停，不轮询用户、不设“多久没回就继续”的计时器。选 ①/② → `breakpoint.status=decided`、记录决定、`checks.J` 置 `skipped`、不刷机；选 ③ → `breakpoint.status=decided`、记录决定并再次确认备份/清空，得到明确确认后才 `backup_and_wipe_confirmed=true`、`checks.J=in_progress`。不要用“等太久默认刷/默认不刷”代替用户决定。

## 9. 找人工：能批量的批量，破坏性确认不打包

- 把彼此独立、无风险的“需要人做”的事合并成**一条编号清单**，说清预期结果和何时停：例如“请依次：打开开发者选项→打开 USB 调试→在手机弹窗允许这台电脑→告诉我好了”。别分成十条消息来回问。
- **破坏性操作绝不打包**：解锁（会清空）、回锁（会再次清空）、GrapheneOS 的“选择刷机”和“已备份/同意清空”都要分别、单独明确确认；不能写成“上面都同意就点继续”。
- 用户不在/正在忙：把 `intake.human_available_now` 如实记；只做不需要人的只读/脚本工作，把 `next_human_action` 写清，**不要假设可以自动下一步**。
- **密码、验证码、2FA、账号**：永远不要让用户发到聊天里；请用户自己在手机/电脑输入；不写日志、不录屏、不截图；若屏幕/日志意外出现凭证，不传播，按隐私流程处理。
- 用户说停、累了、要退货：立即停，更新状态，记录已完成/未测/证据即可；不劝、不威胁。

## 10. 保留证据状态：不重做跳过项，不把确认当实测

| 状态 | 含义 | 后续规则 |
| --- | --- | --- |
| `pass_observed` | 本次亲眼/实测看到 | 可附摘要与证据路径 |
| `pass_user_confirmed` | 用户明确说做过并确认 | 写“用户确认”，**不升级成实测** |
| `fail` | 有具体失败证据 | 保留失败记录；后来的成功不能抹掉 |
| `blocked` | 环境/信息不足，当前不能继续 | 写清卡点与待人工的事，不是通过也不是永久失败 |
| `not_tested` | 没做 | 写原因；不要偷偷补成 pass |
| `skipped` | 用户明确跳过/未选择（如未选 C/J） | **不反复催、不擅自重做**；报告里显著列出 |
| `not_applicable` | 确实不适用（如没有无线配件） | 写原因 |
| `pending` / `in_progress` | 未开始 / 进行中 | 下一步要做什么写清 |

- 恢复会话或换 Agent：先读 `verification/state.json` 和报告，再决定动作；不要靠聊天记忆重测。
- **不重做已经跳过/未选择的检查**，除非用户后来明确要求改选；也不因为“都测一遍更安心”而重复采集已完成的只读项。若设备状态真的变了（例如 OTA、回锁、换 SIM、恢复出厂），对受影响的关键可用性（锁状态、实际通话）做一次新的验证并把结果作为新证据，这不是“重做跳过项”。
- 不重复截同一页面、不反复跑整份只读报告；需要核对时先看已存的日志/摘要。

## 11. 常见反例速查

| 费 token / 有风险的做法 | 更好做法 |
| --- | --- |
| 每秒 `adb devices` / 反复刷新截图 | `wait_for_boot.ps1` 5–10 秒轮询、超时 300–600 秒；看阶段变化 |
| OTA 每 1% 截一张图 | `update_engine` 关键行 + 少量里程碑截图 |
| 整段 dumpsys/logcat/大图贴进对话 | 落本机文件，只抽关键行或用脚本摘要 |
| 每步都问人一个小问题 | 无风险事项合并成一次编号清单；破坏性确认仍单独 |
| 30 秒没进度就判卡死/重启/重试 | 5–10 分钟无进展再检查；超时标 `blocked` 报告 |
| 官方 `flash-all` 运行时去 adb 看进度 | 不碰、不拔线、不并发、不重复启动；等退出码 |
| “看见 5G/LTE 信号了，通话通过” | 实际拨号看到 ACTIVE + 计时才算（见[指南](grapheneos.md)） |
| 把 `skipped`/用户确认写成通过 | 用准确状态词，显著列出未测/跳过 |
| 让用户把密码/验证码贴聊天 | 用户自己输入，不记录、不截图、不外传 |
