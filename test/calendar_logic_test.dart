import 'package:calendar_alarm/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('calendar dates', () {
    test('month-end validity clamps to leap-day February', () {
      expect(addDuration(DateTime(2024, 1, 31, 9, 15), 1, 'months'),
          DateTime(2024, 2, 29, 9, 15));
      expect(addDuration(DateTime(2025, 1, 31, 9, 15), 1, 'months'),
          DateTime(2025, 2, 28, 9, 15));
    });

    test('yearly validity handles a leap-day anniversary', () {
      expect(addDuration(DateTime(2024, 2, 29, 18, 0), 1, 'years'),
          DateTime(2025, 2, 28, 18, 0));
    });

    test('week and day validity cross a year boundary at the same wall time',
        () {
      expect(addDuration(DateTime(2025, 12, 28, 23, 45), 1, 'weeks'),
          DateTime(2026, 1, 4, 23, 45));
      expect(addDuration(DateTime(2025, 12, 31, 0, 5), 1, 'days'),
          DateTime(2026, 1, 1, 0, 5));
    });

    test('clock labels handle midnight and noon', () {
      expect(clock(DateTime(2026, 1, 1, 0, 5)), '12:05 AM');
      expect(clock(DateTime(2026, 1, 1, 12, 0)), '12:00 PM');
      expect(clock(DateTime(2026, 1, 1, 23, 59)), '11:59 PM');
    });
  });

  group('local event data', () {
    test('round trip retains notes, completion, and snooze timestamps', () {
      final original = Event(
        id: 'synthetic-1',
        title: 'Test event',
        due: DateTime(2030, 6, 30, 8, 20),
        category: 'Health',
        sound: 'Gentle',
        duration: 28,
        unit: 'days',
        note: 'Synthetic note',
        completedAt: DateTime(2030, 6, 29, 14),
        snoozeUntil: DateTime(2030, 6, 30, 8, 30),
      );

      final restored = Event.fromJson(original.toJson());
      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.due, original.due);
      expect(restored.category, original.category);
      expect(restored.sound, original.sound);
      expect(restored.duration, original.duration);
      expect(restored.unit, original.unit);
      expect(restored.note, original.note);
      expect(restored.completedAt, original.completedAt);
      expect(restored.snoozeUntil, original.snoozeUntil);
      expect(restored.completed, isTrue);
    });

    test('older event JSON retains supported defaults', () {
      final restored = Event.fromJson({
        'id': 'legacy',
        'title': 'Older event',
        'due': '2030-01-02T03:04:00.000',
      });
      expect(restored.sound, 'Classic');
      expect(restored.category, 'Other');
      expect(restored.note, isEmpty);
      expect(restored.duration, 0);
      expect(restored.completed, isFalse);
      expect(restored.snoozeUntil, isNull);
    });
  });

  test('all supported languages have the same keys and privacy messages', () {
    expect(strings.keys,
        containsAll(['English', 'Roman Hindi', 'हिन्दी', 'اردو', 'العربية']));
    final englishKeys = strings['English']!.keys.toSet();
    for (final entry in strings.entries) {
      expect(entry.value.keys.toSet(), englishKeys, reason: entry.key);
      for (final key in [
        'lockTitle',
        'lockDescription',
        'genericNoticeTitle',
        'genericNoticeBody',
        'genericAlarmTitle',
        'genericAlarmBody',
      ]) {
        expect(entry.value[key], isNotEmpty, reason: '${entry.key}: $key');
      }
    }
  });
}
