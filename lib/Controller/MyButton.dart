import 'package:flutter/material.dart';

// تعريف ودجت (Widget) الزر المخصص (Custom Button)
class MyButton extends StatelessWidget {
  // مُنشئ الفئة (Constructor)
  // يتلقى الخصائص الأساسية المطلوبة لبناء الزر.
  MyButton(
      {required this.color,
      required this.title,
      required this.onPressed,
      AnimatedContainer?childrin, // (غير مستخدم، تم الإبقاء عليه كما هو)
      Cubic ?curve, // (غير مستخدم، تم الإبقاء عليه كما هو)
      Text ?context, // (غير مستخدم، تم الإبقاء عليه كما هو)
      Future Function() ?onClicked}); // (غير مستخدم، تم الإبقاء عليه كما هو)

  // المتغير color: لون خلفية الزر.
  final Color color;
  // المتغير title: النص الذي سيظهر على الزر.
  final String title;
  // المتغير onPressed: دالة يتم تنفيذها عند الضغط على الزر (وظيفة الزر).
  final VoidCallback onPressed;

  // دالة بناء الواجهة (Build Method)
  @override
  Widget build(BuildContext context) {
    // ودجت Padding لتوفير مسافة عمودية حول الزر
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      // ودجت Material لتطبيق خصائص المظهر (مثل الارتفاع والظل)
      child: Material(
        elevation: 5, // ارتفاع الظل
        color: const Color.fromARGB(255, 179, 148, 46), // لون خلفية الـ Material (يتم تجاوزه لاحقًا بواسطة MaterialButton)
        
        borderRadius: BorderRadius.circular(10), // حواف دائرية
        // ودجت MaterialButton الذي يستجيب للضغط
        child: MaterialButton(
          onPressed: onPressed, // ربط وظيفة الضغط
          minWidth: 200, // الحد الأدنى لعرض الزر
          height: 42, // ارتفاع الزر
          // النص داخل الزر
          child: Text(
            title,
            style: TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }
}