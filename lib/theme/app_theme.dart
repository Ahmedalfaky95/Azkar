import 'package:flutter/material.dart';

/// ألوان التطبيق وخطوطه في مكان واحد.
class AppTheme {
  AppTheme._();

  // أزرق كوبالت على أبيض خزفي، مع ذهبي الشعار:
  // gold فوق الأزرق، وbronze للنصوص والرموز فوق الفاتح.
  static const Color cobalt = Color(0xFF1D4E89);
  static const Color ink = Color(0xFF14243A);
  static const Color gold = Color(0xFFFCC048);
  static const Color bronze = Color(0xFFA86C00);
  static const Color porcelain = Color(0xFFFDFEFF);

  /// خط الواجهة، وخط الأذكار، وخط الآيات بالرسم العثماني.
  static const String uiFont = 'Tajawal';
  static const String dhikrFont = 'Amiri';
  static const String quranFont = 'AmiriQuran';

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: cobalt,
      brightness: brightness,
    ).copyWith(
      primary: isDark ? const Color(0xFF9CC2F0) : cobalt,
      onPrimary: isDark ? const Color(0xFF0B2342) : Colors.white,
      surface: isDark ? const Color(0xFF111820) : const Color(0xFFEDF1F5),
      surfaceContainerLow: isDark ? const Color(0xFF1B2530) : porcelain,
      onSurface: isDark ? const Color(0xFFE8EDF3) : ink,
      onSurfaceVariant:
          isDark ? const Color(0xFFAAB6C4) : const Color(0xFF55637A),
      outlineVariant:
          isDark ? const Color(0xFF2E3B49) : const Color(0xFFD5DDE6),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: uiFont,
      // يوفّر الرموز غير الموجودة في خط الواجهة مثل ﷺ
      fontFamilyFallback: const <String>[dhikrFont],
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: uiFont,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// لون القسم بدرجة مقروءة على الخلفية الفاتحة أو الداكنة.
  static Color accent(BuildContext context, Color color) {
    if (Theme.of(context).brightness == Brightness.light) return color;
    return Color.lerp(color, Colors.white, 0.5)!;
  }
}
