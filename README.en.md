# Pixel Verification · pixel-verification

> **Language:** [中文](README.md) | **English**

> A Google Pixel verification skill for **people + AI agents** working together: first choose what you actually want checked, then get started; let automation collect evidence where it can, and explicitly assign a human to whatever needs eyes; finish with a report that is **evidence-based and clearly bounded**.

This repository distills the full, bumpy journey of one real Pixel 8—from unboxing to stock-system OTA and then GrapheneOS—into reusable prompts, checklists, lightweight scripts, and templates. It is **not a "one-click, fully automatic diagnostic"**, and it does **not** promise to find every problem.

> **Chinese documentation** starts at [README.md](README.md); every guide has a Chinese counterpart in the same directory.

- Current status: **v0.1 public release**. The scripts have not been re-run against a real device in this repository; the measured evidence in these pages comes from one real Pixel 8 verification. All four screenshots and all text were reviewed and approved for public release by the owner (see [PRIVACY-REVIEW.en.md](PRIVACY-REVIEW.en.md)); maintained at: <https://github.com/wh1tea/pixel-verification>.
- The repository does **not** bundle <code>platform-tools</code>, firmware images, third-party APKs, signing keys, or any personal raw logs.

---

## What this repository helps with

- **Nothing gets missed—but this is not a test-everything suite**: checks are grouped A–K; before starting, the Agent asks in one go which ones you want and which you don't—**anything you skip is not asked about again, and is never quietly tested anyway**.
- **"Looks normal" never becomes "passed"**: every result distinguishes "observed", "user-confirmed", "not tested", "skipped", "failed", and "not applicable".
- **Never charges ahead with dangerous operations**: unlocking, wiping data, and flashing require a separate explanation of the risks and explicit consent; **after stock-system verification there is a mandatory human breakpoint where you decide whether to flash GrapheneOS**.
- **Saves tokens**: anything a script can compute is not pasted as a huge image; raw evidence goes to disk, and the conversation carries only summaries, anomalies, and items awaiting your confirmation; long waits come with expected durations and sparse-polling rules.
- **Usable by beginners**: start with the [Beginner's Guide](docs/beginner-guide.en.md). Terms are explained, and you are not expected to write code.

## Scope and limits

| Item | Notes |
|---|---|
| Tested baseline | **Pixel 8, codename shiba, 8 GB + 128 GB, international GPJ41**; one complete verification run: stock Android 15 → Wi‑Fi OTA to Android 17 → GrapheneOS flashed with authorization. |
| Expected to be adaptable | Pixel 8a, Pixel 9 / 9 Pro, and similar models that also use Android + fastboot; the workflow, checklists, and prompts are a reference, **but have not been verified on hardware**—hardware specs, camera, OTA UI, and carrier VoLTE paths may differ, so probe first before applying anything. |
| Not guaranteed | Does not guarantee detection of every refurbished/modified/fraudulent device, and does not replace official diagnostics or warranty; it only systematizes visible evidence, human observation, and risk points. |
| Platform | The helper PowerShell scripts are for Windows; the core checklists and prompts do not depend on Windows. On Linux/macOS, use the official adb/fastboot tools and official documentation directly; do not copy the Windows paths. |
| Carriers/regions | Strongly tied to carrier, model, and region. The mainland-China VoLTE experience in this repository is only **one measured data point**, not a general network-setup tutorial. |

## Quick start (for first-time users)

1. **Bring your own tools**: install Android SDK Platform-Tools from Google's official Android developer website, and confirm that `adb` and `fastboot` run in your terminal. The repository ships no binaries. Optional: Python + Pillow for the screen image analysis script (not required).
2. **On the phone, turn on Developer options → USB debugging**, and connect it to the computer with a USB cable; if an RSA authorization prompt appears on the phone, tick "Always allow" and allow it. Whenever a step needs a human tap, the Agent should stop and tell you where to tap.
3. **Have the Agent read this repository**. Copy the prompt from [prompts/agent-quickstart.en.md](prompts/agent-quickstart.en.md), or say directly to the Agent:
   > Please read SKILL.en.md in this repository first and start the Pixel verification workflow. First ask me which checks I want; do not modify the phone; tell me explicitly whenever you need me to do something.
4. **Answer the pre-kickoff questions**: the Agent should present the choices in the [Checklists](docs/checklists.en.md); for beginners we recommend the non-destructive **A, B, D, E, F, G, H, I**. C (unlock → relock) and J (flashing GrapheneOS) are off by default and require separate, explicit authorization.
5. **Follow along and confirm**: the Agent handles read-only collection, script calculations, and evidence archiving; how the screen looks, camera focus, touch feel, and actual calls must be seen or tried by you. Whenever you need to tap the screen, plug/unplug USB, switch networks/proxies, enter a password, or press the volume keys, the Agent should stop first and explain.
6. **Read the report and decide**: when done, review the Agent's report and <code>verification/state.json</code>. **Completing stock-system verification is a breakpoint: whether to flash GrapheneOS is your decision, not a default next step.**
7. **Wrap up**: follow [Privacy and Cleanup](docs/privacy-and-cleanup.en.md) to clean up test artifacts and permissions, and decide whether to keep or turn off debugging.

For a more detailed walkthrough, including how to perform each check and its pass criteria, see the [Beginner's Guide](docs/beginner-guide.en.md) and [Checklists](docs/checklists.en.md). The Agent execution protocol is in [SKILL.en.md](SKILL.en.md).

## The workflow at a glance

```text
A Appearance → B Read-only baseline → (optional: C Unlock/relock, or skip it)
         → D Screen → E Camera → F Charging → G Sensors and more → H Network/Calls → I OTA
         → Produce the stock-phase report
         → [HUMAN BREAKPOINT] Keep stock / return or exchange / explicitly choose to flash GrapheneOS
                          └─ Only if "flash" is chosen → J (another confirmation of data wipe is required; see docs/grapheneos.en.md)
         → K Cleanup and handover
```

> **About the breakpoint (hard rule)**: even if A–I are all green—even if you said at the start that you wanted "a full verification" or "to test the unlock capability"—the Agent must still stop at the breakpoint and ask "Do you want to flash GrapheneOS?". Only if you **separately and explicitly choose flashing after seeing the report** may the Agent proceed to J; J must not be treated as a default next step, and the Agent must not decide on its own to unlock or flash. Flashing still wipes data, so the scope and backups must be confirmed.

## Check groups and who does what

| Group | What it covers | Who does it | Recommended by default? |
|---|---|---|---|
| A Unboxing and appearance | Packaging/seals/body/screen scratches, accessories | **Human**: look and photograph for evidence | Recommended |
| B Read-only identity and baseline | Model and codename, OS version, lock state, boot chain, battery health readings; optional check of unlock eligibility | **Agent**: read-only adb / fastboot queries | Recommended; cheapest |
| C Bootloader unlock → relock | fastboot unlock, wipe, re-enable debugging, relock verification | Human confirms with button presses + Agent directs; **wipes data, risky** | Only when explicitly needed |
| D Screen | Solid colors, grid, refresh rate, lowest-brightness appearance/flicker | Agent prepares images + **human** looks | Recommended (PWM-sensitive items can be skipped) |
| E Camera and video | Main/ultrawide/front camera, close-up focus, 4K recording ≥1 minute | **Human** shoots and observes + Agent checks files | Recommended |
| F Charging and battery | Battery level/health readings, 30-minute charge from 20%, wireless/reverse (only if accessories are available) | **Human** plugs in the charger and observes + Agent records | Recommended (mark not tested if accessories are missing) |
| G Sensors/touch/audio/vibration/fingerprint | Accelerometer, gyroscope, light, proximity, touch trace, speakers, microphone, vibration, fingerprint | Mixed: **human** tries + Agent reads the records | Recommended |
| H Calls/mobile network/Wi‑Fi/Bluetooth | SIM data, actual dialing/VoLTE, Wi‑Fi 2.4/5 GHz, Bluetooth headset | **Human** inserts the SIM/dials/connects; Agent checks status and records actual results | Recommended |
| I System update (OTA) | Check, download, install, reboot, confirm up to date | Agent directs/observes; **human** taps buttons/authorizes networks when needed | Recommended; needs a working network and time |
| J GrapheneOS flashing | Unlock → verify official image signature → flash-all → relock → usability checks | **Only if explicitly chosen at the breakpoint**; human presses volume keys; see [Guide](docs/grapheneos.en.md) | Not by default; advanced, optional |
| K Cleanup and handover | Uninstall test apps, delete test files, turn off debugging, restore settings, privacy review | Agent lists items; **human** approves, then Agent or human executes | Mandatory closing step |

See [docs/checklists.en.md](docs/checklists.en.md) for detailed steps for each group, pass criteria, and which items are only user-confirmed.

## Key safety red lines

- **Never unlock, wipe data, flash, relock, or factory-reset without consent.** Explain the consequences first, then ask; treat "permission" and "confirmed data wipe" as two separate things.
- **Relocking has preconditions.** Only consider relocking on a complete official stock system (expected locked=1 / green) or a GrapheneOS install completed by following the official steps. Do not lock halfway through a flash, and do not lock over a third-party or unknown-origin image—the device may fail to boot.
- **Trust only official installation packages and official steps.** When flashing, read the [official GrapheneOS installation instructions](https://grapheneos.org/install/cli) directly; this repository's guide is supplementary only. Verify hashes and signatures; we do not mirror, bundle, or download anything from unknown sources on your behalf.
- **The Agent does not touch passwords, accounts, payments, SMS verification codes, or proxy configuration.** If signing in/out of accounts, switching networks, configuring proxies, plugging in USB cables, or tapping confirmation buttons on the phone is needed → stop and hand it to the human.
- **Do not substitute a successful status query for functional verification.** For example, a mobile network being registered (IN_SERVICE) does not mean calls connect; you must actually place a call and see the call timer. Whether VoLTE works is determined by a real call, not just some boolean in carrier_config.
- **Do not upload raw evidence.** Logs and screenshots may contain serial numbers, IMEI, phone numbers, SIM identity, Wi‑Fi names, IP/MAC addresses, notifications, accounts, faces, and raw microphone audio. Keep them local by default, and redact before sharing.

## About the screenshots (reviewed and approved by the owner)

The three "stock system update" screenshots below come from the stock system before flashing (the "update available" and "download in progress" screens are the Android 15 UI; the "up to date" screen is after the OTA to Android 17); the fourth is the GrapheneOS home screen after first boot. All were voluntarily provided by the repository owner and reviewed and approved for public release on 2026-12-17. See [PRIVACY-REVIEW.en.md](PRIVACY-REVIEW.en.md) for a screenshot-by-screenshot description, risks, and the approval record.

| Stock: update available | Stock: downloading and installing | Stock: up to date | GrapheneOS home screen |
|---|---|---|---|
| <img src="assets/screenshots/stock-system-update-available.png" width="150" alt="Stock system update available"> | <img src="assets/screenshots/stock-system-update-progress.png" width="150" alt="Stock update installation progress"> | <img src="assets/screenshots/stock-system-update-uptodate.png" width="150" alt="Stock system is up to date"> | <img src="assets/screenshots/grapheneos-home.png" width="150" alt="GrapheneOS home screen"> |

- Images illustrate the UI only; they do not represent every Pixel or every Android/GrapheneOS version.
- We have **not** put any raw screenshots containing faces, IMEI, phone numbers, notification contents, or SSID/BSSID/IP/MAC into the repository.
- [assets/screen-test-images/](assets/screen-test-images/) contains script-generated solid-color and grid test images that you can use freely; [assets/screenshots/README.en.md](assets/screenshots/README.en.md) summarizes the source of each screenshot.

## Save tokens, and stay calm through long waits

One measured stock OTA used **3.18 GB in 22 min 49 s** (about 2.3 MB/s), and the reboot to a fully booted system took about **1 min 25 s**; the official GrapheneOS <code>flash-all</code> took **158.9 seconds** in our test. Different networks, mirrors, and versions can vary widely.

- The Agent should first tell you how long something may take and which "no response" moments are normal (for example, adb cannot see the device during a reboot), then wait with **sparse polling/background tasks** instead of hammering status queries every second or taking repeated screenshots.
- This does not "cancel" the wait; it spends tokens where judgment is needed. The full strategy, state templates, and examples are in [docs/agent-wait-and-token.en.md](docs/agent-wait-and-token.en.md).
- The script [scripts/wait_for_boot.ps1](scripts/wait_for_boot.ps1) can wait at a low frequency until boot completes; [scripts/collect_readonly.ps1](scripts/collect_readonly.ps1) collects the whole read-only baseline in one pass, so routine conversation only needs summaries.

## Repository layout

Every Chinese document has an English version with the same name plus `.en.md` in the same directory (at the root: README.en.md, SKILL.en.md, PRIVACY-REVIEW.en.md).

```text
pixel-verification/
├── README.md / README.en.md      Chinese / English overview and quick start
├── SKILL.md / SKILL.en.md        Execution protocol for Agents (the hard rules live here)
├── PRIVACY-REVIEW.md             Screenshot/privacy review and approval record
├── LICENSE                       MIT
├── prompts/
│   └── agent-quickstart.md       Kickoff prompt to copy to your Agent
├── profiles/
│   ├── pixel8-shiba.md           Tested-device baseline; do not apply its numbers to other models
│   └── other-pixels.md           Probing approach for 8a/9 etc. ("expected to work, not verified on hardware")
├── docs/
│   ├── beginner-guide.md         Beginner walkthrough
│   ├── checklists.md             Detailed A–K checklists, pass criteria, human/automation split
│   ├── troubleshooting.md        Common problems and troubleshooting
│   ├── privacy-and-cleanup.md    Privacy, redaction, and phone cleanup
│   ├── grapheneos.md             Optional advanced track: official flashing + the J breakpoint + post-flash calling lessons
│   └── agent-wait-and-token.md   Waiting/polling/token-saving protocol
├── scripts/                      General read-only collection/waiting/analysis helpers (see scripts/README.en.md)
├── templates/
│   ├── state.json                Single source of truth for progress and results (copy to the user's directory)
│   └── report.md                 Verification report skeleton
└── assets/
    ├── screenshots/              Four screenshots approved for public release by the owner
    └── screen-test-images/       Solid-color/grid test images (free to use)
```

## Scripts are assistants, not judges

- [collect_readonly.ps1](scripts/collect_readonly.ps1): read-only baseline collection; refuses to run blindly when the target serial is not in `adb device` state; does not change settings, install anything, or reboot.
- [wait_for_boot.ps1](scripts/wait_for_boot.ps1): low-frequency wait for sys.boot_completed after a reboot/OTA; exits on timeout and does not pester the phone repeatedly.
- [run_official_flash.ps1](scripts/run_official_flash.ps1): optional advanced wrapper that only invokes the **unmodified** official flash-all.bat; dry-run by default, requires an explicit -Execute, and keeps stdout/stderr logs. Not required for beginners.
- [analyze_screen_colors.py](scripts/analyze_screen_colors.py) and [analyze_touch_trace.py](scripts/analyze_touch_trace.py): turn color-patch screenshots/touch traces into summaries so large images do not have to be pasted into the conversation; results only assist human judgment.
- For each script's parameters and dependencies, see [scripts/README.en.md](scripts/README.en.md). **They have not been re-regressed on real hardware on every machine/Pixel model before release**; read the code first, dry-run first, and stop on failure—do not force it.

## Where the measured records come from

This repository grew out of one real verification session (2026-12-17, Asia/Shanghai, one Pixel 8). Raw logs and personal reports stay on the owner's machine and are **not published with the repository**. The repository keeps only:

- reusable steps and templates;
- de-personalized numbers (for example, battery 4,478,000 / 4,550,000 µAh ≈ 98.4%; OTA 3.18 GB / 22m49s; flash-all 158.9s);
- a small set of screenshots approved by the owner (see above);
- GrapheneOS version/hash information from public sources (the official pages are authoritative and may be out of date).

Key lessons: **unlocking alone does not mean the system is usable; the locked state after relocking varies by OS; VoLTE configuration may stop working after flashing; after a reboot/OTA, confirm real calls again.** See [docs/grapheneos.en.md](docs/grapheneos.en.md) and [docs/troubleshooting.en.md](docs/troubleshooting.en.md) for details.

## Contributing

- Have hands-on records for another Pixel model? Add or extend a model baseline under profiles/ and state which parts were measured and which are only official specs.
- Found a problem? Include the steps, what you expected, what actually happened, and the key output after redaction; **do not post raw, unredacted dumpsys/logcat/screenshots**.
- Changing scripts? Dry-run first, keep read-only defaults and explicit gates for dangerous operations; do not add code that auto-downloads firmware/APKs, auto-unlocks/relocks, or bypasses accounts or locks.

## Disclaimer and collaboration statement

This is a community project and is **not affiliated with or endorsed by Google, the GrapheneOS project, any carrier, or any third-party tool author**. Flashing, unlocking, relocking, third-party APKs, and modifying system configuration can all cause data loss, changes to warranty coverage, security risks, or a device that will not boot; the operator bears the risk. If you are unsure, stop at the stock-verification conclusion and do not perform high-risk steps. Third-party tools (such as Shizuku, Ims, PixelVolte5G, etc.) are mentioned/warned about only in the guide and are **not distributed with the repository**.

[MIT License](LICENSE) © 2026 wh1tea · Source: [github.com/wh1tea/pixel-verification](https://github.com/wh1tea/pixel-verification)
