// اختبارات تخطيط الشاشات على مقاسات أجهزة مختلفة.
//
// كل اختبار يعرض الشاشة على مقاس معيّن وبحجم خط عادي ومكبَّر،
// ويفشل تلقائيًا إذا خرج أي عنصر عن حدوده (RenderFlex overflow)
// أو حدث أي خطأ أثناء الرسم.

import 'package:azkar/Splash.dart';
import 'package:azkar/View/Details.dart';
import 'package:azkar/View/Home.dart';
import 'package:azkar/View/azkar_service.dart';
import 'package:azkar/main.dart';
import 'package:azkar/model/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

const Map<String, Size> deviceSizes = {
  'small phone 320x568': Size(320, 568),
  'phone 360x640': Size(360, 640),
  'phone 393x852': Size(393, 852),
  'large phone 430x932': Size(430, 932),
  'phone landscape 640x360': Size(640, 360),
  'phone landscape 852x393': Size(852, 393),
  'tablet 768x1024': Size(768, 1024),
  'tablet landscape 1280x800': Size(1280, 800),
};

const List<double> textScales = [1.0, MyApp.maxTextScale];

void setScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// نفس إعدادات التطبيق (اتجاه RTL + الثيم) مع حجم خط محدد.
Widget wrap(Widget child, double textScale) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.green)
          .copyWith(primary: MyApp.primaryCustomColor),
      useMaterial3: true,
    ),
    builder: (context, c) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: Directionality(textDirection: TextDirection.rtl, child: c!),
    ),
    home: child,
  );
}

Future<List<AzkarCategory>> loadCategories(WidgetTester tester) async {
  final categories =
      await tester.runAsync(() => AzkarService().loadAzkarData());
  expect(categories, isNotNull);
  expect(categories!, isNotEmpty);
  return categories;
}

/// يمرّر القائمة حتى نهايتها ليتم رسم كل العناصر.
Future<void> scrollThrough(WidgetTester tester, Finder scrollable) async {
  for (var i = 0; i < 40; i++) {
    await tester.drag(scrollable, const Offset(0, -400));
    await tester.pump();
  }
}

void main() {
  // يمسح ملفات الأصول المخزّنة من اختبار سابق، حتى لا ينتظر الاختبار التالي
  // نتيجة تحميل قديمة لن تكتمل.
  setUp(() => rootBundle.clear());

  for (final entry in deviceSizes.entries) {
    for (final scale in textScales) {
      final label = '${entry.key} @ text x$scale';

      testWidgets('Splash + welcome screen fit: $label', (tester) async {
        setScreen(tester, entry.value);
        await tester.pumpWidget(wrap(const Splash(), scale));
        // تشغيل الحركة كاملة حتى الانتقال إلى الشاشة الترحيبية
        for (var i = 0; i < 80; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();
        expect(find.byType(SecondPage), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Home screen fits: $label', (tester) async {
        setScreen(tester, entry.value);
        await tester.pumpWidget(wrap(const Home(), scale));
        // انتظار تحميل ملف الأذكار
        for (var i = 0; i < 200 && find.byType(CategoryCard).evaluate().isEmpty; i++) {
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 50)));
          await tester.pump();
        }
        if (find.byType(CategoryCard).evaluate().isEmpty) {
          final scrollable = tester.state<ScrollableState>(find.byType(Scrollable).first);
          debugPrint('DIAG progress=${find.byType(CircularProgressIndicator).evaluate().length} '
              'maxScroll=${scrollable.position.maxScrollExtent} '
              'viewport=${scrollable.position.viewportDimension} '
              'texts=${find.byType(Text).evaluate().map((e) => (e.widget as Text).data).toList()}');
          await scrollThrough(tester, find.byType(CustomScrollView));
          debugPrint('DIAG after scroll cards=${find.byType(CategoryCard).evaluate().length}');
        }
        expect(find.byType(CategoryCard), findsWidgets);
        await scrollThrough(tester, find.byType(CustomScrollView));
        expect(tester.takeException(), isNull);
      });

      testWidgets('Details screens fit: $label', (tester) async {
        setScreen(tester, entry.value);
        final categories = await loadCategories(tester);
        for (final category in categories) {
          await tester.pumpWidget(
              wrap(DetailsScreen(key: UniqueKey(), category: category), scale));
          await tester.pump();
          expect(find.text(category.title), findsWidgets);

          // حالة "مكتمل" لأول ذكر (يتغير نص الزر إلى "إعادة التعيين")
          final first = category.azkarList.first;
          for (var i = 0; i < first.repeat; i++) {
            await tester.ensureVisible(find.text('تسبيح').first);
            await tester.pump();
            await tester.tap(find.text('تسبيح').first);
            await tester.pump();
          }
          expect(find.text('إعادة التعيين'), findsWidgets);

          await scrollThrough(tester, find.byType(ListView));
          expect(tester.takeException(), isNull);

          for (final azkar in category.azkarList) {
            azkar.resetCount();
          }
        }
      });
    }
  }
}
