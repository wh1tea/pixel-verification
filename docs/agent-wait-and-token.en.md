# Agent Waiting and Token-Saving Protocol

> **Language:** [中文](agent-wait-and-token.md) | **English**

> Applies to: human–agent collaboration when using an Agent (or AI assistant) for Pixel verification, OTA, and advanced GrapheneOS operations.
> Goal: **keep waiting, logs, and screenshots on the local machine, and spend tokens on judgment, anomalies, and places where a human decision is needed.** Saving tokens does not mean skipping steps, and certainly does not mean skipping safety confirmations.
> All durations and percentages in this document are measured references from one Pixel 8 on 2026-12-17; they are **not guarantees or timeout standards**.

## 0. Rules on One Page

1. **Ask once at intake**: one set of questions plus an optional matrix (A–K); do not drip-feed repeated questions.
2. **`verification/state.json` is the single source of progress**: do not rely on chat memory; update it after each phase.
3. **After the stock report, you must stop at the human breakpoint "whether to flash GrapheneOS"**; J is not a default next step, waiting for the user is not a timeout task, and there is no "continue automatically when the time is up".
4. **Announce long operations beforehand**: roughly how long to wait, which "no response" states are normal, and when to call a human; saying so up front reduces anxiety and useless polling.
5. **Poll sparsely; do not busy-wait**: use `wait_for_boot.ps1` for reboots (300–600 second timeout, poll every 5–10 seconds); watch `update_engine` progress for OTA; do not query every second or refresh screenshots continuously.
6. **Only call it stuck at a threshold**: after 5–10 minutes with no new progress, check charging/network/screen again; a timeout usually means only "unknown/blocked", not proof of failure, and you should certainly not repeatedly reboot/retry.
7. **While the official `flash-all` runs, never touch the phone, run concurrent adb/fastboot commands, start it a second time, or relock midway**; even though this run measured 158.9 seconds, you must not interrupt it when that time is reached.
8. **Keep screenshots only at milestones**; keep raw logs/large images local, and let the Agent see only key lines or script-computed summaries.
9. **Preserve evidence states**: do not go back and redo `skipped` items, do not pass `pass_user_confirmed` off as first-hand observation, and do not delete failure records just because something succeeded later.
10. **Never transmit passwords, verification codes, or 2FA through chat**; the user enters them on the phone, and they are not written to logs.

## 1. Ask Once at Intake: Optional Check Matrix

The Agent presents the optional matrix in a single message; if the user asks only for one individual item, do only that item—do not push the whole set. For a full-device verification: **A and B are the minimum required for everyone, and K is the required wrap-up** (consistent with the [checklist](checklists.en.md)); for a first run the recommendation is A, B, D–I, plus wrap-up K; **C and J are not selected by default**. When the user says "test everything", restate: C unlock/relock (wipes data) and J GrapheneOS flashing are destructive/flashing operations—are they explicitly included? **"Test everything" does not mean consent to C or J.**

| Group | What it does | Role and recommendation | Who does it |
| --- | --- | --- | --- |
| A Unboxing and appearance | Packaging, body, screen scratches, accessories | Required (minimum for everyone) | **Human** looks and photographs |
| B Read-only identity and baseline | Model/codename, OS, lock state, battery readings, etc. | Required (minimum for everyone; cheapest) | **Agent** read-only collection |
| C Unlock → relock | Unlock, wipe, re-enable debugging, verify relock; optional destructive step | **Not by default**; only when explicitly needed | Human presses volume keys + Agent directs |
| D Screen display | Solid colors, grid, refresh rate, subjective appearance at minimum brightness | Recommended (first run; can skip if PWM-sensitive) | Agent prepares + **human** looks |
| E Camera and video | Each lens, close-up focus, 4K recording | Recommended (first run) | **Human** shoots + Agent checks files |
| F Charging and battery | Charge/health readings, charging for a while, accessory items | Recommended (first run; untested if accessories are missing) | **Human** plugs in and observes + Agent records |
| G Sensors/touch/audio/vibration/fingerprint | Try each one | Recommended (first run) | Human tries + Agent reads records |
| H Calls/mobile network/Wi‑Fi/Bluetooth | Actual call, network, Bluetooth | Recommended (first run) | **Human** inserts SIM/places calls/joins network + Agent checks status |
| I System update OTA | Check, download, install, reboot, confirm up to date | Recommended (first run; needs network and time) | Agent directs/observes, **human** taps buttons |
| J GrapheneOS flashing | Unlock → official signature verification/flash-all → relock → retest | **Not by default**; only via an explicit choice at the breakpoint after the stock report | Human presses volume keys + Agent; see [guide](grapheneos.en.md) |
| K Wrap-up cleanup and delivery | Uninstall test apps, delete test files, restore settings, privacy review | Required wrap-up | List items; do after the **human** agrees |

**Template for asking everything in one message** (adapt to your own voice; do not send item by item):

```text
I can run these checks without touching phone settings at first: A and B are the minimum required, K is the final wrap-up, and everything else is optional as needed:
A unboxing and appearance; B read-only baseline and identity; C unlock → relock (wipes data; not done by default);
D screen display; E camera/video; F charging/battery; G sensors/touch/audio/vibration/fingerprint;
H calls/mobile network/Wi‑Fi/Bluetooth; I system update OTA; J GrapheneOS (not by default; requires a separate later choice); K wrap-up and cleanup.
For a first run I recommend A, B, D–I, plus final wrap-up K; C/J are not done by default.
Please tell me in one go:
1) Model/codename (if unsure, a read-only probe is fine); what you bought it for (keep / 7-day return / second-hand / troubleshoot an issue);
2) Which groups? If you do not specify, I will use the recommended set (A, B, D–I, plus wrap-up K). Saying "test everything" does not include C or J by default;
3) Are you available near the phone now? Do you have a USB cable, Wi‑Fi, SIM card, Bluetooth headphones, charger, etc.?
4) Which checks have you already done that you do not want repeated?
5) How long can you accept? OTA download and installation may take 20–40 minutes or longer, and you do not have to keep watching.
```

Record the answers in `intake` and the corresponding `checks` of [templates/state.json](../templates/state.json); do not invent "all confirmed" on the user's behalf.

## 2. `verification/state.json`: The Single Source of Progress

Copy `verification/state.json` from the template in the **user's current working directory** (not in this repository); keep raw evidence in `verification/logs/` (images may go in `verification/test-assets/`) and the report at `verification/report.md`. Do not write user evidence back into the repository. The template's top-level fields (`schema_version: 1`) are as follows; **do not invent a second state file or rename fields**:

| Field | Purpose / how to write it |
| --- | --- |
| `created_at` / `updated_at` | ISO 8601 with time zone, e.g. `2026-12-17T18:37:49+08:00` |
| `user_goal` | The user's purpose (keep / return window / second-hand, etc.); one sentence is enough |
| `artifacts_dir` | Default `verification` |
| `device` | Alias, model, codename, SKU, OS version, build, patch; leave `serial_local_only` as `null` normally, and if kept, only in local state and never public; `transport` starts as `none` |
| `intake` | `chosen_groups`, `skipped_groups`, `human_available_now`, items already tested, notes |
| `current_step` | Current phase (e.g. `intake`, `B.readonly`, `I.ota_downloading`, `awaiting_grapheneos_decision`); free text |
| `breakpoint` | `name: "grapheneos_decision"`, `status`, `prompted_at`, `decision`, `backup_and_wipe_confirmed`, `confirmed_at`, `note` |
| `destructive_consents` | Record of separate consent for each unlock/relock/data wipe/factory reset (do not bundle C/J with other consent) |
| `checks.A`–`checks.K` | For each: `title`, `status`, `mode` (`human`/`agent`/`mixed`), `summary`, `evidence` (array of relative paths), `notes` |
| `next_human_action` | What you are currently waiting for the user to do; `null` if none. Write it as one concrete action |
| `timeline` | Append-only timeline, e.g. `{"at": "<ISO time>", "event": "<one-sentence fact>"}`; keep failures/rollbacks |
| `cleanup` | `planned`, `done`, `items`; what is cleaned up is test artifacts/permissions, not user data |
| `privacy` | Defaults `raw_artifacts_local_only: true`, `shared_after_redaction: false` |

**Use only these status words** (from SKILL): `pending` not started, `in_progress` in progress, `pass_observed` observed passing in this run, `pass_user_confirmed` user confirmed (not independent verification), `fail`, `blocked`, `not_tested`, `skipped`, `not_applicable`. Do not write `skipped`/`not_tested` as pass.

**What to do on each update**: read the current state → change `updated_at` → update `current_step` and the matching `checks` fields `status/summary/evidence/notes` → append one entry to `timeline` → does it need a human? If yes set `next_human_action`, otherwise `null` → save. Summaries contain only conclusions and numbers; keep long logs local and record relative paths in `evidence`.

### 2.1 Example Update: Stock Report Shown to User, Paused at GrapheneOS Breakpoint

This is only an excerpt; fields not shown keep their original values. The template gave `breakpoint.status` only the initial value `pending`; the convention here is `pending` while undecided and `decided` after an explicit decision (field names unchanged; the facts are in `decision`/`confirmed_at`). The template does not fix the structure of `timeline` elements; this document consistently uses the example's `at`/`event`.

```json
{
  "updated_at": "2026-12-17T16:10:00+08:00",
  "current_step": "awaiting_grapheneos_decision",
  "breakpoint": {
    "name": "grapheneos_decision",
    "status": "pending",
    "prompted_at": "2026-12-17T16:10:00+08:00",
    "decision": null,
    "backup_and_wipe_confirmed": false,
    "confirmed_at": null,
    "note": "Stock report shown; waiting for the user to choose one of three options. J is not authorized: nothing downloaded, not unlocked."
  },
  "checks": {
    "J": {
      "title": "GrapheneOS flashing (optional advanced)",
      "status": "pending",
      "mode": "mixed",
      "summary": "",
      "evidence": [],
      "notes": "Mandatory breakpoint awaiting the user's separate explicit choice; not a default next step"
    }
  },
  "next_human_action": "After reading the stock report, choose: ① keep stock ② return/exchange ③ explicitly choose to flash GrapheneOS (also confirm backup / consent to wiping)",
  "timeline": [
    {"at": "2026-12-17T16:10:00+08:00", "event": "Stock report shown; entered the mandatory breakpoint; J not started"}
  ]
}
```

Handling after the user replies:

- Choice ① keep stock: change `breakpoint.status` to `decided`, make `decision` state "keep stock (do not flash)", change `checks.J.status` to `skipped`, and move to K; do not try to persuade again.
- Choice ② return/exchange: change `breakpoint.status` to `decided`, record the choice clearly in `decision`; do not enter J; change `checks.J.status` to `skipped` and note that the user did not choose it, keeping the phone stock and locked.
- Choice ③: first record the explicit choice and change `breakpoint.status` to `decided`; **then** ask whether they have backed up and whether they agree to wiping. If this has not yet been reconfirmed, `backup_and_wipe_confirmed` is still `false`, `checks.J` stays `pending`, and flashing must not begin. Only after the second confirmation set `backup_and_wipe_confirmed` to `true`, fill `confirmed_at`, move `checks.J` to `in_progress`, and proceed per the [guide](grapheneos.en.md).
- No reply or an ambiguous reply: stay `pending`; if the user changes their mind or backs out, update `decision` and related status per the new choice, and do not continue on the old choice; **under no circumstances continue automatically just because time has passed**.

### 2.2 Example Update: OTA Downloading (Wait on the Machine, Do Not Nag the Person)

```json
{
  "updated_at": "2026-12-17T18:42:14+08:00",
  "current_step": "I.ota_downloading",
  "checks": {
    "I": {
      "title": "System update OTA",
      "status": "in_progress",
      "mode": "mixed",
      "summary": "Started downloading and installing the ~3.18 GB update; update_engine about 16% (~0.52 GB), not complete",
      "evidence": ["logs/ota-progress-summary.txt"],
      "notes": "Read-only observation; page wording does not mean download is complete; keep watching progress at low frequency"
    }
  },
  "next_human_action": null,
  "timeline": [
    {"at": "2026-12-17T18:37:49+08:00", "event": "System update page shows a 3.18 GB update is available"},
    {"at": "2026-12-17T18:38:20+08:00", "event": "User tapped download and install"},
    {"at": "2026-12-17T18:42:14+08:00", "event": "update_engine about 16%, download continuing"}
  ]
}
```

## 3. Before Long Operations: Announce the Expected Wait

**Template**:

```text
Next I will do <operation>. The reference from this observed run is about <x; write a range if needed>; in practice it may be faster or slower, and is not guaranteed.
During it you may see <normal behavior, e.g. no response / adb does not see the device during reboot>; this is normal.
<What you need to do now / you do not need to keep watching>.
I will <check every N minutes / wait with a script / report only when the phase changes>; if it is not ready after <threshold>, I will check first and then decide, without repeatedly rebooting or retrying.
```

| Scenario | Reference measured in this run (single observation) | Normal behavior / what not to do |
| --- | --- | --- |
| Stock OTA (~3.18 GB) | Download + installation **22 min 49 s** (~2.3 MB/s); tapping reboot to `boot_completed=1` about **1 min 25 s** | Heavily affected by the network; expect 20–40 minutes or even longer at first. Keep it charging; do not switch networks repeatedly; do not tap check-for-update or take screenshots every few seconds. |
| GrapheneOS official `flash-all` | **158.9 seconds**, exit code 0 | Not a timeout standard; **do not touch the phone, unplug, run concurrent queries, or kill the process just because 158 seconds passed while it runs**. |
| Unlock / relock and first-run wizard | Unlock to USB debugging enabled again took roughly a dozen-plus minutes (including the user wizard); after relocking you still wait for first boot | Most of the time is user actions/network; do not press volume keys for the user and do not rush them. |
| Waiting for boot after reboot/OTA | Several observations took about 1 minute to 1 min 25 s | `adb devices` being empty during reboot is normal; use `wait_for_boot.ps1` with a 300–600 second timeout. |

## 4. Sparse Polling: Let the Script Wait, Do Not Busy-Wait

### 4.1 `scripts/wait_for_boot.ps1` (wait for boot after reboot/OTA)

The interface is defined by [scripts/README.md](../scripts/README.en.md):

- Parameters: `-Serial` (optional; auto-selects only when exactly one device in `device` state is visible), `-Adb`, `-TimeoutSeconds` (default 300), `-PollSeconds` (default 8).
- It waits for `adb shell getprop sys.boot_completed` to be `1`; absence of the device, or `offline`/`unauthorized`/`recovery` states during a reboot, are ignored by polling.
- Exit code `0`: booted, prints `BOOT_OK=1` etc.; `2`: timeout (also `BOOT_OK=0`), or more than one device during auto-selection; `adb` missing / invalid arguments, etc. produce a non-zero error.
- It **does not reboot or change settings**; it sleeps until the next interval and performs read-only queries.

Example (PowerShell; `scripts` is the path shipped with the repository—in practice use your clone location):

```powershell
pwsh -File .\scripts\wait_for_boot.ps1 -TimeoutSeconds 300 -PollSeconds 8
```

**How the Agent should use it**: run the polling in the background / let the script run by itself, and **do not feed every 8-second output into the context**; read the result when the process ends or the phase changes (`BOOT_OK=...`, `WAITED_SECONDS=...`, or the timeout notice). Suggested timeout 300–600 seconds and polling every 5–10 seconds; a timeout does not mean "bricked"—first check the phone screen, battery, cable, and driver before deciding the next step, and do not immediately switch scripts and start over.

### 4.2 For OTA download/installation, watch `update_engine`, not screenshots

You can read `update_engine` logs at low frequency (`logcat -d -s update_engine`); the key lines look like:

```text
Completed 804/878 operations (91%), 3000226987/3183774722 bytes downloaded (94%), overall progress 92%
```

This run judged progress precisely from these percentages and byte counts. **Check once every 2–3 minutes or when the phase changes**; when normal, report only "about x%, still downloading/installing, no anomaly"—do not flood the chat with logs.

### 4.3 When does it count as "possibly stuck"?

- Check again only after **5–10 minutes with no new progress** (not when nothing changed for 30 seconds). First check: charging/battery, whether the network is still connected, whether the screen is on/stuck, whether log timestamps still advance; keep the exact on-screen error for the user.
- Do not secretly kill update_engine, reboot to recovery, force-reboot, reflash, or switch networks just because a wait timed out. Leave the OTA waiting outcome to the user; if it is still unclear, mark `blocked` and report what is known.
- `blocked` means "cannot continue right now/unknown"; do not write it as `fail`, and certainly do not write unverified things as passing.

## 5. OTA: Which Line Means Completion

Observed timeline from this run (reference only):

1. At 18:37:49 the update page showed an update of about **3.18 GB**; at 18:38:20 the user tapped download and install.
2. At 18:38:29 the page showed "installing system update / downloading and installing update"—**this does not mean the download has finished**; the page combines downloading and installing.
3. At 18:59:54 `update_engine` showed download 100% (3,183,774,722 bytes)—**still not completion**.
4. At 19:01:09 `PostinstallRunnerAction ErrorCode::kSuccess`, `Processing Done`, and `Update successfully applied, waiting to reboot` were seen / the update-complete marker was written—only this means the system side is done and waiting for a reboot.
5. At 19:01:40 the user tapped "Restart now"; at 19:01:53 adb was temporarily empty; at 19:03:05 `boot_completed=1` (about 1 min 25 s).
6. At 19:05 the update page showed "system is up to date"; recapture build / security patch / slot / lock state, and verify calls with an actual call as needed.

**Rules for the Agent**:

- State clearly that "download + installation may take 20–40 minutes or even longer"; this run's 22 min 49 s is only a reference; do not nag against a fixed countdown.
- **Do not take the "installing system update" page or download 100% as "update complete".** Confirm using `update_engine`'s Success/completion marker + the version, patch, and slot after reboot + the update page saying "up to date"; merely "update found" does not count.
- When buttons such as "Download and install" or "Restart now" need to be tapped, tell the user first and wait for them to act (or for their explicit authorization); do not reboot on your own.
- After an OTA (and after a reboot), verify calls with an actual call; registration/signal does not mean calling works. If an OTA completed automatically during a reboot and no download log was captured (such as the automatic GrapheneOS update after reboot in this run), honestly write "no log captured at download time"; do not invent a duration.
- Page/UI wording and percentages come from the version at that time; different versions may word things differently—cross-check with logs/final state.

## 6. Official `flash-all`: Do Not Poll, Do Not Interrupt

- The official `flash-all` is a continuous flashing process; **while it runs, do not touch the phone, unplug the cable, press volume keys, run adb/fastboot queries, take screenshots, run `wait_for_boot`, or relock midway.** Only wait for the official script to end.
- If you want to use the repository wrapper: read [scripts/README.md](../scripts/README.en.md) first; [scripts/run_official_flash.ps1](../scripts/run_official_flash.ps1) defaults to dry-run and only with `-Execute` runs the **unmodified** official `flash-all.bat`, only redirecting input/output and recording exit code/DURATION; it does not unlock or relock. The measured 158.9 seconds / exit code 0 is reference only, **not a timeout threshold**.
- If the tool call times out / the command is moved to the background, first confirm whether the original process is still running; **never start `flash-all` again while that is unconfirmed**. Wait for it to end, get the real exit code, and only then proceed per the official guide (including the relocking decision).
- Before the process ends, do not run concurrent adb/fastboot under any pretext of "checking progress"; after it ends, inspect key lines in the logs (e.g. `Flashing super .../17`, exit code) and any failure messages.

## 7. Screenshots, Logs, and Scripts: Bring Only Summaries into the Conversation

- **Keep raw logs local**: `verification/logs/`; reports/chat contain only key numbers, conclusions, and relative paths. Once output exceeds a few dozen lines, save it to a file and extract only key lines (success markers, errors, percentages, versions).
- **Screenshots only at milestones**: for example "update found / update complete awaiting reboot / up-to-date version after update / key page after relocking / failure scene". Do not take one every 10%, and do not put a screenshot plus UI XML plus a whole dumpsys of the same page into the chat as three copies; one main piece of evidence plus necessary supplements is enough. Prefer `update_engine` text for progress.
- **Sensitive screenshots never go into public chat**: SIM pages/call logs may contain personal phone numbers, camera previews may contain faces, About phone/status pages may contain IMEI/serial numbers or Wi‑Fi names/IPs; handle per [Privacy and Cleanup](privacy-and-cleanup.en.md) before sharing, and keep raw files local by default.
- **Let scripts compute**: [analyze_screen_colors.py](../scripts/analyze_screen_colors.py) computes central-region RGB/dominant colors for solid-color screen screenshots; [analyze_touch_trace.py](../scripts/analyze_touch_trace.py) summarizes touch traces; [collect_readonly.ps1](../scripts/collect_readonly.ps1) collects once and outputs `READONLY_OK`/`REPORT=`/`FACTS=` summary lines. **Do not hand a whole screenshot or a full dumpsys to a model to read with its eyes**; scripts provide supporting numbers, not the final judgment.
- If one read-only collection has already established a fact, do not repeat the collection unnecessarily; when citing it, cite the summary + evidence path.

**Reporting examples (good vs bad)**:

- Bad: every 20 seconds sending "is it still downloading?", pasting 80 lines of logcat, and attaching five progress screenshots.
- Good: explain the expectation before starting (Section 3 template); midway, speak only when the phase changes: "OTA: at 18:42 `update_engine` ~16%, still downloading, no anomaly, waiting." On completion: "Success and the update-complete marker are done; please tap 'Restart now'—boot takes about 1–2 minutes."

## 8. Example of Waiting at the Breakpoint: Whether to Flash GrapheneOS

After the stock verification is complete and the stock report has been shown to the user: first update `state.json` to the example in Section 2.1 (`current_step: awaiting_grapheneos_decision`, `breakpoint.status: pending`, `checks.J: pending`, `next_human_action` lists the three choices), then send this message:

```text
The stock verification phase is complete; the report is at <report location> (summary above). The next step is entirely your choice; flashing is not the default:
① Keep stock, do not flash, and continue wrap-up/delivery;
② Return or exchange: keep stock, stay locked and unwiped; follow the purchase channel's process;
③ After understanding the risks, flash GrapheneOS with assistance following the official documentation.
If you choose ③: unlocking wipes all data, and relocking wipes it again; you need to personally press the volume keys and complete the initial setup wizard, which may require network access; use only the official release package.
Please tell me which option you choose. If you choose ③, please also confirm: have you backed up, and do you agree to wiping data? Do not start yet.
```

**Afterwards**: stay paused until the user replies; do not poll the user or set a "continue if no reply for so long" timer. Choice ①/② → `breakpoint.status=decided`, record the decision, set `checks.J` to `skipped`, do not flash; choice ③ → `breakpoint.status=decided`, record the decision and reconfirm backup/wipe; only after explicit confirmation set `backup_and_wipe_confirmed=true` and `checks.J=in_progress`. Do not substitute "waited too long, so flash by default/do not flash by default" for the user's decision.

## 9. Asking a Human: Batch What Can Be Batched, Never Bundle Destructive Consent

- Combine independent, low-risk "needs a human" steps into **one numbered list**, stating the expected result and when to stop; for example: "Please do these in order: open Developer options → turn on USB debugging → allow this computer in the popup on the phone → tell me when done." Do not send ten separate messages back and forth.
- **Never bundle destructive actions**: unlocking (wipes data), relocking (wipes it again), GrapheneOS's "choose to flash" and "have backed up/agree to wiping" all require separate, explicit individual confirmation; do not write "if you agree to all of the above, tap continue".
- If the user is away/busy: record `intake.human_available_now` truthfully; do only the read-only/script work that needs no human, write `next_human_action` clearly, and **do not assume you may advance automatically**.
- **Passwords, verification codes, 2FA, accounts**: never ask the user to send them in chat; ask the user to type them on the phone/computer; do not log, record screen, or screenshot them; if credentials accidentally appear on screen/in logs, do not spread them—handle per the privacy process.
- If the user says stop, is tired, or wants to return it: stop immediately, update the state, and record only what is done/untested/evidence; do not try to persuade or threaten.

## 10. Preserve Evidence State: Do Not Redo Skipped Items, Do Not Treat Confirmation as Observation

| State | Meaning | Follow-up rule |
| --- | --- | --- |
| `pass_observed` | Seen first-hand/measured in this run | May attach a summary and evidence path |
| `pass_user_confirmed` | The user explicitly said they did it and confirmed | Write "user-confirmed"; **do not upgrade it to first-hand observation** |
| `fail` | There is specific failure evidence | Keep the failure record; a later success must not erase it |
| `blocked` | Environment/information insufficient; cannot continue now | State the blocker and what needs a human; it is neither passing nor permanent failure |
| `not_tested` | Not done | Write the reason; do not quietly turn it into pass |
| `skipped` | The user explicitly skipped/did not select it (e.g. did not select C/J) | **Do not repeatedly nag or redo it unilaterally**; list it prominently in the report |
| `not_applicable` | Genuinely not applicable (e.g. no wireless accessories) | Write the reason |
| `pending` / `in_progress` | Not started / in progress | State clearly what happens next |

- When resuming a session or switching Agents: read `verification/state.json` and the report first, then decide the action; do not rely on chat memory to re-test.
- **Do not redo checks already skipped/not chosen**, unless the user later explicitly asks to change the selection; also do not repeat completed read-only collections just because "testing everything again feels safer". If device state has actually changed (e.g. OTA, relocking, SIM change, factory reset), do one new verification of the affected key usability (lock state, actual calling) and treat the result as new evidence—this is not "redoing skipped items".
- Do not screenshot the same page repeatedly or rerun the whole read-only report over and over; when cross-checking is needed, look at stored logs/summaries first.

## 11. Common Anti-Patterns at a Glance

| Token-wasting / risky practice | Better practice |
| --- | --- |
| `adb devices` every second / refreshing screenshots repeatedly | `wait_for_boot.ps1` polling every 5–10 seconds with 300–600 second timeout; watch phase changes |
| Screenshot every 1% of OTA | Key `update_engine` lines + a few milestone screenshots |
| Pasting whole dumpsys/logcat/large images into chat | Save local files; extract only key lines or script summaries |
| Asking the human a small question at every step | Combine low-risk items into one numbered list; destructive confirmations remain separate |
| Calling it stuck/restarting/retrying after 30 seconds with no progress | Check again after 5–10 minutes without progress; on timeout mark `blocked` and report |
| Running adb to check progress while official `flash-all` runs | Do not touch, unplug, run concurrently, or restart; wait for the exit code |
| "I see 5G/LTE signal, so calling passes" | Only an actual call reaching ACTIVE + timer counts (see [guide](grapheneos.en.md)) |
| Writing `skipped`/user confirmation as passing | Use accurate status words; prominently list untested/skipped |
| Asking the user to paste passwords/verification codes into chat | User enters them; do not record, screenshot, or share |
