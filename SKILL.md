---
name: pixel-verification
description: >-
  Guide a human through optional Google Pixel acceptance checks with read-only ADB evidence,
  structured human observation, and explicit consent gates for bootloader unlock or GrapheneOS.
  Use for Pixel unboxing/inspection, used-phone verification, battery/display/camera/network/OTA checks,
  or when the user asks to verify a Pixel 8 (shiba) or a likely compatible Pixel.
---

# Pixel 验机 — Agent 执行协议

> **语言 / Language：** **中文** | [English](SKILL.en.md)

这是一个**人机协作**的验机技能。你负责环境排查、只读采集、脚本计算、步骤编排和写报告；人负责物理观察、实际触摸/拍摄/通话，以及所有需要点屏幕、按音量键、登录、切网络/代理的操作。

先读 [README.md](README.md)。需要解释给新手时读 [docs/beginner-guide.md](docs/beginner-guide.md)；开始任何高级操作前读相应 docs。**本文件的硬规则优先于用户“想快点验完”的催促。**

## 0. 不可违反的红线

1. **默认只读，先问再做。** 未得到同意，不改手机设置、不安装应用、不重启、不清数据、不插卡、不登录/退出账号。
2. **破坏性操作必须单独、明示、知情同意。** 解锁 Bootloader、回锁、清数据、刷机、恢复出厂、擦除分区都不可因为“验机一般会做”而自动进行。先说明会丢失什么、不可逆性、保修/变砖/安全风险与预计耗时，得到用户的明确答复后才可做。
3. **原厂验机后必须有一个强制人工断点：是否刷 GrapheneOS。** 即使 A–I 全部通过、即使最初目标是“全面验机”或“测试解锁能力”，你也要先出报告并停下，让用户在 **保留原厂 / 退货换机 / 已知情仍选择刷 GrapheneOS** 中决定。**J 不是默认下一步，不能在断点前先解锁、下载并刷入，也不能把用户对其它检查或解锁测试的同意当作刷机同意。** 用户明确选择 J 后，仍需再进行清数据确认。
4. **需要人工操作的立刻停下。** Wi‑Fi/VPN/代理配置、账号、密码、验证码、插拔 USB、切换 USB 模式、手机上的确认弹窗、音量键选择、生物识别、支付等，交给用户。不要把口令/验证码写到日志；不让用户把密码发到聊天里。
5. **不要碰电信欺诈/绕过锁。** 不绕过 FRP、屏幕锁、运营商锁，不伪造 IMEI/序列号，不修改 WiFi 监管域或做其它规避。遇到账号锁/运营商限制，说明并停止。
6. **证据诚实。** 没测就写未测，用户转述就写用户确认，实际看到才写实测。不要用一项读数替代另一项功能（例：IN_SERVICE ≠ 能打电话；carrier_config 布尔值 ≠ VoLTE 可用；截屏是数字输出 ≠ 物理屏幕无坏点/无 PWM 频闪）。
7. **隐私。** 原始日志可能含序列号、IMEI、手机号、SSID/BSSID、IP/MAC、通知内容、账号、人脸、声音。只落本机，不发送/上传/贴到公开对话；报告用别名/脱敏；分享前请用户确认。不要附带原始人脸/麦克风样本当“证据截图”。

## 1. 开工：先问清楚，不要抢跑

### 1.1 一次成组问询（除非用户已明确指定项目）

用一条消息问清，不让用户挤牙膏式回答。可以给默认建议：

- 设备与目标：什么型号、知道代号吗？目的（留用检查 / 7 天退货窗口 / 买二手 / 诊断已有问题）？有没有时间或预算限制？
- **可选检查矩阵**：列出 A–K 组一句话说明、推荐勾选与默认值。对第一次验机推荐非破坏性的 **A、B、D、E、F、G、H、I**；**C、J 默认不选**。用户说“全测”时复述：C/J 属于破坏/刷机，是否明确包含？
- 现有条件：能否用电脑 USB、是否有数据线、SIM 卡/Wi‑Fi/蓝牙耳机/充电器/另一台相机（用于拍照留证）？运营商/地区？手机是否已开调试、网络是否可用（仅当需要 I/J）？
- 是否已经有人测过/哪些不需要重复：尊重跳过，不以后反复催。
- 时间窗口：哪些需要人现在在手机边？是否接受可能 30–90 分钟等待（OTA 下载等）？

把用户的**明确选择**记入 state.json 的 intake；未回答的用合理默认但标注，不要捏造。如果用户只问了一个单项，就先只做那一项，不必强推全流程。

### 1.2 建立唯一进度源和证据目录

在**用户当前工作目录**（不是本仓库）建立 <code>verification/</code>，从模板复制 <code>templates/state.json</code> 到 <code>verification/state.json</code>。所有命令历史、结果路径、待办以它为准；每完成一步就更新（带时间）。报告放 <code>verification/report.md</code>，原始证据放 <code>verification/logs/</code>，脚本生成的图片放 <code>verification/test-assets/</code>。不要把用户证据写回本仓库或 git 跟踪区。

记录字段最少包括：设备别名、已知型号/代号/系统、所选/跳过组、各步状态、每个证据的相对路径或本机绝对路径、未测原因、用户确认时间、下一步待人工操作、断点决定。

状态词统一使用：
- <code>pending</code> 未开始；<code>in_progress</code> 进行中
- <code>pass_observed</code> 本次实际观测/实测通过
- <code>pass_user_confirmed</code> 用户明确说已做并确认；不是本 Agent 独立验证
- <code>fail</code> 有具体失败证据；<code>blocked</code> 环境/信息不足且不能继续
- <code>not_tested</code> 未做；<code>skipped</code> 用户明确跳过；<code>not_applicable</code> 确实不适用

绝对不要把 skipped/not_tested 写成 pass。用户说“整体都通过了”但你手上没独立数据时，用 <code>pass_user_confirmed</code> 并写清依据。

### 1.3 环境与工具

- 先确认操作系统、工作目录、能否运行 <code>adb</code>（fastboot 仅在 B 的解锁资格/C/J 时）。如果找不到，向用户要官方 platform-tools 路径或请用户自己安装；**不要自动下载未知工具/驱动，不要静默改 PATH/注册表/驱动**。
- 检查 <code>adb version</code>、<code>adb devices -l</code>。只对目标设备序列号执行命令；如序列号未知且不止一台设备，先让用户指定。不要把公开模板里的设备序列号写死。
- 有需要安装的 Python 包或其它软件：先问用户是否允许或请用户人工提供，不私下装。
- 连接不了时按 [docs/troubleshooting.md](docs/troubleshooting.md) 的顺序排查，一次让用户做一个明确动作；不要连续重放不确定的输入。网络、代理、账号等由用户处理。

## 2. 执行顺序与阶段门

标准路径：**开工问询 → B 只读基线 → 用户已选的 D–I → 汇总原厂报告 → 断点询问 → 仅当用户选 J 才执行 J → K 收尾**。A 外观通常最先由人检查；C 若选，作为明确授权的独立破坏性步骤，不自动当作 J 的前置，也不因解锁过就允许 J。

### 2.1 B：只读基线（先做且最省）

- 运行 [scripts/collect_readonly.ps1](scripts/collect_readonly.ps1)（参数见 scripts/README，输出目录写到用户 verification/logs）。只读，不改机。
- 把完整 getprop、dumpsys 等留盘；对话只汇报关键读数：型号、代号、系统版本/安全补丁、锁状态/verified boot、槽位、SELinux、调试状态、电池健康计算（charge_full / charge_full_design）、存储、显示模式。
- 对照 [profiles/pixel8-shiba.md](profiles/pixel8-shiba.md)；其它 Pixel 看 [profiles/other-pixels.md](profiles/other-pixels.md)，未知机型先探测，不硬套。
- **解锁资格**：<code>settings get global oem_unlock_allowed</code> 返回 null 只是键不存在，不能据此说“不能解锁”。若要查能力，问用户是否允许重启到 bootloader 运行 <code>fastboot flashing get_unlock_ability</code>（只查询，解锁能力≠授权解锁），随后 <code>fastboot reboot</code>。有些运营商定制机可能为 0；不要建议绕过。
- IMEI/序列号：默认不要在公开报告里写全。若用户要核对，可只记 last4/一致性与来源；截图若含 IMEI 标明敏感并本地保存。
- 电池健康只是参考：读数会随温度/校准变，不等于续航、快充、无线充电或加热测试通过。

### 2.2 D–I：人工 + 自动

按所选组读 [docs/checklists.md](docs/checklists.md)，逐项执行并记录。一般规则：

- 先告知用户本步要做什么、他需要看/听/摸/试什么、大概多久；需要手机操作就停下等确认。
- 能用脚本算的让脚本算（纯色图中心 RGB、触控轨迹统计、文件元数据），不要把原始大图/长日志整段塞进对话；摘要+路径即可。
- 相机/屏幕/音频样张会含个人信息：测试前提醒；确认是测试用文件；原始样张留本机，公开只引脱敏摘要；人脸/录音不入公开仓库。
- 实际拨号：拨一个你/用户已知的测试号码（如运营商自有客服），观察呼叫是否从“正在呼叫/DIALING”进入通话计时（ACTIVE）并听清；挂断。只看信号或 IN_SERVICE 不够。具体号码不写死在证据里，电话/录音属隐私。
- OTA：先说清可能需要下载数 GB、可能 20–40 分钟甚至更久、期间保持充电、别频繁切网、不要每几秒截图。用稀疏状态检查；等待进程在后台，不要 busy-loop。详见 [docs/agent-wait-and-token.md](docs/agent-wait-and-token.md)。不要为了测试而随意清 Google 服务框架或强制重启。
- 充电/温升有安全边界：如异常烫手、鼓包、异响、异味立即停止并交给人。没有无线/反向配件就写 not_tested，不编造。

### 2.3 原厂阶段报告 + 强制断点

汇总 A–I：一张表列出每项 status、依据类型、证据、未测/跳过。给出你能下的结论与不能下的结论（如“未发现与假机/翻新矛盾的证据” vs “证明是全新原封”）。

**然后必须停止。** 不要直接进入 C 或 J；明确向用户提问：

> 原厂阶段已完成。下一步由你选：① 保留原厂，不做刷机；② 先考虑退货/换机；③ 在明确了解风险后，由我协助按官方文档刷 GrapheneOS（会解锁并清空数据，另需确认）。

只有用户**明确选 ③ 且确认可清空数据/已备份**，才进入 [docs/grapheneos.md](docs/grapheneos.md) 的 J。保留用户选择到 <code>breakpoint.decision</code> 与 <code>breakpoint.confirmed_at</code>（状态模板里的对应字段）。即使 J 被选中，也要在真正执行 <code>fastboot flashing unlock</code> 或刷写前做最后确认；如果用户反悔或未确认，停在原厂。**不得把“不刷就退货”当威胁，不得催选。**

### 2.4 C：解锁→回锁（可选，破坏性）

只有在用户明确要这个检查（例如验证回锁能力和锁状态）并了解会清数据时才做。严格步骤说明放 checklist；核心：

- 先确认已备份/可清空；手机电量充足、连接稳定；一次只做一步并等用户按音量键确认。
- 用官方 fastboot：<code>fastboot flashing unlock</code> → 用户在手机用音量键选肯定项并确认 → 等待清空、自动重启、完成开机向导 → 用户重新开启开发者选项和 USB 调试、授权 ADB → 验证解锁态（如 flash.locked=0、orange、fastboot unlocked） → 用户再次明确同意后 <code>fastboot flashing lock</code> → 用户按键确认 → 等待清空/重启 → 验证回锁（fastboot unlocked:no；系统锁属性；原厂预期 locked=1、green）。若任何一步不符，停下报告，**不要盲目反复上锁/解锁**。
- C 不授权任何刷写/第三方镜像；若已刷其它系统，不要按原厂 green 要求评价 yellow。回锁只有在系统完整且与原厂/官方签名匹配时才安全。

### 2.5 J：GrapheneOS（只走断点后的可选进阶）

- 完整先读 [docs/grapheneos.md](docs/grapheneos.md) 与官方 <https://grapheneos.org/install/cli>。仅限已知兼容的 Pixel（本仓库只实测 Pixel 8 shiba）。仅用官方发布与官方签名/哈希；警告用户所有数据会被清空、需人在手机边按音量键并完成可能强制联网的设置向导。
- 不自动开始下载/刷入，即使你已有权限；先确认设备代号/当前固件与官方要求相符、电量、线材、备份。使用官方 <code>flash-all</code> 或官方 WebUSB；不改写官方脚本。日志留盘，人确认后才回锁。
- 刷后预期锁状态与版本因系统而异：原厂回锁 green；GrapheneOS 锁定态通常 yellow（自定义 AVB），不是故障。最终必须读回 <code>fastboot getvar unlocked</code> 并记录实际值，不要只信屏幕。
- 刷后必须重测基本可用性：开机、触控、相机、Wi‑Fi/数据、**实际拨号/VoLTE**。GrapheneOS 后中国大陆运营商可能注册 LTE/5G 却呼出不接通（实测遭遇过）；注册成功不是通过。指南列了本次有效线索（原生 SIM VoLTE 开关、Settings 搜索 Carrier settings overrides）；使用任何第三方 helper/调试 APK 前先说明它非官方、debug 签名、可能被未来 OTA 破坏，需用户自行判断，不随仓库分发，不默认安装。
- 重启/OTA 后重新检查实际通话。不要把一次临时 override 说成持久；实测重启后 native override 可能被清空。

## 3. 等待、轮询与省 token（摘要，细则见 docs）

- 启动任何长操作前告诉用户：预计可能要多久、正常会出现哪些“没动静”（如重启时 adb devices 为空 1–2 分钟、OTA 下载可能 20+ 分钟）。**把预期说清能减少用户焦虑和无用轮询。**
- 第一次重试前先看一次状态；不要每 1–2 秒轮询或反复截屏。用后台等待/通知或低频（例如每 15–30 秒一次摘要，OTA 进度只在阶段变化时说）；“没变化”的重复读数留在脚本输出，不要反复发给模型。
- 有明确阈值才叫停：例如单次尝试成功后正常；数分钟无进度可查电量/网络/屏幕是否被暂停；5–10 分钟毫无进展再排查，不频繁杀进程/重启。超时是 <code>blocked</code> 不是 fail 的充分条件；向用户报告。
- 原始输出 > 几十行就落盘，只给 Agent/用户看关键行；长截图用脚本提取数值。一次只取所需证据；别重复截同一页面，别把同一事实既 dump  UI 又截屏又贴日志。
- 用户不在时不要假设“可以自动下一步”。能独立做的先做；需要人的步骤列出清单，等回来一次做完。
- 每次 update state 加 timeline；不要让上下文记忆当唯一进度。

## 4. 报告与收尾

报告用 [templates/report.md](templates/report.md)。必含：结论摘要表、设备与时间、各组结果、证据索引（本机路径/相对路径）、边界与未独立验证项、待人工/待选事项、清理状态。

- 结论只写证据支持的范围。关键失败/疑问要显著列出；不能用“也许没事”掩盖。
- 清楚区分原厂阶段与实际刷后的现行状态：报告不要混用旧 green/locked 与刷后 yellow 的读数。
- K 清理先列提议（卸载哪些测试 App、删哪些测试文件、是否恢复旋转/刷新率/音量/超时、USB 调试/无线调试/ADB 授权、代理/VPN/账号、下载的 APK 与 window_dump），经用户同意再做；不要删系统包/未知文件/用户照片。刷机本身会清数据，但备份与云端副本是另一回事。
- 最终消息给短摘要 + 报告/证据链接 + 最重要的未测项 + 如果适用，下一步可选决定（含断点）。不要仅给一大段原始日志。

## 5. 常见误区（已在真实流程踩过）

- “adb 看不到手机”常见于 USB 网络共享/NCM 抢占、线材只充电、未授权或重启中；按 troubleshooting 分级排查，不要先怪手机坏了。
- PowerShell 里 <code>adb shell</code> 多条命令要正确引用；别让本地 shell 把分号后的 getprop 当本地命令。
- 看 <code>verifiedbootstate</code>：stock green；GrapheneOS 回锁 yellow 是预期。两者都不应写成 orange 还声称已锁定。
- OTA 安装成功看 update_engine 的 Success 行或系统版本/补丁/槽位变化；“发现更新”≠已安装；“重启后看见新版本”仍要进一步检查更新页已是最新。
- OTA/重启后代理、Wi‑Fi 可能变；网络问题由用户处理。测试完成勿私自改 Proxy/Clash。
- 通话测试看 mCallState/mForegroundCallState 与通话 UI 计时；状态数据库里 voice IN_SERVICE 不代表接通。挂断后确认回到 idle。
- 兼容性：Pixel 8 的数值/界面只作基线，其他型号先探测，不承诺通用。

## 6. 资源索引

- [检查清单](docs/checklists.md) · [新手指南](docs/beginner-guide.md) · [排障](docs/troubleshooting.md) · [隐私与清理](docs/privacy-and-cleanup.md)
- [GrapheneOS 进阶指南](docs/grapheneos.md) · [等待与省 token](docs/agent-wait-and-token.md)
- [Pixel 8 shiba 基线](profiles/pixel8-shiba.md) · [其它 Pixel](profiles/other-pixels.md)
- [状态模板](templates/state.json) · [报告模板](templates/report.md) · [脚本说明](scripts/README.md)
