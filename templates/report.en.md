# Pixel Verification Report

> **Language:** [中文](report.md) | **English**

- Generated at: YYYY-MM-DD HH:mm (timezone)
- Device alias: my-pixel (do not write the full serial number/IMEI publicly)
- Scope of this report: [stock / current state after flashing / both, please specify]

## 1. Summary of Conclusions

| Group | Result | Basis type | One-line explanation |
| --- | --- | --- | --- |
| A Unboxing and appearance | To be filled | Human confirmation / not tested | |
| B Read-only baseline | To be filled | Measured | |
| ... | | | |

**Overall judgment (only as far as the evidence supports)**: [e.g., the selected items in A–I passed, and no evidence directly contradicts the phone being genuine (no direct sign of a fake or refurbished device); this does not prove it is brand new and factory-sealed.]
**Most important untested/skipped items**: [...]
**Currently awaiting a human decision**: [e.g., stock verification is complete; see the breakpoint in Section 5]

Status terms: pass_observed = measured in this run; pass_user_confirmed = confirmed as relayed by the user; fail; blocked; not_tested; skipped; not_applicable. Do not mix them up.

## 2. Device and Timeline

| Item | Value |
| --- | --- |
| Model / codename / SKU | |
| OS / build / security patch | |
| Slot / bootloader | |
| Final lock state (stock or after flashing) | |
| Battery health reading (for reference) | charge_full / charge_full_design = %; cycle count |
| Start / end time | |

Timeline (key milestones): [...]

## 3. User Choices at Kickoff

- Purpose: [...]
- Selected groups: [...]; explicitly skipped: [...]
- Stated waiting time/duration:
- Things the user asked not to do: [respect; do not do them afterwards]

## 4. Results by Group

### A Unboxing and Appearance — [status]

- What the human saw/confirmed: [...]
- Evidence: [local path / redacted image name]
- Boundary: [e.g., box consistency was only confirmed verbally by the user and was not independently checked]

### B Read-only Identity and Baseline — [status]

- Key readings: [model, codename, build, patch, lock, green/orange/yellow, SELinux, battery, storage]
- Unlock eligibility: [whether `get_unlock_ability` was checked; value; time of check]
- Raw files: [...]

[Continue with the groups actually selected; do not write subsections for groups that were not selected — or list them under “not tested/skipped”.]

## 5. Mandatory Breakpoint After the Stock Report: Whether to Flash GrapheneOS

- Has the stock report been shown to the user: [yes/no]
- User's choice: [keep stock / return or exchange / explicitly choose to flash GrapheneOS / not yet asked]
- Decision time and a summary of the user's own words: [...]
- If flashing was chosen: was wiping data and backup confirmed again? [...]; see the GrapheneOS appendix/report for details.

## 6. Not Independently Verified, Skipped, and Limitations

- not_tested / skipped and why:
- pass_user_confirmed (user confirmation only):
- Device/environment limitations (missing accessories, network, etc.):
- Conclusions that cannot be drawn from this report:

## 7. Cleanup and Handover

- Restoration of test apps/files/screenshots, permissions, refresh rate/volume/timeouts, etc.:
- Still left for the user to handle themselves: [proxy/VPN, accounts, SIM card, final return, etc.]
- Raw evidence stays local only; whether the public version has been redacted: [...]

## 8. Evidence Index (local only; do not commit to the repository)

| Type | Path | Notes / sensitive? |
| --- | --- | --- |
| Read-only collection report/facts | verification/logs/... | Contains serial numbers/IMEI, etc.; local only |
| Screen/camera/audio samples | verification/... | May contain faces/voices; local only |

[If GrapheneOS was done: also attach version/hash verification, flash-all logs, fastboot reads after relocking, actual call results after reboot/OTA, and the final lock state.]
