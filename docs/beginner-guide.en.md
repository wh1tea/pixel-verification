# Beginner Guide: Your First Pixel Verification

> **Language:** [中文](beginner-guide.md) | **English**

> Written for people verifying a phone for the first time who are not familiar with the command line. After reading it, you will know what this repository can do for you, which tasks you must do yourself, what to test first, how long to wait, and when you must stop.
>
> Further reading: [Checklists](checklists.en.md) (tick items off one by one) · [Troubleshooting Guide](troubleshooting.en.md) · [Privacy and Cleanup](privacy-and-cleanup.en.md) · [GrapheneOS Advanced Guide](grapheneos.en.md) · [Agent Waiting and Token Saving](agent-wait-and-token.en.md)

## 0. The One-Minute Version

1. **Inspect the appearance first and record the whole unboxing** (Group A). Do this before powering on, then apply the screen protector and case.
2. **Connect to a computer and take a read-only baseline** (Group B). Model, OS version, lock state, battery health, then check unlock eligibility once more. It is read-only and does not wipe data.
3. **Run the functional checks you need** (Groups D–I): display, camera, charging, sensors, calls and network, OTA. These are recommended for a first verification.
4. **Produce the stock-phase report and then stop**: keep the stock system, return or exchange the phone, or explicitly consent to installing GrapheneOS? You decide. **Flashing is not the default next step.**
5. **Clean up and wrap up** (Group K): delete test files, turn off debugging, restore settings, and protect your privacy.

Remember one sentence: **Verify before flashing; prefer read-only; destructive actions require separate explicit consent.**

---

## 1. What This Repository Is and Is Not

**What it is**: a Pixel verification process built for collaboration between a person and an AI Agent. It distills a real Pixel 8 verification (stock Android 15 → Wi‑Fi OTA to Android 17 → GrapheneOS flashed after separate explicit user authorization) into checklists, scripts, prompts, report templates, and troubleshooting experience.

**What it is not**:

- It is not a one-click fully automatic diagnostic, and it does not promise to find every problem or identify every refurbished or modified phone.
- It does not bundle `adb`, `fastboot`, firmware images, third-party APKs, or signing keys, and it contains no one's raw logs, serial number, IMEI, phone number, or Wi‑Fi information. Install the tools yourself from official sources.
- It does not represent Google, the GrapheneOS project, any carrier, or any third-party tool author, and it has no endorsement from them.
- It is not the next step in a flashing tutorial: GrapheneOS is only an optional advanced path. See [docs/grapheneos.md](grapheneos.en.md).

### Measured Baseline Do Not Apply These Values Blindly to Other Phones

| Item | Actually verified this time | Notes |
| --- | --- | --- |
| Model | **Pixel 8 (codename `shiba`, 8 GB + 128 GB, international SKU `GPJ41`)** | Other Pixel models (8a, 9, etc.) have **not been tested on a real device**; the process can be adapted, but UI, camera, thresholds, and carrier configuration may differ |
| Stock system | Android 15 → OTA to Android 17 (SDK 37), security patch 2026‑10‑05 | Build numbers are recorded for reference only, not as a must-match criterion |
| Final state (stock phase) | `locked=1` / `verifiedbootstate=green` / `vbmeta.device_state=locked` | Expected values for stock after relocking |
| Later (separately authorized by the user) | Official GrapheneOS flashed, after relocking `locked=1` / `yellow` / `locked` | **Yellow is expected for a locked GrapheneOS install**, not an unlocked state or verification failure |
| Platform | Helper PowerShell scripts target Windows | The checklists, prompts, and official adb/fastboot commands themselves do not depend on Windows |

The repository's [profiles/pixel8-shiba.en.md](../profiles/pixel8-shiba.en.md) records the measured baseline. Before switching models, read the principle in [profiles/other-pixels.en.md](../profiles/other-pixels.en.md): probe first, do not blindly apply thresholds.

---

## 2. First Learn to Distinguish Three Kinds of Results

The worst mistake in a verification report is writing “it looks fine” as “passed.” This repository uses the following consistent terminology (matching the status terms in [SKILL.en.md](../SKILL.en.md)):

| What the report says | Status term | Meaning | Example |
| --- | --- | --- | --- |
| ✅ **Observed pass** | `pass_observed` | The Agent actually executed or read it this time, or checked objective evidence and saw a pass | The read-only script read `flash.locked=1`; the Agent saw the call reach `ACTIVE` with the timer running |
| 👤 **User confirmed** | `pass_user_confirmed` | You explicitly said “I did it / I saw it / it passed,” and the Agent did not independently retest it | Fingerprint: “I tried it”; Bluetooth headset: “tested” |
| ❌ **Fail** | `fail` | There is specific evidence of failure | After relocking, stock is not green; a check reports an explicit error |
| ⏸ **Not tested / Skipped / Not applicable** | `not_tested` / `skipped` / `not_applicable` | It was not done, you chose to skip it, or the required conditions genuinely do not exist | No wireless charging pad; no Bluetooth headset |
| ⛔ **Blocked** | `blocked` | The environment or information is insufficient to continue, and this is not a device failure either | No usable network, so updates cannot be checked |

**Hard rule**: if it was not tested, write not tested; if the user reported it, write user confirmed; only write observed when you actually saw it. **Never pre-tick untested items, and never turn them into passes just to make everything green.**

The real record contains examples worth remembering:

- Charging (Group F) was **not independently retested**: the user chose to skip it midway and later only said “everything passed overall,” so it can only be recorded as overall user confirmation, not as an “observed charging pass.” A static battery health reading of 98.42% does not equal a charging test.
- Fingerprint and Bluetooth were **self-tested or self-reported by the user**, and the Agent did not independently recheck them; the report marks them “user confirmed.”
- OTA (Group I) was **observed end to end**: the 3.18 GB download and installation succeeded, the version and patch changed after reboot, and the update page showed the system was up to date.
- Physical display defects, flicker at minimum brightness, camera focus and stabilization, speaker sound quality, and vibration feel **can only be judged by a person looking, listening, and touching**. Screenshots and logs are supporting evidence only.

---

## 3. How People and the Agent Divide the Work

| | The Agent is responsible for | You (the person) are responsible for |
| --- | --- | --- |
| Connection | Checking whether `adb`/`fastboot` are available and running read-only commands | Plugging in the cable, choosing the USB mode, unlocking the screen, and tapping “Allow USB debugging” |
| Evidence | Running scripts, saving logs to disk, calculating battery health, analyzing touch and screenshot summaries | Looking, listening, touching, and photographing: appearance, display appearance, focus, speakers, vibration, and whether calls are intelligible |
| Decisions | Explaining each step's purpose, risks, and expected wait, and giving advice | **Making the decision**: which groups to run, whether to unlock or relock, whether to install an OTA, whether to flash, and whether to factory reset |
| Risky operations | Explaining the consequences and executing only after explicit consent; confirmations on the phone are pressed by you | Confirming with the volume or power keys, tapping Allow in phone dialogs, and safeguarding passwords and accounts |

**Situations where the Agent must stop and ask you first**:

- Any operation that **changes the phone's state**: unlocking, relocking, wiping data, flashing, factory reset, installing or uninstalling apps, changing settings, or installing an OTA.
- Any operation that **needs you to act**: plugging or unplugging the cable, changing the USB mode, connecting to Wi‑Fi or a proxy, entering passwords or verification codes, tapping dialogs, or pressing the volume keys.
- Any **result that does not match expectations** or situation that **looks risky**: record first, ask first, and do not force ahead.

Likewise, **do not follow online tutorials to run `fastboot flashing unlock` / `lock` or flashing commands on your own before checking with the Agent**. Unlocking and relocking both wipe data, and relocking has preconditions (see Section 7 and [Troubleshooting T7](troubleshooting.en.md#t7-unlocking-and-relocking-wipe-data-when-green-and-yellow-are-expected)).

---

## 4. What to Prepare Before Starting

### 4.1 Phone and Accessories

- [ ] **Pixel phone** (this repository was only tested on a Pixel 8; probe other models first and do not apply thresholds directly)
- [ ] The original or a reliable data cable (one that transfers data, not just charges); connect directly to the computer's USB port and avoid poor-quality hubs where possible
- [ ] Enough battery: 50% or more is recommended for normal verification; if you will unlock, relock, or flash, keep it at least 30% and connected to power
- [ ] A Wi‑Fi connection with internet access (OTA and some setup steps need access to Google; you manage the network and proxy)
- [ ] A SIM card (**insert it after finishing Group B and before starting Group H**; you can run A, B, D, E, F, G, and I without a SIM)
- [ ] Optional accessories: charger, wireless charging pad, reverse wireless charging device, Bluetooth headset. **If you do not have them, truthfully record “not tested”; that is not a failure**
- [ ] A device that can take photos or record video (phone or camera) for the unboxing video and evidence

### 4.2 Computer and Tools

- [ ] A computer (Windows, macOS, or Linux); the repository's `.ps1` scripts need PowerShell on Windows
- [ ] **Android SDK Platform-Tools** downloaded from Google's official Android developer website (contains `adb` and `fastboot`). **The repository provides no binaries.** Extract them to a directory with an ASCII-only name and no spaces, and confirm the terminal can run `adb version` and `fastboot --version`
- [ ] Optional: Python 3 + Pillow (for the screen color analysis script) and `ffmpeg` (for video decoding and frame extraction). They are not required; see [scripts/README.en.md](../scripts/README.en.md) for details
- [ ] Windows drivers: the ones built into the system usually recognize the device. If Device Manager shows a problem, first check USB mode, cable, and authorization using [Troubleshooting T1–T2](troubleshooting.en.md), **do not start changing drivers at random**
- [ ] This repository (or give the whole directory to the Agent to read)

### 4.3 Mindset and Prerequisites

- **You do not need to sign in to a Google account**, and signing in or restoring a backup is not recommended: after signing in, a factory reset may trigger an FRP account lock; verification does not need it either.
- **Do not insert the SIM yet**, to avoid call or carrier state interfering with the read-only baseline.
- Know your **return window** (the real session this time was planned around 7 days): if there is a problem, preserve evidence first, then decide whether to keep or return the phone.
- Read [Privacy and Cleanup](privacy-and-cleanup.en.md) first: verification produces sensitive material, which stays local only by default.
- Do not expect to finish in “ten minutes.” See Section 6.

---

## 5. How to Run Your First Verification

### 5.1 Recommended Route

```text
A Unboxing and appearance (human, before powering on)
  → B Read-only identity and baseline (Agent + human authorization and checks)
  → [Optional C Unlock → Relock: only if you explicitly consent and understand data is wiped twice]
  → D Display → E Camera and video → F Charging and battery → G Sensors/Touch/Audio/Vibration/Fingerprint → H Calls/Mobile/Wi‑Fi/Bluetooth → I OTA
  → Summarize the stock-phase report
  → [HUMAN BREAKPOINT] Keep stock / Return or exchange / Explicitly consent to GrapheneOS
  → (Only if flashing was chosen) J GrapheneOS → Post-flash recheck of actual calls
  → K Cleanup and handover
```

**Minimum required**: A + B. It is the cheapest, least error-prone combination and the best at ruling out “not the advertised model” or an abnormal lock state; A is done by you, B by read-only commands.

**Recommended for a first verification**: **A, B, D, E, F, G, H, I** (non-destructive; C and J are not done by default). If time or accessories are limited, you can omit some groups, but the report must explain why they were not tested.

**Only with your explicit consent**:

- **C Unlock → Relock**: proves “this phone can both unlock and relock,” but **wipes data twice**. It is not required for verification and is not a prerequisite for J.
- **J Flash GrapheneOS**: an optional advanced operation, done only if you **separately and explicitly choose it** after seeing the stock-phase report; see Section 8 and [docs/grapheneos.md](grapheneos.en.md).

### 5.2 Each Group in One Sentence

| Group | What it covers | Led by | Recommended for a first check? | Details |
| --- | --- | --- | --- | --- |
| A Unboxing and appearance | Packaging, accessories, scratches on the body and screen, buttons, applying protector and case; record on video throughout | You | Required | [Group A](checklists.en.md#a-unboxing-and-appearance-before-first-boot) |
| B Read-only identity and baseline | Model and codename, serial number check, lock and boot chain, OS version, battery health, unlock eligibility | Agent + you check | Required | [Group B](checklists.en.md#b-read-only-identity-and-baseline) |
| C Unlock → Relock | fastboot unlock → verify → relock → verify; two data wipes | Agent directs + you press volume keys | No, requires separate explicit consent | [Group C](checklists.en.md#c-unlock-and-relock-optional-and-destructive) |
| D Display | Solid colors and grid for dead pixels or tint, 120 Hz smoothness, appearance at minimum brightness | You look + Agent prepares images | Recommended (PWM item can be skipped) | [Group D](checklists.en.md#d-display) |
| E Camera and video | Main, ultrawide, and front cameras, 10 cm close-up, 4K recording for ≥1 minute | You shoot + Agent inspects files | Recommended | [Group E](checklists.en.md#e-camera-and-video) |
| F Charging and battery | 30 minutes starting from 20%, wireless and reverse charging (only if accessories exist), static health | You plug in + Agent records readings | Recommended | [Group F](checklists.en.md#f-charging-and-battery) |
| G Sensors/Touch/Audio/Vibration/Fingerprint | Accelerometer, gyroscope, light, proximity, touch trace, both speakers, microphone, vibration, fingerprint | You try + Agent reads records | Recommended | [Group G](checklists.en.md#g-sensors-touch-audio-vibration-and-fingerprint) |
| H Calls/Mobile/Wi‑Fi/Bluetooth | SIM insertion, mobile data, **an actual call**, VoLTE, Wi‑Fi 2.4/5 GHz, Bluetooth | You insert SIM and call + Agent checks state | Recommended | [Group H](checklists.en.md#h-calls-mobile-data-wi-fi-and-bluetooth) |
| I OTA | Check for update → download and install → reboot → confirm up to date; you decide before installation | Agent observes + you tap buttons and authorize the network | Recommended (needs network and time) | [Group I](checklists.en.md#i-system-update-ota) |
| J GrapheneOS | Unlock → verify official package signature → official flash‑all → relock → usability checks | Only after the breakpoint if you separately and explicitly choose it; you press volume keys | **Not done by default** | [Group J](checklists.en.md#j-grapheneos-optional-advanced-separate-choice) · [Guide](grapheneos.en.md) |
| K Cleanup and handover | Delete test files, uninstall test apps, turn off debugging, restore settings, privacy review; factory reset is optional | Agent lists items + executes after your consent | Required final step | [Group K](checklists.en.md#k-cleanup-and-handover) |

### 5.3 First Walkthrough Using the Recommended Route

**Step 1: Ask clearly before starting.** The Agent should ask everything in one go: phone model, goal, which groups to run, whether there is a computer, cable, SIM, headset, or charging pad, the network situation, and what has already been tested and does not need retesting. You can simply say “Use the first-check recommendation: A, B, D, E, F, G, H, I, and skip C and J.”

**Step 2: Group A appearance (done by the person).** Start recording from the moment you open the shipping bag, check off the accessories, inspect the appearance, then apply the screen protector and case first. Tell the Agent “pass” or “problem,” and it records that in the report. The Agent cannot judge appearance for you from logs.

**Step 3: Group B read-only baseline (led by the Agent).** You enable Developer options and USB debugging and tap “Allow”; the Agent runs the read-only script (`scripts/collect_readonly.ps1`, usage in [scripts/README.en.md](../scripts/README.en.md); by default it outputs to `.pixel-verification-logs` under the current directory, and `-OutDir` can point to your local evidence directory), and with your consent may reboot to the bootloader to read unlock eligibility once. **This step is read-only and does not wipe data.** Key readings:

- Whether the model, codename, and SKU match the order (Pixel 8 / `shiba` / `GPJ41`);
- `ro.boot.flash.locked=1`, `verifiedbootstate=green`, `vbmeta.device_state=locked`;
- Battery health (`charge_full ÷ charge_full_design`) and cycle count;
- OS version, security patch, slot, and SELinux;
- Whether `fastboot flashing get_unlock_ability` is `1` (this is the decisive reading for unlock eligibility).

**Step 4: Groups D–I functional checks (you + Agent).** Work through the [Checklists](checklists.en.md) group by group. Before each group the Agent should tell you what you need to do, approximately how long it takes, how a pass is determined, and where the evidence goes. Record each item as soon as it is done; **do not tick everything at the end from memory**.

**Step 5: Stock-phase report.** Have the Agent summarize a table: the status of each item (observed / user confirmed / not tested / fail), the basis, evidence paths, and limitations. **Then it must stop.**

**Step 6: Human breakpoint.** The Agent gives you three options:

1. **Keep the stock system** and do not flash (you can continue with cleanup);
2. **Return or exchange the phone** (keep the unboxing video, report, and key evidence first);
3. **Flash GrapheneOS after explicitly understanding the risks** (this unlocks and wipes data, and requires another confirmation).

**J is not the default next step**: even if A–I all pass, and even if you initially said you “want a full verification” or “want to test unlocking,” at this breakpoint you must separately and explicitly choose “flash.” If you do not choose it, stop; if you do, another confirmation to wipe data is still required. See Section 8.

**Step 7: K Cleanup.** Handle test apps, images, call logs, temporary settings, debugging authorizations, and proxy settings item by item; whether to factory reset is your decision (see [Privacy and Cleanup](privacy-and-cleanup.en.md)).

---

## 6. How Long to Wait: Normal Behavior and Reference Times

Verification is not something that finishes with one tap. Below are timings actually measured this time; **they are references only, not promises**.

| Scenario | Measured or observed this time | What you should know |
| --- | --- | --- |
| Complete stock phase | From the first read-only collection to OTA completion, spanning about 6.5 hours (including breaks and decision time for the person) | Do not schedule only a few minutes; doing it in several sessions is normal |
| OTA download + installation | 3.18 GB, **22 minutes 49 seconds** (2.4 GHz Wi‑Fi, about 2.3 MB/s) | Slower networks take longer; do not repeatedly switch networks or interrupt it |
| Reboot after OTA until boot completes | About **1 minute 25 seconds** | It is normal for adb not to see the device during this time |
| First boot after unlock/relock and the setup wizard after wiping | Several minutes | You need to complete the wizard, re-enable Developer options and USB debugging; adb authorization disappears |
| During a reboot or while in the bootloader | `adb devices` is empty | In the bootloader, use `fastboot devices`; empty adb during a reboot is normal |
| Official GrapheneOS `flash-all` | About **158.9 seconds** | Never unplug the cable or cut power during this time; you must press the volume keys to confirm unlock and relock |
| GrapheneOS reboot or update | Boot in about 65 seconds; the version may update automatically during a reboot | Actual calls still need to be retested after flashing |

**What the Agent should do**: before a long operation, first tell you approximately how long it will take and what behavior is normal, then wait with low-frequency polling (such as `scripts/wait_for_boot.ps1` or a background job) instead of polling every second, repeatedly taking screenshots, or flooding the chat. See [Agent Waiting and Token Saving Guide](agent-wait-and-token.en.md).

**What you can do**: you do not need to stare at it while waiting; however, during OTA installation or reboot, flashing, and first boot, try to leave the phone connected to power, do not unplug the cable, and do not press keys at random.

---

## 7. When You Must Stop and Ask for Help

If any of the following happens, stop first and do not keep “trying to see”:

- **A warning or confirmation page appears on the phone**: volume-key selections during unlock, relock, or flashing must be confirmed by you in person; if you do not understand it, photograph it and send it to the Agent or ask first.
- **The phone asks for a PIN, password, Google account, or verification code**: do not guess, and do not send passwords to the chat or write them in logs.
- **`get_unlock_ability` is not `1`** (for example `0`, empty, or unreadable): do not unlock; report and ask first.
- **The state after relocking does not match expectations**: relocked stock should be `locked=1` / `green` / `locked`; if it becomes orange/red or the phone cannot boot, **stop immediately and do not repeatedly lock/unlock/flash**; record the screen and command output, then ask for help.
- **The phone cannot boot, reboots repeatedly, or is stuck on the warning page**: stop later steps, preserve the scene, and ask first.
- **A call stays in DIALING and never connects**: do not keep redialing and do not immediately declare “the hardware is broken”; check SIM, VoLTE, and configuration using [Troubleshooting T10](troubleshooting.en.md#t10-signal-and-data-work-and-even-in_service-shows-but-dialing-stays-in-dialing-including-after-grapheneos).
- **OTA makes no progress for a long time, a “metered Wi‑Fi” dialog pops up, or a system update needs to be installed**: you decide whether to continue, switch networks, or postpone; the Agent should not tap “Continue” or install on its own.
- **Anything involving wiping data or changing state**: unlocking, relocking, flashing, factory reset, or uninstalling an app that may affect calls — all require an explanation first and your explicit consent first.
- **Sensitive information appears in evidence** (phone numbers, IMEI, faces, Wi‑Fi/IP, notifications, accounts): pause sharing first and handle it according to [Privacy and Cleanup](privacy-and-cleanup.en.md).
- **You want to stop, time is short, or you decide to return the phone**: you can stop at any time; just write the completed items, untested items, evidence, and next steps into the report.

---

## 8. About GrapheneOS: A Separate Decision Not the Next Verification Step

**Mandatory human breakpoint**: after the stock verification (A, B, and any C–I you chose) ends and the report is issued, the Agent **must stop** and ask you to choose among the following three options:

1. **Keep the stock system** (do not flash; finish or continue cleanup);
2. **Return or exchange the phone**;
3. **Flash GrapheneOS after explicit informed consent**.

Rules:

- **J is never the default next step**; A–I passing, or your initial statement that you “want a full verification / want to test unlock capability,” never automatically authorizes unlocking, downloading, or flashing.
- Even if you choose option 3, before flashing you must **confirm again** that you have a backup and consent to data being wiped; confirmations on the phone with the volume keys during unlock and relock must be pressed by you in person.
- Flashing GrapheneOS **wipes data and removes installed apps and configuration**; after flashing, calls may temporarily fail (observed this time) and need reconfiguration plus **actual dialing to verify**.
- The expected state after flashing and relocking is `locked=1` / **`yellow`** / `locked` (GrapheneOS uses a custom AVB public key), **not the green of stock**. Yellow is not a fault, and you should not perform extra operations just to “make it green.”
- For the complete process, risks, official signature verification, and post-flash VoLTE experience, see [docs/grapheneos.md](grapheneos.en.md). This guide does not replace it.

If you do not want to flash: that is completely normal. Keeping the stock system and doing the final cleanup is a complete and reasonable route.

---

## 9. How to Write the Report and Evidence

- Record items one by one with the [Checklists](checklists.en.md); for the report skeleton see [templates/report.en.md](../templates/report.en.md), and progress can be recorded in `verification/state.json` (copied from [templates/state.json](../templates/state.json)).
- Each entry should at least state: **item, status (observed / user confirmed / not tested / fail), date and time, what you saw, where the evidence is, and who confirmed it**.
- Example (placeholders; do not put real personal data into a public repository):

  `B2 Lock state｜✅ Observed｜<date time>｜flash.locked=1 / verifiedbootstate=green / vbmeta.device_state=locked｜verification/logs/<readonly report filename>`

- **Raw evidence stays local only**: raw screenshots, logs, sample photos, and recordings in `verification/logs/` may contain serial numbers, IMEI, phone numbers, Wi‑Fi names, and faces. Put only redacted summaries in public repositories and chats.
- Conclusions must stay within what the evidence supports: for example, “found no evidence contradicting the claim that this is a genuine phone” does not equal “proven brand-new and factory sealed”; “an update was found” does not equal “it was installed successfully.”
- Untested or skipped items must be **listed prominently** in the report, not hidden.

---

## 10. Glossary

| Term | In plain language |
| --- | --- |
| `adb` | The official command-line tool for communication between a computer and an Android phone. Read-only collection relies on it |
| `fastboot` | The official computer-side tool for querying or flashing the phone when it is in bootloader mode |
| Bootloader / Unlocking | The lowest-level boot lock on the phone. Unlocking allows non-stock systems to be flashed, but wipes data and shows an orange warning |
| Relocking / `flashing lock` | Locking the bootloader again. It wipes data again; stock should return to green after relocking, while GrapheneOS is yellow |
| Verified boot (`verifiedbootstate`) | Boot-chain verification state: stock locked is `green`; unlocked is `orange`; locked GrapheneOS is `yellow`; `red` means verification failure or an abnormality |
| `locked=1` / `unlocked: no` | Readings for locked; `0` / `yes` means unlocked |
| OTA | System update: check for update → download → install → reboot to take effect |
| VoLTE | Making calls over the 4G/5G network. Availability depends on the carrier, SIM, and system configuration |
| `IN_SERVICE` | Successfully registered on the network. **It only means registration succeeded, not that calls can connect**; you must actually dial and see the call connect and the timer run |
| `DIALING` / `ACTIVE` | Dialing (not yet connected) / connected. Only ACTIVE plus a running timer counts as an actual successful call |
| Factory reset | Clears accounts, apps, and data on the phone to return it to its initial state. Requires your consent before wiping data |
| GrapheneOS | A third-party Android system focused on privacy. Optional, advanced, wipes data; not a default verification step |

---

## 11. Frequently Asked Questions

**Q: I only want to confirm “is it genuine / has it been opened before?” What is the minimum?**
Do A + B: inspect the appearance and packaging once, then check the read-only identity, lock state, boot chain, and battery health. Whether to cross-check the IMEI is your decision. But A+B cannot prove that the display, camera, charging, and calls all work normally.

**Q: Do I have to unlock?**
No. Group B's read-only queries show the current lock state; Group C is an additional real-world test that “it can unlock and can relock,” and wipes data twice. Skip it if you do not need it; it does not affect running D–I.

**Q: What if I have no SIM, headset, or wireless charging pad?**
Record the corresponding items as “not tested,” not as failures. Do not buy or borrow things just to complete the checklist. Do only what you can.

**Q: An update is available. Do I have to install it?**
No. Checking for updates is read-only; downloading and installing changes the OS version and is your decision. Before installing, save screenshots of the current version and patch; after installing, recheck the lock state and actual functions.

**Q: Can the report include serial numbers, IMEI, or phone numbers?**
Do not write them in full in public material. When cross-checking is needed, record only “match / does not match” and the source, or keep only the last 4 digits; raw screenshots stay local only. See [Privacy and Cleanup](privacy-and-cleanup.en.md).

**Q: The Agent says “wait a while,” but adb cannot see the phone. Is it broken?**
It is normal not to see the phone during a reboot, while in the bootloader, or during the setup wizard after a wipe. First see [Troubleshooting T3](troubleshooting.en.md#t3-adb-devices-is-empty-after-reboot-bootloader-or-data-wipe), and do not unplug the cable or try things at random.

**Q: What should I read next?**
For step-by-step execution see the [Checklists](checklists.en.md); when you hit an error see the [Troubleshooting Guide](troubleshooting.en.md); before sharing, handing over, or cleaning up see [Privacy and Cleanup](privacy-and-cleanup.en.md); if you want the advanced flashing path see the [GrapheneOS Guide](grapheneos.en.md).
