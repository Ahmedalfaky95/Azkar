import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:azkar/app_version.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// إصدار أحدث من المثبّت على الجهاز.
class AppUpdate {
  const AppUpdate({
    required this.version,
    required this.build,
    required this.url,
    this.notes = '',
  });

  final String version;
  final int build;
  final String url;
  final String notes;
}

/// يسأل صفحة إصدارات التطبيق في GitHub عن آخر إصدار منشور.
/// لا يرسل أي بيانات عن المستخدم، ولا يؤثر انقطاع الإنترنت في التطبيق.
class UpdateService {
  UpdateService({
    Future<String?> Function()? latestTag,
    Future<String?> Function(String url)? readText,
    bool? isSupported,
    DateTime Function()? now,
  })  : _latestTag = latestTag ?? _fetchLatestTag,
        _readText = readText ?? _fetchText,
        _now = now ?? DateTime.now,
        isSupported = isSupported ?? (!kIsWeb && Platform.isAndroid);

  static UpdateService instance = UpdateService();

  static const String _repo = 'Ahmedalfaky95/Azkar';
  static const String _nextCheckKey = 'update_next_check';
  static const MethodChannel _links = MethodChannel('azkar/links');
  static const Duration _timeout = Duration(seconds: 12);

  final Future<String?> Function() _latestTag;
  final Future<String?> Function(String url) _readText;
  final DateTime Function() _now;

  /// التحديث من ملف APK متاح في أندرويد فقط.
  final bool isSupported;

  /// يرجع الإصدار الأحدث، أو null إذا كان المثبّت هو الأخير.
  /// يرمي استثناءً إذا تعذّر الاتصال.
  Future<AppUpdate?> check() async {
    final String? tag = await _latestTag();
    if (tag == null) throw const HttpException('No release found');
    final String base = 'https://raw.githubusercontent.com/$_repo/$tag';
    final String? pubspec = await _readText('$base/pubspec.yaml');
    final RegExpMatch? match =
        RegExp(r'^version:\s*([\d.]+)\+(\d+)', multiLine: true)
            .firstMatch(pubspec ?? '');
    if (match == null) throw const HttpException('No version found');
    final int build = int.parse(match.group(2)!);
    if (build <= appBuild) return null;

    String notes = '';
    try {
      notes = (await _readText('$base/whats_new.txt') ?? '').trim();
    } catch (_) {
      // قائمة الجديد اختيارية.
    }
    return AppUpdate(
      version: match.group(1)!,
      build: build,
      url: 'https://github.com/$_repo/releases/download/$tag/azkar.apk',
      notes: notes,
    );
  }

  /// الفحص التلقائي عند فتح التطبيق: مرة في اليوم على الأكثر، وبصمت عند الخطأ.
  Future<AppUpdate?> checkOnOpen() async {
    if (!isSupported) return null;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final int next = prefs.getInt(_nextCheckKey) ?? 0;
      if (_now().millisecondsSinceEpoch < next) return null;
      final AppUpdate? update = await check();
      await _waitFor(const Duration(days: 1));
      return update;
    } catch (e) {
      debugPrint('Update check failed: $e');
      return null;
    }
  }

  /// يؤجّل التنبيه ثلاثة أيام عند اختيار «لاحقًا».
  Future<void> snooze() => _waitFor(const Duration(days: 3));

  Future<void> _waitFor(Duration duration) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      _nextCheckKey,
      _now().add(duration).millisecondsSinceEpoch,
    );
  }

  /// يفتح رابط التحميل في المتصفح. يرجع false إذا تعذّر ذلك.
  Future<bool> open(AppUpdate update) async {
    try {
      return await _links.invokeMethod<bool>('open', update.url) ?? false;
    } catch (_) {
      return false;
    }
  }

  // -------------------------------------------------------------- الاتصال

  /// رابط «آخر إصدار» يحوّل إلى صفحة الإصدار نفسه، ومنها يُعرف وسمه.
  static Future<String?> _fetchLatestTag() => _request(
        'https://github.com/$_repo/releases/latest',
        followRedirects: false,
        read: (HttpClientResponse response) async {
          await response.drain<void>();
          final String location =
              response.headers.value(HttpHeaders.locationHeader) ?? '';
          return RegExp(r'/releases/tag/([\w.\-]+)$')
              .firstMatch(location)
              ?.group(1);
        },
      );

  static Future<String?> _fetchText(String url) => _request(
        url,
        read: (HttpClientResponse response) async {
          if (response.statusCode != HttpStatus.ok) {
            await response.drain<void>();
            return null;
          }
          return response.transform(utf8.decoder).join();
        },
      );

  static Future<String?> _request(
    String url, {
    required Future<String?> Function(HttpClientResponse response) read,
    bool followRedirects = true,
  }) async {
    final HttpClient client = HttpClient()..connectionTimeout = _timeout;
    try {
      return await () async {
        final HttpClientRequest request = await client.getUrl(Uri.parse(url));
        request.followRedirects = followRedirects;
        return read(await request.close());
      }()
          .timeout(_timeout);
    } finally {
      client.close(force: true);
    }
  }
}
