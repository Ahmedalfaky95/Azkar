// اختبارات تخطيط الشاشات على مقاسات أجهزة مختلفة.
//
// كل اختبار يعرض الشاشة على مقاس معيّن وبحجم خط عادي ومكبَّر،
// ويفشل تلقائيًا إذا خرج أي عنصر عن حدوده (RenderFlex overflow)
// أو حدث أي خطأ أثناء الرسم.

import 'package:azkar/Controller/app_settings.dart';
import 'package:azkar/Splash.dart';
import 'package:azkar/View/Details.dart';
import 'package:azkar/View/Favorites.dart';
import 'package:azkar/View/Home.dart';
import 'package:azkar/View/azkar_service.dart';
import 'package:azkar/View/settings_sheet.dart';
import 'package:azkar/main.dart';
import 'package:azkar/model/models.dart';
import 'package:azkar/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Map<String, Size> deviceSizes = <String, Size>{
  'tiny phone 240x432': Size(240, 432),
  'folded phone 280x653': Size(280, 653),
  'small phone 320x568': Size(320, 568),
  'phone 360x640': Size(360, 640),
  'phone 393x852': Size(393, 852),
  'large phone 430x932': Size(430, 932),
  'phone landscape 640x360': Size(640, 360),
  'phone landscape 852x393': Size(852, 393),
  'tablet 768x1024': Size(768, 1024),
  'tablet landscape 1280x800': Size(1280, 800),
};

const List<double> textScales = <double>[1.0, MyApp.maxTextScale];

void setScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// نفس إعدادات التطبيق (اتجاه RTL + الثيم) مع حجم خط محدد.
Widget wrap(Widget child, double textScale, {bool dark = false}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: dark ? AppTheme.dark() : AppTheme.light(),
    builder: (BuildContext context, Widget? c) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: Directionality(textDirection: TextDirection.rtl, child: c!),
    ),
    home: child,
  );
}

Future<List<AzkarCategory>> loadCategories(WidgetTester tester) async {
  final List<AzkarCategory>? categories =
      await tester.runAsync(() => AzkarService().loadAzkarData());
  expect(categories, isNotNull);
  expect(categories!, isNotEmpty);
  return categories;
}

/// يمرّر القائمة حتى نهايتها ليتم رسم كل العناصر.
Future<void> scrollThrough(WidgetTester tester, Finder scrollable) async {
  for (int i = 0; i < 60; i++) {
    await tester.drag(scrollable, const Offset(0, -500), warnIfMissed: false);
    await tester.pump();
  }
}

Future<void> waitForHome(WidgetTester tester) async {
  for (int i = 0;
      i < 200 && find.byType(CustomScrollView).evaluate().isEmpty;
      i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
  }
}

void main() {
  setUp(() async {
    // يمسح ملفات الأصول المخزّنة من اختبار سابق، حتى لا ينتظر الاختبار التالي
    // نتيجة تحميل قديمة لن تكتمل.
    rootBundle.clear();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppSettings.instance.load();
  });

  for (final MapEntry<String, Size> entry in deviceSizes.entries) {
    for (final double scale in textScales) {
      final String label = '${entry.key} @ text x$scale';

      testWidgets('Splash + welcome screen fit: $label',
          (WidgetTester tester) async {
        setScreen(tester, entry.value);
        await tester.pumpWidget(wrap(const Splash(), scale));
        for (int i = 0; i < 60; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();
        expect(find.byType(SecondPage), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Home screen fits: $label', (WidgetTester tester) async {
        setScreen(tester, entry.value);
        await tester.pumpWidget(wrap(const Home(), scale));
        await waitForHome(tester);
        expect(find.byKey(const ValueKey<String>('suggestion')), findsOneWidget);
        await scrollThrough(tester, find.byType(CustomScrollView));
        expect(find.byType(CategoryCard), findsWidgets);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Details screens fit: $label', (WidgetTester tester) async {
        setScreen(tester, entry.value);
        final List<AzkarCategory> categories = await loadCategories(tester);
        for (final AzkarCategory category in categories) {
          await tester.pumpWidget(
              wrap(DetailsScreen(key: UniqueKey(), category: category), scale));
          await tester.pump();
          expect(find.text(category.title), findsWidgets);
          await scrollThrough(tester, find.byType(ListView));
          expect(tester.takeException(), isNull, reason: category.title);
        }
      });
    }
  }

  testWidgets('Dark theme and settings sheet render',
      (WidgetTester tester) async {
    setScreen(tester, const Size(360, 640));
    await tester
        .pumpWidget(wrap(const Scaffold(body: SettingsSheet()), 1.3, dark: true));
    await tester.pump();
    expect(find.text('المظهر'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Counting completes a dhikr, saves it, and can be reset',
      (WidgetTester tester) async {
    setScreen(tester, const Size(393, 852));
    final List<AzkarCategory> categories = await loadCategories(tester);
    final AzkarCategory category =
        categories.firstWhere((AzkarCategory c) => c.key == 'prayer_after');
    final SingleAzkar first = category.azkarList.first;
    await tester.pumpWidget(wrap(DetailsScreen(category: category), 1));

    final Finder counter = find.byKey(ValueKey<String>('count_${first.id}'));
    for (int i = 0; i < first.repeat; i++) {
      await tester.tap(counter);
      await tester.pump(const Duration(milliseconds: 250));
    }
    expect(first.isCompleted, isTrue);
    expect(find.text('اكتمل'), findsOneWidget);

    // نقرة زائدة لا تتجاوز العدد المطلوب.
    await tester.tap(counter);
    await tester.pump();
    expect(first.currentCount, first.repeat);

    await tester.tap(find.byTooltip('البدء من جديد').first);
    await tester.pumpAndSettle();
    expect(first.currentCount, 0);
  });

  testWidgets('A saved dhikr appears in favorites',
      (WidgetTester tester) async {
    setScreen(tester, const Size(393, 852));
    final List<AzkarCategory> categories = await loadCategories(tester);
    final SingleAzkar dhikr = categories.first.azkarList[4];
    await tester
        .pumpWidget(wrap(FavoritesScreen(categories: categories), 1));
    expect(find.text(dhikr.textAr), findsNothing);
    AppSettings.instance.toggleFavorite(dhikr.id);
    await tester.pump();
    expect(find.text(dhikr.textAr), findsOneWidget);
    AppSettings.instance.toggleFavorite(dhikr.id);
  });

  testWidgets('Search shows matching adhkar', (WidgetTester tester) async {
    setScreen(tester, const Size(393, 852));
    final List<AzkarCategory> categories = await loadCategories(tester);
    await tester.pumpWidget(wrap(SearchScreen(categories: categories), 1));
    await tester.enterText(find.byType(TextField), 'أصبحنا');
    await tester.pump();
    expect(find.textContaining('أَصْبَحْنَا'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
