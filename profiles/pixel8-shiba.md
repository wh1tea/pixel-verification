# Pixel 8（shiba）实测基线

> **语言 / Language：** **中文** | [English](pixel8-shiba.en.md)

> 只在 2026‑12‑17 的一台 **Pixel 8 / 8 GB + 128 GB / 国际版 GPJ41** 上完整实测。其它地区、存储版本、翻新/改机、不同系统版本可能不同；**这是对照基线，不是真伪判据或统一阈值。**

## 一眼识别

| 字段 | 本次实测机读数 | 说明 |
| --- | --- | --- |
| ro.product.model | Pixel 8 | 其它 Pixel 不应套用 |
| ro.product.device | shiba | 代号最重要；8 Pro 是 husky，8a 是 akita（未实测） |
| SKU | ro.boot.product.hardware.sku = GPJ41 | 地区/批次不同可能不同，不等同于真伪 |
| 存储组合 | 8 GB RAM + 128 GB | 其它版本可能不同 |
| 屏幕 | 物理 1080×2400，density 420 | dumpsys display；非所有机型通用 |
| 电池设计容量 | charge_full_design = 4,550,000（µAh） | 实测机 OTA 后 charge_full 约 4,478,000 → 98.42%；GrapheneOS 后约 98.55%；循环约 6 |
| 充电 | USB powered 读数可读；支持无线充电；Pixel 8 支持反向无线充电（需配件） | 本次无无线/反向配件，未独立实测，不当作通用通过结论 |

## 原厂系统基线（本机历史，不要当当前版本要求）

- 入手记录：Android 15，build BP1A.250505.005.B1，安全补丁 2025-05-05，槽 _b。
- Wi‑Fi OTA 后（一次实测）：Android 17 / SDK 37，build CP3A.261005.005，安全补丁 2026-10-05，槽 _a，bootloader ripcurrent‑17.0‑15681527。更新页显示“系统已是最新版本”。这些版本号会过时，**正确做法是看当前版本/补丁 + 更新页是否还有可用更新**，不要背数字。
- 锁属性（原厂未解锁/回锁后）：<code>ro.boot.flash.locked=1</code>、<code>ro.boot.verifiedbootstate=green</code>、<code>ro.boot.vbmeta.device_state=locked</code>；fastboot 里 <code>unlocked: no</code>。若显示 orange/unlocked 说明当前是解锁态，不是原厂安全启动闭环。
- 解锁资格：bootloader 中 <code>fastboot flashing get_unlock_ability</code> 曾为 **1**；而 <code>settings get global oem_unlock_allowed</code> 返回 null（键不存在，不代表不能解锁）。某些运营商/地区机可能为 0，不要绕过。
- 解锁→回锁验证：解锁态曾读 locked=0/orange/unlocked；按授权回锁后再次读 locked=1/green/locked 且 fastboot unlocked:no。**解锁必清数据。**

## 显示/触摸

- dumpsys display 曾列两个模式：id1 60 Hz（可切 120）、id2 120 Hz（可切 60）；supportedRefreshRates 含 120/60/40/30/24/20。可通过系统设置看 Smooth Display/刷新率；需要读时解析 dumpsys display 的 activeMode、renderFrameRate 等实际值。
- 屏幕测试可用 [assets/screen-test-images](../assets/screen-test-images/)：solid_red/green/blue/white/black/gray50 与 grid_60px。先推图到手机并在相册全屏展示；截屏分析只证明数字输出，坏点/频闪/亮度观感必须人看。测完恢复原刷新率/设置。

## 相机（来自实测线索，非硬性规格阈值）

- 后置主摄、超广角与前置都有可用样张；切换镜头/变焦时以相机界面实际为准。原厂后期改用 GrapheneOS 自带相机（app.grapheneos.camera），不依赖 Google 相机。
- 4K 录 ≥1 分钟：本次补录 83.74 s（3840×2160 HEVC 30 fps）才算达标；第一段 31.7 s 不作数。测试后若录机热/微热，记录实际温度与用户感觉。
- 10 cm 近摄对焦、防抖是人的观察；EXIF 距离只作参考，不能当仪器测量。

## 通话/网络（最需要看地区和运营商）

- 原厂阶段这台机插中国联通 SIM 后曾出现：LTE 注册、语音显示 IN_SERVICE，但呼出停在 DIALING。用户安装第三方调试签名工具/配置后真实接通；OTA 后拨 10010 通话计时 00:26，语音 RAT=LTE。之后刷 GrapheneOS，原配置被清，又出现 DIALING；最终把原生 SIM 的 VoLTE 开关打开（LTE→NR_SA）并配合 Carrier settings overrides，真实通话恢复。重启/OTA 后需复查。细节与风险见 [docs/grapheneos.md](../docs/grapheneos.md)。
- **注册状态不是通话通过。** 需实际拨号并看到计时/听到接通，再挂断确认 idle。
- Wi‑Fi：本机测过 5 GHz（866 Mbps link, 11ac, RSSI 约 −38）与 2.4 GHz（OTA 下载使用）；在 Wi‑Fi 上完整下载安装过一次 3.18 GB 更新（约 22m49s，重启约 1m25s）。不同网络差十倍都可能，时间仅供参考。
- 蓝牙只确认过开关；真实耳机/通话未测（当时没有设备）。

## 传感器/触控/音频/振动/指纹

- 本次读到 35 个传感器并配合人验证了加速度/陀螺/光线/距离；触控轨迹使用 Pointer location + getevent 记录；扬声器左/右/双声道、麦克风录音、振动马达经人确认；屏下指纹由用户自测（未独立复核）。
- 这些具体传感器名字/数量可能随系统版本变化；下次只要枚举实际列表、选择用户要测的即可。小工具/探针不随仓库分发。

## 检查这个机型的坑

1. 不要把某一次版本号/补丁/槽位当固有身份；经历 OTA 后会变。
2. 电池健康计算 (charge_full / charge_full_design × 100%) 只是静态参考，不能替代续航/充电测试；health 字符串可能在旧系统读不到。
3. 解锁能力必须进 bootloader 查询；oem_unlock_allowed null 不是 0。
4. 刷机后先不要按原厂 green 要求；GrapheneOS 回锁后 yellow 是预期，而且需要实际读 fastboot unlocked:no 与系统属性确认。
5. 不要把这个 profile 的其他数值直接套到 Pixel 8a/9：先读 [other-pixels.md](other-pixels.md)。
