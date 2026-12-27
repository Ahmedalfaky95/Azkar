import 'dart:io';

import 'package:azkar/Controller/app_settings.dart';
import 'package:azkar/Controller/update_service.dart';
import 'package:azkar/View/Home.dart';
import 'package:azkar/View/settings_sheet.dart';
import 'package:azkar/View/update_dialog.dart';
import 'package:azkar/app_version.dart';
import 'package:azkar/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

DateTime clock = DateTime(2027);
int requests = 0;

UpdateService serviceFor(int build, {bool offline = false}) => UpdateService(
      isSupported: true,
      now: () => clock,
      latestTag: () async {
        requests++;
        if (offline) throw const SocketException('offline');
        return 'v1.0.99';
      },
      readText: (String url) async => url.endsWith('pubspec.yaml')
          ? 'name: azkar\nversion: 9.8.7+$build\n'
          : 'سطر من الجديد',
    );

Widget wrap(Widget child, {double scale = 1}) => MaterialApp(
      theme: AppTheme.light(),
      builder: (BuildContext context, Widget? c) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: Directionality(textDirection: TextDirection.rtl, child: c!),
      ),
      home: child,
    );

void main() {
  setUp(() async {
    rootBundle.clear();
    clock = DateTime(2027);
    requests = 0;
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppSettings.instance.load();
  });
  tearDown(() => UpdateService.instance = UpdateService());

  test('App version matches pubspec.yaml', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains(RegExp('^version: ${RegExp.escape('$appVersion+$appBuild')}\\s*\$',
          multiLine: true)),
    );
  });

  test('Finds a newer release and links to its APK', () async {
    final AppUpdate? update = await serviceFor(appBuild + 1).check();
    expect(update!.version, '9.8.7');
    expect(update.notes, 'سطر من الجديد');
    expect(update.url,
        'https://github.com/Ahmedalfaky95/Azkar/releases/download/v1.0.99/azkar.apk');
  });

  test('Same or older release is not an update', () async {
    expect(await serviceFor(appBuild).check(), isNull);
    expect(await serviceFor(appBuild - 1).check(), isNull);
  });

  test('Checks once a day, and waits three days after "later"', () async {
    final UpdateService service = serviceFor(appBuild + 1);
    expect(await service.checkOnOpen(), isNotNull);
    expect(await service.checkOnOpen(), isNull);
    expect(requests, 1);
    clock = clock.add(const Duration(days: 1, minutes: 1));
    expect(await service.checkOnOpen(), isNotNull);
    await service.snooze();
    clock = clock.add(const Duration(days: 2));
    expect(await service.checkOnOpen(), isNull);
    clock = clock.add(const Duration(days: 2));
    expect(await service.checkOnOpen(), isNotNull);
  });

  test('Being offline is silent and tried again next time', () async {
    expect(
        await serviceFor(appBuild + 1, offline: true).checkOnOpen(), isNull);
    expect(await serviceFor(appBuild + 1).checkOnOpen(), isNotNull);
  });

  testWidgets('Home announces a new release', (WidgetTester tester) async {
    UpdateService.instance = serviceFor(appBuild + 1);
    await tester.pumpWidget(wrap(const Home()));
    for (int i = 0;
        i < 100 && find.byType(UpdateDialog).evaluate().isEmpty;
        i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('صدر الإصدار 9.8.7'), findsOneWidget);
    // إغلاق النافذة دون انتظار دوران مؤشر التحميل.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('لاحقًا'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(UpdateDialog), findsNothing);
  });

  testWidgets('Dialog and settings fit a tiny phone with large text',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(240, 432);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    UpdateService.instance = serviceFor(appBuild);
    await tester.pumpWidget(wrap(
      const UpdateDialog(
        update: AppUpdate(
            version: '9.8.7', build: 99, url: '', notes: 'سطر\nسطر\nسطر'),
      ),
      scale: 1.3,
    ));
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
        wrap(const Scaffold(body: SettingsSheet()), scale: 1.3));
    await tester.ensureVisible(find.byType(UpdateTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(OutlinedButton));
    await tester.pumpAndSettle();
    expect(find.text('لديك آخر إصدار.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
