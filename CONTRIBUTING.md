# Contributing to Calendar Alarm

Calendar Alarm is a pre-release Flutter Android project. Before preparing a public contribution, check the [asset rights status](ASSET_LICENSES.md): some bundled assets are not yet cleared for redistribution. Do not add new third-party assets without their source, license, copyright notice, and redistribution evidence.

## Start locally

1. Read the [README](README.md) for the verified Flutter, Dart, JDK, and Android SDK versions. Fork or clone the repository, then run `flutter pub get --enforce-lockfile`.
2. Run `flutter analyze`, `flutter test`, and `flutter build apk --debug` before requesting review.
3. Use an emulator or a disposable test device for alarm and permission checks. Follow [docs/DEVICE_TESTING.md](docs/DEVICE_TESTING.md). Automated tests cannot establish actual notification or reboot behavior.

Keep signing keys, passwords, event data, and local Android configuration out of Git. Do not run `flutter create` over the project or change its application ID.

## Code and change scope

- Follow `dart format` and the rules in `analysis_options.yaml`. Keep Dart widget and Kotlin platform changes small and explain any scheduling or storage behavior changes.
- Preserve the offline design, five languages, alarm recovery, and existing user data. Add or update tests for behavior changes.
- Keep translation keys aligned across English, Roman Hindi, Hindi, Urdu, and Arabic. Ask a fluent reviewer to check wording and RTL presentation when possible.
- Use branches such as `fix/alarm-recovery`, `docs/privacy-clarity`, `test/date-edges`, or `feature/short-description`.
- Write concise commits in the imperative, for example `Test month-end renewal` or `Clarify lock-screen privacy`. Avoid contact details, secrets, or private event information in commit messages and metadata.

## Issues and pull requests

Search existing issues before filing one. Use the bug or feature template and provide a minimal reproduction with synthetic event names and dates. State Android version, device or emulator model, app source revision, expected behavior, actual behavior, and relevant permission settings. Remove personal details from screenshots and logs. **Report vulnerabilities privately** using [SECURITY.md](SECURITY.md), not a public issue.

For a pull request, describe the change and user impact, link the relevant issue, list automated checks run, and mark device tests as completed or pending. Include screenshots only when they are real, sanitized captures and their redistribution is allowed. Mention any translation, privacy, permission, or data migration effects. A maintainer review is required before merge.

Feature requests should describe the use case, proposed behavior, offline impact, and any new permissions or data handling. Translation contributions should identify the language, changed keys, reviewer or source of wording, and RTL checks. Do not add machine-generated translations without human review.

The project has no public release yet; contribution and review processes may be refined before publication.
