# 发布前隐私审阅 · PRIVACY-REVIEW

> **语言 / Language：** **中文** | [English](PRIVACY-REVIEW.en.md)

> **状态（2026‑12‑17）：所有者已审阅并批准公开发布；发布目标：<https://github.com/wh1tea/pixel-verification>。**
> 本表是发布前的隐私闸门记录，保留从“待审”到“已批准”的过程；有新的图片或实测记录加入时，重新走一遍。公开前检查与发布后的核验结果见第 4 节。

## 1. 结论速览

- [x] 所有者在看过本表与 4 张截图后于 2026‑12‑17 明确批准公开发布。
- [x] 所有者确认公开署名用 **wh1tea**；仓库原有 LICENSE 的版权行 “Copyright (c) 2026 Baiquan Wang” 保持不变，未改写。
- 当前 4 张已批准公开的截图：**均未包含可见的序列号、IMEI、手机号、通知内容、账号邮箱、Wi‑Fi SSID/BSSID、IP/MAC、人脸或真实拍摄画面**。
- 图像是完整 1080×2400 原始分辨率，**未做打码/裁剪/元数据重写**；只有界面文字。所有者已亲自查看并批准公开，其中可见的公共细节（例如运营商名称、语言、版本页面）不视为个人数据。
- 仓库不包含任何原始 logs、报告、设备序列号/IMEI、通话记录、相机样张、录音、第三方 APK、固件或签名私钥。
- 除图片外仍可能与个人相关的公开文字：设备规格/一次实测电池读数/时间/粗略网络读数（已不写 SSID、IP、MAC、序列号、号码）。运营商名“中国联通”出现在运营商相关经验中——这是常见公共信息，所有者已确认保留。
- 本地隐私日志、.private/ 与任何未脱敏产物都不进入仓库；.gitignore 也已经排除 verification/、artifacts/、pixel-verification-logs/。

## 2. 逐张审阅：已批准公开的截图（assets/screenshots/）

| 公开文件名 | 来源（本机私有用日期命名文件） | 画面内容 | 人工查看结论 | 状态 |
|---|---|---|---|---|
| stock-system-update-available.png | 2026‑12‑17_1421_d6_system_update_page.png | 原厂 Android 15 的系统更新页：发现更新、约 3.18 GB、Download and install；顶部状态栏 | 无 IMEI/手机号/通知/Wi‑Fi 名/IP；纯系统页 | 已批准公开（2026‑12‑17） |
| stock-system-update-progress.png | 2026‑12‑17_1840_ota_progress.png | 原厂 OTA 下载安装中：进度、大小、暂停按钮；中文系统文案 | 同上；仅系统更新进度，无个人数据 | 已批准公开（2026‑12‑17） |
| stock-system-update-uptodate.png | 2026‑12‑17_1905_ota_uptodate.png | 原厂更新页：系统已是最新版本 / Android 17 / 安全更新 2026‑10‑05 / 上次检查 19:05 | 同上；显示系统和补丁版本（非个人） | 已批准公开（2026‑12‑17） |
| grapheneos-home.png | 2026‑12‑17_2019_grapheneos_home.png | GrapheneOS 首次开机后的干净主页，仅有系统应用图标与状态栏 | 无账号、通知内容、Wi‑Fi 名、IP；日期/时间可见但非敏感 | 已批准公开（2026‑12‑17） |

所有文件：1080×2400 PNG，Pillow 读取到的 info 仅 srgb:0，无 EXIF。SHA‑256：

    stock-system-update-available.png  8e682557c3bd131e709c729d9c58e58b4c353bf288b52e3e22f22f60515dd477
    stock-system-update-progress.png   7ad311cc4adcc85bd36ed164ccc194e7c0d8894f90033d3fb829fd22e92b7f69
    stock-system-update-uptodate.png   ac48f476a944a4efe3ee478840058a7d34fc60cf5c7f7077fff55469c1bedccd
    grapheneos-home.png                96711486807075bfdc8800db428c839a08d90e990910b9234a89331497c90689

### 明确未选入 / 不要公开的候选

- 含**人脸**的 GrapheneOS 前摄预览（2026‑12‑17_2021_grapheneos_camera_front_preview.png）：即使只在本机私密目录也应谨慎外传，**不进入公开仓库**。
- “关于本机”滚动页（含 IMEI2）、拨号/通话界面、通知栏截图：有 IMEI、号码或通知，**不进入公开仓库**。
- 任何原始 getprop/dumpsys/logcat/截图（含序列号、ICCID/IMEI、SSID/BSSID/IP/MAC、通话记录等）：只留本机 verification/，**不进入公开仓库**。
- 相机样张、麦克风录音、触控原始轨迹：可能含环境/人脸/声音，**不进入公开仓库**；仓库只保留生成方法。

## 3. 文字与其他资产

| 项目 | 风险 | 目前处理 | 所有者确认 |
|---|---|---|---|
| 实测基线数值 | 低（电池容量/健康读数/耗时/版本） | 只写四舍五入或示例读数；不声称是标准 | [x] |
| 序列号、IMEI、ICCID、EID、手机号 | 高（设备/个人标识） | **全部移除**；文字只用占位符；不含原始日志 | [x] |
| Wi‑Fi SSID/BSSID/IP/MAC、主机名、本地用户名 | 中高 | **不出现**；只写“5 GHz/2.4 GHz 一次实测”之类；不贴绝对本地路径 | [x] |
| 代理地址/端口/配置、VPN、账号邮箱 | 中高 | **不出现**；只说需人工配网络/代理 | [x] |
| 运营商名称、地区、语言 | 低至中（视所有者感受） | 经验段落提到中国联通/中文界面；如介意可改“某运营商” | [x] |
| 第三方 APK / 私有指南 | 版权、来源、安全与签名 | **不打包、不复制**；仅在文字里以公开来源和风险提醒提及；像素级指南 PNG 不公开 | [x] |
| 屏幕纯色/网格测试图（assets/screen-test-images/） | 低（程序生成的纯色/线格） | 保留，无个人数据 | [x] |
| 提示词/模板/检查清单 | 低；不含本机路径、序列号 | 仅通用示例与占位符 | [x] |

## 4. 发布前技术检查（维护者执行）

- [x] 全仓文本扫描本机设备序列号、IMEI/长数字串、实际 Wi‑Fi 名称/热点名、本地绝对路径、手机号、用户名、代理地址/端口等敏感模式 → 无未处理命中（2026‑12‑17 维护者扫描；10010 是公开客服短号）。原始 logs 不在仓库内。
- [x] 所有相对链接可解析（30 个 Markdown：15 中文 + 15 英文；共 454 处链接引用，其中本地 444 处全部存在、10 处外部链接、135 处标题锚点全部匹配），模板 JSON 可解析，4 张截图的 SHA‑256 与上表一致。
- [x] 没有 verification/、*.local.*、*.apk、*.img、*.zip、*.sig、*.keystore、*.log、原始 logs；只含文本、脚本、模板与 PNG（4 张已批准截图 + 7 张自生成测试图）。
- [x] README 首屏已改为“v0.1 公开发布版”，草稿/待审阅提示已去除；四张截图改为已批准说明。
- [x] 提交前查 git status / git diff --cached；**不要先 commit 敏感内容再靠删除补救**（历史会保留）。
- [x] 所有者已明确授权发布到 GitHub 仓库 <https://github.com/wh1tea/pixel-verification>（2026‑12‑17）；保留远端已有的 LICENSE（Copyright (c) 2026 Baiquan Wang）与初始提交历史。

## 5. 审批记录与后续复查

1. 2026‑12‑17：所有者审阅 README 的四张图与全部文字后明确回复：“四张图和文字已审，可以公开发布；署名用 wh1tea”。随后补充英文版本，中文材料与已批准的图片不变；中英文链接与隐私扫描重新复核（见第 4 节）。
2. 2026‑12‑17：仓库公开到 <https://github.com/wh1tea/pixel-verification>；原有 MIT License 与初始提交保留，署名与维护者用 wh1tea。
3. 以后新增截图、实测记录或示例时，仍要逐张审阅并按本表复核；不要先 commit 再删除敏感内容（git 历史会保留）。若某张旧图不再希望公开，应删除该文件、README 引用及本表该行后重新发布。
