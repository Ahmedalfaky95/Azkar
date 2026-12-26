/// تذكير متكرر بأحد أقسام الأذكار.
class Reminder {
  final int id;
  final String title;
  final String body;

  /// القسم الذي يُفتح عند الضغط على الإشعار.
  final String categoryKey;
  final int hour;
  final int minute;

  /// يوم الأسبوع (مثل [DateTime.friday])، أو null إذا كان التذكير يوميًا.
  final int? weekday;
  final bool enabled;

  const Reminder({
    required this.id,
    required this.title,
    required this.body,
    required this.categoryKey,
    required this.hour,
    required this.minute,
    this.weekday,
    this.enabled = false,
  });

  /// ملف الصوت الذي ينطق اسم التذكير (في مجلد raw على أندرويد).
  String get sound => 'azkar_$categoryKey';

  Reminder copyWith({int? hour, int? minute, bool? enabled}) => Reminder(
        id: id,
        title: title,
        body: body,
        categoryKey: categoryKey,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        weekday: weekday,
        enabled: enabled ?? this.enabled,
      );

  /// أول موعد قادم بعد [now] بالتوقيت المحلي للجهاز.
  DateTime nextAfter(DateTime now) {
    DateTime next = DateTime(now.year, now.month, now.day, hour, minute);
    while (!next.isAfter(now) || (weekday != null && next.weekday != weekday)) {
      next = DateTime(next.year, next.month, next.day + 1, hour, minute);
    }
    return next;
  }
}

/// التذكيرات المتاحة وأوقاتها المقترحة. كلها موقوفة حتى يفعّلها المستخدم.
const List<Reminder> defaultReminders = <Reminder>[
  Reminder(
    id: 1,
    title: 'أذكار الصباح',
    body: 'ابدأ يومك بذكر الله. اضغط لقراءة أذكار الصباح.',
    categoryKey: 'morning',
    hour: 6,
    minute: 0,
  ),
  Reminder(
    id: 2,
    title: 'أذكار المساء',
    body: 'حان وقت أذكار المساء. اضغط لقراءتها.',
    categoryKey: 'evening',
    hour: 16,
    minute: 30,
  ),
  Reminder(
    id: 3,
    title: 'أذكار النوم',
    body: 'اختم يومك بذكر الله قبل النوم.',
    categoryKey: 'sleep',
    hour: 22,
    minute: 0,
  ),
  Reminder(
    id: 4,
    title: 'الاستغفار',
    body: 'خذ دقيقة للاستغفار الآن.',
    categoryKey: 'istighfar',
    hour: 12,
    minute: 30,
  ),
  Reminder(
    id: 5,
    title: 'الصلاة على النبي ﷺ يوم الجمعة',
    body: 'اليوم الجمعة، فأكثر من الصلاة على النبي ﷺ.',
    categoryKey: 'salawat',
    hour: 10,
    minute: 0,
    weekday: DateTime.friday,
  ),
];
