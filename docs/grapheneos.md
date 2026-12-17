# GrapheneOS 可选进阶指南（Pixel 8 / shiba）

> **语言 / Language：** **中文** | [English](grapheneos.en.md)

> **可选进阶，不是验机流程的下一步，也不是一键刷机教程。** 原厂验机报告给用户看后必须先停在[第 0 节断点](#0-断点是否刷-grapheneos必须由用户单独明确选择)。
> 适用：仅 **Pixel 8（代号 `shiba`）**；本次实测设备为 Pixel 8、8 GB + 128 GB、国际版 GPJ41。其它 Pixel 请先看 GrapheneOS 官方支持列表并重新确认，不要把本文当通用刷机教程。
> 依据：GrapheneOS 官方安装文档（2026-12-17 查阅）＋本仓库对一台 Pixel 8 的**一次实测**。官方文档会更新，冲突时以官方为准；本文所有版本、数值、界面和运营商经验只代表那一次，**不是保证**。

## 0. 断点：是否刷 GrapheneOS（必须由用户单独明确选择）

这是硬规则，另见 [SKILL.md](../SKILL.md) 与 [新手指南第 8 节](beginner-guide.md#8-关于-grapheneos它是单独的决定不是验机下一步)。

**时点**：原厂验机（A 外观、B 只读基线、用户已选的 C–I）完成，汇总好原厂报告并**展示给用户之后**，必须暂停。

**由用户三选一**：

1. **保留原厂（不刷）**：这是完整、合理的路线。J 记为 `skipped`，进入收尾/交付；不再劝、不自动补做。
2. **退货或换机**：保持原厂未解锁状态，不解锁、不清空、不刷机；按购买渠道的流程处理。
3. **在明确知情同意后刷 GrapheneOS**：才可进入 J。即便选了这一项，真正解锁/清空前仍要**再次确认**用户已备份并同意清空数据；手机上的音量键确认由用户本人按。

**不能做的事**：

- **J 不是默认下一步**。不能因为 A–I 全绿、原厂阶段没发现硬件问题、用户说过“全面验机/测试解锁能力”、就自动进入或先下载/解锁/刷入。即使开工时表达过“想刷”，也要在原厂报告后重新过这个断点，由用户单独明确选择。
- 沉默、没回复、只问价格/时长、“先看看”等都不算同意；断点没有“等超时自动继续”。
- 不能在断点前先解锁或预下载；不要用“接下来就刷机”之类说法把刷机写成必然流程。
- 不用“不刷就退货”施压，也不要反复催选。

**记录到 `verification/state.json`**（字段见 [templates/state.json](../templates/state.json)）：

- 等待选择时：`breakpoint.name="grapheneos_decision"`、`breakpoint.status="pending"`、`breakpoint.prompted_at` 填展示报告的时间；`decision` 为 `null`，`backup_and_wipe_confirmed` 为 `false`；`next_human_action` 写三选一；`checks.J` 保持 `pending`，**不要**写 `in_progress`。
- 用户选 ①：`decision` 写“保留原厂（不刷）”，`checks.J.status="skipped"`，然后进入 K。选 ②：记录“退货/换机”，同样不进入 J。
- 用户选 ③：先记录单独明确的选择（`decision`），再把 `backup_and_wipe_confirmed` 设为 `true` 仅当用户**再次确认已备份且同意清空**；`confirmed_at` 填两次确认的时间点或分开在 `destructive_consents` 里留痕。`checks.J` 才可从 `pending` 转 `in_progress`。
- 用户改口/尚未确认备份：停住，保持原厂；不要抢跑。

**可直接改写的提问模板**（把报告链接/摘要先给用户看）：

```text
原厂验机阶段已完成，报告在 <报告位置>（摘要见上）。接下来是否刷 GrapheneOS 由你决定，不是默认步骤：
① 保留原厂，不刷机，继续收尾/交付；
② 退货或换机：保持原厂未解锁、未清空，按购买渠道处理；
③ 在了解风险后，按官方文档协助刷 GrapheneOS。

若选 ③，请知悉：解锁会清空全部数据，回锁会再次清空；需要你本人按音量键确认，并完成可能要求联网的初始化向导；
只使用官方发布包和官方步骤，不保证回退或保修。

请告诉我选哪一个。若选 ③，请再确认：是否已备份、是否同意清空数据。现在先不开始。
```

## 1. 适用范围、风险与准备

| 项目 | 要求 / 说明 |
| --- | --- |
| 设备 | **只对 Pixel 8 / `shiba`** 做实测基线，型号 `GPJ41`、8 GB + 128 GB；必须先用只读方式确认代号/型号，别把别的机型镜像刷进来。其它 Pixel 只按 GrapheneOS 官方支持列表和官方步骤；本仓库未实测。 |
| 官方入口 | 先读 [GrapheneOS 官方 CLI 安装指南](https://grapheneos.org/install/cli)；发布页 [grapheneos.org/releases](https://grapheneos.org/releases)、签名材料 [grapheneos.org/allowed_signers](https://grapheneos.org/allowed_signers)。本指南不替代官方步骤。 |
| 前置门槛 | 已过[第 0 节断点](#0-断点是否刷-grapheneos必须由用户单独明确选择)，且已完成备份/清空确认；手机电量充足、电脑 USB 直连稳定、网络可用；用户人在手机旁。 |
| 会失去什么 | 解锁会清空全部用户数据；回锁会**再次清空**；应用、设置、账号、旧 VoLTE 配置/辅助 App 都会消失。照片、聊天、验证器/2FA、工作资料等要事先备份。保修/退换可能受影响，自己判断风险。 |
| 警告/风险 | 解锁期间是 `orange`（不再是原厂安全状态）；刷后回锁可能显示黄色启动提示；操作中出错可能无法开机。不能保证“一定成功”或“可无痛回退”。 |
| 不碰的情况 | 运营商锁、FRP、账号锁、非自己的设备、想绕过限制等情况：**停止**，不建议绕过。 |
| 时间与等待 | 解锁到完成原厂向导、再到能刷，实测约十几分钟（含用户操作）；官方 `flash-all` 实测 158.9 秒；回锁后再开机还要等。实际受用户速度、USB、机器影响，详见[等待协议](agent-wait-and-token.md)。 |

**开始前准备清单**：

- 用户已完成备份，并再次确认可以清空；口头的“可以”也要落到 `breakpoint.backup_and_wipe_confirmed` 与时间。
- 从 Google 官方 Android 开发者网站准备较新的 `adb`/`fastboot`（官方 CLI 要求 fastboot ≥ 35.0.1；本次用 37.0.3）。不要用来源不明的工具或驱动。
- 准备好原始 USB 数据线、稳定电源与网络；关掉会抢占设备的手机助手/其它刷机工具；只连接这一台目标手机。
- 先读官方指南当天的步骤；不要凭旧版本号、旧界面或本文的哈希直接操作。

## 2. 官方发布包与验签（只用官方包）

按官方 CLI 的 **Obtaining factory images** 与 **Flashing factory images** 两节执行。核心原则：**只下载 grapheneos.org 的官方发布 zip，并验证官方签名链；不要用网盘转载、第三方镜像、自编译包或其它机型包。**

### 2.1 本次实测的官方包（仅作例子）

- 当天官方发布页 Pixel 8（`shiba`）Stable 为 **2026121000**；文件 `shiba-install-2026121000.zip`，2,229,752,390 字节。
- 下载地址：`https://releases.grapheneos.org/shiba-install-2026121000.zip`，同目录的 `.zip.sig` 是独立签名。**版本号会变，操作当天请重新确认官方发布页，不要刻舟求剑。**
- 实测 SHA-256：`ff5263a58ece53a60a08140115faa0cd3e1ad4a3fbcaadcfdf0a68ada8e5b7ee`。哈希只是完整性附加检查，**不能代替签名校验**。
- `tar` 解压后 35 个文件、约 4.7 GB；`flash-all.bat` 保持官方原样，未改动。

### 2.2 官方验签怎么做（概要）

1. 按官方 CLI 的 **Obtaining factory images**：取得官方 `allowed_signers` 及其独立签名 `allowed_signers.ed25519.sig`，按官方页面给出的旧 Ed25519 公钥核对 `allowed_signers`。信任锚必须来自官方渠道。
2. 同时下载官方 `shiba-install-<版本>.zip` 与 `.zip.sig`。
3. 用官方文档给出的 `ssh-keygen -Y verify` 命令校验 zip 的 `factory images` 签名（身份为 `contact@grapheneos.org`）。官方页面分别列出 Linux/macOS/Windows 的写法；Windows PowerShell 不认 Unix 的 `<` 重定向，请照抄官方对应平台的写法，别把 Linux 命令硬搬到 PowerShell。
4. 校验通过再解压、再刷。**验签失败、文件名/版本不对、或来源可疑：停止，不刷。**

本次实测记录：

- 用官方旧 Ed25519 公钥校验 `allowed_signers` 的独立签名，输出 `Good "allowed signers" signature for contact@grapheneos.org with ED25519 key SHA256:AhgHif0mei+9aNyKLfMZBh2yptHdw/aN7Tlh/j2eFwM`。
- zip 的 `factory images` 验签通过：`Good "factory images" signature for contact@grapheneos.org with ECDSA key SHA256:76bgcCAUVFSZK6VuQm/f1VyzoXGATL7R9ib+b8RIzDc`，退出码 0。
- 以上公钥指纹是公开信息，只用于核对当时输出；以官方页面为准。

> 不要帮用户找“破解版”“免解锁包”或“改好 VoLTE 的镜像”；也不要自行打包 APK/固件进仓库。日常下载和验签请用户自己掌握。

## 3. 解锁、官方 flash-all 与回锁

下面的顺序来自官方 CLI，并标注本次实测情况；**实际执行以官方指南当天文字为准，不跳步、不重排、不添加额外步骤。**

### 3.1 解锁（会清空数据）

1. 最后确认：用户已备份且同意清空（`backup_and_wipe_confirmed: true`）；别的准备就绪；用户人在手机旁。
2. `adb reboot bootloader` 进入 bootloader。解锁只应用官方 `fastboot`，不要用第三方一键工具。
3. `fastboot flashing unlock`；手机屏幕上会出现确认，**由用户本人用音量键选择接受、按电源键确认**。这一步会抹掉全部数据并重启。若命令不被允许、设备的解锁能力为 0、或出现运营商锁提示：停止，不绕过。
4. 等手机重启后，**用户本人**完成原厂向导（可能要联网/登录，密码和验证码不要让用户发到聊天里），再到开发者选项打开 USB 调试、授权电脑。
5. 确认解锁态：本次 20:06:01 读到 `ro.boot.flash.locked=0`、`verifiedbootstate=orange`、`vbmeta.device_state=unlocked`。读数不符合或仍锁着，先停下来查，不要盲刷。

实测提醒：解锁后到重新开好 USB 调试，可能因向导、联网、账号等原因花十几分钟；不是故障，别反复按音量键或反复重启。

### 3.2 运行官方 `flash-all`（不要改脚本、不要中断）

- 只用官方发布 zip 里原样的 `flash-all.bat`（或在 macOS/Linux 用官方 `flash-all.sh`）。**不要编辑、不要绕过、不要自己拆命令重排**；官方脚本已包含它需要的 fastboot 重启、固件与系统分区刷写步骤。
- Windows：按官方 CLI 的说明，在解压出来的目录运行官方 `flash-all.bat`（官方页面也写作 `./flash-all.bat`）。若使用仓库的 [scripts/run_official_flash.ps1](../scripts/run_official_flash.ps1)，先读 [scripts/README.md](../scripts/README.md)：它默认 dry-run，只有加 `-Execute` 才调用**未修改**的官方 `flash-all.bat`，且只重定向输入输出、记录退出码；它不解锁也不回锁。
- **官方脚本运行期间不要碰手机、拔线、再开另一个 adb/fastboot 或刷机命令，也不要中途回锁。** 等它自己完成、看到退出码。
- 本次实测：20:06:24–20:09:03，官方 `flash-all.bat` 原样运行，**`EXIT_CODE=0`、158.9 秒**，出现 `Flashing super 1/17`…`17/17`，无 `FAILED`/error。这是**一次观测**，不能当作超时保证：更慢、界面不同都正常，别因“超过 158 秒”就手动杀进程。
- **失败即停**：若脚本退出码非 0、出现 `FAILED`/error、被中断、拔出线缆，或发现刷错机型/来源不对：**不要回锁**，不要乱重试。保留输出、退出码和屏幕现状，先向官方文档/社区求助；错误输出比盲目重试更有用。

### 3.3 回锁（会再次清空）

- 官方要求：**等 flash-all 成功完成后、正常使用前**，再锁定 bootloader；锁定会再次清空数据。
- `fastboot flashing lock` → 手机端确认（官方：音量键切换选择、电源键确认）→ 用户本人按。
- **硬红线：只允许在“刚用官方 `flash-all` 完整刷完官方签名发布包”后回锁。绝不能用非官方、自编译、来路不明或改过的镜像回锁。** 锁定后系统靠 matched AVB key 验证；非官方镜像可能导致无法启动/变砖。不要为了把 `yellow` 变成 `green` 做任何额外操作。
- 本次实测：20:09:15 `fastboot flashing lock` 返回 `OKAY`；20:09:47 用户在手机上确认；随后 fastboot 读到 `unlocked: no`、`current-slot: a`（这是回锁当时；之后 OTA 活动槽位到 `_b`）。回锁后再次清空，`fastboot reboot` 后第一次启动成功。
- 若回锁后无法开机、卡启动、读到 `orange`/`red`/仍 `unlocked: yes`：停止，不要反复上锁/解锁/刷写；记录屏幕与命令输出并求助。

### 3.4 首次开机与收尾

- 回锁后首次开机可能要等一阵，别急着拔线或重刷；完成 GrapheneOS 首次设置向导（可能需联网，Wi‑Fi/密码由用户操作）。
- 官方说明：首次设置的最后一步会有一个关于 `OEM unlocking` 的开关，默认处于勾选状态；保持勾选会禁用 OEM unlocking，官方推荐这样做。之后如需更改，可在开发者选项里操作。是否保持 USB 调试开启由用户决定；本次测试保持 ADB 开启，只是当时状态，不是通用建议。
- 之后按第 4、5 节核对版本、锁状态、可用性和实际通话；不要把“开机看到桌面”就当作全部通过。

## 4. 本次实测：版本、锁状态与可用性

### 4.1 那次实际读数

| 项目 | 本次实测 |
| --- | --- |
| 刷入/首次启动 | GrapheneOS **2026121000**（官方 `shiba-install-2026121000.zip`，回锁后首次启动成功） |
| 重启时自动更新 | 2026121000 → **2026121001**；build `CP4A.261205.008.B2`；Android 17 / SDK 37；安全补丁 `2026-12-05`；slots `_b`；`sys.boot.reason=reboot,ota`。**具体下载时点未抓 log，不能据此说下载用了多久。** |
| 最终锁状态 | `ro.boot.flash.locked=1`、`ro.boot.verifiedbootstate=yellow`、`ro.boot.vbmeta.device_state=locked`（21:09:10 只读采集）；回锁后 fastboot 当时读到 `unlocked:no`。 |
| 其它只读状态 | SELinux `Enforcing`、`ro.debuggable=0`；电池健康读数 **98.55%**（4,484,000 / 4,550,000）、循环 6、25.1 °C；`/data` 约 **3%** 已用；ADB USB 在线。 |
| 刷后做过的检查 | 正常开机；回锁属性；无 GMS/vending；GrapheneOS 包身份；Wi‑Fi 连接；相机应用启动/前摄预览（后摄遮挡下不作为画质结论）；实际拨号成功；重启/自动 OTA；最终只读采集。 |
| 没有做的 | 没有在 GrapheneOS 上重跑完整 D1–D6 验机体检；没装 Google Play/沙盒 Play；没 root；没关 ADB；没有独立 auditor；**不提供任何保修保证**。原厂阶段的屏幕/相机/传感器/指纹/充电记录只能作为刷机前依据，**不再代表现系统复测**。 |

### 4.2 为什么原厂是 green，而 GrapheneOS 锁定是 yellow

- **原厂 Android 锁定**：预期 `locked=1` / `green` / `locked`。原厂解锁后是 `orange`。
- **GrapheneOS 回锁**：预期 `locked=1` / **`yellow`** / `locked`。GrapheneOS 使用自己的 verified boot 公钥；“加载 alternate OS 时显示黄色提示，并给出基于 verified boot 公钥 SHA-256 的 ID”（官方说明）。**yellow 不是解锁、也不是回锁失败，不要试图把它弄成 green。**
- 官方列出的 **Pixel 8 GrapheneOS verified boot key hash**：`cd7479653aa88208f9f03034810ef9b7b0af8a9d41e2000e458ac403a2acb233`。官方说 Pixel 6 及以后会显示完整 hash，可与官方列表对比。
- **本次边界**：只读属性读到 `yellow`；**没有对黄色启动提示里显示的 hash 逐字拍照核对**，因此 hash 一致性属于待复查项，不能写成已独立验证。
- 锁状态以实际读回为准：回锁后看 fastboot `unlocked: no`，系统内看 `ro.boot.flash.locked`、`ro.boot.verifiedbootstate`、`ro.boot.vbmeta.device_state`；不要只看屏幕图标。若出现 `red` / 仍 `orange` / `unlocked: yes`，按第 6 节停止。

## 5. 刷后通话：失败现象、恢复路径与边界

### 5.1 先记住：注册成功 ≠ 能打电话

刷完后，**必须实际拨一次**（用运营商客服这类测试号码；本次拨 10010）并看到通话接通/计时（ACTIVE），才能说“通话可用”。只看 LTE/5G 信号、`IN_SERVICE`、`VoLTE` 开关或 carrier_config 里的布尔值都不够。

**本次实测故障**：首次启动后两次拨号都停在 `DIALING` 约 40 秒，电话不出声、没接通，虽然当时移动网络显示 LTE `IN_SERVICE`。原因是清空数据后，原厂阶段配好的 VoLTE 修复与第三方辅助配置都随清空消失。

### 5.2 那次有效的路径（仅代表中国联通一次实测）

1. **原生 SIM 设置里打开 VoLTE 开关（关键一步）**：设置 → SIM 卡 → 中国联通 → VoLTE（原来为 OFF）点 ON。本次之后 logcat 立即显示语音无线接入技术从 LTE 变为 `NR_SA`（5G SA，band 78），随后 20:52:34 拨 10010 变为 ACTIVE、出现计时。
2. **Carrier settings overrides（原生覆写页）**：在设置里搜索 `carrier` 才能找到 **Carrier settings overrides**（从 SIM 页直接滚到底看不到）。把 VoLTE / VoNR availability、Wi‑Fi calling availability 设为 **Forced available**，把 5G capabilities 设为 **Force NSA and SA**，再点 **Enable overrides**；界面显示 `Overrides active`，`dumpsys carrier_config` 可见 `overrideConfig: subId=1, type=2`。**这一步在重启前没有单独再测一次通话，不能单独归因为它起了作用。** 界面文案/默认值随 GrapheneOS 版本可能略有不同。
3. **重启 + 自动更新后再测**：21:06 重启，系统自动更新到 2026121001。之后 `dumpsys carrier_config` 的 `mPersistentOverrideConfigs` / `mOverrideConfigs` 都是 `null`，`shizuku_server` 也没运行（只有 manager 进程），但 SIM 设置里的 VoLTE 开关仍是开。21:07:49 再拨 10010，21:07:51 采到 `mCallState=2 / mForegroundCallState=1(ACTIVE)`，截图计时 **00:12**，挂断后回到 idle。**也就是说，在那个时点：回锁 + 重启 + OTA 后，实际通话可用。**

**边界**：

- **不要宣称 carrier overrides 在重启后持久**：实测重启后看不到；也不要宣称 PixelVolte5G 或原生覆写解决了问题。各第三方 helper 对最终可用性的具体贡献没有做逐项消融，只能说“那一次最终可通话”。
- 不是“原生 VoLTE 开关一招通吃”。运营商、SIM、地域、版本和系统更新都可能改变结果；这是中国联通的一次观察，不是通用配网教程，也不是长期保证。
- **以后再 OTA、恢复出厂或重启后，要重新看 VoLTE 设置并实际拨号复核**，不要假定一定还在。

### 5.3 试过但没单独解决问题的第三方 helper（不推荐、不捆绑）

以下均为**第三方、非 GrapheneOS 官方**组件，是那次排障的真实经过，不是让所有人都照装：

- Ims（`io.github.vvb2060.ims`，用户提供）+ 官方 Shizuku 13.6：Android 17 上 Shizuku 应用列表显示 0 个应用，Ims 无桌面入口无法授权 → 没解决。
- Cinnazuku v0.1（同包名 `moe.shizuku.privileged.api` 的 Android 17 兼容 fork，**debug 签名**）+ 给 Ims 授权 → 仍 DIALING。
- PixelVolte5G v1.6（**debug 签名**，GitHub K1tor/PixelVolte5G）：应用自报“已应用”，`carrier_config` 也出现 VoLTE/VoNR 等可用布尔值，logcat 有 “IMS Voice Opt-In 已开启”；但 20:46:28 拨号仍 DIALING → **只写 carrier override 不够**。

**风险提示**：这些 APK 不是官方组件，使用 debug 签名、部分要求高权限（Shizuku/ADB 启动 server），可能引入安全、隐私、保修和升级兼容风险，之后 OTA 也可能失效。**本仓库不背书、不打包、不默认安装**；如用户接受风险自行决定，应自行确认来源与包哈希。记录时它们仍留在手机上（未擅自卸载），这只是当时状态，不是推荐。不要把“装了某个 helper”当作持久修复。

### 5.4 如果通话仍卡在 DIALING

- 不要连续狂拨，也不要直接下结论说“硬件坏了”或“刷机把手机弄坏了”。
- 先确认 SIM/运营商/网络与 VoLTE 开关，按[排障手册](troubleshooting.md)排查；每次只改一个点，再实际拨号看是否 ACTIVE。
- 若最终还是不能稳定通话，如实写“刷后通话未通过/未确认”，并按第 6 节考虑是否停止、回退原厂或交给人决定；不要用“信号满格”掩盖。

## 6. 停止条件与红线

出现以下任一情况，**先停**，记录现状并报告，不要“再试一下”：

- 还没得到用户在第 0 节断点的单独明确选择，或用户还没再次确认“已备份且同意清空”。
- 设备解锁资格不被允许、遇到运营商锁/账号锁，或发现型号/代号与官方包不匹配；**不要绕过**。
- 发布包来源不是官方、验签失败、版本/文件名对不上，或你改过官方脚本/镜像。
- 官方 `flash-all` 非 0 退出、出现 `FAILED`/error、被拔线/中断、或设备长时间无响应异常；**不要回锁**、不要随意重跑，保留日志求助。
- 只有官方 `flash-all` 完整成功后、才考虑按官方步骤回锁；**绝不对非官方/自编译/来源不明镜像回锁**。
- 回锁后无法开机、`red`、仍 `orange`/`unlocked: yes`，或与预期不符：不要反复上锁/解锁/刷写。
- 实际拨号长时间 DIALING：按第 5.4 节处理，不吹成通过。
- 用户说不想刷了、要退货、或要求停止：立即停，保持原厂状态并收尾。

## 7. 证据口径：哪些能说，哪些不能说

| 类型 | 本次可以写的内容 | 不能扩大的结论 |
| --- | --- | --- |
| 官方说明（2026-12-17 查阅） | 官方 CLI 的解锁/刷机/回锁顺序与警告；GrapheneOS 自定义 AVB 导致回锁 `yellow`；Pixel 8 官方 verified boot hash `cd7479653aa88208f9f03034810ef9b7b0af8a9d41e2000e458ac403a2acb233`。 | 不把官方文档当作已实测；官方页面会变，不能保证最新。 |
| 本次实测 | 官方包 SHA-256/签名结果；官方 `flash-all.bat` EXIT 0 / 158.9 秒；锁状态 `locked=1`/`yellow`；自动 OTA 到 2026121001（`CP4A.261205.008.B2`、Android 17、补丁 2026-12-05、slot `_b`）；SELinux Enforcing；电池 98.55%；`/data` 约 3%；实际拨号 ACTIVE 并计时；重启后 override 为 null、server 不在仍可用。 | 不写成所有机器/所有运营商都会一样；不说“永久解决 VoLTE”；不说“已证明正品/全新”；不把 `yellow` 写成异常；不把 158.9 秒当保证。 |
| 未验证 / 待复查 | 动画提示黄色启动页的 hash 是否与官方一致（未逐字拍照）；Carrier overrides 是否持久（实测重启后看不到）；各 helper 的贡献（未消融）；GrapheneOS 下完整 D1–D6（未重跑）；长期稳定性（未测）；独立审计（未做）；保修（无保证）。 | 不写成“已验证”“永久修复”“已全面复测”“有保修”。 |

**证据与隐私**：原始日志、截图、应用/签名材料只留本机 `verification/`，不进公开仓库。不要公开序列号、IMEI、手机号（含 SIM 设置整页截图）、Wi‑Fi/IP/MAC、人脸/前摄合影、账号等；本文只用公开客服短号 10010 作为示例。公开摘要中的路径全部写相对路径；不写本机绝对路径。

**对外一句话口径**：*Pixel 8 / shiba 一次实测：官方 2026121000 验签通过，官方 flash-all 退出 0、158.9 秒；回锁 locked=1/yellow（GrapheneOS 预期），重启时自动 OTA 到 2026121001；回锁+重启后实际通话可用，但不保证 carrier overrides 持久，也未在 GrapheneOS 重跑完整验机。*
