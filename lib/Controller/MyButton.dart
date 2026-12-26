import 'package:azkar/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// الزر الرئيسي المستخدم في الشاشة الترحيبية.
class MyButton extends StatelessWidget {
  const MyButton({super.key, required this.title, required this.onPressed});

  final String title;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppTheme.tulip,
        foregroundColor: Colors.white,
        minimumSize: const Size(220, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontFamily: AppTheme.uiFont,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Text(title),
    );
  }
}
