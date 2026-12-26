import 'dart:convert';

import 'package:calendar_alarm/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAndroidBridge {
  FakeAndroidBridge({List<Event>? events, this.initialAlarm})
      : state = {
          'events': (events ?? []).map((event) => event.toJson()).toList(),
          'language': 'English',
          'onboarded': true,
        };

  Map<String, dynamic> state;
  String? initialAlarm;
  int stopCalls = 0;

  void attach() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(native, (call) async {
      switch (call.method) {
        case 'loadState':
          return jsonEncode(state);
        case 'initialAlarm':
          return initialAlarm;
        case 'saveState':
          state = jsonDecode(call.arguments as String) as Map<String, dynamic>;
          return null;
        case 'setLockScreenPrivacy':
          state['showEventTitleOnLockScreen'] = call.arguments as bool;
          return null;
        case 'stopAlarm':
          stopCalls++;
          initialAlarm = null;
          return null;
        case 'requestPermissions':
        case 'previewSound':
        case 'stopPreview':
          return null;
      }
      throw MissingPluginException('Unexpected call: ${call.method}');
    });
  }

  void detach() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(native, null);
  }

  List<dynamic> get savedEvents => state['events'] as List<dynamic>;
}

Event syntheticEvent([String title = 'Synthetic event']) => Event(
      id: 'synthetic-1',
      title: title,
      due: DateTime.now().add(const Duration(days: 40)),
      note: 'Synthetic note',
    );

Future<void> showApp(WidgetTester tester, FakeAndroidBridge bridge) async {
  bridge.attach();
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    bridge.detach();
  });
  await tester.pumpWidget(const CalendarAlarm());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('form rejects an empty title', (tester) async {
    final bridge = FakeAndroidBridge();
    await showApp(tester, bridge);
    await tester.tap(find.text('Add Reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save reminder'));
    await tester.pump();
    expect(find.text('Enter a title'), findsOneWidget);
    expect(bridge.savedEvents, isEmpty);
  });

  testWidgets('form rejects an invalid validity period', (tester) async {
    final bridge = FakeAndroidBridge();
    await showApp(tester, bridge);
    await tester.tap(find.text('Add Reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set validity'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'New synthetic event');
    await tester.enterText(find.byType(TextField).at(1), '0');
    await tester.tap(find.text('Save reminder'));
    await tester.pump();
    expect(find.text('Enter a validity between 1 and 36500.'), findsOneWidget);
    expect(bridge.savedEvents, isEmpty);
  });

  testWidgets('form creates a future event from a validity period',
      (tester) async {
    final bridge = FakeAndroidBridge();
    await showApp(tester, bridge);
    await tester.tap(find.text('Add Reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set validity'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'New synthetic event');
    await tester.tap(find.text('Save reminder'));
    await tester.pumpAndSettle();
    expect(bridge.savedEvents, hasLength(1));
    final saved = bridge.savedEvents.single as Map<String, dynamic>;
    expect(saved['title'], 'New synthetic event');
    expect(saved['duration'], 28);
  });

  testWidgets('editing preserves event ID and deletion removes local event',
      (tester) async {
    final bridge = FakeAndroidBridge(events: [syntheticEvent()]);
    await showApp(tester, bridge);

    await tester.tap(find.text('Synthetic event').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byType(TextField).first, 'Edited synthetic event');
    await tester.tap(find.text('Save reminder'));
    await tester.pumpAndSettle();
    expect((bridge.savedEvents.single as Map<String, dynamic>)['id'],
        'synthetic-1');
    expect((bridge.savedEvents.single as Map<String, dynamic>)['title'],
        'Edited synthetic event');

    await tester.tap(find.text('Edited synthetic event').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(bridge.savedEvents, isEmpty);
  });

  testWidgets('completion saves event and shows it in Completed',
      (tester) async {
    final bridge = FakeAndroidBridge(events: [syntheticEvent()]);
    await showApp(tester, bridge);

    await tester.tap(find.text('Synthetic event').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark done'));
    await tester.pumpAndSettle();
    expect((bridge.savedEvents.single as Map<String, dynamic>)['completedAt'],
        isNotNull);
    expect(bridge.stopCalls, 1);

    await tester.tap(find.text('Completed').last);
    await tester.pumpAndSettle();
    expect(find.text('Synthetic event'), findsOneWidget);
  });

  testWidgets('snooze stores a later time and stops the current alarm',
      (tester) async {
    final bridge = FakeAndroidBridge(
      events: [syntheticEvent()],
      initialAlarm: 'synthetic-1',
    );
    await showApp(tester, bridge);
    expect(find.text('Synthetic event'), findsNothing);
    expect(find.text('Calendar alarm'), findsOneWidget);

    final before = DateTime.now();
    await tester.tap(find.text('Snooze 10 min'));
    await tester.pumpAndSettle();
    final saved = bridge.savedEvents.single as Map<String, dynamic>;
    final snooze = DateTime.parse(saved['snoozeUntil'] as String);
    expect(snooze.isAfter(before.add(const Duration(minutes: 9))), isTrue);
    expect(snooze.isBefore(DateTime.now().add(const Duration(minutes: 11))),
        isTrue);
    expect(bridge.stopCalls, 1);
  });

  testWidgets('privacy defaults off and persists after app restart',
      (tester) async {
    final bridge = FakeAndroidBridge();
    await showApp(tester, bridge);
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    final toggle =
        find.widgetWithText(SwitchListTile, 'Show Event Title on Lock Screen');
    await tester.ensureVisible(toggle);
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(bridge.state['showEventTitleOnLockScreen'], isTrue);

    // A later full-state save must retain the preference too.
    final vibration = find.widgetWithText(SwitchListTile, 'Vibration');
    await tester.ensureVisible(vibration);
    await tester.tap(vibration);
    await tester.pumpAndSettle();
    expect(bridge.state['showEventTitleOnLockScreen'], isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const CalendarAlarm());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(toggle);
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
  });
}
