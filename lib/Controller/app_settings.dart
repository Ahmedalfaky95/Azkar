import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// إعدادات المستخدم المحفوظة على الجهاز:
/// المظهر، وحجم الخط، والمفضلة، وتقدّم اليوم في الأذكار.
class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  static const double minFontScale = 0.8;
  static const double maxFontScale = 1.6;

  SharedPreferences? _prefs;

  ThemeMode _themeMode = ThemeMode.system;
  double _fontScale = 1.0;
  bool _welcomeSeen = false;
  Set<int> _favorites = <int>{};
  Map<int, int> _progress = <int, int>{};
  String _progressDay = '';

  ThemeMode get themeMode => _themeMode;
  double get fontScale => _fontScale;
  bool get welcomeSeen => _welcomeSeen;
  Set<int> get favorites => Set<int>.unmodifiable(_favorites);

  Future<void> load() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      _prefs = prefs;
      final int mode = prefs.getInt('theme_mode') ?? ThemeMode.system.index;
      _themeMode = ThemeMode.values[mode.clamp(0, ThemeMode.values.length - 1)];
      _fontScale = (prefs.getDouble('font_scale') ?? 1.0)
          .clamp(minFontScale, maxFontScale)
          .toDouble();
      _welcomeSeen = prefs.getBool('welcome_seen') ?? false;
      _favorites = (prefs.getStringList('favorites') ?? const <String>[])
          .map(int.tryParse)
          .whereType<int>()
          .toSet();
      _progressDay = prefs.getString('progress_day') ?? '';
      final Map<String, dynamic> saved =
          json.decode(prefs.getString('progress') ?? '{}')
              as Map<String, dynamic>;
      _progress = saved.map(
        (String key, dynamic value) => MapEntry(int.parse(key), value as int),
      );
    } catch (e) {
      // عند تعذّر قراءة الإعدادات يعمل التطبيق بالقيم الافتراضية.
      debugPrint('Settings could not be loaded: $e');
    }
    startNewDayIfNeeded();
    notifyListeners();
  }

  // ---------------------------------------------------------------- المظهر

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    _prefs?.setInt('theme_mode', mode.index);
    notifyListeners();
  }

  void setFontScale(double scale) {
    _fontScale = scale.clamp(minFontScale, maxFontScale).toDouble();
    _prefs?.setDouble('font_scale', _fontScale);
    notifyListeners();
  }

  void markWelcomeSeen() {
    _welcomeSeen = true;
    _prefs?.setBool('welcome_seen', true);
  }

  // --------------------------------------------------------------- المفضلة

  bool isFavorite(int id) => _favorites.contains(id);

  void toggleFavorite(int id) {
    if (!_favorites.remove(id)) _favorites.add(id);
    _prefs?.setStringList(
      'favorites',
      _favorites.map((int e) => e.toString()).toList(),
    );
    notifyListeners();
  }

  // ----------------------------------------------------------- تقدّم اليوم

  int countOf(int id) => _progress[id] ?? 0;

  void setCount(int id, int count) {
    startNewDayIfNeeded();
    if (count <= 0) {
      _progress.remove(id);
    } else {
      _progress[id] = count;
    }
    _saveProgress();
    notifyListeners();
  }

  void resetCounts(Iterable<int> ids) {
    ids.forEach(_progress.remove);
    _saveProgress();
    notifyListeners();
  }

  /// تبدأ العدّادات من الصفر مع بداية كل يوم جديد.
  /// ترجع true إذا مُسح تقدّم يوم سابق.
  bool startNewDayIfNeeded() {
    final DateTime now = DateTime.now();
    final String today = '${now.year}-${now.month}-${now.day}';
    if (_progressDay == today) return false;
    final bool hadProgress = _progress.isNotEmpty;
    _progressDay = today;
    _progress = <int, int>{};
    _saveProgress();
    return hadProgress;
  }

  void refreshDay() {
    if (startNewDayIfNeeded()) notifyListeners();
  }

  void _saveProgress() {
    _prefs?.setString('progress_day', _progressDay);
    _prefs?.setString(
      'progress',
      json.encode(
        _progress.map((int k, int v) => MapEntry(k.toString(), v)),
      ),
    );
  }
}
