# Pre-publication Privacy Review · PRIVACY-REVIEW

> **Language:** [中文](PRIVACY-REVIEW.md) | **English**

> Status (2026‑12‑17): **APPROVED for public release** — the owner has reviewed this file and approved publication; publication target: <https://github.com/wh1tea/pixel-verification>.
> This table is the pre-publication privacy gate record and preserves the process from “pending review” to “approved”; if new images or measured records are added, go through it again. See Section 4 for pre-publication checks and post-publication verification results.

## 1. Summary of Findings

- [x] The owner explicitly approved public release on 2026‑12‑17 after reviewing this table and the 4 screenshots.
- [x] The owner confirmed **wh1tea** as the public attribution; the repository's original LICENSE copyright line “Copyright (c) 2026 Baiquan Wang” remains unchanged and has not been rewritten.
- The 4 screenshots currently approved for public release: **none contain any visible serial number, IMEI, phone number, notification content, account email, Wi‑Fi SSID/BSSID, IP/MAC, face, or real photographed scene**.
- The images are full 1080×2400 original resolution, **with no redaction/cropping/metadata rewriting**; there is only interface text. The owner has personally viewed them and approved public release; the public details visible in them (e.g., carrier name, language, version page) are not treated as personal data.
- The repository contains no raw logs, reports, device serial numbers/IMEI, call logs, camera samples, audio recordings, third-party APKs, firmware, or signing private keys.
- Public text besides the images that may still be related to an individual: device specs / one measured battery reading / times / coarse network readings (SSID, IP, MAC, serial numbers, and phone numbers are no longer written). The carrier name “China Unicom” appears in carrier-related experience notes — this is common public information, and the owner has confirmed keeping it.
- Local privacy logs, .private/, and any unredacted artifacts never enter the repository; .gitignore also excludes verification/, artifacts/, and pixel-verification-logs/.

## 2. Screenshot-by-screenshot review: screenshots approved for public release (assets/screenshots/)

| Public filename | Source (private local file named by date) | On-screen content | Manual inspection conclusion | Status |
|---|---|---|---|---|
| stock-system-update-available.png | 2026‑12‑17_1421_d6_system_update_page.png | Stock Android 15 system update page: update available, about 3.18 GB, Download and install; top status bar | No IMEI/phone number/notifications/Wi‑Fi name/IP; pure system page | Approved for public release (2026‑12‑17) |
| stock-system-update-progress.png | 2026‑12‑17_1840_ota_progress.png | Stock OTA download and installation in progress: progress, size, pause button; Chinese system UI text | Same as above; only system update progress, no personal data | Approved for public release (2026‑12‑17) |
| stock-system-update-uptodate.png | 2026‑12‑17_1905_ota_uptodate.png | Stock update page: system is already up to date / Android 17 / security update 2026‑10‑05 / last checked 19:05 | Same as above; shows system and patch versions (non-personal) | Approved for public release (2026‑12‑17) |
| grapheneos-home.png | 2026‑12‑17_2019_grapheneos_home.png | Clean home screen after GrapheneOS first boot, with only system app icons and the status bar | No accounts, notification content, Wi‑Fi name, or IP; date/time visible but not sensitive | Approved for public release (2026‑12‑17) |

All files: 1080×2400 PNG; Pillow reads info as only srgb:0, no EXIF. SHA‑256:

    stock-system-update-available.png  8e682557c3bd131e709c729d9c58e58b4c353bf288b52e3e22f22f60515dd477
    stock-system-update-progress.png   7ad311cc4adcc85bd36ed164ccc194e7c0d8894f90033d3fb829fd22e92b7f69
    stock-system-update-uptodate.png   ac48f476a944a4efe3ee478840058a7d34fc60cf5c7f7077fff55469c1bedccd
    grapheneos-home.png                96711486807075bfdc8800db428c839a08d90e990910b9234a89331497c90689

### Candidates explicitly not selected / not to be published

- GrapheneOS front camera preview containing a **face** (2026‑12‑17_2021_grapheneos_camera_front_preview.png): even if kept only in a private local directory, share it with caution; **it does not go into the public repository**.
- “About phone” scrolling screens (contain IMEI2), dialer/call UI, notification shade screenshots: contain IMEI, phone numbers, or notifications; **do not go into the public repository**.
- Any raw getprop/dumpsys/logcat/screenshot (containing serial numbers, ICCID/IMEI, SSID/BSSID/IP/MAC, call logs, etc.): keep only in local verification/; **do not go into the public repository**.
- Camera samples, microphone recordings, raw touch traces: may contain surroundings/faces/voices; **do not go into the public repository**; the repository keeps only the generation methods.

## 3. Text and Other Assets

| Item | Risk | Current handling | Owner confirmation |
|---|---|---|---|
| Measured baseline values | Low (battery capacity/health readings/durations/versions) | Write only rounded or example readings; do not claim they are standards | [x] |
| Serial numbers, IMEI, ICCID, EID, phone numbers | High (device/personal identifiers) | **All removed**; text uses placeholders only; no raw logs | [x] |
| Wi‑Fi SSID/BSSID/IP/MAC, hostnames, local usernames | Medium-high | **Do not appear**; only things like “one measured run on 5 GHz/2.4 GHz”; no absolute local paths | [x] |
| Proxy addresses/ports/configurations, VPN, account emails | Medium-high | **Do not appear**; only a note that network/proxy setup must be done manually | [x] |
| Carrier name, region, language | Low to medium (depends on the owner's comfort) | Experience sections mention China Unicom / the Chinese UI; if the owner objects, change to “a certain carrier” | [x] |
| Third-party APKs / private guides | Copyright, provenance, security, and signatures | **Not bundled, not copied**; mentioned in text only with public sources and risk reminders; pixel-level guide PNGs are not published | [x] |
| Solid-color/grid screen test images (assets/screen-test-images/) | Low (programmatically generated solid colors/line grid) | Kept; no personal data | [x] |
| Prompts/templates/checklists | Low; contain no local paths or serial numbers | Generic examples and placeholders only | [x] |

## 4. Pre-publication Technical Checks (performed by maintainer)

- [x] Repo-wide text scan for local device serial numbers, IMEI/long digit strings, actual Wi‑Fi names/hotspot names, local absolute paths, phone numbers, usernames, proxy addresses/ports and similar sensitive patterns → no unresolved hits (maintainer scan on 2026‑12‑17; 10010 is a public customer-service short number). Raw logs are not in the repository.
- [x] All relative links resolve (30 Markdown files: 15 Chinese + 15 English; 454 link references in total: all 444 local links exist, 10 external links, and all 135 heading anchors match), the template JSON parses, and the SHA‑256 hashes of the 4 screenshots match the table above.
- [x] No verification/, *.local.*, *.apk, *.img, *.zip, *.sig, *.keystore, *.log, or raw logs; contains only text, scripts, templates, and PNGs (4 approved screenshots + 7 self-generated test images).
- [x] The README first screen has been changed to “v0.1 public release”; draft/pending-review notices have been removed, and the four screenshots now have approved notes.
- [x] Check git status / git diff --cached before committing; **do not commit sensitive content first and try to fix it later by deleting it** (history retains it).
- [x] The owner has explicitly authorized publication to the GitHub repository <https://github.com/wh1tea/pixel-verification> (2026‑12‑17); the existing remote LICENSE (Copyright (c) 2026 Baiquan Wang) and initial commit history are retained.

## 5. Approval Record and Future Re-review

1. 2026‑12‑17: After reviewing the four images in the README and all of the text, the owner explicitly replied: “The four images and the text have been reviewed and are approved for public release; use wh1tea as the attribution.” The English versions were added afterwards, with the Chinese materials and the approved images unchanged; Chinese and English links and the privacy scan were rechecked (see Section 4).
2. 2026‑12‑17: The repository was published at <https://github.com/wh1tea/pixel-verification>; the original MIT License and initial commit are retained, and wh1tea is used for attribution and as maintainer.
3. When new screenshots, measured records, or examples are added later, they must still be reviewed one by one and checked against this table; do not commit sensitive content and then delete it (git history retains it). If you no longer want an old image to be public, delete that file, its README reference, and that row of this table, then republish.
