# Calendar Alarm privacy

Calendar Alarm is an offline Android app. It does not require an account and does not include ads, analytics, or tracking. The production Android manifest does not request internet access; Flutter's debug and profile variants request it for development tooling. The developer does not operate a server that receives app data. Android and app stores may process their own device or installation information under their separate policies.

## Data stored on the device

Event titles, notes, dates, alarm sound choices, completion and snooze state, language, notice time, and settings are stored as JSON in Android app-private SharedPreferences. This data is not encrypted by the app. Calendar Alarm uses it to show events and schedule local reminders and alarms. Android may show alarm and notification information to people with access to the device, subject to device settings.

You can edit, complete, renew, or delete events in the app. The app has no bulk erase control. Android's **Clear storage** control or uninstalling the app removes its local app data; this also removes saved events and settings. Clearing only the Android app cache is not the same as clearing storage. The app does not provide account sync or recovery after storage is cleared or the app is uninstalled.

## Notifications and lock screen

The evening-before reminder is a silent local notification. At the due time, the app can play a local alarm sound and show an alarm notification or full-screen alarm view where Android permits it. The app requests notification, exact-alarm, full-screen-intent, foreground-service, and vibration capabilities for these features. It receives boot, time, timezone, app-update, and exact-alarm-permission broadcasts so it can restore scheduled alarms. You can manage notification and exact-alarm access in Android settings; denying access may delay or prevent alerts.

**Show Event Title on Lock Screen** is off by default. When off, reminder and alarm notifications use generic text without event titles or notes. The alarm view also hides its event title, category, and date/time, including while the device is locked. When on, notification titles may include the event title, and the alarm view may display event details on the lock screen. Changing the setting updates visible reminders and active alarm notifications in place and affects future alarms without changing the saved events. Android and device manufacturers control how notifications and full-screen intents appear; review your device's lock-screen notification settings too.

## Backup and transfer

Android backup is disabled for this app. The project also includes explicit rules excluding app data from Android cloud backup and device-to-device transfer. These settings do not delete data already on the device and do not control copies a user makes outside the app. Data normally stays until an event is deleted, the app's storage is cleared, or the app is uninstalled.

This document describes the source implementation as of the Phase 2 update. Lock-screen presentation and alarm behavior still need testing on physical devices and supported Android versions.
