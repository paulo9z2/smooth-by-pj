# Smooth by PJ 0.7.2 — validation status

**Date:** 2027-01-01
**Status:** fixes implemented; practical validation incomplete.

## Confirmed cause

The apparent clipboard-history loss was caused by running the older 0.7.1 executable alongside a 0.7.2 data format. The old executable did not understand the `SMOOTH-AESGCM1` stash, moved it to `stash.bad`, and created a new legacy DPAPI stash. This was a version/format compatibility problem, not evidence by itself that the AES or DPAPI key was corrupt.

## Implemented recovery and startup changes

- Load and decrypt the active stash and recoverable `.bad` backup, merge entries without duplicates, then persist the merged stash in the current format.
- Preserve pinned entries and relevant metadata during merge; retain `.bad` as a backup.
- Recovery evidence: 13 entries in `.bad` plus 7 in the active stash, with one duplicate, yielded 19 unique entries.
- Migrate the startup target to the executable currently running. For elevated execution, configure a highest-privilege logon task.
- Request administrator execution in `smooth.manifest`.
- The `Smooth` scheduled task was observed in `Ready` state and targeted `Smooth-0.7.2-Standalone-x64.exe` at the last check.

## Likely resolved

- Recovery of the previously displaced history: the backup was decrypted and parsed, and 19 unique entries were recovered.
- Avoiding silent loss of a recoverable `.bad` stash when 0.7.2 loads history.
- Startup configuration now points at the current standalone executable and is configured for elevated logon.

## Not yet proven / likely still open

- **No real Windows reboot or logoff test was performed.** Task execution after a fresh sign-in, task enabled state, and listener startup remain unverified end to end.
- Smooth captures clipboard changes only while its process is running. It cannot recover items copied while the app is closed or before autostart has started it.
- `Win+V` was not specifically validated for opening, selecting, and pasting from Smooth's history. Do not mark it fixed.
- No complete manual text/image cycle was recorded: copy, observe in history, close/reopen Smooth, and confirm retention.
- OCR tests/build do not prove real Windows Runtime OCR on actual images or search of recognized text on this machine.
- The scheduled task previously appeared disabled and had to be re-registered/enabled manually. It was `Ready` at the last check, but must be rechecked after a fresh logon.
- DPAPI portability across Windows accounts or machines was not tested and should not be assumed.
- Clippy was not run because the component was unavailable in the installed Rust toolchain.

## Manual acceptance checklist

1. Copy text and an image while Smooth is running; verify both appear in history.
2. Close and reopen Smooth; verify both entries remain.
3. Reboot Windows; verify Smooth starts elevated, `Get-ScheduledTask -TaskName Smooth` remains `Ready`, and a new clipboard change is captured.
4. Test `Win+V` independently, including selecting and pasting an item.
5. If OCR is enabled, copy an image containing text and verify indexing and search.

## Current artifact

- Path: `C:\Users\9z2.pj\Downloads\Smooth-0.7.2-Standalone-x64.exe`
- Size: 4,233,216 bytes
- SHA-256: `6BCAE712E288DA1A109A2C29931B16374C7825ECCE3878A4D0AAE849D9101886`
- Scheduled task last observed: `Smooth` / `Ready`.

**Conclusion:** code, tests, and packaging passed in the previous validation run, and stash recovery was confirmed. The application is not yet 100% validated in real use; reboot/autostart, `Win+V`, full clipboard round-trip, and real OCR remain acceptance gates.
