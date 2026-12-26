# Production APK build preparation

**Status:** Procedure prepared; no production keystore, signed release APK, or in-place upgrade has been created or verified. Do not install a differently signed APK over a device containing Calendar Alarm data without first resolving signing compatibility.

## Current configuration

- Application ID and Kotlin package: `com.shaif.calendar_alarm`. Keep both unchanged.
- `pubspec.yaml` currently declares `version: 1.0.0+1` (`versionName` 1.0.0, `versionCode` 1). The changelog's later numbers describe development phases, not Android releases. Choose the first public release version deliberately; increase the numeric code for later releases. Do not change it solely to make a debug build pass.
- The Android release signing block reads `CALENDAR_ALARM_KEYSTORE_PATH`, `CALENDAR_ALARM_KEYSTORE_PASSWORD`, `CALENDAR_ALARM_KEY_ALIAS`, and `CALENDAR_ALARM_KEY_PASSWORD`. Its validation task fails when they are absent. Debug builds use separate debug signing.
- The locally tested toolchain is Flutter 3.47.1, Dart 3.13.1, Microsoft JDK 17.0.21.1, Gradle 9.9.4, Android Gradle Plugin 9.3.1, and Kotlin Gradle Plugin 2.4.20. AGP 9.3 requires at least Gradle 9.5 and JDK 17; the current combination builds locally. The Gradle wrapper pins its distribution checksum. Review security advisories and retest before changing any tool version for release.

## Create and protect a signing key

First decide whether this is a directly distributed APK or an upload to a store with separate app-signing and upload keys. Keep the correct signing certificate available for every future update. If no appropriate key exists, a developer can run the following **interactively** after replacing the path with a private location outside the repository:

```sh
keytool -genkeypair -v -keystore "PATH_OUTSIDE_REPOSITORY/calendar-alarm-release.p12" -storetype PKCS12 -keyalg RSA -keysize 3072 -validity 10000 -alias calendar_alarm
```

Let `keytool` prompt for passwords. Do not put passwords in command arguments, shell history, source files, issue reports, CI logs, or GitHub Actions. Save the keystore and credentials in restricted, backed-up secure storage. Limit access to the release operator. The `.p12`, `.jks`, `.keystore`, and `key.properties` patterns are ignored by Git, but Git ignore rules are not a substitute for private storage. **No key was generated for this preparation.**

## Build and verify

1. Resolve asset rights, history privacy, the release version, device tests, and the installed-app signing certificate first.
2. In a private, short-lived release environment, supply the four `CALENDAR_ALARM_*` values from a secret manager. `CALENDAR_ALARM_KEYSTORE_PATH` should be an absolute path to the private keystore. For a PKCS12 keystore, the key and store passwords may be the same if `keytool` configured them that way.
3. From the repository root, run:

   ```sh
   flutter pub get --enforce-lockfile
   flutter analyze --no-pub
   flutter test --no-pub
   flutter build apk --release --no-pub
   ```

4. Verify `build/app/outputs/flutter-apk/app-release.apk` with Android SDK Build Tools:

   ```sh
   apksigner verify --verbose --print-certs build/app/outputs/flutter-apk/app-release.apk
   aapt dump badging build/app/outputs/flutter-apk/app-release.apk
   ```

   Confirm signature verification, expected certificate, application ID, version name, version code, and minimum SDK. Record the APK SHA-256 digest and test the exact artifact on a spare device before publishing it. Keep the key and passwords out of the artifact record.

## Existing-device data and signing compatibility

Android accepts an in-place update only when the application ID matches, the signing certificate matches (or has a valid rotation proof), and the version code is acceptable. A new production key normally differs from the automatically generated debug key. **Do not uninstall the developer's currently used app or clear its storage to install a release APK:** doing so would delete locally stored events. Identify the installed certificate first. If it differs, agree on a data-preserving migration or export/import plan and test it before changing the installed app. This project currently has no built-in backup or transfer feature.

The debug GitHub Actions artifact is never a production release. A signed release build and update test remain pending.

References: [Flutter Android release guide](https://docs.flutter.dev/deployment/android), [Android app signing](https://developer.android.com/studio/publish/app-signing), [Android update requirements](https://developer.android.com/google/play/app-updates), and [APK signature verification](https://developer.android.com/tools/apksigner).
