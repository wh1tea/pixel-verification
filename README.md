# Pixel 验机 · pixel-verification

> **语言 / Language：** **中文** | [English](README.en.md)

> 一套给**人 + AI Agent** 协作使用的 Google Pixel 验机技能：先选你真正要查的项目，再开工；能自动采集的留证据，必须人看的就明确安排人；最后给出**有依据、有边界**的报告。

本仓库把一次真实 Pixel 8 从开箱到原厂 OTA、再到 GrapheneOS 的完整踩坑，整理成可复用的提示词、检查清单、轻量脚本和模板。**不是“一键全自动诊断”，也不承诺查出所有问题。**

> **English documentation** starts at [README.en.md](README.en.md); every guide has an English counterpart in the same directory.

- 当前为 **v0.1 公开发布版**：脚本未在本仓库重新绑定真机回归；文中的实测证据来自一次真实 Pixel 8 验机。四张截图与全部文字已由所有者审阅并批准公开（见 [PRIVACY-REVIEW.md](PRIVACY-REVIEW.md)）；维护源：<https://github.com/wh1tea/pixel-verification>。
- 仓库内**没有**打包 <code>platform-tools</code>、固件镜像、第三方 APK、签名密钥或任何个人原始日志。

---

## 这个仓库解决什么问题

- **不会漏项，但不是全测**：检查分 A–K 组；开工前由 Agent 一次问清哪些要做、哪些不做，**跳过的不反复追问，也不偷偷补测**。
- **不会把“看起来正常”说成通过**：每条结果区分「实测」「用户确认」「未测」「跳过」「失败」「不适用」。
- **不在危险操作上自动往前冲**：解锁、清数据、刷机必须单独说明风险并取得明确同意；**原厂验机完成后有强制人工断点，由你决定要不要刷 GrapheneOS**。
- **少烧 token**：能脚本算的就不贴大图；原始证据落盘，对话只报摘要、异常和待你确认的事；长时间等待有预期范围和稀疏轮询规则。
- **新手也能用**：先读 [新手指南](docs/beginner-guide.md)。术语会解释，不要求你会写代码。

## 适用边界

| 项目 | 说明 |
|---|---|
| 已实测基线 | **Pixel 8，代号 shiba，8 GB + 128 GB，国际版 GPJ41**；一次完整验机：原厂 Android 15 → Wi‑Fi OTA 到 Android 17 → 按授权刷 GrapheneOS。 |
| 预计可借鉴 | Pixel 8a、Pixel 9 / 9 Pro 等也使用 Android + fastboot 的机型；流程、清单和提示词可参考，**但未实机验证**，硬件规格/相机/OTA 界面/运营商 VoLTE 路径可能不同，需要先探测再套用。 |
| 不保证 | 不保证鉴别所有翻新/改机/欺诈，不替代官方检测或保修；只是把可见证据、人工观察和风险点系统化。 |
| 平台 | 辅助 PowerShell 脚本面向 Windows；核心清单与提示词不依赖 Windows。Linux/macOS 请直接用官方 adb/fastboot 与官方文档，不要照搬 Windows 路径。 |
| 运营商/地区 | 与运营商、型号、地区强相关。本仓库的中国大陆 VoLTE 经验只是**一次实测线索**，不是通用配网教程。 |

## 快速开始（给第一次用的人）

1. **自己准备工具**：从 Google 官方 Android 开发者网站安装 Android SDK Platform‑Tools，并确认终端里能运行 adb、fastboot。仓库不附二进制。可选：Python + Pillow 用于屏幕图像分析脚本（不是必需）。
2. **在手机上打开开发者选项 → USB 调试**，用数据线连接电脑；手机上若弹 RSA 授权，勾选始终允许并允许。遇到需要人工点的步骤，Agent 应停下并告诉你点哪里。
3. **让 Agent 读本仓库**。复制 [prompts/agent-quickstart.md](prompts/agent-quickstart.md) 的提示词，或在 Agent 中直接说：
   > 请先读本仓库的 SKILL.md，按流程开始 Pixel 验机。先问我要检查哪些项，不要修改手机；需要我操作时明确告诉我。
4. **回答开工前的选项**：Agent 应按 [检查清单](docs/checklists.md) 让你选择；对小白推荐非破坏性的 **A、B、D、E、F、G、H、I**。C（解锁→回锁）和 J（刷 GrapheneOS）默认关闭、必须单独明确授权。
5. **跟着做与确认**：Agent 做只读采集、脚本计算和证据归档；屏幕观感、相机对焦、触感、实际拨号等必须你来看/试。凡需要你点屏幕、插拔 USB、切网络/代理、输密码或按音量键，都应该先停下说明。
6. **看报告并做决定**：完成后看 Agent 的报告与 <code>verification/state.json</code>。**原厂验机完成是一个断点：是否刷 GrapheneOS 由你决定，不是默认下一步。**
7. **收尾**：按 [隐私与清理](docs/privacy-and-cleanup.md) 清理测试产物和权限，决定是否保留或退出调试。

更细的走查、每个检查项怎么做和通过标准见 [新手指南](docs/beginner-guide.md) 与 [检查清单](docs/checklists.md)。Agent 执行协议见 [SKILL.md](SKILL.md)。

## 工作流一眼看懂

    A 外观 → B 只读基线 →（可选 C 解锁/回锁或直接跳过）
             → D 屏幕 → E 相机 → F 充电 → G 传感器等 → H 网络/通话 → I OTA
             → 出原厂阶段报告
             → 【人工断点】保留原厂 / 退货换机 / 明确选择刷 GrapheneOS
                              └─ 仅选“刷”→ J（需再次确认清数据；见 docs/grapheneos.md）
             → K 清理与交付

> **关于断点（硬性规则）**：即使 A–I 全绿、即使你最初说过“想全面验机”或“想测试解锁能力”，Agent 到断点也必须停下来问“是否要刷 GrapheneOS”。只有你在看到报告后**单独明确选择刷机**，Agent 才能继续 J；不能把 J 当默认下一步，不能自作主张解锁/刷机。刷机仍会清空数据，需要确认范围与备份。

## 检查分组与是否需要人

| 组 | 检查内容 | 谁来做 | 是否建议默认 |
|---|---|---|---|
| A 开箱与外观 | 包装/封条/机身/屏幕划痕、配件 | **人**：看、拍照留证 | 建议 |
| B 只读身份与基线 | 型号代号、系统版本、锁状态、启动链、电池健康读数；可选查解锁资格 | **Agent**：只读 adb / fastboot 查询 | 建议，最便宜 |
| C Bootloader 解锁→回锁 | fastboot 解锁、清空、重新开调试、回锁验证 | 人按键确认 + Agent 指挥；**清数据、有风险** | 仅明确需要时 |
| D 屏幕 | 纯色、网格、刷新率、最低亮度观感/闪烁 | Agent 准备图 + **人**目视 | 建议（可跳过 PWM 敏感项） |
| E 相机与录像 | 主摄/超广角/前摄、近摄对焦、4K 录 ≥1 分钟 | **人**拍摄观察 + Agent 查文件 | 建议 |
| F 充电与电池 | 电量/健康读数、20% 起充 30 分钟、无线/反向（有配件才测） | **人**插充电器观察 + Agent 记录 | 建议（配件不足标未测） |
| G 传感器/触控/音频/振动/指纹 | 加速度、陀螺、光线、距离、触控轨迹、扬声器、麦克风、振动、指纹 | 混合：**人**试 + Agent 读记录 | 建议 |
| H 通话/移动网络/Wi‑Fi/蓝牙 | SIM 数据、实际拨号/VoLTE、Wi‑Fi 2.4/5 GHz、蓝牙耳机 | **人**插卡/拨号/联网；Agent 查状态、记录实际结果 | 建议 |
| I 系统更新 OTA | 检查、下载、安装、重启、确认最新 | Agent 指挥/观察，必要时**人**点按钮/授权网络 | 建议；需要可用网络与时间 |
| J GrapheneOS 刷机 | 解锁→官方镜像验签→flash‑all→回锁→可用性检查 | **只有断点明确选择才做**；人按音量键；见 [指南](docs/grapheneos.md) | 默认不做，进阶可选 |
| K 清理与交付 | 卸测试应用、删测试文件、关调试、恢复设置、隐私审查 | Agent 列清单，**人**同意后执行/自行操作 | 必做收尾 |

各组的详细步骤、通过标准与“哪些只是用户确认”见 [docs/checklists.md](docs/checklists.md)。

## 关键安全红线

- **不要未获同意就解锁、清数据、刷机、回锁或恢复出厂。** 先把后果讲清楚，再问；把“允许”与“已确认清空”区分开。
- **回锁有门槛。** 只有完整官方原厂系统（预期 locked=1 / green）或按官方步骤完整刷好的 GrapheneOS 才可考虑回锁。不要拍到一半就锁，不要锁第三方/来路不明镜像，否则可能无法开机。
- **只信官方安装包与官方步骤。** 需要刷机时直接读 [GrapheneOS 官方安装文档](https://grapheneos.org/install/cli)，本仓库指南只作辅助。校验哈希与签名，不镜像、不打包、不代下未知来源。
- **Agent 不碰密码、账号、支付、短信验证码与代理配置。** 需要登录/退出账号、切网络、配代理、接 USB/插拔线、点手机确认键 → 停下来交给人。
- **不要用“状态查询成功”替代功能验证。** 例如移动网络已注册（IN_SERVICE）不等于电话能接通；必须实际拨一次并看到通话计时；VoLTE 是否可用要看真实通话，不只看 carrier_config 的某个布尔值。
- **不要上传原始证据。** 日志/截图可能含序列号、IMEI、号码、SIM、Wi‑Fi 名称、IP/MAC、通知、账号、人脸、麦克风原音。默认只留本机，分享前脱敏。

## 截图说明（所有者已审阅并批准）

下面三张“原厂系统更新”截图来自刷机前的原厂系统（发现更新与下载进度为 Android 15 界面，已是最新为 OTA 到 Android 17 后的界面）；另一张是 GrapheneOS 首次开机后的主页。都是本仓库所有者自愿提供、并于 2026‑12‑17 审阅批准公开的截图。逐张说明、风险与审批记录见 [PRIVACY-REVIEW.md](PRIVACY-REVIEW.md)。

| 原厂：发现更新 | 原厂：下载安装中 | 原厂：已是最新 | GrapheneOS 主页 |
|---|---|---|---|
| <img src="assets/screenshots/stock-system-update-available.png" width="150" alt="原厂系统更新可用"> | <img src="assets/screenshots/stock-system-update-progress.png" width="150" alt="原厂更新安装进度"> | <img src="assets/screenshots/stock-system-update-uptodate.png" width="150" alt="原厂系统已是最新"> | <img src="assets/screenshots/grapheneos-home.png" width="150" alt="GrapheneOS 主页"> |

- 图片仅示意界面，不代表所有 Pixel 或所有 Android/GrapheneOS 版本。
- 我们**没有**把含人脸、IMEI、手机号、通知内容、SSID/BSSID/IP/MAC 的原始截图放进仓库。
- [assets/screen-test-images/](assets/screen-test-images/) 里是脚本生成的纯色与网格测试图，可以放心使用；[assets/screenshots/README.md](assets/screenshots/README.md) 有每张图的来源概述。

## 省 token、等得久也不慌

一次原厂 OTA 实测用了 **3.18 GB、22 分 49 秒**（约 2.3 MB/s），重启到开机完成约 **1 分 25 秒**；官方 GrapheneOS <code>flash-all</code> 实测 **158.9 秒**。不同网络/镜像/版本会差很多。

- Agent 应先告诉你预计可能要等多久、哪些“看起来没反应”是正常的（比如重启期间 adb 看不到设备），再用 **稀疏轮询/后台任务** 等待，而不是每秒狂查、重复截图。
- 这不是把等待“取消”，而是把 token 花在需要判断的地方。完整策略、状态模板和示例见 [docs/agent-wait-and-token.md](docs/agent-wait-and-token.md)。
- 脚本 [scripts/wait_for_boot.ps1](scripts/wait_for_boot.ps1) 可低频等到重启完成；[scripts/collect_readonly.ps1](scripts/collect_readonly.ps1) 一次采完只读基线，平时对话只看摘要。

## 目录结构

所有中文文档都在同目录提供同名 `.en.md` 英文版（根目录为 README.en.md、SKILL.en.md、PRIVACY-REVIEW.en.md）。

    pixel-verification/
    ├── README.md / README.en.md      中文 / 英文总览与快速开始
    ├── SKILL.md / SKILL.en.md        给 Agent 的执行协议（硬规则在这里）
    ├── PRIVACY-REVIEW.md            截图/隐私审阅与批准记录
    ├── LICENSE                      MIT
    ├── prompts/
    │   └── agent-quickstart.md      复制给 Agent 的开工提示词
    ├── profiles/
    │   ├── pixel8-shiba.md          已实测机型基线；不要把数值套到别的型号
    │   └── other-pixels.md          8a/9 等“预计可用、未实机验证”的探测思路
    ├── docs/
    │   ├── beginner-guide.md        小白走查
    │   ├── checklists.md            A–K 组详细清单、通过标准、人工/自动分工
    │   ├── troubleshooting.md       常见故障与排查
    │   ├── privacy-and-cleanup.md   隐私、脱敏与手机清理
    │   ├── grapheneos.md            可选进阶：官方刷机 + J 断点 + 刷后通话经验
    │   └── agent-wait-and-token.md  等待/轮询/省 token 协议
    ├── scripts/                     通用只读采集/等待/分析辅助（见 scripts/README.md）
    ├── templates/
    │   ├── state.json               进度与结果唯一来源（复制到用户目录）
    │   └── report.md                验机报告骨架
    └── assets/
        ├── screenshots/             四张已获所有者批准公开的截图
        └── screen-test-images/      纯色/网格测试图（可自由使用）

## 脚本是助手，不是判官

- [collect_readonly.ps1](scripts/collect_readonly.ps1)：只读采集基线；拒绝在目标序列号不是 adb device 状态时乱跑；不改设置、不安装、不重启。
- [wait_for_boot.ps1](scripts/wait_for_boot.ps1)：重启/OTA 后低频等待 sys.boot_completed，超时退出，不反复骚扰手机。
- [run_official_flash.ps1](scripts/run_official_flash.ps1)：可选高级包装器，只调用**未经修改**的官方 flash‑all.bat；默认 dry‑run，需显式 -Execute，并保留 stdout/stderr 日志。不是新手必需。
- [analyze_screen_colors.py](scripts/analyze_screen_colors.py)、[analyze_touch_trace.py](scripts/analyze_touch_trace.py)：把色块截图/触控轨迹转成摘要，避免把大图塞进对话；结果只辅助人工判断。
- 所有脚本的具体参数与依赖见 [scripts/README.md](scripts/README.md)。**发布前未在每台机器/每款 Pixel 上重新实机回归**；先读代码、先 dry‑run，失败就停下，不要硬套。

## 实测记录从哪里来

本仓库由一次真实验机沉淀（2026‑12‑17，Asia/Shanghai，一台 Pixel 8）。原始日志与个人报告留在所有者本机，**不随仓库公开**。仓库只保留：

- 可复用的步骤与模板；
- 去个人化的数值（例如电池 4,478,000 / 4,550,000 µAh ≈ 98.4%；OTA 3.18 GB / 22m49s；flash‑all 158.9s）；
- 少量已批准公开的截图（见上）；
- 公开来源的 GrapheneOS 版本/哈希信息（以官方页面为准，可能过时）。

关键经验：**解锁本身不等于系统可用；回锁状态因系统而异；刷机后 VoLTE 配置可能失效；重启/OTA 后要重新确认实际通话。** 详见 [docs/grapheneos.md](docs/grapheneos.md) 与 [docs/troubleshooting.md](docs/troubleshooting.md)。

## 参与改进

- 有别的 Pixel 机型实测记录：新增或补充 profiles/ 的机型基线，并注明哪些是实测、哪些只是官方规格。
- 发现问题：请提供步骤、期望、实际与脱敏后的关键输出；**不要贴未脱敏的原始 dumpsys/logcat/截图**。
- 改脚本：先 dry‑run，保留只读默认与显式危险操作门槛；不要加入自动下载固件/APK、自动解锁/回锁、绕过账号或锁的代码。

## 免责与合作声明

本项目是社区整理，**与 Google、GrapheneOS 项目、任何运营商或第三方工具作者无隶属或背书关系**。刷机、解锁、回锁、第三方 APK、修改系统配置都可能造成数据丢失、保修变化、安全风险或设备无法启动；风险由操作者自行承担。若不确定，停在原厂验机结论，不要执行高风险步骤。第三方工具（如 Shizuku、Ims、PixelVolte5G 等）只在指南中被提及/警示，**不随仓库分发**。

[MIT License](LICENSE) © 2026 wh1tea · 维护源：[github.com/wh1tea/pixel-verification](https://github.com/wh1tea/pixel-verification)
