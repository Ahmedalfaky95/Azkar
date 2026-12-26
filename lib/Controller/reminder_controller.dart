import 'package:azkar/Controller/notification_service.dart';
import 'package:azkar/model/reminder.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// يحفظ اختيارات المستخدم في التذكيرات ويبقي جدول الإشعارات مطابقًا لها.
class ReminderController extends ChangeNotifier {
  ReminderController(this._gateway);

  static ReminderController instance =
      ReminderController(LocalNotificationGateway());

  final NotificationGateway _gateway;

  /// القسم المطلوب فتحه بعد الضغط على إشعار. تقرؤه الشاشة الرئيسية ثم تمسحه.
  final ValueNotifier<String?> pendingCategory = ValueNotifier<String?>(null);

  SharedPreferences? _prefs;
  List<Reminder> _reminders = defaultReminders;
  bool _ready = false;
  bool _permission = true;

  List<Reminder> get reminders => List<Reminder>.unmodifiable(_reminders);
  bool get isSupported => _gateway.isSupported;
  bool get hasEnabled => _reminders.any((Reminder r) => r.enabled);

  /// هناك تذكيرات مفعّلة لكن الجهاز يمنع إشعارات التطبيق.
  bool get isBlocked => isSupported && hasEnabled && !_permission;

  Future<void> start() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      _prefs = prefs;
      _reminders = <Reminder>[
        for (final Reminder r in defaultReminders)
          r.copyWith(
            enabled: prefs.getBool('reminder_${r.id}_on'),
            hour: prefs.getInt('reminder_${r.id}_hour'),
            minute: prefs.getInt('reminder_${r.id}_minute'),
          ),
      ];
      notifyListeners();
      if (!isSupported) return;
      await _gateway.initialize((String key) => pendingCategory.value = key);
      _ready = true;
      await refresh();
    } catch (e) {
      // فشل الإشعارات لا يمنع استخدام التطبيق.
      debugPrint('Reminders could not start: $e');
    }
  }

  /// يعيد قراءة الإذن وجدولة التذكيرات، عند التشغيل والعودة إلى التطبيق.
  Future<void> refresh() async {
    if (!_ready) return;
    try {
      _permission = await _gateway.hasPermission();
      for (final Reminder r in _reminders) {
        await _apply(r);
      }
    } catch (e) {
      debugPrint('Reminders could not be scheduled: $e');
    }
    notifyListeners();
  }

  /// ترجع false إذا رفض الجهاز إذن الإشعارات أو تعذّرت الجدولة.
  Future<bool> setEnabled(int id, bool enabled) async {
    if (!_ready) return false;
    try {
      if (enabled) {
        _permission = await _gateway.requestPermission();
        if (!_permission) {
          notifyListeners();
          return false;
        }
      }
      await _update(id, (Reminder r) => r.copyWith(enabled: enabled));
      return true;
    } catch (e) {
      debugPrint('Reminder $id could not be changed: $e');
      return false;
    }
  }

  Future<bool> setTime(int id, int hour, int minute) async {
    if (!_ready) return false;
    try {
      await _update(id, (Reminder r) => r.copyWith(hour: hour, minute: minute));
      return true;
    } catch (e) {
      debugPrint('Reminder $id could not be changed: $e');
      return false;
    }
  }

  /// يرسل الإشعار الآن ليسمع المستخدم صوته.
  Future<bool> sendTest(Reminder reminder) async {
    if (!_ready) return false;
    try {
      _permission = await _gateway.requestPermission();
      notifyListeners();
      if (!_permission) return false;
      await _gateway.showTest(reminder);
      return true;
    } catch (e) {
      debugPrint('Test notification failed: $e');
      return false;
    }
  }

  /// لا يُحفظ التغيير إلا بعد نجاح الجدولة، فلا يظهر تذكير مفعّلًا وهو لا يعمل.
  Future<void> _update(int id, Reminder Function(Reminder) change) async {
    final int index = _reminders.indexWhere((Reminder r) => r.id == id);
    final Reminder updated = change(_reminders[index]);
    await _apply(updated);
    _reminders = <Reminder>[..._reminders]..[index] = updated;
    await _prefs?.setBool('reminder_${id}_on', updated.enabled);
    await _prefs?.setInt('reminder_${id}_hour', updated.hour);
    await _prefs?.setInt('reminder_${id}_minute', updated.minute);
    notifyListeners();
  }

  Future<void> _apply(Reminder r) =>
      r.enabled ? _gateway.schedule(r) : _gateway.cancel(r.id);
}
