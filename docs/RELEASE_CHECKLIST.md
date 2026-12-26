# Public open-source release checklist

**Status: not approved for public publication.** The developer confirms personal use and a successful latest GitHub Actions debug build with no Node.js deprecation warning. The run record has not been independently inspected here, and no itemized physical-device case is recorded. Record evidence, date, reviewer, and resulting decision for each remaining item before checking it off. Do not include personal events or signing secrets in shared evidence.

## Rights and repository history

- [x] Record developer-confirmed ChatGPT provenance for the alarm sounds, logo, background, and design references; review current OpenAI terms in [`ASSET_LICENSES.md`](../ASSET_LICENSES.md). The exact terms revision at creation remains unverified.
- [ ] Confirm permitted source inputs and edits, then review the generated outputs and app branding for third-party similarity, copyright, and trademark concerns.
- [x] Identify the active launcher/notification vector as a developer-approved logo derivative and exclude the unused raster files depicting the Flutter mark from the public snapshot. Keep the Noto OFL notices with the fonts and preserve the separate MIT code license.
- [ ] Approve the publication history approach in [`PUBLIC_HISTORY_PLAN.md`](PUBLIC_HISTORY_PLAN.md). Review a sanitized public candidate for old contact text, image content, commit metadata, and unintended files.
- [ ] Configure the developer-confirmed GitHub noreply address locally in the **new public repository** before any public commit; verify the effective author and committer identity without publishing the address in logs.

## Security and GitHub settings

- [x] Prepare a separate 62-file source snapshot without inherited `.git`, local configuration, signing material, generated outputs, backups, or the five Flutter-mark raster icons. Locked dependency resolution, clean analysis, all 14 tests, and a debug APK build passed in that snapshot. Generated verification files were removed afterward.
- [ ] Review branch protection, minimal workflow token permissions, secret-scanning options, and repository security settings on the intended public repository.
- [ ] Provide a working private vulnerability reporting path. GitHub's private vulnerability reporting is a public-repository setting; enable and verify it as soon as a public candidate is created, before announcing the release.
- [x] Developer confirms the latest Node.js 24 GitHub Actions workflow passed and the previous Node.js 20 deprecation warning is absent. Retain the run URL/log as evidence; it was not independently inspected in this review.
- [ ] Repeat dependency advisory and secret scans immediately before publication; triage any new findings.

## Device behavior and existing data

- [ ] Record the app revision, Android version, model, result, and evidence for each case in [`DEVICE_TESTING.md`](DEVICE_TESTING.md). Personal use alone is not a completed test record.
- [ ] Verify day-before reminders, due alarms, all sounds, vibration, snooze, dismissal, reboot recovery, time/timezone changes, permissions, lock-screen privacy, offline use, all five languages, and RTL layouts on representative devices.
- [ ] Verify the installed app's signing certificate. If a new production key differs, approve and test a data-preserving path before installing a release APK over the developer's existing app. Do not uninstall or clear its data as a shortcut.
- [ ] Verify Android backup and device-transfer exclusions on a disposable device; confirm upgrade retention using synthetic data.

## Production artifact

- [ ] Decide the first public `versionName` and monotonically increasing `versionCode`; keep `com.shaif.calendar_alarm` unchanged.
- [ ] Generate or select a production signing key privately, store it securely with restricted backups, and confirm the four signing environment variables. See [`RELEASE_BUILD.md`](RELEASE_BUILD.md). Do not put keys in this repository or debug CI.
- [ ] Build a signed release APK in a private environment. Verify its signature, certificate, application ID, version, minimum SDK, and SHA-256 digest; install and test the exact artifact on a spare device.
- [ ] Capture and review **actual application screenshots** with synthetic events. Label them as real captures; keep AI-generated design mockups separately identified.

## Publication and follow-up

- [ ] Obtain explicit developer approval for the reviewed public source snapshot and asset inventory. Only then create or make a repository public; do not expose the original private history by accident.
- [ ] Write accurate GitHub release notes with tested features, device limitations, privacy behavior, asset-license status, version, and artifact digest. Do not claim a production release before the signed artifact is verified.
- [ ] After publication, collect **genuine** opt-in user feedback and adoption evidence. Do not invent download, user, or reliability statistics; use feedback to prioritize fixes.

The checklist records decisions to be made later. Creating this file does not authorize signing, publication, commits, pushes, or history changes.
