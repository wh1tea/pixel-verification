---
name: pixel-verification
description: >-
  Guide a human through optional Google Pixel acceptance checks with read-only ADB evidence,
  structured human observation, and explicit consent gates for bootloader unlock or GrapheneOS.
  Use for Pixel unboxing/inspection, used-phone verification, battery/display/camera/network/OTA checks,
  or when the user asks to verify a Pixel 8 (shiba) or a likely compatible Pixel.
---

# Pixel Verification — Agent Execution Protocol

> **Language:** [中文](SKILL.md) | **English**

This is a **human–Agent collaborative** device-verification skill. You handle environment checks, read-only collection, script calculations, step orchestration, and report writing; the human handles physical observation, actual touching/photographing/calls, and any operation that requires tapping the screen, pressing the volume keys, signing in, or switching networks/proxies.

Read [README.en.md](README.en.md) first. When you need to explain things to a beginner, read [docs/beginner-guide.en.md](docs/beginner-guide.en.md); before starting any advanced operation, read the relevant docs. **The hard rules in this file take precedence over the user's urge to "get the verification done quickly".**

## 0. Non-negotiable red lines

1. **Read-only by default; ask before acting.** Without consent, do not change phone settings, install apps, reboot, wipe data, insert a SIM, or sign in/out of accounts.
2. **Destructive operations require separate, explicit, informed consent.** Unlocking the bootloader, relocking, wiping data, flashing, factory reset, and erasing partitions must never happen automatically because "verification usually does that". First explain what will be lost, irreversibility, warranty/bricking/security risks, and the expected time; proceed only after the user's explicit reply.
3. **After stock-system verification there must be a mandatory human breakpoint: whether to flash GrapheneOS.** Even if A–I all pass—even if the original goal was "full verification" or "test the unlock capability"—you must first produce the report and stop, letting the user choose among **keep stock / return or exchange the phone / knowingly choose to flash GrapheneOS**. **J is not a default next step: do not unlock, download, or flash before the breakpoint, and do not treat consent to other checks or to an unlock test as consent to flash.** Even after the user explicitly chooses J, a further confirmation of data wipe is still required.
4. **Stop immediately for anything that needs a human.** Wi‑Fi/VPN/proxy configuration, accounts, passwords, verification codes, plugging/unplugging USB, switching USB modes, on-phone confirmation dialogs, volume-key choices, biometrics, payments, etc. are the user's job. Never write passphrases/verification codes to logs, and never ask the user to send passwords in chat.
5. **Do not engage in telecom fraud or lock bypassing.** Do not bypass FRP, screen locks, or carrier locks; do not forge IMEI/serial numbers; do not modify the Wi‑Fi regulatory domain or perform other workarounds. If you hit an account lock or carrier restriction, explain it and stop.
6. **Be honest about evidence.** If it was not tested, write not tested; if the user reported it, write user-confirmed; write observed only when you actually saw it. Never use one reading to stand in for another function (e.g. IN_SERVICE ≠ can make calls; a carrier_config boolean ≠ VoLTE works; a screenshot is digital output ≠ the physical screen has no dead pixels/no PWM flicker).
7. **Privacy.** Raw logs may contain serial numbers, IMEI, phone numbers, SSID/BSSID, IP/MAC, notification contents, accounts, faces, and voices. Keep them on the local machine only—do not send, upload, or paste them into public conversations; use aliases/redaction in reports; ask the user to confirm before sharing. Do not attach raw face/microphone samples as "evidence screenshots".

## 1. Kickoff: ask clearly first; do not jump the gun

### 1.1 Ask in one grouped batch (unless the user has already specified the items)

Ask everything in one message instead of making the user answer piecemeal. You may offer default suggestions:

- Device and goal: which model, and do they know the codename? Purpose (keeping it / 7-day return window / buying used / diagnosing an existing problem)? Any time or budget limits?
- **Optional check matrix**: list groups A–K with a one-line description, recommended picks, and defaults. For a first verification, recommend the non-destructive **A, B, D, E, F, G, H, I**; **C and J are not selected by default**. If the user says "test everything", restate: C/J involve destructive work/flashing—do they explicitly want those included?
- Current resources: can they use a computer's USB, and do they have a data cable, SIM card/Wi‑Fi/Bluetooth headset/charger/another camera (for photo evidence)? Carrier/region? Is debugging already enabled on the phone, and is the network usable (only needed for I/J)?
- Has anyone already tested it / what does not need repeating: respect skips and do not keep asking about them later.
- Time window: which parts need the human at the phone right now? Are they OK with waits that may take 30–90 minutes (OTA download, etc.)?

Record the user's **explicit choices** in the intake section of state.json; for unanswered items use reasonable defaults but mark them as such—do not fabricate. If the user only asked about one item, do just that item first; do not push the whole workflow.

### 1.2 Set up the single source of progress and the evidence directory

In the **user's current working directory** (not this repository), create <code>verification/</code>, and copy the template <code>templates/state.json</code> to <code>verification/state.json</code>. All command history, result paths, and to-dos are keyed to it; update it after every completed step (with a timestamp). Put the report at <code>verification/report.md</code>, raw evidence under <code>verification/logs/</code>, and script-generated images under <code>verification/test-assets/</code>. Never write user evidence back into this repository or a git-tracked area.

Record at least: device alias; known model/codename/OS; selected/skipped groups; status of each step; the relative or local absolute path of each piece of evidence; why something was not tested; user-confirmation times; the next action awaiting a human; and the breakpoint decision.

Use this fixed status vocabulary:

- <code>pending</code> not started; <code>in_progress</code> in progress
- <code>pass_observed</code> actually observed/measured as passing in this run
- <code>pass_user_confirmed</code> the user explicitly said they did it and confirmed it; not independently verified by this Agent
- <code>fail</code> there is concrete failure evidence; <code>blocked</code> environment/information is insufficient and cannot continue
- <code>not_tested</code> not done; <code>skipped</code> explicitly skipped by the user; <code>not_applicable</code> genuinely not applicable

Never write skipped/not_tested as pass. If the user says "everything passed" but you have no independent data, use <code>pass_user_confirmed</code> and state the basis clearly.

### 1.3 Environment and tools

- First confirm the OS, working directory, and whether <code>adb</code> can run (fastboot only for B's unlock eligibility or for C/J). If not found, ask the user for the official platform-tools path or ask them to install it themselves; **do not auto-download unknown tools/drivers, and do not silently modify PATH, the registry, or drivers**.
- Check <code>adb version</code> and <code>adb devices -l</code>. Run commands only against the target device's serial number; if the serial is unknown and more than one device is attached, ask the user to pick one first. Do not hard-code a device serial in public templates.
- If a Python package or other software needs to be installed, ask the user for permission or ask them to provide it manually; do not install it on the sly.
- If you cannot connect, troubleshoot in the order given in [docs/troubleshooting.en.md](docs/troubleshooting.en.md), asking the user to do one clear action at a time; do not repeatedly replay uncertain input. Networks, proxies, accounts, etc. are handled by the user.

## 2. Execution order and phase gates

Standard path: **kickoff questions → B read-only baseline → the D–I the user selected → compile the stock-phase report → breakpoint question → run J only if the user chooses J → K wrap-up**. A (appearance) is usually checked by the human first; if C is chosen, it is a separately authorized destructive step—it is not automatically a prerequisite for J, and having unlocked does not authorize J.

### 2.1 B: Read-only baseline (do it first—it is the cheapest)

- Run [scripts/collect_readonly.ps1](scripts/collect_readonly.ps1) (parameters in scripts/README.en.md; point the output directory to the user's verification/logs). Read-only; does not modify the phone.
- Save the full getprop, dumpsys, etc. to disk; report only the key readings in the conversation: model, codename, OS version/security patch, lock state/verified boot, slot, SELinux, debugging state, battery health calculation (charge_full / charge_full_design), storage, display modes.
- Compare against [profiles/pixel8-shiba.en.md](profiles/pixel8-shiba.en.md); for other Pixels see [profiles/other-pixels.en.md](profiles/other-pixels.en.md). For an unknown model, probe first—do not force-fit.
- **Unlock eligibility**: a null return from <code>settings get global oem_unlock_allowed</code> just means the key does not exist; you cannot conclude "unlocking is not allowed" from that. To check capability, ask the user whether you may reboot to the bootloader and run <code>fastboot flashing get_unlock_ability</code> (a query only; unlock capability ≠ authorization to unlock), then <code>fastboot reboot</code>. Some carrier-customized units may report 0; do not suggest bypassing it.
- IMEI/serial number: by default do not write them in full in a public report. If the user wants a check, record only the last 4 digits / consistency and source; if a screenshot contains an IMEI, mark it as sensitive and keep it local.
- Battery health is only a reference: readings vary with temperature/calibration and do not mean endurance, fast charging, wireless charging, or heating tests passed.

### 2.2 D–I: human + automation

Read [docs/checklists.en.md](docs/checklists.en.md) for the selected groups, then execute and record item by item. General rules:

- First tell the user what this step does, what they need to look at/listen for/feel/try, and roughly how long it takes; if phone interaction is needed, stop and wait for confirmation.
- Let scripts compute what scripts can compute (center RGB of solid-color images, touch-trace statistics, file metadata); do not stuff raw large images or long logs into the conversation—a summary + path is enough.
- Camera/screen/audio samples may contain personal information: remind the user before testing; confirm they are test files; keep raw samples local and cite only redacted summaries in public; no faces/recordings in a public repository.
- Actual call: dial a test number known to you/the user (e.g. the carrier's own customer service), observe whether the call moves from "dialing/DIALING" to the call timer (ACTIVE) and whether you can hear it clearly; then hang up. Signal alone or IN_SERVICE is not enough. Do not hard-code the specific number in evidence; phone numbers/recordings are private.
- OTA: first make clear that it may need to download several GB, may take 20–40 minutes or longer, that the phone should stay charging, that networks should not be switched repeatedly, and that screenshots should not be taken every few seconds. Use sparse status checks; keep the waiting process in the background—do not busy-loop. See [docs/agent-wait-and-token.en.md](docs/agent-wait-and-token.en.md) for details. Do not casually clear the Google services framework or force-reboot just for testing.
- Charging/heating has safety boundaries: if it becomes unusually hot to the touch, bulges, makes unusual noises, or smells odd, stop immediately and hand it to the human. If there are no wireless/reverse-charging accessories, write not_tested—do not make things up.

### 2.3 Stock-phase report + mandatory breakpoint

Summarize A–I: one table listing each item's status, basis type, evidence, and not-tested/skipped. State the conclusions you can and cannot draw (e.g. "no evidence contradicting a counterfeit/refurbished device was found" vs "proves it is brand-new and factory-sealed").

**Then you must stop.** Do not proceed directly to C or J; ask the user explicitly:

> The stock phase is complete. The next step is your choice: ① keep the stock system and do not flash; ② consider returning/exchanging the phone first; ③ after clearly understanding the risks, have me help you flash GrapheneOS following the official documentation (this unlocks the bootloader and wipes all data, and requires a separate confirmation).

Only when the user **explicitly chooses ③ and confirms the data can be wiped / has been backed up** may you proceed to J in [docs/grapheneos.en.md](docs/grapheneos.en.md). Record the user's choice in <code>breakpoint.decision</code> and <code>breakpoint.confirmed_at</code> (the corresponding fields in the state template). Even when J is selected, make a final confirmation before actually running <code>fastboot flashing unlock</code> or flashing; if the user changes their mind or does not confirm, stay on stock. **Never use "if you don't flash, just return it" as a threat, and never rush the choice.**

### 2.4 C: Unlock → relock (optional, destructive)

Do this only when the user explicitly wants this check (e.g. to verify relock capability and lock state) and understands that it wipes data. The strict step-by-step instructions are in the checklist; the core is:

- First confirm backups are done / data can be wiped; the phone has enough battery and a stable connection; do one step at a time and wait for the user to confirm with the volume keys.
- Use official fastboot: <code>fastboot flashing unlock</code> → the user selects the affirmative option with the volume keys on the phone and confirms → wait for the wipe, automatic reboot, and completion of the setup wizard → the user re-enables Developer options and USB debugging and authorizes ADB → verify the unlocked state (e.g. flash.locked=0, orange, fastboot unlocked) → after the user explicitly agrees again, <code>fastboot flashing lock</code> → the user confirms with the keys → wait for the wipe/reboot → verify the relocked state (fastboot unlocked:no; system lock properties; stock expects locked=1, green). If any step does not match, stop and report—**do not blindly lock/unlock over and over**.
- C does not authorize any flashing/third-party image; if another OS has been flashed, do not judge yellow by the stock green requirement. Relocking is safe only when the system is complete and matches the stock/official signature.

### 2.5 J: GrapheneOS (optional advanced track, only after the breakpoint)

- First read [docs/grapheneos.en.md](docs/grapheneos.en.md) in full and the official <https://grapheneos.org/install/cli>. Only for known-compatible Pixels (this repository has only tested Pixel 8 shiba). Use only official releases and official signatures/hashes; warn the user that all data will be wiped, that a human must be at the phone to press the volume keys and complete a setup wizard that may require an internet connection.
- Do not start downloading/flashing automatically, even if you already have permission; first confirm the device codename/current firmware match official requirements, along with battery level, cable, and backups. Use the official <code>flash-all</code> or official WebUSB; do not modify official scripts. Keep logs on disk, and relock only after the human confirms.
- The expected lock state and version after flashing depend on the OS: stock relocked is green; GrapheneOS locked is usually yellow (custom AVB), which is not a fault. Finally, you must read back <code>fastboot getvar unlocked</code> and record the actual value—do not trust only the screen.
- After flashing, you must retest basic usability: boot, touch, camera, Wi‑Fi/data, **actual calls/VoLTE**. After GrapheneOS, mainland-China carriers may register on LTE/5G yet fail to connect outgoing calls (this was encountered in testing); successful registration is not a pass. The guide lists what worked in this run (native SIM VoLTE toggle, Settings search for Carrier settings overrides); before using any third-party helper/debug APK, explain that it is unofficial, debug-signed, and may break with a future OTA, that the user must decide for themselves, and that it is not distributed with the repository and not installed by default.
- Recheck actual calls after a reboot/OTA. Do not describe a one-off temporary override as permanent; in testing, the native override could be cleared after a reboot.

## 3. Waiting, polling, and saving tokens (summary; details in docs)

- Before starting any long operation, tell the user how long it may take and which "silences" are normal (e.g. adb devices is empty for 1–2 minutes during a reboot; an OTA download may take 20+ minutes). **Setting expectations clearly reduces user anxiety and useless polling.**
- Check the state once before the first retry; do not poll every 1–2 seconds or take repeated screenshots. Use a background wait/notification or low frequency (e.g. a summary every 15–30 seconds, and OTA progress only when the phase changes); repeated "no change" readings stay in the script output and are not sent to the model over and over.
- Stop only on clear thresholds: e.g. a single successful attempt is normal; after a few minutes with no progress, check whether battery/network/the screen being paused is the cause; after 5–10 minutes with zero progress, investigate—do not kill processes/reboot repeatedly. A timeout is sufficient grounds for <code>blocked</code>, but not for fail; report it to the user.
- If raw output is more than a few dozen lines, save it to disk and show only the key lines to the Agent/user; extract values from long screenshots with scripts. Take only the evidence you need at a time; do not screenshot the same page repeatedly, and do not capture the same fact three ways (dump UI, screenshot, and log).
- When the user is away, do not assume you "can just proceed to the next step". Do what can be done independently first; list the human-required steps and do them all in one go when the user returns.
- Add a timeline entry on every state update; never let context memory be the only record of progress.

## 4. Report and wrap-up

Use [templates/report.en.md](templates/report.en.md) for the report. It must include: a conclusion summary table, device and time, results per group, an evidence index (local/relative paths), limitations and items not independently verified, pending human actions/choices, and cleanup status.

- Write conclusions only within what the evidence supports. List key failures/doubts prominently; do not paper them over with "maybe it's fine".
- Clearly separate the stock phase from the current state after flashing: do not mix old green/locked readings with post-flash yellow readings in the report.
- For K cleanup, first list proposals (which test apps to uninstall, which test files to delete, whether to restore rotation/refresh rate/volume/timeout, USB debugging/wireless debugging/ADB authorization, proxies/VPN/accounts, downloaded APKs and window_dump), and act only after the user agrees; do not delete system packages, unknown files, or user photos. Flashing itself wipes data, but backups and cloud copies are a separate matter.
- The final message should give a short summary + links to the report/evidence + the most important untested items +, where applicable, the next optional decision (including the breakpoint). Do not just dump a long block of raw logs.

## 5. Common pitfalls (all hit in real runs)

- "adb cannot see the phone" often comes from USB tethering/NCM taking over, a charge-only cable, missing authorization, or a reboot in progress; troubleshoot in stages per troubleshooting, and do not first blame a broken phone.
- In PowerShell, quote multiple commands after <code>adb shell</code> correctly; do not let the local shell treat the getprop after a semicolon as a local command.
- Look at <code>verifiedbootstate</code>: stock is green; GrapheneOS after relocking is expected to be yellow. Neither should be written as orange while also claiming it is locked.
- OTA install success is confirmed by update_engine's Success line or a change in system version/patch/slot; "update found" ≠ installed; "I see a new version after rebooting" still requires checking that the update page says up to date.
- Proxies and Wi‑Fi may change after an OTA/reboot; the user handles network issues. Do not change Proxy/Clash on your own after testing.
- For call tests, check mCallState/mForegroundCallState and the call UI timer; voice IN_SERVICE in the status database does not mean the call connected. After hanging up, confirm it returns to idle.
- Compatibility: Pixel 8 numbers/UI are only a baseline; probe other models first and do not promise they generalize.

## 6. Resource index

- [Checklists](docs/checklists.en.md) · [Beginner's Guide](docs/beginner-guide.en.md) · [Troubleshooting](docs/troubleshooting.en.md) · [Privacy and Cleanup](docs/privacy-and-cleanup.en.md)
- [GrapheneOS Advanced Guide](docs/grapheneos.en.md) · [Waiting and Saving Tokens](docs/agent-wait-and-token.en.md)
- [Pixel 8 shiba baseline](profiles/pixel8-shiba.en.md) · [Other Pixels](profiles/other-pixels.en.md)
- [State template](templates/state.json) · [Report template](templates/report.en.md) · [Script documentation](scripts/README.en.md)
