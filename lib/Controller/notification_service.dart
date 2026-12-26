import 'package:azkar/model/reminder.dart';
import 'package:azkar/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// ما يحتاجه التطبيق من نظام الإشعارات.
/// فُصل عن التنفيذ حتى يمكن اختبار التذكيرات دون جهاز.
abstract class NotificationGateway {
  /// هل يدعم هذا الجهاز التذكيرات المجدولة؟
  bool get isSupported;

  /// يهيّئ الإشعارات. تُستدعى [onOpen] بمفتاح القسم عند الضغط على إشعار،
  /// بما في ذلك الإشعار الذي فتح التطبيق وهو مغلق.
  Future<void> initialize(ValueChanged<String> onOpen);

  Future<bool> requestPermission();
  Future<bool> hasPermission();
  Future<void> schedule(Reminder reminder);
  Future<void> cancel(int id);
  Future<void> showTest(Reminder reminder);
}

/// إشعارات محلية على الجهاز نفسه، لا تحتاج إلى إنترنت ولا إلى خادم.
class LocalNotificationGateway implements NotificationGateway {
  static const int _testId = 999;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  @override
  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
  MacOSFlutterLocalNotificationsPlugin? get _macos =>
      _plugin.resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin>();

  @override
  Future<void> initialize(ValueChanged<String> onOpen) async {
    // الإذن يُطلب عند تفعيل أول تذكير، لا عند فتح التطبيق.
    const DarwinInitializationSettings darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: darwin,
        macOS: darwin,
      ),
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final String? key = response.payload;
        if (key != null && key.isNotEmpty) onOpen(key);
      },
    );

    // قناة النسخة السابقة ذات النغمة الموحدة.
    await _android?.deleteNotificationChannel('azkar_reminders');

    final NotificationAppLaunchDetails? launch =
        await _plugin.getNotificationAppLaunchDetails();
    final String? key = launch?.notificationResponse?.payload;
    if ((launch?.didNotificationLaunchApp ?? false) &&
        key != null &&
        key.isNotEmpty) {
      onOpen(key);
    }
  }

  @override
  Future<bool> requestPermission() async {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return await _android?.requestNotificationsPermission() ?? false;
      case TargetPlatform.iOS:
        return await _ios?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      case TargetPlatform.macOS:
        return await _macos?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      default:
        return false;
    }
  }

  @override
  Future<bool> hasPermission() async {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return await _android?.areNotificationsEnabled() ?? false;
      case TargetPlatform.iOS:
        return (await _ios?.checkPermissions())?.isEnabled ?? false;
      case TargetPlatform.macOS:
        return (await _macos?.checkPermissions())?.isEnabled ?? false;
      default:
        return false;
    }
  }

  /// لكل تذكير قناة مستقلة، لأن أندرويد يربط الصوت بالقناة لا بالإشعار.
  static NotificationDetails _details(Reminder r) => NotificationDetails(
        android: AndroidNotificationDetails(
          'reminder_${r.categoryKey}',
          r.title,
          channelDescription: 'تذكير صوتي: ${r.title}',
          sound: RawResourceAndroidNotificationSound(r.sound),
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          color: AppTheme.cobalt,
          styleInformation: BigTextStyleInformation(r.body),
        ),
        iOS: const DarwinNotificationDetails(),
        macOS: const DarwinNotificationDetails(),
      );

  @override
  Future<void> schedule(Reminder reminder) {
    // يُحوَّل الموعد المحلي إلى التوقيت العالمي، وتُعاد الجدولة مع كل فتح
    // للتطبيق، فيبقى الوقت صحيحًا بعد السفر أو تغيّر التوقيت.
    final tz.TZDateTime when =
        tz.TZDateTime.from(reminder.nextAfter(DateTime.now()), tz.UTC);
    return _plugin.zonedSchedule(
      reminder.id,
      reminder.title,
      reminder.body,
      when,
      _details(reminder),
      // جدولة موفّرة للبطارية ولا تحتاج إلى إذن «المنبهات الدقيقة».
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: reminder.weekday == null
          ? DateTimeComponents.time
          : DateTimeComponents.dayOfWeekAndTime,
      payload: reminder.categoryKey,
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id);

  @override
  Future<void> showTest(Reminder reminder) => _plugin.show(
        _testId,
        reminder.title,
        reminder.body,
        _details(reminder),
        payload: reminder.categoryKey,
      );
}
