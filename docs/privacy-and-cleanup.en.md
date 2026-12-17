# Privacy and Cleanup: Verification Evidence, Personal Information, and Pre-Handover Wrap-Up

> **Language:** [中文](privacy-and-cleanup.md) | **English**

> Companion to the [Beginner Guide](beginner-guide.en.md), [Checklist Group K](checklists.en.md#k-cleanup-and-handover), [Troubleshooting Guide](troubleshooting.en.md), and [GrapheneOS Guide](grapheneos.en.md). Verification inevitably touches sensitive material: raw logs, screenshots, sample shots, recordings, call logs… This document explains clearly **what can leak, how to keep it local and redact it, how to clean the phone, the trade-offs of a factory reset, and what requires your explicit consent**.
>
> This is not legal advice; where returns, warranty, or platform handover impose data-erasure requirements, follow the platform/organization rules.

## 0. One-Minute Version

1. **Raw evidence stays local only**: `verification/logs/`, `verification/test-assets/`, raw screenshots/videos/recordings are not uploaded to the repository, sent to chat, or put in cloud drives.
2. **Redact first, then share**: give only necessary summaries; replace/cover serial numbers, IMEI, phone numbers, real Wi‑Fi names, IP/MAC, accounts, faces, voices, addresses, etc. The four screenshots already in the repository were reviewed one by one per [PRIVACY-REVIEW.en.md](../PRIVACY-REVIEW.en.md) and approved by the owner for public release as of 2026-12-17; however, “already in the repository” does not mean new material is cleared—new images still require fresh review first.
3. **Cleanup starts with a list, item by item with your consent**: the Agent does not delete your personal files, system packages, or unknown files; does not uninstall helper apps that may affect calls on its own; does not touch your accounts, passwords, verification codes, or proxy/VPN configuration.
4. **Cleanup ≠ factory reset**: Group K cleanup is mandatory wrap-up; factory reset is optional and needs **separate explicit consent**. A factory reset may wipe the just-configured calling helper environment and make calls fail again (see Section 4).

---

## 1. What Verification Produces and What May Leak

First build the awareness “when I see something, think of how it could leak.” Each category below appeared in this real session or could appear in your evidence:

| Material | Sensitive information it may contain | Default handling |
|---|---|---|
| Unboxing video, exterior photos | Name/phone number/address/order number on the shipping label; rooms, belongings, faces, voices at home; screen contents in reflections | Local only; before sharing crop/mask the shipping label and background and check reflections; videos/photos may also carry camera-device and GPS metadata |
| Settings screenshots (About phone, system update, battery, network, etc.) | Serial number, IMEI, phone number, account email/avatar, notification contents, Wi‑Fi names, IP/MAC, carrier name, app list, time | Keep only the necessary region; cover thoroughly before publishing; report only summaries/last 4 digits |
| adb / fastboot / dumpsys / logcat logs | Device serial number, IMEI (if readable), accounts, Wi‑Fi SSID/BSSID, IP, location hints, app/notification/usage traces, carrier info; **raw dumpsys collected by scripts often contains these** | Raw logs stay local; share only relevant fields excerpted and redacted; do not paste whole raw logs into public issues/chat |
| Camera samples, 4K video, front-camera selfie | Faces, family, rooms, papers/screens, voices, shooting location (EXIF GPS), device model; front preview/selfies are especially sensitive | Local only; report only resolution/duration/decode results; if sharing is needed, reshoot with test objects and strip metadata. Do not publish sample shots |
| Microphone recordings, call recordings (if any) | Voices, voiceprints, background conversation, numbers; content may be private | Local only for listening yourself; report only duration/level; delete after use. Do not upload |
| Call logs, dialer screenshots | Phone numbers, contacts, carrier, call times | Mask some/all numbers; do not publish; during cleanup delete this session's test records |
| Wi‑Fi/Bluetooth/network state and proxy configuration | Real Wi‑Fi names, BSSID, IP, MAC, scanned nearby networks, proxy/VPN subscription URLs and passwords, accounts | Report only bands/frequencies (e.g. 2.4 GHz, 5 GHz); do not record/publish real SSIDs, IPs, or subscription links; you manage proxy configuration |
| Sensor/touch traces, probe logs | Mostly technical readings; may contain timestamps and usage periods | Low risk; still local only; report summaries only |
| Third-party calling helper apps | Package names, versions, debug-signing origins; high-privilege (ADB/Shizuku-level) components, authorization records | Do not install/uninstall without your consent; report what was installed and whether kept; do not publish authorization tokens/accounts |
| Transaction/identity material | Order numbers, payment information, invoices, platform accounts | Only needed for returns/rights protection, kept locally; mask before publishing/sending to others; the Agent does not touch payments or accounts |

**Special reminder this session**: real serial numbers/IMEI/phone numbers/real Wi‑Fi names/network egress information should stay only in your own raw records; **the repository's documentation, templates, and screenshots use only placeholders or redacted summaries**. No Agent should write these raw values into reports or chat replies meant to be public or submitted.

---

## 2. Local-Only Storage and Redaction Methods

### 2.1 Storage principles

- **Evidence lives by default under `verification/` in the user's working directory**: `logs/` (raw logs), `test-assets/` (test pictures/samples/videos/recordings), `state.json` (progress), `report.md` (redacted report). Do not put it in a repository meant to be public/pushed; if the working directory itself is version-controlled, confirm `verification/` is not `git add`-ed/uploaded.
- **Mind the scripts' default directory**: `scripts/collect_readonly.ps1` outputs by default to `.\pixel-verification-logs` in the current directory and does not automatically go into `verification/logs/`; you can use `-OutDir .\verification\logs`, or archive afterwards yourself/the Agent (see [scripts/README.en.md](../scripts/README.en.md)). That default directory also contains serial numbers and raw dumpsys; the security requirement does not drop because the directory is different.
- **Access permissions matter even locally**: do not place evidence in public folders on shared computers or synced cloud drives; protect it with your own account. For a shared/borrowed computer, handle adb authorization and adbkey per Section 3.4 after use.
- **Minimize even what the Agent sees**: give the Agent only relevant fragments of raw logs; when a local summary suffices, do not send the whole file. **Passwords, verification codes, account login state, payment information, and proxy subscriptions must never be sent to an Agent or written into logs/chat**. If sent by accident, stop distribution immediately and change passwords/revoke sessions per platform advice.
- **Evidence lifecycle**: collect → use to judge and write the redacted report → keep per your decision (for returns/warranty) or delete. Do not hoard unneeded raw material long-term.
### 2.2 How to redact text logs

1. Keep the original file untouched and **make a copy** for redaction; do not edit the sole original until it can no longer be cross-checked.
2. Replace with placeholders rather than only deleting half: `<device serial>`, `<IMEI>`, `<phone number>`, `<ICCID/IMSI>`, `<Wi‑Fi name>`, `<IP>`, `<MAC>`, `<email>`, `<account>`, `<name>`, `<address>`. When verifiability is needed, write at most the last 4 digits (and confirm those 4 are not sensitive either).
3. Excerpt only the **time window/fields relevant to the conclusion** (for example keep only a few lines such as `flash.locked=1`, `verifiedbootstate=green`, `sys.boot_completed=1`); do not paste whole dumpsys blocks into the report.
4. Before publishing/sending search once for: `serial number`, IMEI, `+86`, phone numbers starting with `1[3-9]`, `@`, `wlan0`/`SSID`, BSSID, `ipv4`, `http` and similar keywords, to confirm nothing slipped through. Replace real values found in the search results, then check again.

**Example wording in a report (with placeholders)**:
```text
H2 Actual dialed call | ✅ Observed pass | <date time> | Called <phone/customer-service number redacted>, ACTIVE timer 00:26, voice RAT=LTE, hung up returned to idle; user confirmed both sides heard clearly | verification/logs/<redacted call summary>
B3 Lock state | ✅ Observed pass | <date time> | flash.locked=1 / verifiedbootstate=green / vbmeta.device_state=locked | verification/logs/<read-only summary>
```

### 2.3 How to redact images video and audio

- **Screenshots/photos**: crop to only the region supporting the conclusion; cover sensitive information with an **opaque solid color** (do not rely only on a reversible annotation layer; weak mosaics may be recoverable); check notifications, status bar, reflections, QR codes, barcodes, account avatars. Re-export after covering, then inspect the exported image.
- **Metadata**: EXIF in camera photos/videos may contain GPS, device, time; strip metadata with reliable tools or reshoot before sending. Screenshots usually carry less metadata, but do not let that skip visual inspection.
- **Video**: keep only necessary clips; cover/mute faces and conversations; report only technical metrics (resolution, frame rate, duration, decode exit code). If an unboxing rights-protection video must be kept raw, keep it **local only** and handle it per platform requirements when submitting.
- **Audio**: only for your own playback confirmation; the report notes only duration, codec, and level summary; do not upload raw voices.
- **Repository/public material**: the four images in `assets/screenshots/` have been reviewed one by one per [PRIVACY-REVIEW.en.md](../PRIVACY-REVIEW.en.md) and approved by the owner for public release as of 2026-12-17; new images must be reviewed again—do not treat “already in the repository” as publication permission; do not add your own unredacted screenshots/sample shots to the repository or public posts.
- **Do not promise “unrecoverable”**: ordinary deletion/gallery trash/emptying trash is not secure erase; for sensitive photos/videos consider encrypted storage or thoroughly deleting the original files according to your device and situation.

---

## 3. Phone Cleanup Checklist (Group K Expanded)

> Principle: **the Agent first lists “what was installed/deleted, which settings were changed, what files were produced this session,” and acts only after you approve item by item.** Suggested cleanup order: delete data/files first → uninstall test apps → restore settings → turn off debugging/authorization → only at the end consider whether to factory reset. **Do not turn off USB debugging first**, or adb cleanup commands will not work either.

### 3.1 Test apps and calling helper components

- [ ] **Self-built probe/test app**: this session used `com.example.pixelverify` (read-only sensor/audio collection; the repository bundles no APK), uninstalled during cleanup. For other temporary test apps the Agent likewise proposes uninstalling and confirms no residue (for example `pm list packages` does not list them).
- [ ] **Third-party calling helper apps**: the real session involved Shizuku (official or the fork Cinnazuku v0.1), Ims (`io.github.vvb2060.ims`), PixelVolte5G v1.6 (`com.zt.volte5g`). They are **not official GrapheneOS/Google components** and were provided/installed with the user's consent. **Whether to keep them is your decision; the Agent does not uninstall them on its own**:
  - Keep: may maintain the current VoLTE/calling configuration and suit continued daily use; in the report's “open items” state which tools remain and that they may stop working after reboot/OTA.
  - Remove: may make the calling configuration fail too and DIALING reappear (see [T10](troubleshooting.en.md#t10-signal-and-data-work-and-even-in_service-shows-but-dialing-stays-in-dialing-including-after-grapheneos)); you may consider removing them before a return/handover, but be prepared for “calls may need reconfiguration,” and retest an actual call after removal (if still in use).
- [ ] **Your own apps and system packages**: the Agent must not delete your personal apps, system packages, or unknown files.
### 3.2 Test files gallery trash downloads and cloud sync

- [ ] **Measured and deleted this session**: `/sdcard/Pictures/PixelVerify` (test images/screenshots/samples, etc.) and the temporary test files placed under `/data/local/tmp` this session; media rescan was then triggered to confirm no residue appears in the gallery.
- [ ] Check other possible locations: `/sdcard/Download`, `/sdcard/DCIM/Camera`, `/sdcard/Movies`, `/sdcard/Pictures`, `/sdcard/Music`/`Recordings`, and working directories you specify; delete test images, 10 samples, 4K video, microphone recordings, touch traces, extracted frames, etc. generated this session. Delete only files **created this session and confirmed by you**; do not accidentally delete your own photos.
- [ ] **Gallery “Recently Deleted/Trash”**: after ordinary deletion files may remain in trash (commonly about 30 days); empty this session's test files from trash too, not just the main gallery.
- [ ] **Cloud sync/backup/sharing**: if gallery/files have cloud backup enabled, test photos, videos, and screenshots may already have synced to the cloud (even if deleted on the phone they remain in the cloud); you check and delete them on the phone and in the cloud (web gallery/cloud drive), and check whether sharing links were generated. **This session's records cover only local deletion, not independent verification of cloud sync state—you need to confirm that personally.**
- [ ] Check private vaults/file-manager recycle bins/download history too if any of this session's files might appear there.

### 3.3 Call logs notifications and recordings

- [ ] **Call logs**: this session dialed test numbers for validating actual calls (carrier customer service or a consenting friend); delete these records in the Phone app's “Recent calls.” Prefer deleting individual entries; if only “Clear all call history” is possible, get your consent first and back up if needed—do not clear all important personal records just for one test number.
- [ ] **Screenshots/notifications**: dialer interface screenshots (containing numbers) must not remain in the gallery/sharing history; this session's debugging notifications can be cleared from the notification shade/history.
- [ ] **Recordings/recorded video**: microphone tests and in-call recordings (if any) are deleted as above; do not keep their content in the report.
- [ ] **SMS/verification codes**: this workflow does not need to send SMS; if you received verification codes during setup, do not forward them to the Agent or leave them in evidence.

### 3.4 Developer options USB debugging wireless debugging and adb authorization

- [ ] **Wireless debugging**: Settings > System > Developer options > Wireless debugging → off; exit any paired-devices/pairing-code screen. This session also ran `adb usb` and disconnected the `:5555` wireless connection, and set `service.adb.tcp.port` to `0`; finally `adb devices` showed only the USB connection.
- [ ] **USB debugging**: turn off “USB debugging” after cleanup is done; optionally turn off “Developer options.” Once off, adb no longer works—so this comes last in cleanup.
- [ ] **Revoke USB debugging authorizations**: Developer options > Revoke USB debugging authorizations (makes the phone forget computers it once trusted); this session's wipe/relock also clears authorizations automatically.
- [ ] **adb keys on the computer**: if you verified on a shared/borrowed/someone else's computer, consider deleting `adbkey` and `adbkey.pub` in `.android` under that computer's user directory (other devices using `adb` will need to reauthorize too); your own daily computer need not delete them. Confirm the path before deleting so you do not remove other files by mistake.
### 3.5 Restore settings changed this session (against the original baseline)

Do not just flip switches back; also check for residual keys. Specific records from this session:

| Item | During testing | Restored after cleanup | How to verify |
|---|---|---|---|
| Smooth display / high refresh rate | Enabled, `mActiveModeId=2`, about 120 Hz | Off, `mActiveModeId=1`, 60 Hz | Settings page state + `dumpsys` display modes |
| Peak/minimum refresh rate override keys | Written during tests | `peak_refresh_rate`, `min_refresh_rate` restored to `null`; residual `settings system peak_refresh_rate=60.0` deleted | `adb shell settings get system peak_refresh_rate` / `min_refresh_rate` |
| Stay awake while plugged in `stay_on_while_plugged_in` | Temporarily set to 2 | Restored to `0` | `adb shell settings get global stay_on_while_plugged_in` |
| Screen-off timeout `screen_off_timeout` | Possibly changed temporarily | Restored to `30000` (this session's baseline) | `adb shell settings get system screen_off_timeout` |
| Pointer location `pointer_location` | Turned on during touch tests | Restored to `null`/off | `adb shell settings get secure pointer_location` or turn off in Developer options |
| Media volume | 25/25 during speaker tests | Restored to 8/25 | Check the UI with the volume keys or a `dumpsys audio` summary |

- [ ] Restore item by item against the **baseline before work started**; if you do not remember the baseline ask the user or record the current value first; do not guess on your own.
- [ ] **Distinguish “later changes”**: after cleanup this session, by 18:37, `stay_on_while_plugged_in` and similar values had changed again, but **not by the Agent** (possibly from user actions/system/setup wizard). If you or the system changed settings afterwards, do not call them Agent residue; ask if unsure.
- [ ] If you changed other items such as brightness, font, animations, or location toggles, restore them too or explain that they are being kept.

### 3.6 Proxy VPN Wi-Fi Bluetooth and call/carrier configuration

- [ ] **Proxy/VPN (user-managed)**: this environment used tools such as Clash Meta for Android; after the upgrade “Stopped/configuration not selected” appeared, and Wi‑Fi auto-connected to a metered network (see [T8](troubleshooting.en.md#t8-after-ota-google-is-unreachable-proxy-shows-stopped-and-wi-fi-connects-to-a-metered-network)). Whether to restore the proxy, which configuration to keep, which test Wi‑Fi to forget are all your decisions; restore manual proxy, Private DNS, saved networks, and Bluetooth pairings (test headphones/speakers) as needed. **The Agent does not modify your Wi‑Fi/proxy/VPN configuration, nor read subscription links.**
- [ ] **Carrier override settings**: if you changed `Carrier settings overrides` (VoLTE/VoNR/Wi‑Fi calling, 5G modes, etc.) or the native VoLTE switch to troubleshoot calls, record old/new values; restore per the record if you want to. This session after reboot/OTA `mPersistentOverrideConfigs`/`mOverrideConfigs` were already `null`, while the native VoLTE switch was still on—**do not assume override configuration persists, and do not write “permanently effective” in the report**.
- [ ] **Third-party calling helper authorization/wireless debugging**: if no longer used, decide per 3.1 whether to uninstall the apps, and in Developer options turn off wireless debugging/revoke authorization; after removal, if you still need to use the phone for calls, retest an actual dialed call.

### 3.7 Accessibility certificates device administration accounts and other security items

If any of the following was installed/enabled during verification for testing, check item by item and withdraw only with consent:
- [ ] **Accessibility services**: turn off accessibility permissions for test tools/helper apps or uninstall the app.
- [ ] **User-installed CA certificates**: Settings > Security > Encryption & credentials > Trusted credentials > User; delete test packet-capture/debugging certificates (after deletion Wi‑Fi/proxy that rely on them may stop working; ask whether you need this first).
- [ ] Restore permissions changed during testing such as **notification access, device admin apps, default apps, display over other apps/usage access**.
- [ ] **Accounts**: at the verification stage signing in to a Google account/restoring backups is not recommended anyway; if you signed in, whether to sign out/remove the account is your decision (removal may delete that account's data on this phone; requires knowing your password; do not let the Agent handle it for you).
- [ ] **Lock screen/PIN**: the Agent should not know, record, or set your PIN/password; if you ever exposed your password in screen sharing/recordings, change it yourself.

### 3.8 Evidence report and final confirmation

- [ ] Write `verification/report.md`: status per group (observed/user-confirmed/not tested/skipped/failed), evidence index, boundaries, cleanup results, apps/settings you choose to keep, open items.
- [ ] The report and any summary to share are redacted: no real serial numbers/IMEI/phone numbers/accounts/real Wi‑Fi names/IPs/MACs/faces/voices/proxy credentials. Raw evidence remains local only, or is deleted per your decision.
- [ ] For a return/handover: back up/export the evidence and personal data you need first, then handle the phone per platform requirements; do not leave raw evidence on the phone you hand over.
---

## 4. Factory Reset: An Option, Not the Default, and Not “Mandatory Cleanup”

### 4.1 First distinguish “cleanup” and “factory reset”

| | Group K cleanup (mandatory wrap-up) | Factory reset (optional) |
|---|---|---|
| What it does | Uninstalls test apps, deletes test files, restores temporary settings, turns off debugging, privacy review | Wipes the whole phone's user data/accounts/apps/settings and returns it to the initial state |
| Scope of impact | Touches only items produced/changed by this session's testing (with your consent) | All personal data, photos, contacts, messages, apps, account login state, Wi‑Fi/proxy/calling helper configuration |
| Consent requirement | Your consent item by item | **Separate, explicit consent**; the Agent must not execute it on its own or tap confirmation for you |
| Can it replace the other? | Cannot replace a factory reset | Not a fix for hardware faults, nor an unlock/relock method |

**Measured relationship this session**: after Group K cleanup finished, the user kept using the phone and retained the calling helpers, until later separately deciding to flash GrapheneOS—only then did the wipe happen through the flashing process. Cleanup itself did not mandate a factory reset.

### 4.2 Benefits of a factory reset

- Before a return/sale/handover, wipe personal accounts, photos, messages, saved Wi‑Fi/proxy, test apps, and helper apps together, reducing privacy residue;
- Return the phone to a state ready for the next user/processing per platform requirements;
- If configuration was changed messily during verification, a reset returns to a clean system (but network/accounts/calling helpers still need reconfiguring).

### 4.3 Costs and pitfalls (important)

1. **Calling helpers may all stop working**: this is the most real cost this session. At early stock, dialing was initially stuck at DIALING and only passed after the user installed Shizuku + Ims and turned on VoLTE; after flashing GrapheneOS the VoLTE helper was wiped and DIALING stuck again, until native VoLTE, `Carrier settings overrides`, and third-party helpers were reconfigured/installed. **Once factory reset, these apps, wireless debugging authorizations, Carrier settings overrides/VoLTE adjustments may all disappear, and calls may fail again**. If you only want to “clean up” but need to make calls on this phone right away, think first: after reset can you reinstall the tools/configure VoLTE? Which apps do you need to keep? The decision is yours; the Agent only explains consequences and records them.
2. **All personal data and accounts**: photos, contacts, messages, files, app data, chat history are wiped; back them up first. A phone that has signed in to a Google account may trigger **FRP account lock** after factory reset, requiring the original account password—at the verification stage signing in is not recommended; if already signed in and you are unsure of the password, do not factory reset yet.
3. **SIM/eSIM and verification codes**: factory reset may affect eSIM configuration and receiving SMS verification codes, depending on carrier/model; you keep/remove physical SIMs safely. For accounts needing verification codes, make sure you can receive them first.
4. **Network and proxy**: saved Wi‑Fi and proxy/VPN configuration are wiped; redoing the setup wizard may need a network/proxy (see [T6](troubleshooting.en.md#t6-setup-wizard-is-stuck-after-a-data-wipe-or-cannot-get-past-google-sign-in)), which you reconfigure.
5. **It does not change the system/lock state**: factory reset wipes only user data; it does **not** turn unlocked back to locked, does not downgrade OTA, does not turn GrapheneOS back to stock, and cannot fix abnormal relock states. Do not relock on incomplete stock “to get clean”; that is a red line in [T7](troubleshooting.en.md#t7-unlocking-and-relocking-wipe-data-when-green-and-yellow-are-expected).
6. **Evidence/report still exist**: rebooting or resetting does not restore deleted raw evidence; to keep it for returns/warranty/support, export the needed evidence to a safe local location first. Conversely, ordinary deletion is not “forensically unrecoverable”; where handover privacy demands more, choose reset or a secure-erase method per platform/organization rules, and do not advertise ordinary deletion as absolutely safe.
### 4.4 How to decide (advice, not a decision made for you)

- **Keep using it yourself**: usually **no** factory reset is needed; doing Group K cleanup is enough. If you rely on third-party calling helpers, do not reset lightly; keep them and know that calls must be retested after reboot/OTA.
- **Return/exchange**: confirm with the platform first whether a reset is needed and when; export the unboxing video, report, and necessary evidence first; reset/remove personal data before sending it back. Whether to keep helper apps is your decision; note that after removal calls may return to their original state.
- **Sell/give to someone else**: keep evidence for your own records, then wipe following the reset process in platform/phone settings; remove the SIM; confirm accounts are signed out/removed.

### 4.5 How the Agent should ask (sample wording)

> “The cleanup items for this session have been handled as you agreed. Would you like to do a **factory reset** as well? It is optional and will wipe the whole phone (accounts, photos, apps, saved networks/proxy, calling helpers, VoLTE configuration, etc.); afterwards reconfiguration may be needed, and it could even stop the calls that were just fixed from working. Do you confirm you have backed up and want to reset? Not resetting is completely fine; I will record `skipped` in the report.”

**Record**: your explicit answer “reset/do not reset,” whether you have backed up, and whether you consent; the Agent never defaults to “yes” for you.

---

## 5. Informed Consent and Red Lines

### 5.1 Which matters require your separate explicit consent

- Any **deleting phone files or uninstalling apps** (especially Shizuku/Ims/Cinnazuku/PixelVolte5G that may affect calls);
- Any **changing/restoring settings** (especially network, proxy/VPN, carrier overrides, accessibility, certificates);
- **Factory reset**;
- **Unlocking, relocking, flashing, wiping data** (each requires separate consent; J also requires a separate choice after the breakpoint and a second confirmation for wiping data);
- Sending any raw evidence/screenshots/numbers/logs to a third party or uploading them; before publishing to a public repository/issue you should also confirm the privacy review.

### 5.2 Red lines (the Agent will not do these; users should also watch for them)

- ❌ Upload raw logs, screenshots, sample shots, recordings, call logs, proxy configuration, or account information to public repositories, public cloud drives, group chats, or issues;
- ❌ Paste real serial numbers, IMEI, phone numbers, ICCID/IMSI, real Wi‑Fi SSIDs, IP/MAC, account emails, faces, or voices into reports/chat;
- ❌ Delete your personal photos, chat history, contacts, unknown files, or system packages;
- ❌ Uninstall helper apps that may affect calls without explicit consent, or factory reset/wipe data on your own;
- ❌ Ask for/record/guess your passwords, PIN, SMS verification codes, or ask for proxy subscriptions/payment information;
- ❌ Change your Wi‑Fi/proxy/VPN on your own, or tap “Continue” for you on a metered-network prompt;
- ❌ Present “ordinary deletion/reset” as absolutely unrecoverable secure erase;
- ❌ Claim “completely cleaned” without redaction and without confirming cloud sync.

### 5.3 Final page before handover (copyable checklist)

- [ ] The local location of raw evidence is known; it has not gone into public repositories/cloud drives; it has been redacted or deleted as needed
- [ ] Test apps are uninstalled (including the probe); retention/removal of calling helper apps has been decided by me and recorded
- [ ] Test pictures/videos/recordings/downloads/temporary files are deleted; gallery trash is emptied; cloud sync has been checked by me
- [ ] Test numbers in call logs are deleted; screenshots/notifications leak no sensitive information
- [ ] Wireless debugging is off, `adb usb`, port closed; USB debugging/authorization is off or revoked; adbkey on shared computers handled
- [ ] High refresh rate/peak refresh rate/stay awake/timeout/pointer location/volume etc. are restored to the pre-work baseline with no residual keys
- [ ] Modifications to proxy/VPN/Wi‑Fi/Bluetooth/carrier overrides/VoLTE are recorded, with a decision to keep or restore
- [ ] Security items such as accessibility/user CAs/notification access/device admin/accounts have been checked (if ever changed)
- [ ] The report clearly states status, boundaries, cleanup results, and retained items; nothing untested is written as passed
- [ ] Whether to factory reset has been explicitly decided by me; if reset, I know calling helpers/VoLTE may need reconfiguration

For more complete per-group status and evidence indexing see [Checklists](checklists.en.md) and `verification/report.md`; for stock restore/flashing boundaries see the [GrapheneOS Guide](grapheneos.en.md) and [Troubleshooting Guide](troubleshooting.en.md).