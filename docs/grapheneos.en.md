# GrapheneOS Optional Advanced Guide (Pixel 8 / shiba)

> **Language:** [中文](grapheneos.md) | **English**

> **Optional advanced track: this is not the next step in the verification flow, and it is not a one-click flashing tutorial.** After showing the user the stock verification report, you must first stop at the [Section 0 breakpoint](#0-the-breakpoint-flashing-grapheneos-is-a-separate-explicit-user-decision).
> Applies to: **Pixel 8 (codename `shiba`) only**; the device in this observed run was a Pixel 8, 8 GB + 128 GB, international version GPJ41. For other Pixel models, check GrapheneOS's official supported-device list first and reconfirm; do not treat this document as a general flashing tutorial.
> Basis: GrapheneOS official installation documentation (consulted 2026-12-17) plus **one observed run** on a single Pixel 8 in this repository. Official documentation changes; where there is a conflict, follow the official documentation. Every version, value, UI label, and carrier observation here describes only that one run; it is **not a guarantee**.

## 0. The Breakpoint: Flashing GrapheneOS Is a Separate, Explicit User Decision

This is a hard rule; see also [SKILL.md](../SKILL.en.md) and [Beginner Guide Section 8](beginner-guide.en.md#8-about-grapheneos-a-separate-decision-not-the-next-verification-step).

**When:** after stock verification (A appearance, B read-only baseline, and any C–I items the user chose) is complete and the stock report has been summarized and **shown to the user**, you must pause.

**The user chooses one of three options**:

1. **Keep stock (do not flash)**: This is a complete, reasonable path. Record J as `skipped` and move to wrap-up/delivery; do not try to persuade the user again or add it automatically.
2. **Return or exchange the phone**: Keep the stock, locked state; do not unlock, wipe, or flash; follow the purchase channel's process.
3. **Flash GrapheneOS after explicit informed consent**: Only then may you proceed to J. Even if this option is chosen, before actually unlocking/wiping you must **confirm again** that the user has backed up and agrees to wipe the data; the user personally presses the volume keys on the phone to confirm.

**What you must not do**:

- **J is not the default next step.** Do not automatically enter J or pre-download/unlock/flash merely because A–I are all green, the stock phase found no hardware issue, or the user said "comprehensive check / test unlocking capability". Even if the user said at intake that they "want to flash", pass this breakpoint again after the stock report; the user must choose separately and explicitly.
- Silence, no reply, asking only about price or duration, or "let me see first" all do not count as consent; there is no "continue automatically after timeout" at this breakpoint.
- Do not unlock or pre-download before the breakpoint; do not use wording such as "next we'll flash" that presents flashing as an inevitable step.
- Do not pressure the user with "if you do not flash, just return it", and do not repeatedly nag them to choose.

**Record in `verification/state.json`** (see [templates/state.json](../templates/state.json) for the fields):

- While waiting for a choice: `breakpoint.name="grapheneos_decision"`, `breakpoint.status="pending"`, `breakpoint.prompted_at` set to when the report was shown; `decision` is `null`, `backup_and_wipe_confirmed` is `false`; `next_human_action` lists the three choices; keep `checks.J` as `pending`, and **do not** write `in_progress`.
- If the user chooses ①: set `decision` to "keep stock (do not flash)", set `checks.J.status="skipped"`, and then proceed to K. If they choose ②: record "return/exchange"; likewise do not enter J.
- If the user chooses ③: first record this separate, explicit choice (`decision`), and set `backup_and_wipe_confirmed` to `true` only when the user **confirms again that they have backed up and agree to wiping**; put the time of the second confirmation in `confirmed_at`, or keep a record of both confirmations separately in `destructive_consents`. Only then may `checks.J` move from `pending` to `in_progress`.
- If the user changes their mind, or backup has not been confirmed: stop and stay on stock; do not get ahead of them.

**Ready-to-adapt question template** (show the user the report link/summary first):

```text
The stock verification phase is complete; the report is at <report location> (summary above). You decide whether to flash GrapheneOS next; it is not a default step:
① Keep stock, do not flash, and continue wrap-up/delivery;
② Return or exchange: keep stock, stay locked and unwiped; follow the purchase channel's process;
③ After understanding the risks, flash GrapheneOS with assistance following the official documentation.

If you choose ③, please note: unlocking wipes all user data, and relocking wipes it again; you must personally confirm with the volume keys and complete the initial setup wizard, which may require network access;
use only official release packages and official steps. Rollback and warranty are not guaranteed.

Please tell me which option you choose. If you choose ③, please also confirm: have you backed up, and do you agree to wiping the data? Do not start yet.
```

## 1. Scope, Risks, and Preparation

| Item | Requirement / Notes |
| --- | --- |
| Device | Measured baseline is for **Pixel 8 / `shiba` only**: model `GPJ41`, 8 GB + 128 GB. First confirm the codename/model read-only; never flash another model's image. For other Pixel models, follow only GrapheneOS's official supported-device list and official steps; they were not tested in this repository. |
| Official starting points | Read the [GrapheneOS official CLI installation guide](https://grapheneos.org/install/cli) first; release page [grapheneos.org/releases](https://grapheneos.org/releases), signing material [grapheneos.org/allowed_signers](https://grapheneos.org/allowed_signers). This guide does not replace official steps. |
| Prerequisites | The [Section 0 breakpoint](#0-the-breakpoint-flashing-grapheneos-is-a-separate-explicit-user-decision) has been passed, and backup/data-wipe confirmation has been completed; the phone has enough charge, the computer has a stable direct USB connection, the network works, and the user is next to the phone. |
| What will be lost | Unlocking wipes all user data; relocking **wipes it again**. Apps, settings, accounts, old VoLTE configuration, and helper apps will all be gone. Back up photos, chats, authenticator/2FA, work profiles, etc. beforehand. Warranty/return options may be affected; judge the risk for yourself. |
| Warnings / risks | While unlocked the state is `orange` (no longer the stock secure state); after flashing, relocking may show a yellow boot notice; an error during the process may leave the phone unable to boot. "It will definitely succeed" or "painless rollback" cannot be guaranteed. |
| Do not touch | Carrier locks, FRP, account locks, devices that are not yours, or requests to bypass restrictions: **stop**; do not suggest bypassing them. |
| Time and waiting | From unlocking through completing the stock setup wizard until flashing can start took roughly a dozen-plus minutes in this run (including user actions); the official `flash-all` measured 158.9 seconds; after relocking, first boot also takes waiting. Actual time depends on the user's pace, USB, and machine; see the [waiting protocol](agent-wait-and-token.en.md). |

**Checklist before starting**:

- The user has made a backup and confirmed again that the phone may be wiped; even a spoken "yes" must be recorded in `breakpoint.backup_and_wipe_confirmed` together with a timestamp.
- Obtain reasonably recent `adb`/`fastboot` from Google's official Android developer site (official CLI requires fastboot ≥ 35.0.1; this run used 37.0.3). Do not use tools or drivers of unknown origin.
- Prepare the original USB data cable, stable power, and network; close phone-assistant/flashing tools that may grab the device; connect only this one target phone.
- First read the official guide's steps for the day; do not act from older version numbers, older UI, or hashes in this document.

## 2. Official Release Packages and Signature Verification (Use Only Official Packages)

Follow the official CLI sections **Obtaining factory images** and **Flashing factory images**. Core principle: **download only the official release zip from grapheneos.org and verify the official signature chain; do not use cloud-drive reuploads, third-party mirrors, self-built packages, or packages for other models.**

### 2.1 Official packages from this run (examples only)

- On that day the official releases page listed Pixel 8 (`shiba`) Stable as **2026121000**; file `shiba-install-2026121000.zip`, 2,229,752,390 bytes.
- Download URL: `https://releases.grapheneos.org/shiba-install-2026121000.zip`; the `.zip.sig` beside it is a separate signature. **Version numbers change: recheck the official releases page on the day you act; do not rely on a stale snapshot.**
- Measured SHA-256: `ff5263a58ece53a60a08140115faa0cd3e1ad4a3fbcaadcfdf0a68ada8e5b7ee`. A hash is only an additional integrity check; **it cannot replace signature verification**.
- After `tar` extraction there were 35 files, about 4.7 GB; `flash-all.bat` remained exactly as shipped and was not modified.

### 2.2 How official signature verification works (overview)

1. Follow the official CLI's **Obtaining factory images** section: obtain the official `allowed_signers` and its separate signature `allowed_signers.ed25519.sig`, and check `allowed_signers` against the old Ed25519 public key given on the official page. The trust anchor must come from official channels.
2. Download both the official `shiba-install-<version>.zip` and its `.zip.sig`.
3. Use the `ssh-keygen -Y verify` command given in the official documentation to verify the zip's `factory images` signature (identity `contact@grapheneos.org`). The official page gives separate Linux/macOS/Windows forms; Windows PowerShell does not understand Unix `<` redirection, so copy the official form for the platform you are on rather than forcing a Linux command into PowerShell.
4. Verify first, then extract, then flash. **If signature verification fails, the filename/version is wrong, or the source is suspicious: stop; do not flash.**

Observed in this run:

- Verifying the separate signature of `allowed_signers` with the official old Ed25519 public key produced `Good "allowed signers" signature for contact@grapheneos.org with ED25519 key SHA256:AhgHif0mei+9aNyKLfMZBh2yptHdw/aN7Tlh/j2eFwM`.
- The zip's `factory images` verification passed: `Good "factory images" signature for contact@grapheneos.org with ECDSA key SHA256:76bgcCAUVFSZK6VuQm/f1VyzoXGATL7R9ib+b8RIzDc`, exit code 0.
- These public key fingerprints are public information and serve only to cross-check the output from that time; the official page is authoritative.

> Do not help the user find "cracked" or "unlock-free" packages or images with a "pre-patched VoLTE"; do not bundle APKs/firmware into the repository yourself. The user should handle daily downloads and signature verification themselves.

## 3. Unlocking, Official flash-all, and Relocking

The order below follows the official CLI, with notes on what this run observed; **for actual execution, the official guide's text for that day is authoritative. Do not skip steps, reorder them, or add extra steps.**

### 3.1 Unlocking (wipes data)

1. Final confirmation: the user has backed up and agrees to wiping (`backup_and_wipe_confirmed: true`); other preparations are ready; the user is next to the phone.
2. `adb reboot bootloader` to enter the bootloader. Use only official `fastboot` for unlocking, never a third-party one-click tool.
3. `fastboot flashing unlock`; a confirmation appears on the phone screen and **the user personally selects accept with the volume keys and confirms with the power button**. This step erases all data and reboots. If the command is not allowed, unlock capability is 0, or a carrier-lock notice appears: stop; do not bypass it.
4. After the phone reboots, **the user personally** completes the stock setup wizard (which may require network/sign-in; do not ask the user to send passwords or verification codes into the chat), then enables USB debugging in developer options and authorizes the computer.
5. Confirm the unlocked state: this run read `ro.boot.flash.locked=0`, `verifiedbootstate=orange`, and `vbmeta.device_state=unlocked` at 20:06:01. If the readings do not match or the phone is still locked, stop and investigate; do not flash blindly.

Observed reminder: from unlocking to having USB debugging re-enabled again can take a dozen-plus minutes because of the wizard, network, accounts, etc.; this is not a failure. Do not keep pressing volume keys or repeatedly rebooting.

### 3.2 Run the official `flash-all` (do not modify the script, do not interrupt it)

- Use only the `flash-all.bat` exactly as shipped in the official release zip (or the official `flash-all.sh` on macOS/Linux). **Do not edit it, do not bypass it, do not split its commands and reorder them yourself**; the official script already contains the fastboot reboots, firmware, and system-partition flashing steps it needs.
- Windows: per the official CLI instructions, run the official `flash-all.bat` from the extracted directory (the official page also writes `./flash-all.bat`). If using this repository's [scripts/run_official_flash.ps1](../scripts/run_official_flash.ps1), read [scripts/README.md](../scripts/README.en.md) first: it defaults to dry-run and only with `-Execute` invokes the **unmodified** official `flash-all.bat`; it only redirects input/output and records the exit code; it neither unlocks nor relocks.
- **While the official script is running, do not touch the phone, unplug the cable, start another adb/fastboot or flashing command, and do not relock midway.** Let it finish by itself and read the exit code.
- Observed in this run: from 20:06:24 to 20:09:03 the official `flash-all.bat` ran unmodified, with **`EXIT_CODE=0`, 158.9 seconds**, showing `Flashing super 1/17`…`17/17` and no `FAILED`/error. This is **one observation**, not a timeout guarantee: slower runs or a different UI are normal; do not kill the process by hand just because "158 seconds have passed".
- **On failure, stop**: if the script exits non-zero, shows `FAILED`/error, is interrupted, the cable is pulled, or you discover the wrong model/source: **do not relock**, do not retry randomly. Preserve the output, exit code, and what the screen shows, and first seek help from the official docs/community; error output is more useful than blind retries.

### 3.3 Relocking (wipes data again)

- Official requirement: relock the bootloader only **after flash-all has completed successfully and before normal use**; locking wipes data again.
- `fastboot flashing lock` → confirm on the phone (official: volume keys switch the selection, power button confirms) → the user presses it personally.
- **Hard red line: relock only after "just fully flashing an officially signed release package with the official `flash-all`". Never relock with a non-official, self-built, unknown-origin, or modified image.** After locking, the system verifies through a matched AVB key; a non-official image may prevent booting or brick the phone. Do not perform extra operations just to turn `yellow` into `green`.
- Observed in this run: at 20:09:15 `fastboot flashing lock` returned `OKAY`; at 20:09:47 the user confirmed on the phone; fastboot then read `unlocked: no`, `current-slot: a` (that was at relock time; later OTA moved the active slot to `_b`). Relocking wiped data again, and the first boot after `fastboot reboot` succeeded.
- If after relocking the phone cannot boot, is stuck booting, reads `orange`/`red`/still `unlocked: yes`: stop; do not repeatedly lock/unlock/flash; record the screen and command output and seek help.

### 3.4 First boot and wrap-up

- The first boot after relocking may take a while; do not rush to unplug or reflash. Complete the GrapheneOS first-run setup wizard (network may be needed; the user handles Wi‑Fi/passwords).
- Official note: the final screen of first setup has a toggle for `OEM unlocking` that is checked by default; leaving it checked disables OEM unlocking, which the official docs recommend. If it needs to be changed later, that can be done in developer options. Whether to keep USB debugging enabled is the user's decision; this test left ADB enabled, which is only that run's state, not general advice.
- Afterwards check version, lock state, usability, and actual calls as described in Sections 4 and 5; do not treat "booted to the home screen" as everything passing.

## 4. Observed Run: Versions, Lock State, and Usability

### 4.1 Actual readings from that run

| Item | Observed in this run |
| --- | --- |
| Flashed / first boot | GrapheneOS **2026121000** (official `shiba-install-2026121000.zip`; first boot after relocking succeeded) |
| Automatic update on reboot | 2026121000 → **2026121001**; build `CP4A.261205.008.B2`; Android 17 / SDK 37; security patch `2026-12-05`; slots `_b`; `sys.boot.reason=reboot,ota`. **No log was captured at the actual download time, so no statement about how long the download took can be made from this.** |
| Final lock state | `ro.boot.flash.locked=1`, `ro.boot.verifiedbootstate=yellow`, `ro.boot.vbmeta.device_state=locked` (read-only capture at 21:09:10); fastboot immediately after relocking had read `unlocked:no`. |
| Other read-only state | SELinux `Enforcing`, `ro.debuggable=0`; battery health reading **98.55%** (4,484,000 / 4,550,000), cycle count 6, 25.1 °C; `/data` about **3%** used; ADB over USB online. |
| Checks performed after flashing | Normal boot; relocked properties; no GMS/vending; GrapheneOS package identity; Wi‑Fi connection; camera app launch/front-camera preview (with the rear camera covered, not a basis for image-quality conclusions); an actual successful call; reboot/automatic OTA; final read-only capture. |
| Not done | Did not rerun the full D1–D6 verification battery on GrapheneOS; did not install Google Play/sandboxed Play; no root; did not turn off ADB; no independent auditor; **no warranty is provided**. Stock-phase screen/camera/sensor/fingerprint/charging records are only pre-flash evidence and **no longer represent retests on the current system**. |

### 4.2 Why stock is green while a locked GrapheneOS device is yellow

- **Stock Android, locked**: expect `locked=1` / `green` / `locked`. A stock device after unlocking is `orange`.
- **GrapheneOS relocked**: expect `locked=1` / **`yellow`** / `locked`. GrapheneOS uses its own verified boot public key; "when an alternate OS is loaded, a yellow notice is shown together with an ID based on the SHA-256 of the verified boot public key" (official explanation). **Yellow does not mean unlocked, nor does it mean relocking failed; do not try to turn it green.**
- The official **Pixel 8 GrapheneOS verified boot key hash** is `cd7479653aa88208f9f03034810ef9b7b0af8a9d41e2000e458ac403a2acb233`. The official docs say Pixel 6 and later show the full hash, which can be compared with the official list.
- **Boundary for this run**: the read-only property showed `yellow`; **the hash shown on the yellow boot notice was not photographed and checked character by character**, so whether the hash matches remains to be rechecked and cannot be written up as independently verified.
- Trust the actual read-back lock state: after relocking, check fastboot `unlocked: no` and, inside Android, `ro.boot.flash.locked`, `ro.boot.verifiedbootstate`, and `ro.boot.vbmeta.device_state`; do not go by the screen icon alone. If `red` / still `orange` / `unlocked: yes` appears, stop and follow Section 6.

## 5. Post-flash Calling: Failure Symptoms, Recovery Path, and Limits

### 5.1 Remember first: successful registration does not mean calls work

After flashing, **you must actually place a call** (to a carrier customer-service style test number; this run called 10010) and see the call connect and the timer run (ACTIVE) before saying "calls work". LTE/5G signal bars, `IN_SERVICE`, the `VoLTE` toggle, or boolean values in carrier_config alone are not enough.

**Failure observed in this run**: after first boot, two calls both stayed at `DIALING` for about 40 seconds, with no audio and no connection, even though the mobile network then showed LTE `IN_SERVICE`. The cause was that wiping data removed the VoLTE fix configured during the stock phase and the third-party helper configuration.

### 5.2 The path that worked (one observation on China Unicom only)

1. **Turn on the VoLTE switch in native SIM settings (the key step)**: Settings → SIM cards → China Unicom → VoLTE (previously OFF), tap ON. Right after this in the run, logcat showed the voice radio access technology changing from LTE to `NR_SA` (5G SA, band 78), and then at 20:52:34 the call to 10010 became ACTIVE with a timer running.
2. **Carrier settings overrides (native overrides page)**: **Carrier settings overrides** could only be found by searching for `carrier` in Settings (it was not visible by scrolling directly to the bottom of the SIM page). Set VoLTE / VoNR availability and Wi‑Fi calling availability to **Forced available**, set 5G capabilities to **Force NSA and SA**, then tap **Enable overrides**; the UI showed `Overrides active`, and `dumpsys carrier_config` showed `overrideConfig: subId=1, type=2`. **This step was not followed by a separate call test before the reboot, so it cannot be credited on its own for making calls work.** UI wording/defaults may differ slightly by GrapheneOS version.
3. **Retest after reboot + automatic update**: rebooted at 21:06 and the system automatically updated to 2026121001. Afterwards `dumpsys carrier_config` showed both `mPersistentOverrideConfigs` and `mOverrideConfigs` as `null`, and `shizuku_server` was not running either (only the manager process), but the SIM settings VoLTE switch was still on. At 21:07:49 a call to 10010 was placed again; at 21:07:51 `mCallState=2 / mForegroundCallState=1(ACTIVE)` was captured, the screenshot timer read **00:12**, and after hanging up it returned to idle. **That is, at that point—after relocking + reboot + OTA—actual calling worked.**

**Limits**:

- **Do not claim carrier overrides persist across reboot**: they were not visible after the observed reboot; do not claim that PixelVolte5G or the native overrides solved the problem either. No per-item ablation was done to determine each third-party helper's contribution to final usability; all that can be said is that "actual calling worked in that run at the end".
- This is not a "native VoLTE switch fixes everything" recipe. Carrier, SIM, region, version, and system updates can all change the result; this is one observation on China Unicom, not a general network configuration tutorial and not a long-term guarantee.
- **After any later OTA, factory reset, or reboot, check the VoLTE setting again and verify with an actual call**; do not assume it still works.

### 5.3 Third-party helpers that were tried but did not solve it on their own (not endorsed, not bundled)

All of the following are **third-party, non-GrapheneOS** components. This is the actual troubleshooting history from that run, not an instruction for everyone to install them:

- Ims (`io.github.vvb2060.ims`, provided by the user) + official Shizuku 13.6: on Android 17 Shizuku's app list showed 0 apps, and Ims has no launcher entry so it could not be authorized → did not solve it.
- Cinnazuku v0.1 (an Android 17-compatible fork using the same package name `moe.shizuku.privileged.api`, **debug-signed**) + granting Ims authorization → still `DIALING`.
- PixelVolte5G v1.6 (**debug-signed**, GitHub K1tor/PixelVolte5G): the app reported "applied", `carrier_config` showed available booleans for VoLTE/VoNR and more, and logcat contained "IMS Voice Opt-In 已开启" (IMS Voice Opt-In enabled); but a call at 20:46:28 was still `DIALING` → **writing carrier overrides alone is not enough**.

**Risk warning**: these APKs are not official components, use debug signatures, and some require elevated privileges (starting a server via Shizuku/ADB); they may introduce security, privacy, warranty, and upgrade-compatibility risks, and may stop working after a later OTA. **This repository does not endorse, bundle, or install them by default**; if the user accepts the risk and decides for themselves, they should check the source and package hashes themselves. They were still on the phone when recorded (not uninstalled unilaterally); that is only the state at that time, not a recommendation. Do not treat "installed some helper" as a durable fix.

### 5.4 If calls still stay stuck on DIALING

- Do not keep redialing frantically, and do not conclude "the hardware is broken" or "flashing broke the phone".
- First check SIM/carrier/network and the VoLTE switch, and work through the [troubleshooting guide](troubleshooting.en.md); change only one variable at a time, then place an actual call to see whether it reaches ACTIVE.
- If stable calling still cannot be achieved, honestly write "post-flash calling not passed/unconfirmed" and consider, per Section 6, whether to stop, roll back to stock, or leave it to a human to decide; do not paper over it with "full signal bars".

## 6. Stop Conditions and Red Lines

If any of the following occurs, **stop first**, record the situation, and report it; do not "try once more":

- The user has not yet given a separate, explicit choice at the Section 0 breakpoint, or has not confirmed again that they "have backed up and agree to wiping".
- The device's unlock capability is not allowed, a carrier lock/account lock is encountered, or the model/codename does not match the official package; **do not bypass**.
- The release package is not from the official source, signature verification failed, version/filename does not match, or you modified the official script/image.
- The official `flash-all` exits non-zero, shows `FAILED`/error, the cable is unplugged/it is interrupted, or the device is unresponsive for a long time; **do not relock**, do not rerun casually, keep the logs and seek help.
- Only after the official `flash-all` succeeds completely should you consider relocking per official steps; **never relock a non-official, self-built, or unknown-origin image**.
- After relocking the phone cannot boot, shows `red`, is still `orange`/`unlocked: yes`, or otherwise differs from expectations: do not repeatedly lock/unlock/flash.
- An actual call stays on DIALING for a long time: handle it per Section 5.4; do not overstate it as passing.
- The user says they no longer want to flash, want to return it, or ask to stop: stop immediately, keep the stock state, and wrap up.

## 7. Evidence Claims: What You Can and Cannot Say

| Type | What may be written for this run | Conclusions that must not be stretched |
| --- | --- | --- |
| Official explanation (consulted 2026-12-17) | Official CLI order and warnings for unlocking/flashing/relocking; GrapheneOS custom AVB makes relocking show `yellow`; the official Pixel 8 verified boot hash `cd7479653aa88208f9f03034810ef9b7b0af8a9d41e2000e458ac403a2acb233`. | Do not present official docs as something measured; official pages change, so their being current is not guaranteed. |
| Observed in this run | Official package SHA-256/signature results; official `flash-all.bat` EXIT 0 / 158.9 seconds; lock state `locked=1`/`yellow`; automatic OTA to 2026121001 (`CP4A.261205.008.B2`, Android 17, patch 2026-12-05, slot `_b`); SELinux Enforcing; battery 98.55%; `/data` about 3%; an actual call reached ACTIVE with a timer; after reboot overrides were null and the server was not running yet calling still worked. | Do not write as if every device/every carrier behaves the same; do not say "permanently fixed VoLTE"; do not say "proven genuine/new"; do not call `yellow` abnormal; do not treat 158.9 seconds as a guarantee. |
| Unverified / to recheck | Whether the hash shown on the yellow boot screen matches the official one (not photographed character by character); whether Carrier overrides persist (not visible after the observed reboot); each helper's contribution (no ablation); full D1–D6 on GrapheneOS (not rerun); long-term stability (not tested); independent audit (not done); warranty (no guarantee). | Do not write "verified", "permanent fix", "fully retested", or "under warranty". |

**Evidence and privacy**: raw logs, screenshots, app/signing material stay only on the local machine under `verification/`, never in the public repository. Do not publish serial numbers, IMEI, phone numbers (including full-page screenshots of SIM settings), Wi‑Fi/IP/MAC addresses, face/front-camera images, accounts, etc.; this document uses only the public service short code 10010 as an example. All paths in public summaries are relative; do not write local absolute paths.

**One-sentence external statement**: *One observed run on a Pixel 8 / shiba: the official 2026121000 passed signature verification; official flash-all exited 0 in 158.9 seconds; relocked to locked=1/yellow (expected for GrapheneOS); on reboot it automatically updated over OTA to 2026121001; after relocking and rebooting, actual calling worked—but carrier overrides are not guaranteed to persist, and the full verification battery was not rerun on GrapheneOS.*
