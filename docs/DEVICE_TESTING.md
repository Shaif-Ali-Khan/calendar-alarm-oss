# Real-device testing checklist

**Status: every checklist case below is pending.** The developer reports personal use, but no case-by-case device result is recorded here. Use a spare device or emulator with synthetic events. Record the app revision, APK type, Android version, device model, battery policy, timezone, permissions, actual result, and date for each run. Do not include personal event data in shared evidence.

## Installation, data, and calendar

- [ ] Fresh install: launch, select each language, grant or deny prompts, create an event, and restart the app. Confirm the event remains.
- [ ] Upgrade: install a prior build with synthetic saved events, then install the new build over it without clearing storage. Confirm titles, notes, completion, snooze state, language, and privacy preference survive. Keep a safe copy of test data before upgrading.
- [ ] Create by date/time and by validity period. Check days, weeks, months, years, 28 and 56 days, month-end dates, leap day, and a year boundary.
- [ ] Reject an empty title, invalid validity, and a past due time. Edit and delete events; confirm scheduled notifications follow the change.
- [ ] Complete and renew an event. Confirm completed items appear in Completed and renewal returns them to upcoming events.

## Reminders and alarms

- [ ] Schedule a one-day-before silent notice with its configured evening time still in the future. Confirm exactly one notice at the intended local time and no alarm sound.
- [ ] Create an event after its preceding-evening notice time has passed. Confirm the app does not issue a late duplicate notice.
- [ ] Trigger a due-time alarm. Check sound looping, notification, full-screen view where Android permits, and wake/lock-screen behavior.
- [ ] Try all four alarm sounds and previews. Check the existing vibration setting and actual device vibration behavior; record any mismatch.
- [ ] Snooze for 10 minutes. Confirm the current alarm stops and exactly one later alarm occurs; then dismiss or mark done and confirm no further repeat.
- [ ] Reboot with a pending event. Confirm pending notice and due alarm schedules recover without duplicate alerts.
- [ ] Change device time and timezone on a disposable test device. Confirm future schedules follow the new local time and past notices are not duplicated.
- [ ] Deny and re-enable notification permission on Android 13+. Record notice and due-alarm behavior and permission prompts.
- [ ] Deny and re-enable exact-alarm access. Confirm the documented inexact fallback and rescheduling after access is restored.
- [ ] On Android 14+, check full-screen intent access and behavior with access allowed and denied.
- [ ] Apply restrictive battery optimization or background limits. Record actual delivery delays or suppression; restore device settings afterward.

## Lock-screen privacy and languages

- [ ] Confirm **Show Event Title on Lock Screen** defaults off on a fresh install and after upgrading data that lacks the preference key.
- [ ] With the preference off, inspect both notices and due alarms on a locked device. Confirm notification and alarm-view text, category, and date/time do not reveal event details or notes.
- [ ] Turn the preference on and off while a day-before notice is visible; confirm it updates in place without a second notice.
- [ ] Turn the preference on and off while a due alarm notification is active, where reachable; confirm generic text replaces the title without another alarm or full-screen launch.
- [ ] Restart the app and reboot the phone after changing the preference. Confirm it persists and future notifications follow it.
- [ ] Check English, Roman Hindi, Hindi, Urdu, and Arabic on the main screens, forms, settings, notifications, and alarm view. Record untranslated or clipped text.
- [ ] Check Arabic and Urdu RTL navigation, alignment, date/time labels, dialogs, and notification legibility.

## Privacy, backup, and offline use

- [ ] Turn off Wi-Fi and mobile data. Create, edit, complete, and alarm an event; confirm core functions remain available.
- [ ] On a disposable device/account, verify cloud backup and device-to-device transfer do not restore Calendar Alarm's event data. Do not clear a personal phone to perform this test.
- [ ] Verify deleting an event removes it from the app and cancels future alerts. Separately, confirm Android **Clear storage** or uninstall removes all local data only on a disposable test installation.

When recording a result, replace the checkbox with a checked box and add the device/build details and evidence reference. Keep failures visible until resolved; a successful debug build does not complete any item here.
