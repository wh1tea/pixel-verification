# Troubleshooting Guide: Symptom → What to Do

> **Language:** [中文](troubleshooting.md) | **English**

> Companion to the [Beginner Guide](beginner-guide.en.md), [Checklists](checklists.en.md), [Privacy and Cleanup](privacy-and-cleanup.en.md), and the [GrapheneOS Guide](grapheneos.en.md). This records pitfalls hit or encountered in this real session; look at the symptom and collect evidence first, then decide on action.
>
> **Remember three sentences first**: ① If unsure, stop; **do not keep retrying destructive commands**; ② `IN_SERVICE` does not mean calls work, **only an actual connected call counts**; ③ A timeout means “blocked / still waiting,” do not judge “the hardware is broken” by gut feeling.

## Quick Index

| No. | Typical symptom | What to do first |
| --- | --- | --- |
| [T1](#t1-no-adb-device-while-connected-to-the-computer) | Cable plugged in, `adb devices` empty; the computer gained a network connection | Turn off USB tethering/NCM, switch to file transfer, check the cable/direct connection |
| [T2](#t2-adb-devices-shows-unauthorized-or-the-authorization-prompt-does-not-appear) | `unauthorized`, authorization prompt does not appear | Unlock the screen, reauthorize, restart the adb server |
| [T3](#t3-adb-devices-is-empty-after-reboot-bootloader-or-data-wipe) | `adb devices` empty during reboot/post-flash/during the setup wizard | Distinguish normal waiting, bootloader, or needing reauthorization |
| [T4](#t4-powershell-cannot-find-a-command-or-treats-quotes-paths-or-division-as-a-filename) | `adb` not recognized, `abd` misspelled, quotes/path/division errors | `.\adb` or PATH, read values separately then calculate, use scripts for complex commands |
| [T5](#t5-oem-unlock-switch-is-greyed-out-or-oem_unlock_allowed-returns-null) | `oem_unlock_allowed` is `null`, switch greyed out | Use `fastboot flashing get_unlock_ability` as the decisive reading |
| [T6](#t6-setup-wizard-is-stuck-after-a-data-wipe-or-cannot-get-past-google-sign-in) | Stuck at Welcome/Google setup after a wipe | Do not sign in or insert SIM yet; you handle network/proxy; re-enable USB debugging |
| [T7](#t7-unlocking-and-relocking-wipe-data-when-green-and-yellow-are-expected) | Unlock is orange? Relock is not green? GrapheneOS is yellow? | Compare with expectations by stage; do only official procedures; stop immediately on anything abnormal |
| [T8](#t8-after-ota-google-is-unreachable-proxy-shows-stopped-and-wi-fi-connects-to-a-metered-network) | After upgrade Google unreachable, Clash stopped, Wi‑Fi auto-connected to a metered network | Network/proxy environment issue; you restore the proxy or switch networks; do not change your configuration |
| [T9](#t9-ota-download-or-installation-is-slow-and-seems-stuck) | OTA very slow / no movement for a long time | Stay connected to power; do not switch networks or reboot; 3.18 GB took 22 minutes 49 seconds this session |
| [T10](#t10-signal-and-data-work-and-even-in_service-shows-but-dialing-stays-in-dialing-including-after-grapheneos) | Dialing stuck in Calling/DIALING, not connecting (early stock, after flashing GrapheneOS) | Check SIM/VoLTE/carrier override settings; only an actual connected call counts |
| [T11](#t11-no-volte-or-carrier-toggle-in-sim-settings-and-carrier-settings-overrides-is-hidden-in-search) | Cannot find VoLTE/carrier enhancement toggle on the SIM page | Settings search for `carrier` → `Carrier settings overrides` |
| [T12](#t12-should-you-install-third-party-calling-helpers-such-as-shizuku-ims-or-pixelvolte5g) | Considering third-party tools to fix calls | Try native settings first; only with your explicit consent; record risks/residue |
| [T13](#t13-red-lines-stop-immediately-in-these-situations) | Any abnormality/uncertainty/out-of-bounds operation | Stop, preserve evidence, ask a human, write the report |

> Index anchors are only for convenient navigation; if a link does not work, search for `T1`…`T13` directly.

---

### T1 No adb device while connected to the computer

**What you will see**

- `adb devices` shows nothing underneath; or the phone only shows charging while Windows Device Manager gained an “adapter” such as NCM/RNDIS.
- The phone can access the internet/share its network with the computer, but adb cannot see the phone at all, or the connection is intermittent.

**Why**: USB tethering on Windows often appears as an NCM/RNDIS network adapter—it is “letting the computer borrow the phone's network,” not the same thing as the adb debugging channel; with tethering on or the wrong USB mode selected, adb enumeration may be disturbed. This environment did hit NCM/USB tethering interfering with adb.

**What to do**

1. Tap the “USB connected / Charging via USB” notification on the phone and set USB use to a data-capable mode such as **File transfer (File transfer / Android Auto)**; **turn off “USB tethering.”**
2. Try a different cable that is known to transfer data, not a “charging only” cable; connect directly to a computer USB port, avoiding docks/hubs when possible.
3. If Windows Device Manager shows an NCM/RNDIS virtual adapter or an unknown device: first confirm USB tethering is off; do not rush to uninstall drivers or install “one-click driver” tools of unknown origin. If an official driver is really needed, use Google's official Android USB Driver and install it only when necessary.
4. Check `adb devices` again: if it shows `unauthorized` → go to [T2](#t2-adb-devices-shows-unauthorized-or-the-authorization-prompt-does-not-appear); if still empty → check whether Developer options > USB debugging is actually on, whether the prompt was ignored, and whether the screen is unlocked.

**Do not**: change Wi‑Fi/proxy/VPN to look for the device; tap “USB tethering repair tools” of unknown origin.
**Preserve evidence**: save the raw `adb devices` output and Device Manager screenshot (cover the computer name/username/other devices).

---

### T2 adb devices shows unauthorized or the authorization prompt does not appear

**What you will see**: `adb devices` shows `<serial> unauthorized` or `offline`; the computer reports `device unauthorized`; after plugging/unplugging the phone there is no “Allow USB debugging?” prompt.

**Why**: this computer's RSA debugging authorization has not yet been accepted by the phone; **authorization inevitably disappears after unlock/relock/data wipe**, so USB debugging must be turned on again and Allow tapped. This session after the wipe at 13:16 `unauthorized` appeared; at 13:17 running `adb kill-server`/`start-server` and tapping Allow restored it to `device`.

**What to do**

1. **Unlock the phone screen first** and stay on the home or Settings screen; plug the USB cable in again; set USB mode to file transfer.
2. Pull down notifications and tap the “Charging via USB / debugging” notification; confirm it is not stuck on “charging only”; look on the screen for an “Allow USB debugging?” prompt → tick “Always allow from this computer” → tap **Allow**. You tap the prompt yourself; the Agent does not tap it for you.
3. If the prompt never appears: go to Settings > System > Developer options → **Revoke USB debugging authorizations** (this clears old computers' authorizations; replug afterwards) → plug the cable in again → wait for the prompt. If necessary, turn USB debugging off and on again in Developer options first.
4. If still `unauthorized`/`offline`: on the computer run `adb kill-server`, then `adb start-server`, then `adb devices`; confirm the `adb` version is not too old; connect only one device to avoid interference.
5. If `adb devices` is simply empty (not unauthorized) → go back to [T1](#t1-no-adb-device-while-connected-to-the-computer).

**Do not**: repeatedly run `adb shell` without looking at the phone screen; copy `adbkey` from another computer to “skip authorization.”
**Preserve evidence**: `adb devices` output before and after the fix, with timestamps (do not publish full serial numbers; mask them when sharing).

---

### T3 adb devices is empty after reboot bootloader or data wipe

**First determine which stage you are in**—an empty adb list means different things at different stages:

| Current situation | Is empty adb normal? | What to do |
| --- | --- | --- |
| Just ran `adb reboot` / `fastboot reboot` / OTA reboot; the screen is on the boot animation | **Normal.** This session's post-OTA reboot ran 19:01:40 → 19:03:05 (about 85 seconds); just after unlock/relock/first boot it may take longer | Wait; do not repeatedly replug or run commands every few seconds. The Agent uses sparse waiting (such as `scripts/wait_for_boot.ps1`, default 8-second polling, 300-second timeout; exit code 0 = booted, 2 = timeout; see [scripts/README.en.md](../scripts/README.en.md)) |
| Phone is on the bootloader / FASTBOOT MODE screen | **Normal**; adb is not used here anyway | Use `fastboot devices`; `fastboot getvar ...`/`flashing` commands run here; if fastboot also cannot see it → check cable/mode/drivers, see T1 |
| Just wiped data; phone is in Welcome/setup wizard | No adb authorization; you need to finish the wizard and re-enable USB debugging first | Complete the wizard per [T6](#t6-setup-wizard-is-stuck-after-a-data-wipe-or-cannot-get-past-google-sign-in) → Developer options → USB debugging → tap Allow ([T2](#t2-adb-devices-shows-unauthorized-or-the-authorization-prompt-does-not-appear)) |
| System is on the home screen but still `unauthorized` | That is authorization, not empty | Go back to [T2](#t2-adb-devices-shows-unauthorized-or-the-authorization-prompt-does-not-appear) |
| Screen black for a long time/repeated reboots/no progress for several minutes beyond expectation | **Abnormal signal** | Stop first; do not flash or lock again; record symptoms and times and ask a human; see [T7](#t7-unlocking-and-relocking-wipe-data-when-green-and-yellow-are-expected) and [T13](#t13-red-lines-stop-immediately-in-these-situations) |

**Agent waiting discipline**: before long operations tell the user roughly how long to wait and what is normal; poll at a low rate (15–30 second summary intervals, no screen flooding, no `adb devices` every second, no screenshot loops); write long output to disk and report only summaries. **A timeout is `blocked` or still waiting, not `fail`.** See [agent-wait-and-token.en.md](agent-wait-and-token.en.md).
**Do not**: unplug the cable, pull the battery (not removable), or force reboot during OTA installation/reboot, flashing, or first boot unless a human explicitly asks; do not treat “empty adb” as a bricked device.

---

### T4 PowerShell cannot find a command or treats quotes paths or division as a filename

**What you will see**

- `adb : The term 'adb' is not recognized as a cmdlet...`, or the same error after typing `adb` as `abd`.
- A path with spaces produces an error when not quoted; `>`, `|` in a command get interpreted by PowerShell first;
- You see `cat: ...: No such file or directory`, but the cause is treating `a ÷ b` (a division expression) as a file path.

**Why**: PowerShell does not automatically load `adb.exe` from the current directory; its quoting/escaping rules also differ from cmd; `adb shell cat` only takes a **file path on the phone**, not an arithmetic expression.

**What to do**

1. **Confirm which adb you are using**: inside the extracted platform-tools directory prefix with `.\`, or add that directory to PATH and use `adb` directly. Watch the spelling (this session's real typo was `abd`):

```powershell
.\adb version
.\adb devices
& "<platform-tools extraction directory>\adb.exe" devices
```

1. **Paths with spaces**: wrap the full executable path in quotes and invoke with `&` (see above); phone-side paths after `adb shell` need no Windows drive letter.
2. **Do not write `cat a ÷ b`**: for battery health **read the two files separately** and calculate on the computer, for example:

```powershell
$full = [int](adb shell cat /sys/class/power_supply/battery/charge_full)
$design = [int](adb shell cat /sys/class/power_supply/battery/charge_full_design)
[math]::Round(100 * $full / $design, 2)
```

1. **Write fewer complex one-liners**: when quotes/pipes/redirection are needed, prefer repository scripts (`scripts/collect_readonly.ps1`, etc.) and look up parameters in [scripts/README.en.md](../scripts/README.en.md); the scripts' default output directory, `-OutDir`, `-Serial`, etc. follow that README. If a `.ps1` is blocked by the execution policy, follow the README's run method or ask the Agent to explain; do not disable system security protection just to run one script.
2. When saving output use UTF‑8 (for example `| Tee-Object -FilePath <log file>` or `Out-File -Encoding utf8`), and read only summaries of long logs; **raw logs may contain serial numbers and raw dumpsys and must be redacted before publishing**.

**Do not**: blame every PowerShell error on the phone; copy whole commands with odd quotes/escapes from the internet and run them directly; change `ExecutionPolicy` for scripts of unknown origin.
**Preserve evidence**: the full command (redact paths/usernames) + the raw error line, and record the exit code.

---

### T5 OEM unlock switch is greyed out or oem_unlock_allowed returns null

**What you will see**:

- `adb shell settings get global oem_unlock_allowed` returns **`null`**;
- or “OEM unlocking” in Developer options is greyed out and cannot be tapped.

**Do not misread `null`**: `null` means this setting key does not exist/has no value assigned, **not “off.”** On stock Android 15 this session it was `null` the whole time, but the user said the OEM switch had always been on, and in the bootloader `fastboot flashing get_unlock_ability` was `1`; **the decisive check is in the bootloader, not this setting key**. It is also normal for it to be reset to `null` after an actual unlock.

**What if the switch is greyed out**: common reasons are the phone has not been online/signed in to a Google account long enough, or no lock-screen PIN is set. Whether to sign in and what PIN to set are decided and done by **you**; the Agent does not touch passwords, verification codes, or accounts. Some carrier-customized devices may restrict unlocking—this session did not cover other models/carriers; if the final reading is `0`, do not attempt to bypass it.

**Correct way to read it (read-only, does not wipe data)**:

```text
adb reboot bootloader
fastboot devices
fastboot flashing get_unlock_ability
fastboot getvar unlocked
fastboot reboot
```

- Returns **`1`** → unlock eligible (observed this session); returns `0`, empty, or unreadable → **do not unlock**; stop, record, and ask a human (see [T13](#t13-red-lines-stop-immediately-in-these-situations)).
- On a normal never-unlocked stock phone `unlocked` should be `no`. If it is already `yes`, it was unlocked before; do not continue assuming it is “brand new and untouched,” tell the user/verify the source first.
- To understand the full unlock → relock flow and expected states see [T7](#t7-unlocking-and-relocking-wipe-data-when-green-and-yellow-are-expected) and [checklist Group C](checklists.en.md#c-unlock-and-relock-optional-and-destructive).

---

### T6 Setup wizard is stuck after a data wipe or cannot get past Google sign-in

**What you will see**: after unlock or relock wipes data, the phone returns to the Welcome screen; after choosing language/Wi‑Fi it gets stuck at “Checking for updates / Sign in to Google / Copy from old phone” steps, or reports it cannot connect; meanwhile USB debugging authorization, Wi‑Fi, and Developer options are all gone.

**Why**: wiping data removes accounts, Wi‑Fi/proxy, Developer options, and USB debugging authorization; some setup steps need Google/network access, and if reaching Google in your network environment requires a proxy, the wizard may get stuck. This session after unlocking and redoing the wizard it took a user-configured proxy to get through, then at 13:16 USB debugging and USB use settings were re-enabled.

**What to do**

1. **Do not sign in to a Google account, restore a backup, or insert a SIM yet**: verification does not need an account; signing in may later trigger an FRP account lock if the phone is factory reset. Skip anything skippable in the wizard first.
2. Connect a usable Wi‑Fi network (your choice); if your environment needs a proxy to pass the Google wizard, **you configure the phone proxy**; the Agent does not change proxy/VPN/Wi‑Fi; you may also try continuing without a network/offline first (options vary by OS version—continue if you can).
3. Once past the wizard on the home screen: Settings > About phone > tap Build number 7 times to enable Developer options → enable USB debugging → plug in, unlock the screen, tap Allow (see [T2](#t2-adb-devices-shows-unauthorized-or-the-authorization-prompt-does-not-appear)).
4. When `adb` is needed set USB use to file transfer and turn off USB tethering ([T1](#t1-no-adb-device-while-connected-to-the-computer)).
5. If the wizard offers Skip/Later, prefer skipping; if it is truly stuck, reboot once and retry and record waiting/blocked in the report; if still not working stop and ask a human, and record a screenshot of the stuck step (cover accounts/numbers).

**Do not**: install unknown tools just to get past the wizard; send Google passwords/verification codes into chat; repeatedly factory reset/unlock to try again.

---

### T7 Unlocking and relocking wipe data when green and yellow are expected

**What you will see**

- After unlocking and booting, the screen shows a warning (orange state); you worry “is it broken / unsafe?”
- After relocking stock, `verifiedbootstate` is not `green`;
- After flashing official GrapheneOS and relocking, you see **`yellow`** and get a fright.

**First look at the comparison table** (observed on this Pixel 8):

| Stage / system | `ro.boot.flash.locked` etc. | `verifiedbootstate` | `vbmeta.device_state` | Expected? |
| --- | --- | --- | --- | --- |
| Stock, not unlocked (Group B baseline) | `locked=1` / `unlocked:no` | **green** | `locked` | ✅ Expected |
| Unlocked (after stock unlock, or flashing unlocked) | `locked=0` | **orange** | `unlocked` | ✅ Expected (unlocked state; orange warning is normal) |
| Stock relocked successfully (Group C goal) | `locked=1` / `unlocked:no` | **green** | `locked` | ✅ The only expected outcome: relocked stock must return to green |
| Official GrapheneOS flashed and relocked (Group J) | `locked=1` / `unlocked:no` | **yellow** | `locked` | ✅ Expected (GrapheneOS uses a custom AVB public key; **not failure, not unlocked**) |
| `red`, still `orange`/`unlocked` after relock, cannot boot, etc. | — | — | — | ❌ Abnormal: stop, preserve evidence, ask a human |

**Key rules**

- **Unlocking and relocking each wipe data once** (twice in Group C). Relocking is **only allowed** for: complete, unmodified stock (expected green), or GrapheneOS flashed by the official process (expected yellow).
- **Never relock after flashing non-official images, modifying system partitions, or rooting**; do not use `fastboot flashing unlock_critical`, `fastboot oem ...`, `fastboot erase ...`, hand-typed individual `fastboot flash ...`, or third-party images.
- Confirmation on the phone's warning screen (Yes/No) must be done by **you personally pressing the volume keys**; the Agent only sends commands and records output.
- **Do not repeatedly unlock/relock/flash to turn yellow into green.** Yellow is the normal result for locked GrapheneOS; forcing green only increases the risk of bricking/data loss.
- Should the state be wrong after relocking or the phone fail to boot: **stop immediately**, save screen photos, command output, and timestamps; do not attempt a second or third relock/flash in a row. The official Android Flash Tool is only a last-resort recovery method and only after your explicit consent, following official documentation.

**Observed this session**: after the user explicitly consented in Group C, `fastboot flashing unlock` → `OKAY [0.014s]` → wipe → `locked=0/orange/unlocked` → relock `OKAY [0.194s]` → wiped again → `locked=1/green/locked`, boots normally. In Group J after the user separately and explicitly chose it, official package `flash-all` exit code 0 (158.9 seconds) → relock → final `locked=1` / **yellow** / `locked` / SELinux Enforcing, boots normally.

**Preserve evidence**: logs and screenshots of `getprop ro.boot.flash.locked`, `ro.boot.verifiedbootstate`, `ro.boot.vbmeta.device_state`, `fastboot getvar unlocked` (mask serial numbers). Full steps, signature verification, and risks are in [grapheneos.en.md](grapheneos.en.md).

---

### T8 After OTA Google is unreachable proxy shows stopped and Wi-Fi connects to a metered network

**What you will see**: after the system update and reboot, the browser cannot open Google/Play and similar sites; your proxy app (Clash Meta for Android this session) shows **“Stopped”** and configuration **“Not selected”**; the phone has automatically connected to a different Wi‑Fi whose network is marked **metered**, then a “Using metered Wi‑Fi / Continue / Switch network” dialog appears; connecting directly to Google fails.

**Why**: after the upgrade reboot the proxy app may not start automatically or its configuration may be lost; the system has also auto-connected to a Wi‑Fi marked as metered. This is a **network/proxy environment change**, not evidence of a phone hardware fault. Before the upgrade the proxy was on and Wi‑Fi connected; after the upgrade the proxy stopped and the phone auto-connected to a metered network, so connecting directly to Google failed.

**What to do**

1. First confirm “is the network itself reachable”: switch to mobile data or another trusted Wi‑Fi, visit an ordinary website/check whether the default network is VALIDATED (mobile LTE could browse this session); distinguish “no network at all” from “only Google/Play unreachable.”
2. If your environment needs a proxy for Google: **you** open the proxy app, choose the right configuration/node and confirm it is connected; if Wi‑Fi/proxy/VPN settings need changing, you do it (the Agent does not touch these settings, nor view/upload subscription links).
3. When the metered Wi‑Fi prompt appears, whether to “Continue / Switch network” is **your** decision based on data charges; the Agent does not tap “Continue” for you or switch networks on its own.
4. Once the network is back, return to the system update page to confirm state, and redo an actual call/internet recheck (see [checklist Group I](checklists.en.md#i-system-update-ota), and [Group H](checklists.en.md#h-calls-mobile-data-wi-fi-and-bluetooth)).
5. Record the symptom and timing: “proxy on before upgrade → proxy stopped/no configuration selected after upgrade, auto-connected to metered Wi‑Fi”; the report states only bands/network types, **do not put real SSIDs, IPs, MACs, or proxy subscription URLs/passwords into public material**.

**Do not**: judge the phone as tampered with or hardware-broken just because Google is unreachable after the upgrade; reset the user's proxy/VPN/Wi‑Fi configuration on your own; download installers from unknown sources to bypass a network problem.

---

### T9 OTA download or installation is slow and seems stuck

**What you will see**: the update page shows 3.18 GB and progress stays still or moves very slowly for a long time; the phone gets warm/uses battery; more than twenty minutes after starting the download it is still not finished.

**Measured reference this session**: 3.18 GB over 2.4 GHz Wi‑Fi (link about 57 Mbps) took **22 minutes 49 seconds** to download + install, about 2.3 MB/s; after completion, reboot to booted took about 85 seconds. 22:49 is only a measurement at this session's network speed, not a promise; a worse network takes longer.

**What to do**

1. Check Wi‑Fi band/signal (this session used the 2.4 GHz band; 5 GHz is usually faster but depends on the environment); keep the phone plugged into power, let the screen turn off and avoid operating it when possible;
2. Do not repeatedly disconnect/reconnect/switch Wi‑Fi/reboot the phone “just to try”—the download may restart from scratch or installation may be interrupted;
3. Observe sparsely: check the system update page progress or `update_engine` log summaries; report only when the stage changes;
4. This session the user saw the update at 14:22 but skipped downloading first; checked again at 18:37, an update was still available, and only then started the download. **It is fine to postpone the update**, your decision; when the “metered Wi‑Fi” prompt pops up, you decide whether to continue;
5. If an explicit failure message/error code appears, record the time and exact text, stop and ask a human; do not mindlessly retry again and again; do not interrupt a stage that is installing.

**Do not**: force power-off/unplug midway through installation; repeatedly reboot when the network is poor; treat “slow” as a fault and flash the phone.
**Preserve evidence**: start/end times (this session 18:38:20 → 19:01:09 installation complete, 19:01:40 reboot, 19:03:05 boot complete); error text (if any); screenshot `stock-system-update-progress.png` may serve as reference.

---

### T10 Signal and data work and even IN_SERVICE shows but dialing stays in DIALING including after GrapheneOS

**What you will see**:

- After dialing the screen stays at Calling/DIALING and rings for a long time (about 30–40 seconds this session) without connecting; hanging up returns to idle;
- Mobile data works (`MOBILE[LTE] CONNECTED`, can browse), and even `IN_SERVICE` appears in status; but voice state is `OUT_OF_SERVICE`/`voice RAT Unknown`, during the call `mCallState=2`, `mForegroundCallState=3` (DIALING), never reaching `ACTIVE`;
- Fields such as `carrier_volte_available_bool=false` look suspicious;
- **After flashing GrapheneOS**, calls that worked at the stock stage fail again—the VoLTE helper app/configuration installed at the stock stage was wiped.

**Remember first**: `IN_SERVICE` only means network registration succeeded, **it does not mean calls can connect**; working data does not mean voice works either. Conversely, one failed DIALING attempt **cannot directly prove broken hardware**. Both early stock and just after flashing this session showed it, and later configuration got calls through.

**Safe troubleshooting order**:

1. **Do not redial repeatedly.** Stop first, record SIM/network state, time, whether roaming, signal strength; ask the user whether the SIM is seated correctly, whether the carrier provisioned VoLTE/supports this phone. SIM and plan are confirmed by the user/carrier; the Agent does not contact them on the user's behalf.
2. **The most basic reset**: confirm the SIM is seated; toggle airplane mode once or reboot—this session at the early stock stage doing this **did not solve it**, so it is only a process of elimination, not a universal fix.
3. **Turn on native VoLTE**: Settings > Network & internet > SIMs > your SIM > VoLTE (paths vary slightly by OS version). This session after flashing GrapheneOS the first two calls stayed in DIALING; after turning on VoLTE in native SIM settings, voice RAT changed from LTE to `NR_SA` (band 78). The stock-stage fix also included turning on VoLTE.
4. **Check the hidden carrier override settings**: see [T11](#t11-no-volte-or-carrier-toggle-in-sim-settings-and-carrier-settings-overrides-is-hidden-in-search). This session in the end, in `Carrier settings overrides`, VoLTE/VoNR/Wi‑Fi calling etc. were set to forced available, overrides were enabled (status “Overrides active”), and actual calls connected. **Changing carrier configuration may affect calls/emergency calls; change it only after you understand and explicitly consent, and record what changed.**
5. **How the stock stage was resolved this session**: the user, personally/with consent, installed Shizuku + Ims, authorized via wireless debugging, and turned on VoLTE; the user then reported “calls, voice, VoLTE all pass.” After OTA the Agent independently placed an actual call to 10010, which connected with timer 00:26 and voice RAT=LTE during the call; hanging up returned to idle—this is direct evidence calls passed at the stock stage. Although `carrier_volte_available_bool` still showed `false`, the actual call succeeded, showing **you cannot conclude from that flag alone**.
6. **How it was resolved after GrapheneOS this session**: the VoLTE helper configuration from the stock stage was wiped, and the first two calls stuck at DIALING. The user installed Ims first, then official Shizuku 13.6 (the list was empty on Android 17 and Ims could not be authorized) → switched to Cinnazuku v0.1 (a fork with the same package name `moe.shizuku.privileged.api`, debug-signed) → then installed PixelVolte5G v1.6 (`com.zt.volte5g`, debug-signed) → finally, with the **native VoLTE switch + Carrier settings overrides** enabled, an actual call to the test number connected (timer 00:12). **This is an observed stack of steps; you cannot simply assert “one particular app fixed it.”** Full timeline and tool risks are in [grapheneos.en.md](grapheneos.en.md) and [T12](#t12-should-you-install-third-party-calling-helpers-such-as-shizuku-ims-or-pixelvolte5g).
7. **Must retest after reboot/OTA/factory reset**: this session after a reboot and an automatic update, `dumpsys` showed `mPersistentOverrideConfigs=null`, `mOverrideConfigs=null`, `shizuku_server` not running, but the native VoLTE switch was still on; the Agent placed another actual call that connected (timer 00:12). **Do not promise the user that override configuration or third-party tools persist**; retest per H2 after every reboot/OTA/factory reset, and if it fails, recheck steps 3–6.
8. **Still failing**: stop, save logs, screenshots, steps already taken, and report as “calls not passed/blocked”; do not repeatedly flash, root, or install tools of unknown origin. Whether to contact the carrier/support or return/exchange is the user's decision.

**What counts as passed**: after actually placing a call, UI/logs reach `ACTIVE` and the timer runs (this session successful calls were 00:26 and 00:12; brief connections of a few seconds do not count as stable), you confirm both sides hear clearly, and hanging up returns to idle. Seeing only `IN_SERVICE`, being able to browse, having installed tools, or the dialer “looking like the call went out” do not count. **After flashing GrapheneOS you must retest an actual call**; the stock result cannot be reused.

**Do not**: dial repeatedly 5 or 10 times while stuck at DIALING; use failed calls as a reason that you “must flash/relock”; change carrier override settings without a backup/confirmation; publish real phone numbers or call recordings.

---

### T11 No VoLTE or carrier toggle in SIM settings and Carrier settings overrides is hidden in search

**What you will see**: going into Settings > Network > SIMs and browsing item by item you see only a VoLTE toggle or very few options, and cannot find carrier enhancements/5G mode and similar settings; yet others mention a “Carrier settings overrides” page.

**Measured path this session**: in the Settings app top **search bar type `carrier`** → the results show **`Carrier settings overrides`** (it is not a regular entry visible by scrolling the SIMs page). Inside you can set VoLTE/VoNR/Wi‑Fi calling availability, 5G mode (Force NSA / SA, etc.); after ticking to enable overrides it shows **“Overrides active”**; `dumpsys` shows records such as `overrideConfig type=2`.

**What to do**

1. First confirm whether you really need to touch it: try the native VoLTE switch and an actual call per [T10](#t10-signal-and-data-work-and-even-in_service-shows-but-dialing-stays-in-dialing-including-after-grapheneos) first. Treat overrides only as a troubleshooting measure, not something done by default.
2. Modify only after **your** informed consent; record the original values before (screenshot), and the new values and status after; do not copy values for other carriers/models from the internet.
3. This session tried setting VoLTE/VoNR/Wi‑Fi calling to Forced available, 5G to Force NSA/SA, and enabling overrides; status became Overrides active; in the end an actual call connected.
4. After reboot/OTA go back in to confirm whether it still applies: this session after the reboot/update `mPersistentOverrideConfigs`/`mOverrideConfigs` became `null`; do not assume persistence; if you want to restore defaults, change the recorded original values back or restore per system settings.
5. Different OS versions/models may lack this entry or use different names/options—go by your actual phone, do not apply this rigidly.

**Risk notice**: forcing carrier configuration is an advanced change and may affect normal calls, incoming calls, emergency calls, or battery use; if unfamiliar with carrier requirements leave it alone first, or ask the carrier. The Agent should not modify it on its own, and cannot guarantee the effect on emergency calls.
**Do not**: treat carrier override configuration as a “one-click mandatory step after flashing”; publish your SIM information/number/carrier account.

---

### T12 Should you install third-party calling helpers such as Shizuku Ims or PixelVolte5G

**Background**: this session at early stock calls stuck at DIALING and the user fixed them with Shizuku + Ims + VoLTE; after flashing GrapheneOS, Ims, official Shizuku, Cinnazuku (same-name Shizuku fork), PixelVolte5G and other tools were used again. **They are not official Google or GrapheneOS components, and the repository bundles no APKs.**

**Risks to know**

- These tools usually need ADB/wireless debugging/Shizuku-level high privileges and can change call/network-related behavior; debug-signed forks/personal projects may update late and come from a single source, with security and privacy risks (a risk surface similar to root, though this session did not root).
- Compatibility is fragile: this session official Shizuku 13.6 could not authorize Ims on Android 17, so Cinnazuku was used instead; PixelVolte5G itself states it does not guarantee persistence. After reboot/OTA/factory reset `shizuku_server` was not running and override configuration was cleared (see T10).
- Some banking/payment/enterprise apps may dislike such debugging components; calls may fail again after removing the tools (because configuration made through them disappears).

**What to do (only after your explicit consent)**

1. Try native settings first: VoLTE switch, Carrier settings overrides ([T10](#t10-signal-and-data-work-and-even-in_service-shows-but-dialing-stays-in-dialing-including-after-grapheneos), [T11](#t11-no-volte-or-carrier-toggle-in-sim-settings-and-carrier-settings-overrides-is-hidden-in-search)); in many cases third-party tools are unnecessary.
2. If you really want to try: obtain APKs only from sources you trust and decide to install yourself; the Agent does not send, bundle, or recommend unknown download links, nor promise results. Record package name, version, and purpose before and after installation; you confirm wireless debugging/authorization.
3. **After installation, still decide only by actual connected calls (ACTIVE + timer + two-way clear audio)**; do not write that calls passed because “Shizuku is running/authorization succeeded/overrides active.”
4. Retest after reboot/OTA/factory reset; if it fails troubleshoot again per T10. Whether to keep tools is your decision: keeping them may maintain the calling configuration; removing them before a return/delivery may restore calls to their original state (reconfiguration may be needed). The Agent does not uninstall/install on its own.
5. In the report's “boundaries/open items” clearly state what was installed, whether kept, which items were not retested; public material carries no account/device identifiers/tool authorization information.

**Do not**: download random “call repair miracle tools” from chat groups/cloud drives; install someone else's APK for the user; promise “works automatically after reboot / permanent”; use third-party tools as a substitute for official unlock/relock procedures.

---

### T13 Red lines stop immediately in these situations

**1. Stop when these symptoms appear; record first, then ask a human**

- `fastboot flashing get_unlock_ability` is not `1` (`0`/empty/unreadable) → **do not unlock**;
- You do not understand the unlock/relock screen confirmation page, or unexpected options appear → take a photo first and ask a human; do not press volume keys randomly;
- State after relocking does not match expectations: stock should be `locked=1/green/locked`; GrapheneOS should be `locked=1/yellow/locked`; if `red` appears, it is still `orange/unlocked`, it cannot power on, reboots repeatedly, or shows a black screen with no response → stop immediately, preserve the scene, do not keep flashing/locking;
- The phone asks for PIN, password, Google account, SMS verification code → you handle it personally; the Agent does not guess, record, or ask for them;
- OTA reports an error/installation fails/noticeably abnormal heat or an overheating warning → stop, record the error and time, do not repeatedly retry;
- Dialing stays at DIALING, calls fail → stop repeated redialing; check per [T10](#t10-signal-and-data-work-and-even-in_service-shows-but-dialing-stays-in-dialing-including-after-grapheneos); never judge hardware from a single failure;
- Evidence shows serial numbers, IMEI, phone numbers, accounts, faces, Wi‑Fi names, IPs, etc. → pause sharing; redact per [Privacy and Cleanup](privacy-and-cleanup.en.md);
- The user says they want to stop, want a return/exchange, are short on time, or feel uncomfortable with a step → stop immediately; simply write clearly what is done and what was not tested.

**2. Commands/actions you must never run (this project's red lines)**

- ❌ `fastboot flashing unlock_critical`;
- ❌ `fastboot oem ...`, `fastboot erase ...`, hand-typed individual `fastboot flash ...`, flashing third-party/unknown-origin images;
- ❌ Relocking on a non-complete stock system (modified partitions, rooted, non-official OS installed);
- ❌ After a failed relock, repeatedly unlocking/relocking/flashing “until it turns green”;
- ❌ Without your explicit consent: unlocking, relocking, flashing, factory reset, wiping data, or uninstalling helper apps that may affect calls;
- ❌ Sending user passwords, verification codes, accounts, proxy subscriptions, raw logs/screenshots/faces/serial numbers to public repositories or chat;
- ❌ The Agent changing Wi‑Fi/VPN/proxy configuration on its own, or deciding for the user to continue downloading on a metered network;
- ❌ Deleting the user's personal photos, unknown files, or system packages;
- ❌ Using “unofficial shortcuts/unlock tools/cracks” in place of official platform‑tools and official images.

**3. How to write reports when problems occur**

- Start with the current state: which step, when, what exact text/state was seen, what has been done;
- Separate statuses `fail` / `blocked` / `not_tested`: only clear device failure evidence is `fail`; insufficient environment/information is `blocked`; not done is `not_tested`; **do not write any of them as pass**;
- Matters needing a user decision (whether to continue, flash, install helper tools, factory reset) go in a separate “Waiting for user decision” section; do not decide for the user.

---

## Appendix: Quick Answers to Common Questions

**Q: After reboot `adb devices` is empty—should I restart the adb server or change the cable?**
First look at which stage the screen is at: normal during boot animation/wizard, just wait; in the bootloader use `fastboot devices`; only if it is still empty on the home screen check cable/USB mode/authorization.

**Q: `oem_unlock_allowed` is null—does that mean unlocking is impossible?**
No. Go by whether `fastboot flashing get_unlock_ability` is `1` in the bootloader (T5).

**Q: Relocked stock is green; why is relocked GrapheneOS yellow?**
The two use different AVB public keys; green/yellow both mean locked and verification passed, only the root of trust differs. GrapheneOS's yellow is expected; do not flash randomly to make it green (T7).

**Q: IN_SERVICE shows and internet works—why cannot I make calls?**
Registration/data and voice calls are not the same thing. Whether VoLTE is provisioned, carrier configuration, and helper tools all matter; go by an actual connected call reaching ACTIVE and clear audio (T10).

**Q: After the OTA upgrade Google will not open—is the phone broken?**
First check whether the proxy stopped and whether Wi‑Fi auto-connected to a metered network; this session it was a network/proxy environment issue (T8).

**Q: How do Group C (unlock → relock) and Group J (flash GrapheneOS) relate?**
There is no ordering dependency. C is an optional “can unlock and also relock to stock” verification; J is an advanced flash chosen separately after the breakpoint, with the official process including unlock/relock itself. Both are off by default and each needs explicit consent; J also needs a second confirmation for wiping data.
