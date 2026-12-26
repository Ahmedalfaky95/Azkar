import 'dart:async';

import 'package:azkar/Controller/app_settings.dart';
import 'package:azkar/Controller/reminder_controller.dart';
import 'package:azkar/Splash.dart';
import 'package:azkar/View/Home.dart';
import 'package:azkar/theme/app_theme.dart';
import 'package:azkar/theme/arabic_localizations.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.instance.load();
  runApp(const MyApp());
  // لا ينتظر فتح التطبيق تهيئة الإشعارات.
  unawaited(ReminderController.instance.start());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  /// أقصى تكبير لخط النظام نسمح به حتى لا تتكسّر الواجهات
  /// (يبقى التكبير مسموحًا حتى 130% لمن يحتاجه).
  static const double maxTextScale = 1.3;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    // إذا بقي التطبيق مفتوحًا حتى اليوم التالي تبدأ العدّادات من جديد.
    AppSettings.instance.refreshDay();
    // قد يكون المستخدم غيّر إذن الإشعارات أو توقيت الجهاز.
    unawaited(ReminderController.instance.refresh());
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppSettings.instance,
      builder: (BuildContext context, Widget? _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'أذكار المسلم',
        localizationsDelegates:
            const <LocalizationsDelegate<dynamic>>[
          ArabicMaterialLocalizations.delegate,
        ],
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: AppSettings.instance.themeMode,
        // الاتجاه من اليمين إلى اليسار + ضبط تكبير الخط لكل الأجهزة
        builder: (BuildContext context, Widget? child) {
          final MediaQueryData mediaQuery = MediaQuery.of(context);
          return MediaQuery(
            data: mediaQuery.copyWith(
              textScaler: mediaQuery.textScaler.clamp(
                minScaleFactor: 0.85,
                maxScaleFactor: MyApp.maxTextScale,
              ),
            ),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: child!,
            ),
          );
        },
        home: const Splash(),
        routes: <String, WidgetBuilder>{
          '/Home': (BuildContext context) => const Home(),
        },
      ),
    );
  }
}
