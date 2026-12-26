<div align="center">

<img src="assets/images/ca_logo.png" alt="Calendar Alarm logo" width="120">

# Calendar Alarm

Offline event reminders and date-based alarms for Android.

![Flutter 3.47.1](https://img.shields.io/badge/Flutter-3.47.1-02569B?logo=flutter)
![Android API 24+](https://img.shields.io/badge/Android-API%2024%2B-3DDC84?logo=android)
![Code license MIT](https://img.shields.io/badge/Code%20license-MIT-blue)
![Status pre-release](https://img.shields.io/badge/Status-pre--release-orange)

</div>

> **Development status:** Source builds have passed locally. The developer confirms personal device use and that the latest GitHub Actions workflow succeeded without the previous Node.js deprecation warning. No itemized physical-device checklist result or public release is recorded. A separate public-source snapshot is under review; the original private history must not be published. See [Release checklist](docs/RELEASE_CHECKLIST.md), [Asset licenses](ASSET_LICENSES.md), and [Security policy](SECURITY.md).

## What the app does

Calendar Alarm keeps events on the device and schedules a silent reminder for the preceding evening and an alarm at the due time. It requires no account, backend, ads, analytics, or production internet permission. Android controls notification display, exact-alarm access, and full-screen alarm presentation.

### Implemented features

- Create an event by a future date and time or a validity period in days, weeks, months, or years, including 28- and 56-day periods.
- Edit, delete, complete, and renew events. Completed events stay visible until deleted.
- Configure the silent day-before notice time; the default is 6:00 PM. Notices are scheduled only when that preceding-evening time is still in the future.
- Use one of four bundled local alarm sounds; preview sounds in the app. Snooze a due alarm for 10 minutes or mark it done.
- Reschedule pending alarms after reboot, time or timezone changes, app updates, and exact-alarm permission changes.
- Use a lock-screen title setting, off by default. When off, notifications and the alarm view show generic text without event details. Visible notifications update when the preference changes.
- Store event and preference data locally in Android app-private SharedPreferences. Android cloud backup and device transfer are disabled for app data.

Exact alarms are used when Android grants access; otherwise scheduling falls back to an inexact alarm. A persistent notice can still be hidden or dismissed by Android or the device owner. The app does not guarantee notification delivery under every battery, permission, or device policy.

### Languages

English is the default. Roman Hindi, Hindi, Urdu, and Arabic are selectable; Urdu and Arabic use RTL layout. Core UI and privacy messages are translated. Category names, sound names, and some generated date or time labels remain in English. All five translation maps have matching keys, but native-speaker review is pending.

## Screens and visual references

**Actual device screenshots:** None have been captured or verified yet.

The following are **ChatGPT-generated design mockups**, not screenshots of a running build. They remain for visual comparison; the developer must complete the input-rights and third-party similarity review described in [ASSET_LICENSES.md](ASSET_LICENSES.md).

| Welcome | Home | Add or edit |
| --- | --- | --- |
| [View mockup](design_refs/01_welcome.png) | [View mockup](design_refs/02_home.png) | [View mockup](design_refs/03_add_edit.png) |

| Completed | Alarm | Settings |
| --- | --- | --- |
| [View mockup](design_refs/04_completed.png) | [View mockup](design_refs/05_alarm.png) | [View mockup](design_refs/06_settings.png) |

These references may differ from the current widgets, including the new lock-screen privacy setting.

## Technology and requirements

- Flutter and Dart UI; Kotlin Android bridge for local storage, AlarmManager, notifications, reboot recovery, and sound playback.
- Locally verified: Flutter **3.47.1**, bundled Dart **3.13.1**, JDK **17.0.21.1**, Android SDK Platform **36**, and Build Tools **36.0.0**.
- Checked-in Android build tools: Gradle **9.9.4**, Android Gradle Plugin **9.3.1**, Kotlin Gradle Plugin **2.4.20**.
- Android minimum SDK from the verified Flutter build: **API 24**. Device behavior across supported Android versions remains untested.
- `pubspec.lock` requires Dart **3.11 or newer** for a locked install. Other Flutter and JDK versions have not been verified for this source tree.

## Install and build from source

1. Install the verified Flutter toolchain, JDK 17, Android SDK Platform 36, and Build Tools 36.0.0. Run `flutter doctor` and resolve reported Android setup issues.
2. Clone the repository and open a terminal in its root. Do not run `flutter create` over this project. `android/local.properties` is generated locally and must remain untracked.
3. Run:

   ```sh
   flutter pub get --enforce-lockfile
   flutter analyze
   flutter test
   flutter build apk --debug
   ```

4. Find the debug APK at `build/app/outputs/flutter-apk/app-debug.apk`. For on-device development, run `flutter run` and grant notification and exact-alarm access as needed.

The included Gradle wrapper supports a fresh-source Android build. The GitHub Actions workflow runs the same checks and uploads only a **debug** APK artifact. The developer confirms that the latest Node.js 24 workflow passed on GitHub without the earlier deprecation warning; its run record was not independently inspected here. Use [the device checklist](docs/DEVICE_TESTING.md) before claiming device compatibility.

### Release signing

A release build requires a private signing key outside the repository. Set `CALENDAR_ALARM_KEYSTORE_PATH`, `CALENDAR_ALARM_KEYSTORE_PASSWORD`, `CALENDAR_ALARM_KEY_ALIAS`, and `CALENDAR_ALARM_KEY_PASSWORD` in a private build environment before running `flutter build apk --release`. The release task fails when these values are missing. Debug builds use normal Android debug signing. No signed release build has been verified. See [production build preparation](docs/RELEASE_BUILD.md), including the existing-data warning for a different signing certificate.

## Repository layout

| Path | Purpose |
| --- | --- |
| `lib/` | Flutter UI, event and date logic, localization, forms |
| `android/` | Android bridge, alarms, notifications, local storage, Gradle wrapper |
| `assets/` | Bundled fonts, logo, and background image |
| `design_refs/` | Design mockups, not actual device screenshots |
| `test/` | Automated unit and widget tests |
| `docs/` | Manual device-testing checklist |
| `docs/RELEASE_CHECKLIST.md` | Publication gates and approval record |
| `.github/` | CI workflow and contribution templates |
| `LICENSES/` | Original third-party font notices |
| `codex/CHANGELOG.md` | Development history and verification notes |

## Privacy and security

Events, notes, snooze state, and settings remain in app-private local storage; the app does not encrypt them itself. The production manifest has no internet permission. Flutter debug and profile builds include an internet permission for development tooling. Android backup and device transfer are disabled for app data. Users can delete individual events; uninstalling or clearing app storage removes local data. Read [PRIVACY.md](PRIVACY.md) for details and [SECURITY.md](SECURITY.md) for private vulnerability reporting. Do not post real event details or credentials in public issues.

## Roadmap

These are plans, not implemented features:

- Validate alarm, reboot, lock-screen, and permission behavior on physical devices and across Android versions.
- Complete accessibility and native-speaker language reviews.
- Complete the ChatGPT asset input-rights and third-party similarity review, and keep the unused Flutter-logo raster icons out of the public repository.
- Review data migration needs before changing the local storage format.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for setup, tests, issue reports, translation work, and pull requests. Report vulnerabilities privately through the process in [SECURITY.md](SECURITY.md).

## License and attribution

The [MIT license](LICENSE) covers code and documentation that the developer has authority to license. Bundled Noto fonts are third-party works under SIL Open Font License 1.1; their original notices are in [LICENSES/](LICENSES/). The developer confirms that the sounds, logo, background, design references, and active Android icon derive from ChatGPT output. They are inventoried separately in [ASSET_LICENSES.md](ASSET_LICENSES.md); the MIT license does not cover them. Input rights, third-party similarity, and trademark review remain the developer's responsibility. Unused raster files depicting the Flutter mark are excluded from the public-source snapshot.

Designed and made by **Shaif Ali Khan**.
