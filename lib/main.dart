// main.dart
import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart'; // <--- (1) إضافة حزمة الخطوط
// تأكد أن المسارات التالية صحيحة
import 'package:azkar/Splash.dart';
import 'package:azkar/View/Home.dart'; 


void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  //static String title;
  static const Color primaryCustomColor = Color.fromARGB(255, 110, 131, 110);
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // (2) تفعيل الاتجاه من اليمين إلى اليسار بشكل عام للتطبيق
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      debugShowCheckedModeBanner: false,
      title: 'أذكار المسلم',
      
      // تخصيص الثيم الخاص بالتطبيق
      theme: ThemeData(
        // تطبيق اللون الأساسي
        primaryColor: primaryCustomColor, 
        
        // (3) تطبيق خط Cairo عبر Google Fonts على الواجهة بالكامل
        // textTheme: GoogleFonts.cairoTextTheme(Theme.of(context).textTheme),

        // (4) استخدام ColorScheme لضمان تطبيق اللون على ElevatedButton
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.green, // يمكن تركها
        ).copyWith(
          primary: primaryCustomColor, // تعيين اللون الأساسي في مخطط الألوان
        ),
        
        useMaterial3: true,
      ),
      
      // تعيين الشاشة الرئيسية والمسارات
      home: const Splash(), 
      routes: {
        '/Home': (context) => const Home(), 
      },
    );
  }
}