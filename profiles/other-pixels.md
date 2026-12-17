# 其它 Pixel 机型：可以借鉴，但未实机验证

> **语言 / Language：** **中文** | [English](other-pixels.en.md)

本仓库只在一台 **Pixel 8（shiba）** 上完成全流程实测。Pixel 8a、Pixel 9 / 9 Pro 等机型理论上可共用“人机协作 + 只读探测 + 可选清单 + 明确授权”的方法，但**不是开箱即用、结果不能照搬**。请把对应机型当“未知设备探测”，不要套 Pixel 8 的数值、功能或风险结论。

## 开始前必须确认

1. **代号**：<code>adb shell getprop ro.product.device</code> 的返回值才是依据（Pixel 8 = shiba，8a = akita，Pixel 9 = tokay 等；以实际为准）。型号名/营销名可被改，不单独作准。
2. **是否官方支持 GrapheneOS**：只查 GrapheneOS 官方支持设备与 releases 页面，别猜代号或下错包。只对与设备代号精确匹配的官方安装包操作。其它机型可能 bootloader 解锁政策不同（运营商版尤其），不支持就不要硬刷。
3. **规格差异**：屏幕分辨率/刷新率、电池设计容量、镜头数量和变焦、无线/反向充电、SIM/eSIM、指纹位置、扬声器、红外等可能不同。尺寸、容量等以官方规格与实际 dumpsys 为准，不抄 Pixel 8 的 1080×2400 或 4,550,000 µAh。
4. **系统与界面**：Android 大版本、设置入口文案、更新页面、VoLTE 开关路径可能不同；不要硬套文字定位，先截图/读 UI 树找到实际控件并让用户确认。GrapheneOS 可能存在机型差异。

## 低成本能力探测（只读）

- 设备：<code>adb shell getprop ro.product.model</code>、<code>ro.product.device</code>、<code>ro.boot.product.hardware.sku</code>、<code>ro.build.version.release</code>、<code>ro.build.version.sdk</code>、<code>ro.build.display.id</code>、<code>ro.build.fingerprint</code>、安全补丁、slot。
- 锁/启动：<code>ro.boot.flash.locked</code>、<code>ro.boot.verifiedbootstate</code>、<code>ro.boot.vbmeta.device_state</code>；进 bootloader 再读 <code>fastboot getvar all</code>、<code>fastboot flashing get_unlock_ability</code>（需用户同意重启；只读）。
- 显示：<code>adb shell wm size</code>、<code>wm density</code>、<code>dumpsys display</code>（列出支持模式/刷新率）；实际切刷新率前确认用户要测。
- 相机：<code>cmd package resolve-activity --brief -a android.media.action.STILL_IMAGE_CAMERA</code> 看默认相机；是否支持 4K/超广角/长焦需实际界面/拍摄判断，不凭机型宣传下结论。
- 传感器与电池：<code>dumpsys sensorservice</code>、<code>dumpsys battery</code>、<code>adb shell ls /sys/class/power_supply/battery</code>；battery sysfs 字段名可能变。没读到就标 not_tested，不猜。
- 网络：<code>dumpsys telephony.registry</code>、<code>dumpsys wifi</code>、<code>cmd wifi status</code>（不同版本可用性不同）；是否支持 eSIM 看系统 SIM 管理/官方规格。

## 怎么扩展 profile

给新机型单独建 <code>profiles/pixel&lt;型号&gt;-&lt;codename&gt;.md</code>，写清：

- 实测日期、设备版本/地区、系统与 build；
- 哪些是**本次实测**（可给一次读数和时间），哪些是**官方标称规格**（附链接），哪些没测；
- 与 Pixel 8 不同、最容易把新手带沟里的地方；
- 验证通过的具体证据类型与阈值（例如 4K 时长以实际文件为准，屏幕纯色以人的观感为准）。

没有该机型实测时，在文件开头明确写“未实机验证”，不要冒充已验证。欢迎在贡献时附脱敏后的观察，但原始 logs/序列号/IMEI 不要提交。
