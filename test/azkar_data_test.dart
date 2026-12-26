// يتحقق من سلامة ملف الأذكار: لا ذكر بلا مصدر أو درجة، ولا معرّفات مكررة.
import 'package:azkar/View/azkar_service.dart';
import 'package:azkar/model/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<AzkarCategory> categories;
  setUpAll(() async => categories = await AzkarService().loadAzkarData());

  test('every category is complete and belongs to a known group', () {
    expect(categories.length, 24);
    for (final AzkarCategory c in categories) {
      expect(categoryGroups.keys, contains(c.group), reason: c.title);
      expect(c.azkarList, isNotEmpty, reason: c.title);
    }
  });

  test('every dhikr has text, source, grade and a valid count', () {
    final Set<int> ids = <int>{};
    for (final AzkarCategory c in categories) {
      for (final SingleAzkar a in c.azkarList) {
        expect(ids.add(a.id), isTrue, reason: 'duplicate id ${a.id}');
        expect(a.textAr.trim(), isNotEmpty);
        expect(a.textAr.contains('\uFFFD'), isFalse, reason: a.textAr);
        expect(a.source.trim(), isNotEmpty, reason: a.textAr);
        expect(a.grade.trim(), isNotEmpty, reason: a.textAr);
        expect(a.grade.contains('?'), isFalse, reason: a.textAr);
        expect(a.repeat, greaterThan(0));
      }
    }
  });

  test('search ignores diacritics, hamza forms and Uthmani spelling', () {
    expect(AzkarService.search(categories, 'سبحان الله وبحمده'), isNotEmpty);
    expect(AzkarService.search(categories, 'أستغفر'), isNotEmpty);
    expect(AzkarService.search(categories, 'ربنا آتنا في الدنيا'), isNotEmpty);
    expect(AzkarService.search(categories, 'zzz'), isEmpty);
  });
}
