import 'dart:io';

import 'package:azkar/Controller/app_settings.dart';
import 'package:azkar/Controller/notification_service.dart';
import 'package:azkar/Controller/reminder_controller.dart';
import 'package:azkar/View/Details.dart';
import 'package:azkar/View/Home.dart';
import 'package:azkar/View/Reminders.dart';
import 'package:azkar/View/azkar_service.dart';
import 'package:azkar/model/reminder.dart';
import 'package:azkar/theme/arabic_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'widget_test.dart' show deviceSizes, setScreen, textScales, waitForHome, wrap;

class FakeGateway implements NotificationGateway {
  FakeGateway({this.isSupported = true, this.allowed = true});

  @override
  final bool isSupported;
  bool allowed;
  bool failSchedule = false;
  final List<int> tests = <int>[];
  final Map<int, Reminder> scheduled = <int, Reminder>{};
  ValueChanged<String>? onOpen;

  @override
  Future<void> initialize(ValueChanged<String> onOpen) async =>
      this.onOpen = onOpen;
  @override
  Future<bool> requestPermission() async => allowed;
  @override
  Future<bool> hasPermission() async => allowed;
  @override
  Future<void> schedule(Reminder reminder) async {
    if (failSchedule) throw StateError('schedule failed');
    scheduled[reminder.id] = reminder;
  }

  @override
  Future<void> cancel(int id) async => scheduled.remove(id);
  @override
  Future<void> showTest(Reminder reminder) async => tests.add(reminder.id);
}

Future<FakeGateway> startWith(FakeGateway gateway) async {
  ReminderController.instance = ReminderController(gateway);
  await ReminderController.instance.start();
  return gateway;
}

void main() {
  setUp(() async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppSettings.instance.load();
  });

  group('next occurrence', () {
    final Reminder daily = defaultReminders.first; // 6:00
    final Reminder friday =
        defaultReminders.firstWhere((Reminder r) => r.weekday != null);

    test('is today when the time has not passed', () {
      expect(daily.nextAfter(DateTime(2026, 12, 26, 5, 59)),
          DateTime(2026, 12, 26, 6));
    });

    test('is tomorrow when the time has passed or is now', () {
      expect(daily.nextAfter(DateTime(2026, 12, 31, 6)), DateTime(2027, 1, 1, 6));
    });

    test('weekly reminder lands on Friday', () {
      final DateTime next = friday.nextAfter(DateTime(2026, 12, 26, 12));
      expect(next.weekday, DateTime.friday);
      expect(next, DateTime(2027, 1, 1, friday.hour, friday.minute));
    });
  });

  test('reminders point to existing sections and have unique ids', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final Set<String> keys = (await AzkarService().loadAzkarData())
        .map((c) => c.key)
        .toSet();
    expect(defaultReminders.map((Reminder r) => r.id).toSet().length,
        defaultReminders.length);
    for (final Reminder r in defaultReminders) {
      expect(keys, contains(r.categoryKey));
      expect(r.enabled, isFalse);
    }
  });

  test('enabling, retiming and disabling keep the schedule in sync', () async {
    final FakeGateway gateway = await startWith(FakeGateway());
    final ReminderController c = ReminderController.instance;
    expect(gateway.scheduled, isEmpty);

    expect(await c.setEnabled(1, true), isTrue);
    expect(await c.setTime(1, 5, 15), isTrue);
    expect(gateway.scheduled[1]!.hour, 5);

    // تُستعاد الاختيارات وتُجدول من جديد عند إعادة تشغيل التطبيق.
    final FakeGateway restarted = await startWith(FakeGateway());
    expect(restarted.scheduled.keys, <int>[1]);
    expect(restarted.scheduled[1]!.minute, 15);

    expect(await ReminderController.instance.setEnabled(1, false), isTrue);
    expect(restarted.scheduled, isEmpty);
  });

  test('denied permission or a scheduling error leaves the reminder off',
      () async {
    await startWith(FakeGateway(allowed: false));
    expect(await ReminderController.instance.setEnabled(1, true), isFalse);
    expect(ReminderController.instance.hasEnabled, isFalse);

    await startWith(FakeGateway()..failSchedule = true);
    expect(await ReminderController.instance.setEnabled(1, true), isFalse);
    expect(ReminderController.instance.hasEnabled, isFalse);
  });

  for (final MapEntry<String, Size> entry in deviceSizes.entries) {
    for (final double scale in textScales) {
      testWidgets('Reminders screen fits: ${entry.key} @ text x$scale',
          (WidgetTester tester) async {
        setScreen(tester, entry.value);
        await startWith(FakeGateway());
        await tester.pumpWidget(wrap(const RemindersScreen(), scale));
        await tester.drag(find.byType(ListView), const Offset(0, -900));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Time picker is Arabic and saves the chosen time',
      (WidgetTester tester) async {
    setScreen(tester, const Size(360, 640));
    final FakeGateway gateway = await startWith(FakeGateway());
    await ReminderController.instance.setEnabled(1, true);
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        ArabicMaterialLocalizations.delegate,
      ],
      builder: (BuildContext context, Widget? c) =>
          Directionality(textDirection: TextDirection.rtl, child: c!),
      home: const RemindersScreen(),
    ));
    await tester.tap(find.byKey(const ValueKey<String>('time_1')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('م'));
    await tester.pump();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(gateway.scheduled[1]!.hour, 18);
  });

  testWidgets('Switch enables a reminder', (WidgetTester tester) async {
    setScreen(tester, const Size(393, 852));
    final FakeGateway gateway = await startWith(FakeGateway());
    await tester.pumpWidget(wrap(const RemindersScreen(), 1));
    await tester.tap(find.byKey(const ValueKey<String>('switch_2')));
    await tester.pumpAndSettle();
    expect(gateway.scheduled.keys, <int>[2]);
  });

  testWidgets('Speaker button previews that reminder',
      (WidgetTester tester) async {
    setScreen(tester, const Size(393, 852));
    final FakeGateway gateway = await startWith(FakeGateway());
    await tester.pumpWidget(wrap(const RemindersScreen(), 1));
    await tester.tap(find.byKey(const ValueKey<String>('test_2')));
    await tester.pumpAndSettle();
    expect(gateway.tests, <int>[2]);
  });

  test('every reminder has its own bundled voice clip', () {
    for (final Reminder r in defaultReminders) {
      expect(File('android/app/src/main/res/raw/${r.sound}.ogg').existsSync(),
          isTrue, reason: r.sound);
    }
    expect(defaultReminders.map((Reminder r) => r.sound).toSet().length,
        defaultReminders.length);
  });

  testWidgets('Unsupported platforms explain why switches are off',
      (WidgetTester tester) async {
    setScreen(tester, const Size(393, 852));
    await startWith(FakeGateway(isSupported: false));
    await tester.pumpWidget(wrap(const RemindersScreen(), 1));
    expect(find.textContaining('تعمل في تطبيق الهاتف'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch).first).onChanged, isNull);
  });

  testWidgets('Tapping a notification opens its section',
      (WidgetTester tester) async {
    setScreen(tester, const Size(393, 852));
    final FakeGateway gateway = await startWith(FakeGateway());
    await tester.pumpWidget(wrap(const Home(), 1));
    await waitForHome(tester);
    gateway.onOpen!('evening');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(DetailsScreen), findsOneWidget);
    expect(find.text('أذكار المساء'), findsWidgets);
    expect(ReminderController.instance.pendingCategory.value, isNull);
  });
}
