# Pixel Verification Checklists Groups A to K

> **Language:** [中文](checklists.md) | **English**

> Use together with the [Beginner Guide](beginner-guide.en.md): read the guide first to understand the division of labor, wait times, and stop conditions, then tick items off with this checklist. For errors see the [Troubleshooting Guide](troubleshooting.en.md); for cleanup, sharing, and factory reset see [Privacy and Cleanup](privacy-and-cleanup.en.md); for flashing see the [GrapheneOS Advanced Guide](grapheneos.en.md).
>
> **Remember first**: this checklist comes from one real verification of a Pixel 8 (`shiba`). The numbers, versions, and durations here are **reference values from this session, not passing lines for every device, and there is no promise to find every problem**. For other Pixel models, probe first and record what you actually observe; see [profiles/other-pixels.en.md](../profiles/other-pixels.en.md).

## 0. How to Use This Checklist

### 0.1 Four Status Terms Do Not Mix Them Up

| Marker | Report status term | When it can be used | Example |
| --- | --- | --- | --- |
| ✅ Observed pass | `pass_observed` | The Agent actually executed or read something this time, or checked objective evidence and saw a passing reading | Read `flash.locked=1`; after dialing the Agent read `ACTIVE` with the timer advancing; a video fully decoded |
| 👤 User confirmed | `pass_user_confirmed` | You explicitly said “I looked / tried / it passed,” and the Agent did not independently review it | No scratches on the exterior; clear focus at 10 cm; fingerprint “I tried it”; Bluetooth self-test passed |
| ❌ Fail | `fail` | There is a specific failing reading or phenomenon | After relocking, stock is not green; actual dialing never connects |
| ⏸ Not tested / Skipped / Not applicable | `not_tested` / `skipped` / `not_applicable` | Conditions to test are missing, you chose to skip, or the model genuinely does not apply | No wireless charging pad; no Bluetooth headset; user chose to skip charging |
| ⛔ Blocked | `blocked` | The environment or information is insufficient to continue; this is not a device failure | No usable network, so updates cannot be checked |

- **If it was not tested, write not tested; if it was reported by the user, write user confirmed; only write observed when you actually saw it.** Never pre-tick untested items as passed, and never fill them in as passed just to make everything “all green.”
- A group “pass” means every required or recommended item in that group reached pass (observed or user confirmed) and no item failed; optional items that were skipped must be listed separately and cannot be hidden inside “pass.”
- If the Agent did not independently review it and only heard it from you, always record `pass_user_confirmed` and state who confirmed it.
- When one item has both a human observation and an Agent reading, report them separately: for example, “no bad pixels / not harsh” on the display is confirmed by you, while the central RGB of the screenshot is only observed supporting evidence about the digital output; do not write a physical observation as an Agent measurement.

### 0.2 Who Does What

| Label | Meaning |
| --- | --- |
| **Agent** | Runs read-only commands, records readings, analyzes files, and drafts the report; before any operation that changes the phone's state it must explain first and obtain your consent |
| **You** | Look, listen, touch, and take photos; plug and unplug the cable, change USB modes, connect Wi‑Fi, enter passwords, tap dialogs, and press volume keys; make every decision |
| **Both** | You perform or confirm the action while the Agent simultaneously reads state, times it, and preserves evidence |

### 0.3 Necessity Labels

- **Required**: required on the premise that “you chose this group”; among these, A and B are the **minimum required for everyone**, and K is the **required wrap-up**.
- **Recommended**: suggested for a first verification, but may be skipped because of time, accessories, network, or your preference; record `skipped` when skipped. It is not embarrassing and does not mean failure.
- **Optional**: done only when accessories or conditions exist; if conditions are missing write `not_tested`, which **is not a failure**.
- **Explicit consent only**: Group C (unlock → relock) and Group J (flash GrapheneOS) are not done by default and require your separate, explicit consent; see each group.
- “Required / recommended” in this checklist refers to the **item level**; whether each group is needed is agreed between you and the Agent before starting. Recommended for a first check: **A, B, D, E, F, G, H, I**, plus wrap-up K.

### 0.4 Where Evidence Goes

- By default everything stays local under your working directory's `verification/` (not inside this repository): progress in `verification/state.json`, report in `verification/report.md`, raw logs in `verification/logs/`, and test images/videos/audio in `verification/test-assets/`.
- **Watch the scripts' default output directory**: `scripts/collect_readonly.ps1` writes by default to `.pixel-verification-logs` under the current directory (a relative path), which is not the same as `verification/logs/`; add `-OutDir .\verification\logs` at runtime, or have you or the Agent archive the logs into your evidence directory (follow [scripts/README.en.md](../scripts/README.en.md)). `run_official_flash.ps1` uses the mandatory `-LogDir` to specify its log directory. Wherever they are stored, raw logs are sensitive material and remain local only.
- For each piece of evidence state: **item, status, date and time, what was seen, evidence filename, and who confirmed it**. Avoid personal names or phone numbers in filenames.
- **Raw evidence stays local only**; reports and public material contain only redacted summaries. See [Privacy and Cleanup](privacy-and-cleanup.en.md).

### 0.5 Master Table and Routes

| Group | One-sentence summary | Recommended for a first check? | Led by | Prerequisites / consent | Details |
| --- | --- | --- | --- | --- | --- |
| A Unboxing and appearance | Packaging, accessories, scratches on body and screen, buttons, applying protector and case | **Required** | You | Before powering on; record continuously | [Group A](#a-unboxing-and-appearance-before-first-boot) |
| B Read-only identity and baseline | Model, lock and boot chain, OS, unlock eligibility, static battery health | **Required** | Agent reads + you authorize and check | Needs computer + USB debugging; read-only | [Group B](#b-read-only-identity-and-baseline) |
| C Unlock → Relock | fastboot unlock, verify, relock, verify again; data wiped twice | No (**explicit consent only**) | Agent sends commands + you press volume keys | Separate consent; backup; battery ≥30% | [Group C](#c-unlock-and-relock-optional-and-destructive) |
| D Display | Solid colors and grid for bad pixels and tint, 120 Hz smoothness, appearance at minimum brightness | Recommended | You look + Agent prepares images and reads state | Needs displayable images; physical appearance depends on you | [Group D](#d-display) |
| E Camera and video | Photos from three cameras, 10 cm close-up, 4K recording ≥60 seconds | Recommended | You shoot + Agent inspects files | Needs storage space; samples contain private content | [Group E](#e-camera-and-video) |
| F Charging and battery | 30 minutes wired charging, wireless and reverse charging (only with accessories), static health | Recommended (can skip) | You plug in + Agent records readings | Needs charger; accessories optional | [Group F](#f-charging-and-battery) |
| G Sensors/Touch/Audio/Vibration/Fingerprint | Sensors, touch trace, both speakers, microphone, vibration, fingerprint | Recommended | You perform and feel + Agent records | Fingerprint can be self-tested; no headset needed | [Group G](#g-sensors-touch-audio-vibration-and-fingerprint) |
| H Calls/Mobile data/Wi‑Fi/Bluetooth | Insert SIM, mobile data, **an actual call**, VoLTE, dual-band Wi‑Fi, Bluetooth | Recommended | You insert SIM and call + Agent reads state | Insert SIM after B; needs usable SIM; **actual calls are the key** | [Group H](#h-calls-mobile-data-wi-fi-and-bluetooth) |
| I System update OTA | Check for update → download and install → reboot → confirm up to date | Recommended (needs network and time) | Agent observes + you decide and tap buttons | You decide before install; connected to power recommended | [Group I](#i-system-update-ota) |
| J GrapheneOS | Unlock → verify official package signature → official flash-all → relock → post-flash actual call recheck | **Not done by default** (explicit choice only after the breakpoint) | Agent executes + you press volume keys | Must pass the human breakpoint first, then confirm data wipe again | [Group J](#j-grapheneos-optional-advanced-separate-choice) |
| K Cleanup and handover | Uninstall test apps, delete test files, turn off debugging, restore settings, privacy review; factory reset optional | **Required wrap-up** | Agent lists items + executes after your consent | Item-by-item consent; never delete user data | [Group K](#k-cleanup-and-handover) |

```text
A Unboxing and appearance (human, before powering on)
  → B Read-only identity and baseline
  → [Optional C Unlock → Relock: explicit consent only, data wiped twice]
  → D Display → E Camera and video → F Charging and battery → G Sensors/Touch/Audio/Vibration/Fingerprint → H Calls/Mobile/Wi‑Fi/Bluetooth → I OTA
  → [HUMAN BREAKPOINT] Summarize the stock-phase report and stop; you choose: ① Keep stock (do not flash) ② Return or exchange ③ Explicit informed consent, then flash GrapheneOS
  → Only if ③ is chosen: J GrapheneOS (confirm data wipe again → unlock → verify signature and flash → relock → post-flash actual call recheck)
  → K Cleanup and handover
```

**Minimum required**: A + B; **wrap-up**: K. **Recommended for a first check**: A, B, D, E, F, G, H, I (C and J are not done by default). **J is never the default next step**: even if A–I all pass, and even if you initially said “I want a full verification / to test unlocking,” you must separately and explicitly choose “flash” after the breakpoint.

---

## A. Unboxing and Appearance Before First Boot

**Led by**: you personally. The Agent cannot judge appearance through a screen, nor write “observed pass” for you; the result you report to the Agent is recorded as **user confirmed**.
**Timing**: start recording as soon as you open the shipping bag or packaging. Try to finish the appearance check before inserting the SIM, going online, signing in to accounts, and applying the screen protector or case. Confirm the platform's return and exchange rules before deciding to unseal or activate the phone.
**Evidence**: your explicit conclusion plus unboxing or defect photos/video (local only; make sure names, phone numbers, addresses, and order numbers on labels are not shared).

| ID | Check | How to do it | Who | Pass criterion (this session's reference) | Evidence | Necessity |
| --- | --- | --- | --- | --- | --- | --- |
| A1 | Packaging and unboxing video | Record continuously from opening the shipping bag, capturing the outer packaging, seals, interior tray, and each item as it is taken out | You (Agent reminds) | Outer packaging intact; video continuous and shows seals/labels/accessories clearly | Local video; report records user confirmed | Required (recording recommended) |
| A2 | Accessory inventory | Check against the order: phone, charger, data cable, protective case, screen protector, etc. | You | You confirm all accessories are present and match the order; if anything is missing, photograph it first and contact after-sales | User confirmed; photo optional | Required |
| A3 | Screen appearance | Look for scratches at about 45°; use black/white backgrounds to check bright spots, light leakage, and tint (powered off for black, or display solid colors) | You (Agent can prepare solid-color images) | You confirm no obvious scratches, bright spots, light leakage, or tint; if abnormal, note the location and photograph it | User confirmed; photos optional | Required |
| A4 | Body, back panel, lenses, ports, buttons | No dents or impact marks on the four frame corners; no cracks in the back glass; no scratches or dust ingress on front or rear lenses; no dust accumulation or oxidation in the charging port or speaker holes; volume and power keys rebound normally | You | You confirm each item is normal; record any abnormality and stop first | User confirmed; photos optional | Required |
| A5 | Apply protector and case | After the appearance check and before regular use, apply the screen protector and case | You | You confirm it is done | User confirmed | Suggested (protective action, not a test item) |

**Recorded this session**: the user confirmed all items complete at 12:41; appearance is **user confirmed**, and the Agent did not independently re-inspect it. If you find any scratch, crack, dust ingress, or abnormal button, do not power on or activate yet; photograph the evidence first, then choose return or exchange according to the purchase platform's rules.

---

## B. Read-Only Identity and Baseline

**Led by**: the Agent runs official `adb`/`fastboot` read-only commands and records results; you enable Developer options and USB debugging, tap “Allow,” and check against the order.
**Prerequisites**: the computer has official Android SDK Platform‑Tools installed (the repository bundles no binaries); the data cable can transfer data; the phone connects directly to the computer USB port; “USB tethering” is off on the phone.
**Read-only statement**: this group does not unlock, does not wipe data, and does not change lock state. `adb reboot bootloader` only temporarily enters bootloader mode, followed by queries and a reboot back to the system.
**Evidence**: read-only collection logs go into your local evidence directory (for example `verification/logs/`). You can use `scripts/collect_readonly.ps1`: by default it writes to `.pixel-verification-logs` under the current directory; only adding `-OutDir .\verification\logs` places it directly in the evidence directory. For usage and privacy warnings see [scripts/README.en.md](../scripts/README.en.md).

| ID | Check | How to do it | Who | Pass or determination (this session's reference) | Evidence | Necessity |
| --- | --- | --- | --- | --- | --- | --- |
| B1 | Connection and authorization | Phone: Settings > About phone > tap Build number 7 times to enable Developer options; enable USB debugging in Developer options; plug in the cable and tap “Allow” in the phone dialog (ticking “Always allow” recommended) | Both | `adb devices` shows `device` (not `unauthorized`, `offline`, or empty) | Command output log | Required |
| B2 | Model, codename, SKU, storage | Read `ro.product.model`, `ro.product.device`, SKU, and storage capacity; check against the order and packaging | Agent reads, you check | This session: Pixel 8 / `shiba` / `GPJ41` / 8 GB+128 GB; record other models as they actually are, do not force these values | Read-only log | Required |
| B3 | Lock and boot chain | Read `ro.boot.flash.locked`, `ro.boot.verifiedbootstate`, `ro.boot.vbmeta.device_state` | Agent | Locked stock state should be `locked=1` / `green` / `locked` (read all three together) | Read-only log | Required |
| B4 | OS version and security baseline | Record build display ID, security patch date, current slot, SELinux, `ro.debuggable`, `ro.adb.secure` | Agent | Record as baseline; no specific version required. Initial this session: Android 15 `BP1A.250505.005.B1`, patch 2025‑05‑05, slot `_b`, SELinux Enforcing, `ro.debuggable=0`, `ro.adb.secure=1` | Read-only log | Required (record) |
| B5 | Unlock eligibility (decisive reading) | After your consent: `adb reboot bootloader` → `fastboot devices` → `fastboot flashing get_unlock_ability`; you may also read `fastboot getvar unlocked`, `current-slot`, `secure`, `secure-boot`, `hw-revision` → `fastboot reboot` | Agent (you consent to entering bootloader) | Only a return of `1` from `get_unlock_ability` means unlock eligibility; this session also saw `unlocked:no`, `current-slot:b`, `secure:yes`, `secure-boot:PRODUCTION`, `hw-revision:MP1.0`. If it returns `0`, empty, or unreadable → **stop, do not unlock** | Log + screen photo (optional) | Required (recommended within Group B; must be 1 before any unlock or flashing) |
| B6 | Static battery health and cycle count | Read `/sys/class/power_supply/battery/charge_full` and `charge_full_design` separately, then compute the ratio; read `cycle_count` and health state | Agent | Record actual values. This session `4478000 ÷ 4550000 = 98.42%`, `cycle_count=6`, health `Good`. This is a static snapshot, not a charging test, and not a universal pass line | Log | Required (record) |
| B7 | Identity check (IMEI/serial number) | On Android 15, adb reads of IMEI may be denied (empty/null); instead check IMEI/serial number in Settings > About phone and compare with the box and order | You (Agent prompts) | You confirm match or mismatch; record only the conclusion or last 4 digits, keep screenshots local. This time `oem_unlock_allowed` is irrelevant; the user said to treat it as matching by default for now; **the box label was not independently checked by the Agent** | User confirmed; no full numbers stored | Optional (you decide whether to check) |
| B8 | Leave the bootloader | After entering the bootloader, run `fastboot reboot` and wait for the system to boot | Agent | `sys.boot_completed=1`; usually within 1–2 minutes. This session returned to the system in about 30 seconds | Log/timestamps | Required (if the bootloader was entered) |

**Key reminders from this real session**:

- `settings get global oem_unlock_allowed` returned `null` on this phone, meaning the key does not exist; **it does not mean “off.”** Do not use it to decide whether unlocking is possible. The decisive check is `fastboot flashing get_unlock_ability` = `1` in the bootloader. It is normal for this setting to be reset to null after an actual unlock.
- If the “OEM unlocking” switch in Developer options is greyed out, the phone may first need to go online / sign in to a Google account and stay connected for a while, or set a lock-screen PIN. You handle accounts and passwords; the Agent does not touch them. Eligibility is still determined by `get_unlock_ability`; see [Troubleshooting T5](troubleshooting.en.md#t5-oem-unlock-switch-is-greyed-out-or-oem_unlock_allowed-returns-null).
- Example read-only commands (`adb`/`fastboot` must already be available on the command line):

```text
adb devices
adb shell getprop ro.product.model
adb shell getprop ro.product.device
adb shell getprop ro.boot.flash.locked
adb shell getprop ro.boot.verifiedbootstate
adb shell getprop ro.boot.vbmeta.device_state
adb shell getprop ro.build.display.id
adb reboot bootloader
fastboot devices
fastboot flashing get_unlock_ability
fastboot getvar unlocked
fastboot getvar current-slot
fastboot reboot
```

---

## C. Unlock and Relock Optional and Destructive

> ⚠️ **Not done by default.** This group **wipes phone data twice** (once on unlock, once on relock) and additionally proves “this phone can unlock, can relock, and stock still boots after relocking.” It is not a required verification item and **is not a prerequisite for Group J** (J's official process includes its own unlock).

**Led by**: the Agent explains each step, executes commands, and records output; confirmation keys on the phone must be pressed by **you personally using the volume keys**.
**Prerequisites**:

- You have carefully considered it and **separately and explicitly consented** (for example “I agree to unlock and relock, and I understand data will be wiped twice”); not a default checkbox and not consent given under pressure.
- You have a backup; battery is **≥30% and connected to power**; the data cable connects directly to the computer; `adb`/`fastboot` are ready.
- The phone must be on a **complete, unmodified stock system** to be allowed to relock; do not relock after flashing non-official images or modifying system partitions while unlocked.

| ID | Check | How to do it | Who | Pass or determination (this session's reference) | Evidence | Necessity |
| --- | --- | --- | --- | --- | --- | --- |
| C1 | Informed consent | Agent explains “two wipes, backup, duration, risks”; you explicitly agree and the time is recorded | Agent explains, you decide | Report/state contains a record of your explicit consent (do not copy phone numbers or other private data) | report / state | Prerequisite for entering C |
| C2 | Pre-unlock checks | `adb reboot bootloader` → `fastboot devices` → `fastboot getvar unlocked` (should be `no`) → `fastboot flashing get_unlock_ability` (should be `1`) | Agent; you confirm | Battery, cable, and backup ready; `unlocked:no` and `get_unlock_ability=1`; otherwise stop | Log | Required |
| C3 | Perform unlock | `fastboot flashing unlock` → warning page appears on the phone, **you use the volume keys to confirm Yes** → data is wiped and the phone reboots to the Welcome screen | Agent sends command, you press keys | Command output `OKAY` (this session `OKAY [0.014s]`); you confirm you pressed the confirmation key yourself | Log + user confirmation | Required (destructive) |
| C4 | Verify unlocked state | Complete the first setup wizard (skip account/restore; you may leave the SIM out for now); re-enable Developer options/USB debugging and authorize; read `flash.locked`, `verifiedbootstate`, `vbmeta.device_state`, `sys.boot_completed` | Agent reads, you complete wizard/authorize | `flash.locked=0`, `verifiedbootstate=orange`, `vbmeta.device_state=unlocked`, `sys.boot_completed=1` | Log | Required |
| C5 | Perform relock | (Confirm the system is still complete stock) `adb reboot bootloader` → `fastboot devices` → `fastboot getvar unlocked` (should be `yes`) → `fastboot flashing lock` → **you use the volume keys to confirm Yes** → second data wipe | Agent sends command, you press keys | Output `OKAY` (this session `OKAY [0.194s]`); second wipe and reboot back to the Welcome screen | Log + user confirmation | Required (only on complete stock) |
| C6 | Post-relock verification | Complete the wizard again and authorize USB debugging; read the three boot-state values + `sys.boot_completed`; `fastboot getvar unlocked` should be `no` and `get_unlock_ability` should be `1`; `fastboot reboot` | Agent reads, you authorize | `flash.locked=1`, `verifiedbootstate=green`, `vbmeta.device_state=locked`; `unlocked:no`; boots into the system normally | Log/screenshots | Required |
| C7 | Stop on any abnormality | After relocking it is not green (for example orange/red), or it cannot boot / keeps rebooting | Both | **Stop immediately**; do not unlock, relock, or flash again; save screen photos and output and handle per [T7](troubleshooting.en.md#t7-unlocking-and-relocking-wipe-data-when-green-and-yellow-are-expected); the official Android Flash Tool is a last resort only and needs your consent | On-scene records | Stop rule |

**Observed this session**: at 12:47:31 the user explicitly consented to two wipes → unlock `OKAY`; after the wipe the setup wizard/Google sign-in needed a network, and the user configured a proxy manually to get through → at 13:17 verified `locked=0/orange/unlocked` → relock `OKAY` → second wipe → at 13:27 verified `locked=1/green/locked`, `get_unlock_ability=1`.

**Red lines (absolutely forbidden in Group C)**:

- Do not execute `fastboot flashing unlock_critical`, `fastboot oem ...`, `fastboot erase ...`, `fastboot flash ...`, or any third-party image (Group C only verifies unlocking and relocking).
- Do not relock any system that is not complete stock; do not force ahead with low battery, a loose cable, or abnormal command results; do not repeatedly try to “flash until it turns green.”
- After a wipe, USB debugging authorizations, Wi‑Fi networks, accounts, and settings are all gone; when authorizing again read the dialog carefully before tapping “Allow.” You configure proxy/VPN/Wi‑Fi/account passwords; the Agent does not change them.
- **When to expect green and yellow**: relocked stock should be `green`; official GrapheneOS after flashing and relocking is `yellow` (custom AVB public key), not a failure; the unlocked state is `orange`. See [T7](troubleshooting.en.md#t7-unlocking-and-relocking-wipe-data-when-green-and-yellow-are-expected) and [grapheneos.en.md](grapheneos.en.md).

---
---

## D. Display

**Led by**: only you can judge the screen's physical appearance (bad pixels, light leakage, flicker); the Agent prepares test images, reads display state, takes solid-color screenshots for color sampling, and restores settings.
**Prerequisites**: the screen is clean; temporarily changing display settings happens with your consent; screenshots are only a digital-output reference and **cannot prove the physical panel has no bad pixels or flicker**.

| ID | Check | How to do it | Who | Pass or determination (this session's reference) | Evidence | Necessity |
| --- | --- | --- | --- | --- | --- | --- |
| D1 | Solid colors/grid: bad pixels, tint, light leakage | View 7 images fullscreen in order: red, green, blue, white, black, 50% gray, and a 60px grid (this session used the test images in `assets/screen-test-images/`); focus on bright dots, dark dots, tint, and obvious light leakage on black/white backgrounds | You (Agent prepares images/optionally samples screenshot colors) | You confirm no abnormal dots/tint/obvious light leakage. Central RGB reference from solid-color screenshots this session: red 254/0/0, green 0/255/1, blue 0/0/254, white 255, black 0, gray50 127; the grid was black lines on white | User confirmed + screenshots/color-sampling log (optional) | Recommended (physical appearance is a must-look item) |
| D2 | 120 Hz smoothness and appearance at minimum brightness | Temporarily enable “Smooth display” in Developer options/settings and scroll; inspect the black/gray images at minimum brightness; restore the original settings afterwards | You feel; Agent reads state and restores | You confirm scrolling is smooth and normal and there is no obvious flicker on black/gray at minimum brightness. This session with high refresh enabled: `mActiveModeId=2`, `renderFrameRate≈120`; restored to 60 Hz afterwards (`mActiveModeId=1`). PWM flicker was not instrumented, only subjectively observed | User confirmed + state log + restore log | Recommended (the PWM subjective item may be skipped and recorded as skipped) |

**Observed this session**: D1 and D2 both passed; the user confirmed 120 Hz smoothness and no obvious flicker at minimum brightness. **Boundary**: screenshots can only show that system output colors are roughly correct; physical bad pixels, light leakage, and PWM flicker require human eyes and cannot be concluded from logs. If you see an abnormality, note the position/color/brightness conditions and photograph it as evidence; do not be talked out of it by “the screenshot values look normal.”

---

## E. Camera and Video

**Led by**: you take photos/videos/playback and confirm the appearance; the Agent pulls files, checks resolution/codec/duration, extracts and decodes frames, and records temperature.
**Prerequisites**: enough storage; photos/videos may capture faces, rooms, and voices, so **keep them local only** and do not upload them to public repositories or chats.

| ID | Check | How to do it | Who | Pass or determination (this session's reference) | Evidence | Necessity |
| --- | --- | --- | --- | --- | --- | --- |
| E1 | Photos from all three cameras | Take at least 1 photo each with the main camera 1x, ultrawide 0.5x, and front camera (10 photos total this session); review them and pull them for checking | You shoot/review; Agent checks | All three cameras produce openable photos; this session's EXIF reference: main about 24 mm f/1.68, ultrawide about 13 mm f/2.2, front 2736×3648; you confirm the images are clear and not abnormal | Samples local only + EXIF summary log + user confirmed | Recommended |
| E2 | 10 cm close-up focus | Hold the main camera about 10 cm from a small object, tap to focus, and take a photo | You | You confirm focus is fast and the image is sharp. EXIF SubjectDistance (about 0.238 m this session) is only supporting information, **not rangefinder evidence**; record only as user confirmed | User confirmed (+ EXIF log for reference) | Recommended |
| E3 | 4K recording ≥60 seconds + stabilization | Switch the main camera to 4K 30fps, record ≥60 seconds while walking or gently shaking the phone; play it back | You record/play back; Agent inspects the file | You confirm stabilization is normal and playback is smooth. The re-recording this session was 83.74 seconds, 3840×2160 HEVC 30fps, 2512 frames, about 433 MB; full decode exit code 0; frames extracted at 1/20/40/60/82 seconds were all non-black. **The first recording was only 31.7 seconds, below 60 seconds, and was discarded and re-recorded** | Video local only + decode/ffprobe log | Recommended |
| E4 | Recording heat observation | Touch the body during/after recording and watch for an overheating prompt; the Agent may read temperature | You + Agent record | No overheating exit/warning. About 33.6°C after recording this session, and you said slightly warm; this is only a short observation, **not a long-duration temperature-rise curve** | Log + user confirmed | Optional (go deeper only if abnormal) |

**Observed this session**: E1–E3 passed; close-up sharpness and stabilization are **user confirmed**, not instrument measurements; E4 recorded temperature but no long-duration test was done. **Boundary**: the repository bundles no camera-analysis binaries; without `ffprobe/ffmpeg`, at least confirm duration, clarity, and stabilization by manual playback; do not settle for a duration that is too short—re-record until ≥60 seconds.

---

## F. Charging and Battery

**Led by**: you connect the charger/accessories and confirm the charging icon; the Agent records battery level/time before and after and analyzes static health.
**Prerequisites**: wired testing only needs a charger and cable; wireless/reverse testing needs the matching accessories, and **if you do not have them record not tested—it is not a failure**. Do not deeply discharge the phone just to reach the starting percentage.

| ID | Check | How to do it | Who | Pass or determination (this session's reference) | Evidence | Necessity |
| --- | --- | --- | --- | --- | --- | --- |
| F1 | Static battery health (compare with B6) | Read `charge_full`, `charge_full_design`, `cycle_count`, and health | Agent | Record actual values; this session 98.42%, 6 cycles, Good. A static reference only, cannot replace a charging test | Log | Recommended (record) |
| F2 | Wired charging for 30 minutes | Start charging at about 20% (a reference value, no need to force it); connect the original or a reliable charger, record start time and level → leave it for about 30 minutes (screen off as much as possible) → record end time and level | You plug in; Agent records readings/timing | Phone shows it is charging; level rises after 30 minutes; report states the actual start and end percentages. This session the user **chose to skip**, so there are no independent data | `dumpsys battery` logs before and after + timestamps | Recommended (may skip, record `skipped`) |
| F3 | Wireless charging (only with a charging pad) | Place on a wireless charging pad and confirm it shows wireless charging; record level change over 15–30 minutes (optional) | You place it; Agent records | Recognized as wireless charging and level rises; without a charging pad record `not_tested`, not a failure | Log + user confirmed | Optional (with accessories) |
| F4 | Reverse wireless charging Battery share (only with a receiving device) | Settings > Battery > Battery share, turn it on, and place the receiving device on the phone; turn it off afterwards (it consumes battery) | You operate | The receiving device starts charging; without a device record `not_tested` | User confirmed/screenshot | Optional (with accessories) |

**Observed this session**: at 14:23 the user chose “skip the charging test,” so F2–F4 have no independent retest; a later “all green so far” at 18:36 is recorded only as **overall user confirmation** and **must not be written as “observed charging pass.”** Static health 98.42% and USB-powered 100% are both not equal to a charging function test. No wireless charging pad or reverse-charging device was connected; wireless charging and reverse charging are `not_tested`.

---

## G. Sensors Touch Audio Vibration and Fingerprint

**Led by**: you operate/listen/feel and confirm; the Agent collects readings, plays test tones/triggers vibration, analyzes files, and restores settings.
**Prerequisites**: some items need Developer options (already enabled in Group B); temporary probe/recording files stay local only and are cleaned up under K after use. The self-built read-only probe `com.example.pixelverify` used this session **is not in this repository**; do not install apps from unknown sources.

| ID | Check | How to do it | Who | Pass or determination (this session's reference) | Evidence | Necessity |
| --- | --- | --- | --- | --- | --- | --- |
| G1 | Accelerometer, gyroscope, light, proximity sensors | The Agent collects sensor readings; you tilt/rotate the phone, cover the top, and change lighting | Both | Readings change reasonably with actions; reference this session: acceleration magnitude 4.774–15.788 m/s², gyroscope 0.017–0.609 rad/s, light 0.75–30.70 lux; proximity switched 12 times between 0 and 5 (0 when close, 5 when moved away); user confirms the corresponding functions work normally | Probe log + user confirmed | Recommended |
| G2 | Touch trajectory | Enable “Pointer location” in Developer options; draw/slide continuously with one finger for ≥10 seconds while recording with `getevent`; turn Pointer location off afterwards | You perform; Agent records/restores | Trace is continuous from touch-down to lift, with no breaks or jumps, and coordinates stay on screen (this session 1080×2400 display: X 60–1035, Y 214–2342); this session 11.385 seconds, 2708 points, average interval about 4.2 ms; user confirms tracking feels responsive with no broken touch | Trace log + user confirmed + `pointer_location=null` restore log | Recommended |
| G3 | Both speakers (left/right/both) | Turn media volume up enough first (this session 25/25 was needed to hear clearly; the earlier 8/25 round where you could not tell was void); play left-channel, right-channel, then stereo test tones (this session a 523.25 Hz pure tone) | You listen; Agent plays/records | You confirm: top earpiece = left channel, bottom speaker = right channel, both together are clear with no distortion; restore the original volume afterwards (8/25 this session) | User confirmed + volume restore log | Recommended |
| G4 | Microphone | Record about 8 seconds of speech or ambient sound with a recorder/probe; play it back | You record/listen; Agent inspects the file | File is playable; this session 7.936 seconds AAC 48 kHz mono, average about −19.3 dB, peak −0.2 dB, waveform varies; you confirm playback matches what you said and is clear | Audio local only + summary log + user confirmed | Recommended |
| G5 | Vibration motor | Trigger one vibration of about 800 ms (this session `cmd vibrator_manager synced -f oneshot -a 800 255`) while you hold the phone and feel it | Both | Command `EXIT=0`; `dumpsys` shows Step=800 ms (actually about 910 ms); you confirm the vibration feels normal | Command log + user confirmed | Recommended |
| G6 | Fingerprint | Enroll a fingerprint in Settings and unlock the lock screen (you may use prints you already enrolled; on a new phone enroll via the wizard) | You | You confirm enrollment and unlocking work; this session the user self-tested it with “I tried it” and the Agent did not independently review it → **record only as user confirmed** | User confirmed | Optional (may skip) |
| G7 | Cleanup of temporary probes/test files | If there are self-built probe apps, recordings, or trace files, remind and uninstall/delete them; do not delete the user's own files | Agent proposes, you consent | Probe app and this session's temporary files cleared (finally confirmed in Group K) | Cleanup log | Recommended (at wrap-up) |

**Observed this session**: G1–G5 passed (physical look and listening are user confirmed; readings are Agent observed); fingerprint is user self-test only. **Boundary**: touch testing covered only a single-finger continuous trace, not multi-touch/wet hands/gloves; PWM was only subjectively observed; commands may differ across firmware versions, and the Agent explains before executing.

---
---

## H. Calls Mobile Data Wi-Fi and Bluetooth

**Led by**: you insert the SIM, toggle networks, dial/listen, and connect Wi‑Fi/Bluetooth; the Agent reads registration state, verifies data connectivity, call state, Wi‑Fi link, and timing.
**Prerequisites**: insert the SIM after Group B is complete (doing A/B without a SIM first avoids interference). This group needs a usable SIM and a reachable number (carrier customer service or a friend who agrees); **do not put real phone numbers in the report**.
> **Most important rule**: `IN_SERVICE` only means the phone registered on the network; **it does not mean calls can connect**. You must actually dial, see `ACTIVE` with the timer advancing, and confirm both sides hear each other clearly for the call to pass. **After flashing GrapheneOS you must again verify by actually dialing**; you cannot reuse pre-flash results.

| ID | Check | How to do it | Who | Pass or determination (this session's reference) | Evidence | Necessity |
| --- | --- | --- | --- | --- | --- | --- |
| H1 | SIM recognition and mobile data | You insert the SIM and confirm it is recognized; turn Wi‑Fi off, turn mobile data on, and open a web page; the Agent reads network/APN/connectivity | You insert the SIM/open a page; Agent reads | Mobile data is connected and validated, and actually reaches the internet. This session `MOBILE[LTE] CONNECTED`, APN `ctlte`, default network VALIDATED; ping 223.5.5.5 4/4, <www.baidu.com> 2/2 (about 57.6 ms); Chrome actually loaded a page | Log (redact numbers/IPs) + user confirmed | Recommended |
| H2 | **Actual dialed call (core)** | Call carrier customer service or a friend who agrees; use speakerphone, keep the call connected and converse for ≥15–30 seconds, then hang up; the Agent records call state and timer | You dial/listen; Agent records | UI reaches **ACTIVE with the timer advancing** (successful records this session: 00:26 and 00:12); you confirm both sides hear clearly; log shows ACTIVE/voice RAT (LTE or NR_SA); after hang-up returns to idle. `IN_SERVICE` alone does not count as pass | Call-state log + user confirmed + screenshot (redact numbers) | Recommended (core item) |
| H3 | Network registration/VoLTE clues (for troubleshooting) | Check voice/data `IN_SERVICE`, voice RAT, `carrier_volte_available_bool`, etc. | Agent | Clues only. After the OTA this session an actual call succeeded while `carrier_volte_available_bool=false` still appeared—**it cannot replace or negate the real call result**; if calls fail handle per [T10–T12](troubleshooting.en.md) | Log | Optional (for troubleshooting) |
| H4 | Wi‑Fi 2.4 GHz / 5 GHz | Connect to both router bands; check band/frequency, protocol, RSSI, link rate, validation state, and actually use the internet | You connect; Agent reads | Both bands available and can reach the internet. This session 5 GHz: 5745 MHz/11ac/RSSI≈−38 dBm/link 866 Mbps; 2.4 GHz: 2417 MHz/11n/RSSI≈−62 dBm/link 57 Mbps, `NOT_METERED` and `VALIDATED`, and actually carried the 3.18 GB OTA download; you confirm usable | Log (write only band/frequency, **not the real Wi‑Fi name**) | Recommended |
| H5 | Bluetooth | Pair a headset/speaker and play audio; without a device, only confirm Bluetooth can be turned on and pairing opened | You | With a device: you confirm pairing succeeds and audio plays normally. This session only the user self-reported pass; the Agent only saw Bluetooth switched on and did not independently test a headset → **record only as user confirmed**; without a device record `not_tested` | User confirmed | Optional (no device is not a failure) |
| H6 | Troubleshooting when calls fail | If H2 stays in DIALING/does not connect: do not keep redialing; check SIM, VoLTE, and carrier configuration per [T10–T12](troubleshooting.en.md); third-party helpers only after your explicit consent | Both | Change to pass only after a later **actual call reaches ACTIVE + timer + two-way audio**; `IN_SERVICE`, installing tools, or working data are not enough | Troubleshooting record + later call evidence | As needed |

**Observed this session (an important piece of history)**:

- Mobile data and dual-band Wi‑Fi passed; Bluetooth was only self-reported by the user.
- Stock initial H2 **failed twice**: calls at about 14:11 and 14:17 stuck in Calling/DIALING for about 35 s and 29 s and never reached `ACTIVE`; mobile data LTE worked normally and `IN_SERVICE` also appeared; `carrier_volte_available_bool=false` was only a clue. The user later installed Shizuku + Ims and enabled VoLTE, then reported “calls, voice, and VoLTE all passed.”
- After the OTA the Agent **actually dialed again**, connected with timer 00:26, voice RAT=LTE during the call, and returned to idle after hang-up → this is this session's independently observed call-pass evidence.
- Independent observation covers **outgoing calls**; incoming calls and SMS were not separately recorded—if needed, add items and record evidence separately. The SIM actually inserted this session was one carrier's SIM; other carriers/plans may behave differently with VoLTE. **After flashing GrapheneOS**: the stock-phase VoLTE configuration and helper apps are wiped, so you must reconfigure and **dial for real again**; see J6 and [T10](troubleshooting.en.md#t10-signal-and-data-work-and-even-in_service-shows-but-dialing-stays-in-dialing-including-after-grapheneos).

---

## I. System Update OTA

**Led by**: you decide whether to download/install and tap the buttons; the Agent records versions, observes progress, analyzes logs, and rechecks after reboot.
**Prerequisites**: usable Wi‑Fi (completed on 2.4 GHz Wi‑Fi this session); connected to power recommended; enough time. Merely “checking for updates” is read-only; **download and install changes the OS version and must be your decision**.

| ID | Check | How to do it | Who | Pass or determination (this session's reference) | Evidence | Necessity |
| --- | --- | --- | --- | --- | --- | --- |
| I1 | Check for updates (read-only) | Settings > System > Software update/System update; record current build, patch date, and the update size shown on the page | Agent prompts; you open/confirm | Shows an update available or already up to date, and record actual values. At 14:22 this session a 3.18 GB update appeared and the user chose not to download yet; at 18:37 the update was still offered | Screenshot + build log | Recommended |
| I2 | Download and install | You decide and tap download/install; keep it charging, do not switch networks or interrupt; the Agent records start/end times, progress, and logs | You authorize; Agent observes/records | Download and install complete with a reboot prompt. This session started at 18:38:20; 3.18 GB took **22 minutes 49 seconds**; `update_engine` showed `All post-install commands succeeded`, `ErrorCode::kSuccess`, `Update successfully applied, waiting to be rebooted.` (duration is this session's reference only; slow networks take longer) | Log summary + progress screenshots + timestamps | Recommended (can be postponed; skip and record `skipped`) |
| I3 | Reboot and recheck version/lock state | You tap “Restart now”; wait for boot; check `sys.boot_completed`, Android version, build, patch, slot, lock/boot state | You tap; Agent waits/reads | Boot completes; this session 19:01:40 reboot → 19:03:05 boot complete (about 85 seconds); Android 17 / `CP3A.261005.005` / patch 2026‑10‑05 / slot `_a` / `locked=1` / `green` / `locked` | Log + screenshot | Recommended |
| I4 | Confirm up to date and recheck functions | Look at the update page again; recheck lock state, Wi‑Fi/mobile data, and actually place at least one call (see H2) | Agent reads; you confirm | This session at 19:05 the update page showed “System is up to date” + Android 17 + security update 2026‑10‑05 + last checked 19:05; at 19:06 an actual call connected with timer 00:26 and voice RAT=LTE; handle network/proxy changes per [T8](troubleshooting.en.md#t8-after-ota-google-is-unreachable-proxy-shows-stopped-and-wi-fi-connects-to-a-metered-network) | Screenshot `stock-system-update-uptodate.png`, logs, user confirmed | Recommended |

**Observed this session**: Group I passed as a complete observed check. **Note**: 22 minutes 49 seconds is only the value measured this session on Wi‑Fi at about 2.3 MB/s, not a promise; someone may skip first and update later (which is what happened this session). During installation do not repeatedly switch networks or reboot the phone; when the “Using metered Wi‑Fi” dialog appears, **you** decide whether to continue or switch networks; the Agent does not decide billing for you. If direct access to Google fails after upgrading, first check whether the proxy was stopped and whether Wi‑Fi automatically connected to a metered network (see [T8](troubleshooting.en.md#t8-after-ota-google-is-unreachable-proxy-shows-stopped-and-wi-fi-connects-to-a-metered-network)); do not immediately suspect hardware.

---

## J. GrapheneOS Optional Advanced Separate Choice

> ⚠️ **This is not the default next step in verification.** After completing the stock-phase report, the Agent must stop and let you choose: ① keep stock (do not flash); ② return/exchange; ③ flash GrapheneOS after clearly understanding the risks. **Only if you separately and explicitly choose ③ and again confirm you have backed up and accept data wipe do you enter J.** Even if A–I all pass, and even if you initially said “I want a full verification / to test unlocking,” it must not start automatically. Group C is not a prerequisite for J; J's official process includes its own unlock.
>
> Full commands, risks, official signature verification, and post-flash experience are in [the GrapheneOS guide](grapheneos.en.md); this table is only the checklist view, to keep the optional advanced step from slipping into being a default step.

**Led by**: the Agent explains risks, verifies the official package, executes official steps, and records; you decide, make a backup, and confirm on the phone with volume keys. **Do not** flash by yourself following online tutorials.

| ID | Check | How to do it | Who | Pass or determination (this session's reference) | Evidence | Necessity |
| --- | --- | --- | --- | --- | --- | --- |
| J0 | Human-breakpoint decision | After the stock phase (A, B, and whichever of C–I you chose) ends and the report is delivered, pause; present three options and let you choose | You decide; Agent does not rush or threaten | Continue only if ③ is explicitly chosen; ①② stop at stock (you may still continue to K cleanup); record the choice | report / state | **Mandatory human breakpoint** |
| J1 | Second confirmation and preparation | You again confirm you have backed up and agree to data wipe; battery ≥30% and connected to power; download the official package and verify signatures (app and zip); only official unmodified packages allowed | You confirm; Agent verifies/explains | Record the second confirmation; official signature verification passes. This session's official zip `shiba-install-2026121000.zip`, 2,229,752,390 bytes, SHA‑256 prefix `ff5263a5…`; verification passed | Hash/signature log + user confirmed | Only after choosing ③ |
| J2 | Unlock (first wipe) | Enter the bootloader per official documentation, `fastboot flashing unlock`, and you confirm with the volume keys on the phone; after the wipe verify `locked=0/orange/unlocked` | Agent executes, you press keys | Official steps succeed and the unlocked state orange is reached (orange is expected when unlocked, not a fault) | Log + user confirmed | Only after choosing ③ |
| J3 | Flash the official package | Run only the official unmodified `flash-all` (this session invoked through `scripts/run_official_flash.ps1`); stay connected to power and do not unplug throughout | Agent executes; you confirm | This session exit code 0, about 158.9 seconds, `Flashing super 1/17…17/17` succeeded. **Do not type individual flash commands by hand and do not use third-party images** | Command log + exit code | Only after choosing ③ |
| J4 | Relock (second wipe) | Official process `fastboot flashing lock`, you confirm with the volume keys; wiped again; verify `unlocked:no`, `locked=1`, vbmeta locked | Agent executes, you press keys | This session `OKAY [0.189s]`; after relocking `locked=1`, `vbmeta.device_state=locked`, `unlocked:no`; boots. **Locked GrapheneOS is expected to be yellow, not green** | Log + user confirmed | Only after choosing ③ |
| J5 | Post-flash system and state verification | Confirm GrapheneOS version/package and absence of GMS/Play (if you require it); check lock state, SELinux, battery, data usage; recheck if the system auto-updates | Agent | This session first boot GrapheneOS `2026121000` → auto-updated to `2026121001` / Android 17 / AOSP `CP4A.261205.008.B2` / patch 2026‑12‑05 / slot `_b`; final `locked=1` / **`yellow`** / `locked` / SELinux Enforcing / `ro.debuggable=0`; battery 98.55%, `/data` about 3%. Yellow is expected, not a failure | Log + screenshot (for example `grapheneos-home.png`) | Only after choosing ③ |
| J6 | **Post-flash actual call recheck (must test)** | After reconfiguring VoLTE/carrier settings, actually dial a reachable number, see `ACTIVE` + timer, and confirm two-way audio; test again after reboot/OTA | Both | Only an actual connected call counts as pass. This session the first two calls after flashing stuck in DIALING; after the native SIM VoLTE toggle + “Carrier settings overrides,” calls connected with timer 00:12; after reboot/update an actual call connected again with timer 00:12. Details in [T10–T11](troubleshooting.en.md) | Log + user confirmed | Only after choosing ③ (**key**) |
| J7 | Post-flash boundaries and residual record | The report states: the full D1–D6 was not rerun after flashing, stock results are pre-flash history only; records which third-party calling-helper apps were installed and whether you chose to keep them | Agent records; you decide keep/remove | Report truthfully states “items not retested,” “leftover apps,” “yellow expected”; does not treat stock all-green or IN_SERVICE as post-flash all-pass | report | Only after choosing ③ |

**Observed timeline this session**: at 20:06 the unlocked state was verified → official `flash-all` exit code 0, 158.9 seconds → at 20:09:55 after relocking `unlocked:no` → at 21:09 final locked state `yellow`. After flashing, because the stock-phase VoLTE helper configuration was wiped, **calls failed at first**; the user installed Shizuku/Ims/Cinnazuku/PixelVolte5G and other third-party helpers and finally turned on native VoLTE and Carrier settings overrides, after which calls connected. **Third-party tools are not official GrapheneOS components; they may have debug signatures/security risks and may stop working after a reboot, OTA, or factory reset; use them only with your explicit consent, and you decide whether to keep or remove them.** After flashing only identity/lock/boot/Wi‑Fi/camera launch and front preview/actual calls/OTA were rechecked; the full display, camera, charging, and sensor groups were not rerun.

---

## K. Cleanup and Handover

**Led by**: the Agent first lists “apps to uninstall / files to delete / settings to restore” and executes **after your item-by-item consent**; you handle accounts, passwords, proxies, and cloud services. **Never delete your personal photos, unknown files, or system packages.**
**Principle**: cleanup ≠ factory reset; cleanup is required wrap-up, while factory reset is optional and needs separate explicit consent. See [Privacy and Cleanup](privacy-and-cleanup.en.md).

| ID | Check | How to do it | Who | Pass or determination (this session's reference) | Evidence | Necessity |
| --- | --- | --- | --- | --- | --- | --- |
| K1 | Cleanup list and consent | The Agent lists apps, files, and settings changed during testing; you confirm what to delete and what to keep | Agent lists; you decide | Consent is recorded; personal data/system packages/unknown packages are not touched | report | Required |
| K2 | Temporary test apps | Uninstall self-built probes/test apps; calling-helper apps such as Shizuku, Ims, Cinnazuku, PixelVolte5G: you decide whether to keep or remove them | Agent proposes; you decide | This session `com.example.pixelverify` was uninstalled; third-party helper apps were not removed without permission and are recorded per your decision (**removing them may break calling configuration**) | Cleanup log + report | Required |
| K3 | Test files, gallery trash, cloud/downloads | Delete test photos/videos/recordings/probe output/temporary files from this session; empty the gallery's “Recently deleted”; check cloud sync/backup and download directories; confirm the gallery has no residue after rescanning | Agent deletes with consent; you check cloud | This session deleted `/sdcard/Pictures/PixelVerify` and this session's temporary files under `/data/local/tmp`; rescan found no residue; you check your own gallery/cloud backups, and the report states this truthfully | Cleanup log + screenshot/user confirmed | Required |
| K4 | Debugging and authorization | Turn off wireless debugging and disconnect; `adb usb`; set `service.adb.tcp.port` to 0; turn off USB debugging/Developer options (optional); revoke USB debugging authorizations; you decide whether to remove `adbkey` on a shared computer | Agent changes (with consent); you confirm | This session final `adb devices` lists USB only, wireless debugging is off, and the port is not listening; USB debugging/Developer options are turned off per your choice | Command log | Required |
| K5 | Restore temporary settings | Compare item by item against the original baseline: high refresh/peak refresh rate, stay awake, screen timeout, pointer location, media volume, etc. | Agent reads/changes; you confirm | This session: Smooth display restored to OFF (`mActiveModeId=1` at 60 Hz); `stay_on_while_plugged_in=0`; `screen_off_timeout=30000`; `pointer_location=null`; residual `peak_refresh_rate=60.0` removed; media volume restored to 8/25 | Before/after settings logs | Required |
| K6 | Proxy/VPN/calling configuration | Check whether manual proxy/VPN/Clash, etc. are still present or auto-connect; whether Carrier settings overrides and the VoLTE toggle should be restored; whether saved Wi‑Fi networks should be cleaned up | You (Agent reminds) | Recorded this session: after OTA Clash showed “Stopped / No configuration selected” and Wi‑Fi auto-connected to a metered network; the Agent did not change your proxy; Carrier overrides do not necessarily persist after reboot (see T10) | report + user confirmed | Required (record and remind) |
| K7 | Security items/other | Check whether any accessibility services, user CA certificates, notification access, device administrators, Bluetooth pairings, or accounts/sign-ins were installed or enabled this session; remove those no longer needed | You + Agent reminds | No test-leftover security configuration; you always hold your accounts, passwords, and verification codes | report | Required (if ever changed) |
| K8 | Factory reset (optional) | When returning/exchanging/handing over or wanting to thoroughly erase data, you decide and follow platform requirements; back up first; note this may remove calling-helper apps/configurations and require VoLTE reconfiguration | You operate; Agent explains consequences | Done only with your explicit consent; record `skipped` if not done; report states the choice and consequences | User confirmed + report | Optional, needs explicit consent |
| K9 | Final report and evidence | Write `verification/report.md`: status per group (observed/user confirmed/not tested/skipped/fail), evidence index, boundaries, open items, cleanup status; deliver after redaction | Agent writes; you review | Untested is not written as pass; raw evidence stays local only; public material contains no serial numbers/IMEI/phone numbers/accounts/real Wi‑Fi names/faces | verification/report.md | Required |

**Cleanup observed this session**: between 14:25 and 14:28 the probe was uninstalled, test images and temporary files deleted, and wireless debugging disabled; final `adb devices` showed USB only. Later at 18:37 changes such as `stay_on_while_plugged_in=15` appeared that were not made by the Agent (possibly from your use or the system), a reminder that **restoring settings must be compared against the original baseline and must not count your own later actions as residue**. Later flashing GrapheneOS erased these stock-phase apps/configurations.

---

## Appendix: How to Write One Report Row (examples, all placeholders)

```text
D1 Display solid colors/grid (physical appearance)｜👤 User confirmed｜<date time>｜User confirms all 7 fullscreen images show no bad pixels/obvious light leakage; separately: Agent observed central RGB of solid-color screenshots matches reference, only supporting evidence of digital output｜User statement + verification/logs/<display color-sampling log>
F2 Wired charging 30 minutes｜⏸ skipped｜<date time>｜User chose to skip; no before/after battery levels measured｜verification/report.md
G6 Fingerprint｜👤 User confirmed｜<date time>｜User self-tests that enrollment and unlock work; Agent did not independently review｜record of user statement
H2 Actual dial (connected state)｜✅ Observed pass｜<date time>｜Agent read ACTIVE and timer 00:26 after calling <number placeholder>, voice RAT=LTE, returns to idle after hang-up; both sides hearing clearly is user confirmed｜verification/logs/<call-state log> + user confirmed
```

**Final pre-delivery check**: are A and B recorded? Are the recommended items done and skipped items clearly stated? Has anything untested or user-confirmed been written as observed? Do C/J have separate explicit consent? Are K cleanup and privacy review complete? If not, finish them or truthfully write “not completed.”
