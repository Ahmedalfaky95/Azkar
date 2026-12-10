// main.dart
import 'package:flutter/material.dart';
import 'package:azkar/Splash.dart';
import 'package:azkar/View/Home.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  static const Color primaryCustomColor = Color.fromARGB(255, 110, 131, 110);

  /// أقصى تكبير لخط النظام نسمح به حتى لا تتكسّر الواجهات
  /// (يبقى التكبير مسموحًا حتى 130% لمن يحتاجه).
  static const double maxTextScale = 1.3;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // الاتجاه من اليمين إلى اليسار + ضبط تكبير الخط لكل الأجهزة
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: mediaQuery.textScaler.clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: maxTextScale,
            ),
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          ),
        );
      },
      debugShowCheckedModeBanner: false,
      title: 'أذكار المسلم',
      theme: ThemeData(
        primaryColor: primaryCustomColor,
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.green,
        ).copyWith(
          primary: primaryCustomColor,
        ),
        useMaterial3: true,
      ),
      home: const Splash(),
      routes: {
        '/Home': (context) => const Home(),
      },
    );
  }
}
