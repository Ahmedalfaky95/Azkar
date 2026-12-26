import 'package:azkar/Controller/app_settings.dart';
import 'package:flutter/material.dart';

/// ذكر أو دعاء واحد مع مصدره ودرجته.
class SingleAzkar {
  final int id;
  final String? title;
  final String textAr;
  final int repeat;
  final String? virtueAr;
  final String source;
  final String grade;

  /// نص قرآني يُعرض بخط المصحف.
  final bool isQuran;

  const SingleAzkar({
    required this.id,
    required this.textAr,
    required this.repeat,
    required this.source,
    required this.grade,
    this.title,
    this.virtueAr,
    this.isQuran = false,
  });

  factory SingleAzkar.fromJson(Map<String, dynamic> json) {
    return SingleAzkar(
      id: json['id'] as int,
      title: json['title'] as String?,
      textAr: json['text_ar'] as String,
      repeat: json['repeat'] as int,
      virtueAr: json['virtue_ar'] as String?,
      source: json['source'] as String,
      grade: json['grade'] as String,
      isQuran: json['kind'] == 'quran',
    );
  }

  int get currentCount => AppSettings.instance.countOf(id).clamp(0, repeat);
  int get remaining => repeat - currentCount;
  bool get isCompleted => remaining <= 0;

  void increment() {
    if (!isCompleted) AppSettings.instance.setCount(id, currentCount + 1);
  }

  void resetCount() => AppSettings.instance.setCount(id, 0);

  /// النص الجاهز للنسخ مع مصدره.
  String get shareText => '$textAr\n\n$source — $grade';
}

/// قسم من أقسام الأذكار.
class AzkarCategory {
  final String key;
  final String group;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<SingleAzkar> azkarList;

  const AzkarCategory({
    required this.key,
    required this.group,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.azkarList,
  });

  factory AzkarCategory.fromJson(Map<String, dynamic> json) {
    return AzkarCategory(
      key: json['key'] as String,
      group: json['group'] as String,
      title: json['category_title'] as String,
      subtitle: json['subtitle'] as String,
      icon: _icons[json['icon']] ?? Icons.menu_book_rounded,
      color: Color(int.parse('0xFF${json['color_hex']}')),
      azkarList: (json['azkar_list'] as List<dynamic>)
          .map((dynamic e) => SingleAzkar.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  int get completedCount =>
      azkarList.where((SingleAzkar a) => a.isCompleted).length;

  /// نسبة الإنجاز: كل ذكر له الوزن نفسه مهما كان عدد تكراره.
  double get progress {
    if (azkarList.isEmpty) return 0;
    final double sum = azkarList.fold<double>(
      0,
      (double total, SingleAzkar a) => total + a.currentCount / a.repeat,
    );
    return (sum / azkarList.length).clamp(0.0, 1.0);
  }

  void reset() =>
      AppSettings.instance.resetCounts(azkarList.map((SingleAzkar a) => a.id));
}

/// مجموعات الأقسام بترتيب ظهورها في الشاشة الرئيسية.
const Map<String, String> categoryGroups = <String, String>{
  'daily': 'أذكار اليوم والليلة',
  'worship': 'العبادات',
  'dua': 'الدعاء والذكر',
  'life': 'الحياة اليومية',
  'needs': 'الشدائد والمرض',
};

const Map<String, IconData> _icons = <String, IconData>{
  'sunrise': Icons.wb_sunny_rounded,
  'moon': Icons.nights_stay_rounded,
  'mosque': Icons.task_alt_rounded,
  'bed': Icons.bedtime_rounded,
  'alarm': Icons.wb_twilight_rounded,
  'prayer': Icons.mosque_rounded,
  'adhan': Icons.campaign_rounded,
  'water': Icons.water_drop_rounded,
  'lantern': Icons.light_rounded,
  'kaaba': Icons.explore_rounded,
  'home': Icons.home_rounded,
  'food': Icons.restaurant_rounded,
  'clothes': Icons.checkroom_rounded,
  'travel': Icons.flight_takeoff_rounded,
  'rain': Icons.thunderstorm_rounded,
  'heart': Icons.favorite_rounded,
  'health': Icons.healing_rounded,
  'flower': Icons.local_florist_rounded,
  'people': Icons.groups_rounded,
  'refresh': Icons.autorenew_rounded,
  'beads': Icons.blur_circular_rounded,
  'star': Icons.auto_awesome_rounded,
  'quran': Icons.menu_book_rounded,
  'dua': Icons.volunteer_activism_rounded,
};

/// تحويل الأرقام إلى الأرقام العربية المستخدمة في الواجهة.
String arabicNumber(int number) {
  const String digits = '٠١٢٣٤٥٦٧٨٩';
  return number
      .toString()
      .split('')
      .map((String d) => int.tryParse(d) == null ? d : digits[int.parse(d)])
      .join();
}

/// صياغة عدد الأذكار بالعربية.
String azkarCountLabel(int n) {
  if (n == 1) return 'ذكر واحد';
  if (n == 2) return 'ذكران';
  if (n <= 10) return '${arabicNumber(n)} أذكار';
  return '${arabicNumber(n)} ذكرًا';
}
