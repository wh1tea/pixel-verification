# Other Pixel Models: Borrow the Approach, Not the Results (Not Verified on Hardware)

> **Language:** [中文](other-pixels.md) | **English**

This repository completed the full end-to-end test on just one **Pixel 8 (shiba)**. Pixel 8a, Pixel 9 / 9 Pro, and similar models could in theory share the same method—"human–Agent collaboration + read-only probing + optional checklist + explicit consent"—but they are **not ready to use out of the box, and results must not be copied over**. Treat the model in question as an "unknown device to probe"; do not apply Pixel 8's numbers, features, or risk conclusions to it.

## Must-confirm items before starting

1. **Codename**: the value returned by <code>adb shell getprop ro.product.device</code> is the authority (Pixel 8 = shiba, 8a = akita, Pixel 9 = tokay, etc.; trust the real value). Model/marketing names can be modified and are not authoritative on their own.
2. **Official GrapheneOS support**: check only the official GrapheneOS supported-devices and releases pages; do not guess codenames or download the wrong package. Only work with official installation packages that exactly match the device codename. Other models may have different bootloader unlock policies (carrier variants especially); if it is not supported, do not force a flash.
3. **Specification differences**: screen resolution/refresh rate, battery design capacity, camera count and zoom, wireless/reverse charging, SIM/eSIM, fingerprint position, speakers, infrared, etc. may differ. Take dimensions, capacities, etc. from official specs and actual dumpsys output; do not copy Pixel 8's 1080×2400 or 4,550,000 µAh.
4. **System and UI**: the major Android version, settings labels, update page, and VoLTE toggle path may differ; do not hard-code text-based lookups—take a screenshot/read the UI tree to find the actual control and have the user confirm. GrapheneOS may also differ by model.

## Low-cost capability probing (read-only)

- Device: <code>adb shell getprop ro.product.model</code>, <code>ro.product.device</code>, <code>ro.boot.product.hardware.sku</code>, <code>ro.build.version.release</code>, <code>ro.build.version.sdk</code>, <code>ro.build.display.id</code>, <code>ro.build.fingerprint</code>, security patch, slot.
- Lock/boot: <code>ro.boot.flash.locked</code>, <code>ro.boot.verifiedbootstate</code>, <code>ro.boot.vbmeta.device_state</code>; then enter the bootloader to read <code>fastboot getvar all</code> and <code>fastboot flashing get_unlock_ability</code> (requires the user's consent to reboot; read-only).
- Display: <code>adb shell wm size</code>, <code>wm density</code>, <code>dumpsys display</code> (lists supported modes/refresh rates); before actually switching refresh rates, confirm the user wants that tested.
- Camera: <code>cmd package resolve-activity --brief -a android.media.action.STILL_IMAGE_CAMERA</code> shows the default camera app; whether 4K/ultrawide/telephoto is supported must be judged from the actual UI/shots, not from marketing claims.
- Sensors and battery: <code>dumpsys sensorservice</code>, <code>dumpsys battery</code>, <code>adb shell ls /sys/class/power_supply/battery</code>; battery sysfs field names may change. If you cannot read something, mark it not_tested—do not guess.
- Network: <code>dumpsys telephony.registry</code>, <code>dumpsys wifi</code>, <code>cmd wifi status</code> (availability varies by version); for eSIM support, check the system SIM management/official specs.

## How to extend the profile

Create a separate <code>profiles/pixel&lt;model&gt;-&lt;codename&gt;.md</code> for the new model, stating clearly:

- the test date, device variant/region, system and build;
- which items were **measured in this run** (a single reading and time are fine), which are **official rated specs** (with links), and which were not tested;
- what differs from Pixel 8 and is most likely to lead beginners astray;
- the specific evidence types and thresholds for a pass (e.g. 4K duration comes from the actual file; solid-color screen results come from human observation).

If there has been no hands-on test of that model, say "not verified on hardware" explicitly at the top of the file; do not pass it off as verified. Contributions with redacted observations are welcome, but never submit raw logs, serial numbers, or IMEI.
