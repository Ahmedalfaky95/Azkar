import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// نصوص النظام التي تظهر في التطبيق (نافذة الوقت وقوائم النسخ) بالعربية.
/// أخف كثيرًا من حزمة الترجمة الكاملة التي تضم عشرات اللغات.
class ArabicMaterialLocalizations extends DefaultMaterialLocalizations {
  const ArabicMaterialLocalizations();

  static const LocalizationsDelegate<MaterialLocalizations> delegate =
      _ArabicDelegate();

  @override
  String get okButtonLabel => 'موافق';
  @override
  String get cancelButtonLabel => 'إلغاء';
  @override
  String get closeButtonTooltip => 'إغلاق';
  @override
  String get backButtonTooltip => 'رجوع';
  @override
  String get modalBarrierDismissLabel => 'إغلاق';
  @override
  String get copyButtonLabel => 'نسخ';
  @override
  String get cutButtonLabel => 'قص';
  @override
  String get pasteButtonLabel => 'لصق';
  @override
  String get selectAllButtonLabel => 'تحديد الكل';
  @override
  String get anteMeridiemAbbreviation => 'ص';
  @override
  String get postMeridiemAbbreviation => 'م';
  @override
  String get timePickerHourLabel => 'الساعة';
  @override
  String get timePickerMinuteLabel => 'الدقيقة';
  @override
  String get timePickerHourModeAnnouncement => 'اختر الساعة';
  @override
  String get timePickerMinuteModeAnnouncement => 'اختر الدقيقة';
  @override
  String get inputTimeModeButtonLabel => 'الكتابة بلوحة المفاتيح';
  @override
  String get dialModeButtonLabel => 'الاختيار من الساعة';
  @override
  String get invalidTimeLabel => 'أدخل وقتًا صحيحًا';
}

class _ArabicDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const _ArabicDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture<MaterialLocalizations>(
        const ArabicMaterialLocalizations(),
      );

  @override
  bool shouldReload(_ArabicDelegate old) => false;
}
