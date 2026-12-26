import 'package:azkar/Controller/app_settings.dart';
import 'package:azkar/model/models.dart';
import 'package:azkar/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// بطاقة الذكر الواحد: النص، والفضل، والمصدر، والعدّاد.
class AzkarCard extends StatelessWidget {
  final SingleAzkar azkar;
  final Color color;

  /// يظهر فوق العنوان في شاشتي البحث والمفضلة.
  final String? categoryTitle;

  const AzkarCard({
    super.key,
    required this.azkar,
    required this.color,
    this.categoryTitle,
  });

  void _count() {
    if (azkar.isCompleted) return;
    azkar.increment();
    if (azkar.isCompleted) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _copy(BuildContext context) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: azkar.shareText));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('نُسخ الذكر مع مصدره'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color accent = AppTheme.accent(context, color);
    final AppSettings settings = AppSettings.instance;
    final bool isWide = MediaQuery.sizeOf(context).width > 600;
    final double baseSize = (isWide ? 26 : 23) * settings.fontScale;
    final bool favorite = settings.isFavorite(azkar.id);
    final String heading = azkar.title ?? categoryTitle ?? '';

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: azkar.isCompleted ? accent : scheme.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _count,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      heading,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _copy(context),
                    tooltip: 'نسخ',
                    icon: const Icon(Icons.copy_rounded, size: 20),
                    color: scheme.onSurfaceVariant,
                  ),
                  IconButton(
                    onPressed: () => settings.toggleFavorite(azkar.id),
                    tooltip: favorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
                    icon: Icon(
                      favorite
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 23,
                    ),
                    color: favorite ? accent : scheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                azkar.textAr,
                style: TextStyle(
                  fontFamily:
                      azkar.isQuran ? AppTheme.quranFont : AppTheme.dhikrFont,
                  fontSize: baseSize,
                  height: azkar.isQuran ? 2.15 : 1.95,
                  color: scheme.onSurface,
                ),
              ),
              if (azkar.virtueAr != null) ...<Widget>[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    azkar.virtueAr!,
                    style: TextStyle(
                      fontSize: isWide ? 16 : 14.5,
                      height: 1.7,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text.rich(
                TextSpan(
                  children: <InlineSpan>[
                    TextSpan(text: azkar.source),
                    if (!azkar.isQuran || !azkar.grade.contains('قرآن'))
                      TextSpan(
                        text: '  •  ${azkar.grade}',
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
                style: TextStyle(
                  fontSize: 13,
                  height: 1.6,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              _CounterBar(azkar: azkar, color: accent, onCount: _count),
            ],
          ),
        ),
      ),
    );
  }
}

/// شريط العدّ: يمتلئ مع كل تكرار، ومعه زر البدء من جديد.
class _CounterBar extends StatelessWidget {
  final SingleAzkar azkar;
  final Color color;
  final VoidCallback onCount;

  const _CounterBar({
    required this.azkar,
    required this.color,
    required this.onCount,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool done = azkar.isCompleted;
    final double value = azkar.currentCount / azkar.repeat;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final String label = done
        ? 'اكتمل'
        : azkar.repeat == 1
            ? 'مرة واحدة'
            : '${arabicNumber(azkar.currentCount)} من ${arabicNumber(azkar.repeat)}';

    return Row(
      children: <Widget>[
        Expanded(
          child: Semantics(
            button: true,
            label: label,
            excludeSemantics: true,
            onTap: onCount,
            child: GestureDetector(
              key: ValueKey<String>('count_${azkar.id}'),
              onTap: onCount,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 52,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      ColoredBox(color: color.withValues(alpha: 0.14)),
                      AnimatedFractionallySizedBox(
                        duration: const Duration(milliseconds: 180),
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: value,
                        child: ColoredBox(
                          color: color.withValues(
                            alpha: done ? (isDark ? 0.45 : 0.30) : 0.28,
                          ),
                        ),
                      ),
                      Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                done
                                    ? Icons.check_circle_rounded
                                    : Icons.touch_app_rounded,
                                size: 20,
                                color: scheme.onSurface,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                label,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (azkar.currentCount > 0) ...<Widget>[
          const SizedBox(width: 6),
          IconButton(
            onPressed: azkar.resetCount,
            tooltip: 'البدء من جديد',
            icon: const Icon(Icons.replay_rounded),
            color: scheme.onSurfaceVariant,
          ),
        ],
      ],
    );
  }
}
