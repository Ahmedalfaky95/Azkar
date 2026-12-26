import 'dart:convert';

import 'package:azkar/model/models.dart';
import 'package:flutter/services.dart';

/// نتيجة بحث: الذكر مع القسم الذي ينتمي إليه.
class AzkarMatch {
  final AzkarCategory category;
  final SingleAzkar azkar;

  const AzkarMatch(this.category, this.azkar);
}

class AzkarService {
  static const String _dataPath = 'assets/azkar_data.json';

  Future<List<AzkarCategory>> loadAzkarData() async {
    final ByteData data = await rootBundle.load(_dataPath);
    final String response = utf8.decode(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    final List<dynamic> jsonList = json.decode(response) as List<dynamic>;
    return jsonList
        .map((dynamic e) => AzkarCategory.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// بحث يتجاهل التشكيل واختلاف صور الهمزة والألف والتاء المربوطة.
  static List<AzkarMatch> search(List<AzkarCategory> all, String query) {
    final String q = normalize(query);
    if (q.length < 2) return const <AzkarMatch>[];
    return <AzkarMatch>[
      for (final AzkarCategory c in all)
        for (final SingleAzkar a in c.azkarList)
          if (normalize('${c.title} ${a.title ?? ''} ${a.textAr} ${a.source}')
              .contains(q))
            AzkarMatch(c, a),
    ];
  }

  static final RegExp _marks = RegExp(
    '[\u0610-\u061A\u064B-\u065F\u06D6-\u06ED\u08F0-\u08F2\u0640ء]',
  );

  static String normalize(String text) {
    return text
        // الألف الخنجرية في الرسم العثماني تُكتب ألفًا في الإملاء الحديث
        .replaceAll('\u0670', 'ا')
        .replaceAll(_marks, '')
        .replaceAll(RegExp('[أإآٱ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ی', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll('ة', 'ه')
        // كلمات شائعة تُكتب بلا ألف
        .replaceAll('الرحمان', 'الرحمن')
        .replaceAll('الاه', 'اله')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
