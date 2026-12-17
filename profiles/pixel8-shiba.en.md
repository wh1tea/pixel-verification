# Pixel 8 (shiba) Measured Baseline

> **Language:** [中文](pixel8-shiba.md) | **English**

> Fully tested on only one **Pixel 8 / 8 GB + 128 GB / international GPJ41** unit on 2026-12-17. Other regions, storage variants, refurbished/modified units, and different OS versions may differ; **this is a reference baseline, not a test of authenticity or a universal threshold.**

## At a glance

| Field | Reading on this tested unit | Notes |
| --- | --- | --- |
| ro.product.model | Pixel 8 | Do not apply to other Pixels |
| ro.product.device | shiba | Codename matters most; 8 Pro is husky, 8a is akita (not tested here) |
| SKU | ro.boot.product.hardware.sku = GPJ41 | May vary by region/batch; not proof of authenticity |
| Storage | 8 GB RAM + 128 GB | Other variants may differ |
| Display | Physical 1080×2400, density 420 | From dumpsys display; not universal |
| Battery design capacity | charge_full_design = 4,550,000 (µAh) | On this unit after OTA charge_full was about 4,478,000 → 98.42%; after GrapheneOS about 98.55%; about 6 cycles |
| Charging | USB powered reading is readable; wireless charging supported; Pixel 8 supports reverse wireless charging (accessory required) | No wireless/reverse accessory was available in this run; not independently tested, so do not take this as a general pass |

## Stock system baseline (this unit's history — do not treat as a current-version requirement)

- As received: Android 15, build BP1A.250505.005.B1, security patch 2025-05-05, slot _b.
- After the Wi-Fi OTA (one measured run): Android 17 / SDK 37, build CP3A.261005.005, security patch 2026-10-05, slot _a, bootloader ripcurrent-17.0-15681527. The update page showed "System is up to date". These version numbers will go stale; **the right approach is to check the current version/patch and whether the update page still offers an update**, not to memorize numbers.
- Lock properties (stock, never unlocked / after relocking): <code>ro.boot.flash.locked=1</code>, <code>ro.boot.verifiedbootstate=green</code>, <code>ro.boot.vbmeta.device_state=locked</code>; in fastboot, <code>unlocked: no</code>. If it shows orange/unlocked, the device is currently unlocked and not in the stock verified-boot chain.
- Unlock eligibility: in the bootloader, <code>fastboot flashing get_unlock_ability</code> was **1**; while <code>settings get global oem_unlock_allowed</code> returned null (the key does not exist; it does not mean unlocking is impossible). Some carrier/regional units may report 0—do not bypass that.
- Unlock → relock check: in the unlocked state it read locked=0/orange/unlocked; after relocking as authorized it read locked=1/green/locked again, with fastboot unlocked:no. **Unlocking always wipes data.**

## Display/touch

- dumpsys display listed two modes: id1 60 Hz (switchable to 120) and id2 120 Hz (switchable to 60); supportedRefreshRates contained 120/60/40/30/24/20. You can check Smooth Display/refresh rate in system settings; when reading values, parse the actual activeMode, renderFrameRate, etc. from dumpsys display.
- For screen tests you can use [assets/screen-test-images](../assets/screen-test-images/): solid_red/green/blue/white/black/gray50 and grid_60px. First push the images to the phone and show them full-screen in the gallery; screenshot analysis only proves the digital output—dead pixels/flicker/brightness must be judged by a human. After testing, restore the original refresh rate/settings.

## Camera (observations from this run, not hard spec thresholds)

- The rear main camera, ultrawide, and front camera all produced usable samples; when switching lenses/zoom, trust what the camera UI actually shows. Later, after the stock phase, we switched to GrapheneOS's built-in camera (app.grapheneos.camera), which does not rely on Google Camera.
- 4K recording for ≥1 minute: only the re-recorded 83.74 s clip (3840×2160 HEVC 30 fps) counted as passing; the first 31.7 s clip did not count. If the phone feels hot or warm after the test, record the actual temperature and the user's impression.
- 10 cm close-up focus and stabilization are human observations; the EXIF distance is for reference only and cannot be treated as an instrument measurement.

## Calls/network (most dependent on region and carrier)

- In the stock phase, after a China Unicom SIM was inserted, this unit once showed LTE registered and voice IN_SERVICE, but outgoing calls stuck at DIALING. After the user installed a third-party debug-signed tool/configuration, real calls connected; after the OTA, dialing 10010 showed a call timer of 00:26 with voice RAT=LTE. Then GrapheneOS was flashed, the previous configuration was cleared, and DIALING appeared again; finally, enabling VoLTE on the native SIM (LTE→NR_SA) together with Carrier settings overrides restored real calls. Re-check after reboot/OTA. See [docs/grapheneos.en.md](../docs/grapheneos.en.md) for details and risks.
- **Registration status is not a call pass.** You need to actually dial, see the timer/hear the call connect, then hang up and confirm idle.
- Wi-Fi: this unit was tested on 5 GHz (866 Mbps link, 11ac, RSSI about −38) and 2.4 GHz (used for the OTA download); one 3.18 GB update was downloaded and installed entirely over Wi-Fi (about 22m49s, reboot about 1m25s). Different networks can vary by a factor of ten; timings are for reference only.
- For Bluetooth, only the toggle was confirmed; real headset/audio calls were not tested (no device was available at the time).

## Sensors/touch/audio/vibration/fingerprint

- This run read 35 sensors and, together with the human, verified accelerometer/gyroscope/light/proximity; touch traces were recorded with Pointer location + getevent; left/right/both-channel speaker, microphone recording, and vibration motor were confirmed by the human; the under-display fingerprint sensor was self-tested by the user (not independently re-checked).
- These specific sensor names/counts may vary with the OS version; next time just enumerate the actual list and pick what the user wants to test. The small utilities/probes are not distributed with this repository.

## Pitfalls when checking this model

1. Do not treat any particular version number/patch/slot as a fixed identity; they change after an OTA.
2. The battery health calculation (charge_full / charge_full_design × 100%) is only a static reference and cannot replace battery-life/charging tests; the health string may be unreadable on older systems.
3. Unlock capability must be queried in the bootloader; oem_unlock_allowed being null is not 0.
4. After flashing, do not first expect the stock green state; after relocking GrapheneOS, yellow is expected, and you still need to actually read fastboot unlocked:no and the system properties to confirm.
5. Do not apply this profile's other numbers directly to Pixel 8a/9: read [other-pixels.en.md](other-pixels.en.md) first.
