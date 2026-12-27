import 'package:azkar/Controller/app_settings.dart';
import 'package:azkar/Controller/update_service.dart';
import 'package:azkar/View/update_dialog.dart';
import 'package:azkar/app_version.dart';
import 'package:azkar/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// نافذة الإعدادات: حجم خط الأذكار والمظهر ومصادر المحتوى.
Future<void> showSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (BuildContext context) => const SettingsSheet(),
  );
}

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppSettings settings = AppSettings.instance;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: ListenableBuilder(
          listenable: settings,
          builder: (BuildContext context, Widget? _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const _Label('حجم خط الأذكار'),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTheme.dhikrFont,
                    fontSize: 24 * settings.fontScale,
                    height: 1.8,
                  ),
                ),
              ),
              Slider(
                value: settings.fontScale,
                min: AppSettings.minFontScale,
                max: AppSettings.maxFontScale,
                divisions: 8,
                label: '${(settings.fontScale * 100).round()}%',
                onChanged: settings.setFontScale,
              ),
              const SizedBox(height: 12),
              const _Label('المظهر'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final (ThemeMode mode, String label)
                      in const <(ThemeMode, String)>[
                    (ThemeMode.system, 'حسب الجهاز'),
                    (ThemeMode.light, 'فاتح'),
                    (ThemeMode.dark, 'داكن'),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: settings.themeMode == mode,
                      onSelected: (_) => settings.setThemeMode(mode),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              const _Label('مصادر المحتوى'),
              Text(
                'نصوص الأذكار منقولة من كتب السنة، ومع كل ذكر مصدره ورقمه '
                'ودرجته. ما كان في صحيحي البخاري ومسلم وُصف بالصحيح، وما كان في '
                'غيرهما ذُكر معه حكم الشيخ الألباني. والآيات بالرسم العثماني.\n'
                'تبدأ العدّادات من جديد كل يوم.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.8,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              const _Label('الإصدار $appVersion'),
              if (UpdateService.instance.isSupported) const UpdateTile(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      );
}
