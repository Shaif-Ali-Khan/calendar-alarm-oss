# Changelog

## 1.0.5 — asset review and public-source snapshot preparation (unreleased)

- Recorded the developer's confirmation that four alarm sounds, the logo, background, and six design references came from ChatGPT. The developer approved the active Android calendar/CA vector as a derivative of that logo. Reviewed current OpenAI individual and business terms and documented their limits; generation-time terms, input rights, third-party similarity, and trademark clearance remain unverified.
- Identified five unused Android raster launcher icons depicting the Flutter mark. The production manifest and notifications reference the custom vector instead. Excluded the Flutter-mark rasters from the separate public-source snapshot; the original app assets were not edited.
- Recorded the developer's report that the latest GitHub Actions workflow passed without the previous Node.js deprecation warning. The run record was not independently inspected, and itemized physical-device tests remain pending.
- Prepared a separate source-only public candidate without original Git history, signing material, local configuration, generated outputs, or development backups. Snapshot validation results and publication blockers are recorded in the release checklist; no commit, push, signing key, or remote repository was created.
- Rechecked the private branch after the preceding release-preparation commit: five commits are now reachable, and all five contain non-noreply author or committer metadata. The separate snapshot contains no inherited commit metadata.

## 1.0.4 — final open-source release preparation (unreleased)

- Updated the CI Flutter action to v2.24.0 and artifact upload to v6.0.0 using verified commit SHA pins. Their direct and nested actions now declare the Node 24 runtime. The workflow passed local `actionlint`; the updated workflow has not yet run on GitHub.
- Reviewed the four reachable private-repository commits for contact metadata, historical contact content, sensitive filenames, and high-confidence credential patterns. Documented a privacy-preserving public snapshot plan and rehearsed it in an isolated temporary repository without changing the original Git history.
- Added a release checklist and production build guide covering private signing credentials, versioning, signed APK verification, device tests, asset rights, history review, and publication gates. No signing key or signed release was produced.
- Confirmed the local Git email is not configured to use a GitHub noreply address. The developer must set their own noreply address before creating public commits; existing commit metadata is unchanged.
- Rechecked all 21 bundled asset paths against the license inventory and the three Noto font notices against their binaries. AI-generated and launcher asset redistribution rights still need developer confirmation.
- Queried OSV for 22 locked hosted Dart packages and 52 resolved Maven/plugin coordinates; no advisories were returned at the time of the check. This does not replace future dependency monitoring.
- Verified locked dependency resolution, clean Flutter analysis, 14 passing tests, and a debug APK build in the working tree. A source-only temporary copy also resolved locked dependencies, passed all 14 tests, and built a debug APK. No signed release build or itemized device test was performed.

## 1.0.3 — documentation, automated tests, and GitHub setup (unreleased)

- Reworked the README with a logo, static technology and code-license badges, verified status and toolchain, implemented features, languages, clearly labeled design mockups, build steps, structure, privacy, roadmap, contribution links, licensing boundaries, and developer credit. Corrected the Android minimum SDK in the verified Flutter build to API 24.
- Added contribution and security policies, issue and pull request templates, and an all-pending real-device checklist. Private vulnerability reporting remains unverified in GitHub settings and must be configured before publication.
- Added 14 Flutter unit and widget tests for calendar boundaries, event JSON, form validation and creation, editing, deletion, completion, snooze, translation keys, and lock-screen preference default, serialization, and restart persistence. Added only the Flutter SDK `flutter_test` development dependency. A transparent Material surface inside the existing Glass container resolves a Flutter `ListTile` assertion without changing its visual decoration or layout.
- Added a SHA-pinned GitHub Actions workflow for pushes and pull requests to `main`: read-only token, Microsoft JDK 17, Flutter 3.47.1, locked dependency resolution, analysis, tests, debug APK build, and short-lived artifact upload. Official action tags were verified against their repositories; the workflow passed local `actionlint` and YAML parsing. GitHub Actions execution remains unverified.
- Added `.gitattributes` for LF source and shell scripts, CRLF batch scripts, and binary asset protection. Verified the Gradle wrapper's executable Git mode and existing sensitive-file ignore rules.
- Locally verified `flutter pub get --enforce-lockfile`, `flutter analyze --no-pub` (no issues), all 14 tests, and `flutter build apk --debug --no-pub` using Flutter 3.47.1, Dart 3.13.1, and JDK 17.0.21.1. A source-only temporary copy resolved locked dependencies, passed all 14 tests, and built a debug APK. No device test or signed release build was performed.
- Read-only scans found no current personal contact values, private system paths/URLs, or high-confidence credentials, and no sensitive-looking filenames or high-confidence credential signatures in Git history. Earlier source text and a design image still contain contact information; all four reachable commits have non-noreply email metadata. No history was rewritten. Font notices and unresolved AI/launcher asset redistribution restrictions remain as documented.

## 1.0.2 — privacy and open-source preparation (unreleased)

- Added a five-language **Show Event Title on Lock Screen** setting, off by default and saved in existing local app state. Day-before and due-time notifications use translated generic text when off; the alarm view hides event details when off. Visible reminders and active alarm notifications refresh in place when the setting changes. Scheduled alarm identities and event records are preserved.
- Removed global lock-screen display flags from the activity. A due alarm can request the full-screen view only with an active local alarm token. Dismissing or snoozing clears that state before the app returns to event pages.
- Removed developer email and social links/actions from the app, README, and settings design reference. The developer name remains. Earlier Git history still contains contact information in source text, a design image, and commit email metadata; no history was rewritten.
- Added `PRIVACY.md`, standard MIT `LICENSE` for materials the developer has rights to license, `ASSET_LICENSES.md`, and complete SIL Open Font License 1.1 notices with original Noto copyright lines in `LICENSES/`. AI-generated and launcher asset redistribution rights remain pending developer confirmation.
- Updated README privacy, licensing, and toolchain guidance. Filled three previously missing `tomorrow` translations. Verified matching translation keys across all five languages.
- Verified `flutter pub get`, `flutter analyze` (no issues), and `flutter build apk --debug` with Flutter 3.47.1, Dart 3.13.1, and JDK 17.0.21.1. A source-only temporary copy also resolved dependencies and built a debug APK. No automated tests are present. No real-device alarm or lock-screen behavior was tested.
- Current text-file scans found no personal contact values, private system paths, or credential assignments; all tracked asset paths were found in the license inventory. Sensitive local build/signing files remain ignored and the Gradle wrapper remains tracked. The production manifest has no internet permission; Flutter debug/profile manifests retain their development-only permission.

## 1.0.1 — technical security and build readiness

- Updated the Android build toolchain to Gradle 9.9.4, Android Gradle Plugin 9.3.1, and Kotlin Gradle Plugin 2.4.20. Added the published Gradle distribution checksum.
- Restored the Gradle wrapper JAR and launch scripts for clean-clone Android builds. Verified the wrapper JAR against Gradle's published SHA-256 checksum.
- Replaced debug signing for release variants with environment-based production signing. Release signing requires a private keystore and credentials; debug signing remains available for debug builds.
- Restricted system broadcast handling to the boot, app-upgrade, time, timezone, and exact-alarm-permission actions already declared in the manifest.
- Disabled Android backup and added explicit legacy and Android 12+ extraction rules that exclude app data from cloud backup and device transfer. Existing on-device data is not cleared.
- Updated build instructions and Git ignore rules. App UI, language text, assets, alarms, reminders, and storage format were not changed.
- Verified `flutter pub get`, `flutter analyze`, and a debug APK build with Flutter 3.47.1, Dart 3.13.1, and JDK 17.0.21.1. A source-only temporary copy also built a debug APK. No automated tests are present. The recommended Flutter 3.50/Dart 3.14 combination and device behavior remain untested.
- Confirmed that the release signing validation task fails when signing environment variables are absent. OSV returned no advisories for the eight locked hosted Dart packages, 50 resolved debug-runtime Maven coordinates, Gradle 9.9.4, AGP 9.3.1, or KGP 2.4.20 at the time of this check.

## 1.0.0 — first source handoff

- Locked the six approved forest-green/mint screens and bundled them as visual references.
- Bundled the selected 4K green-accent cream CA-with-clock logo, Noto fonts, and four generated local alarm sounds.
- Built Flutter welcome, home, add/edit, all reminders, detail, completed, alarm, and settings flows with an offline Android bridge.
- Added day-before silent notice, due alarm, snooze, completion, renewal, notification/alarm permissions, and boot/time-change rescheduling.
- Added English-first UI with Roman Hindi, Hindi, Urdu, Arabic and RTL layout; creator credit/contact; removed backup/restore and top-right duplicate settings gear.
- Package is source-only; Flutter/Android SDK build and device verification remain to be performed.
