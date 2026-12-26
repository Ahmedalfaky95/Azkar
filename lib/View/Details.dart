import 'package:azkar/Controller/app_settings.dart';
import 'package:azkar/View/azkar_card.dart';
import 'package:azkar/View/settings_sheet.dart';
import 'package:azkar/model/models.dart';
import 'package:azkar/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// حافة أفقية لا يزيد معها عرض المحتوى عن حد مريح للقراءة.
double contentPadding(BuildContext context, {double maxWidth = 760}) {
  final double width = MediaQuery.sizeOf(context).width;
  final double side = width < 360 ? 12 : 16;
  return width > maxWidth + side * 2 ? (width - maxWidth) / 2 : side;
}

/// شاشة القسم: قائمة أذكاره مع نسبة الإنجاز.
class DetailsScreen extends StatelessWidget {
  final AzkarCategory category;

  const DetailsScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final double side = contentPadding(context);
    final Color accent = AppTheme.accent(context, category.color);

    return ListenableBuilder(
      listenable: AppSettings.instance,
      builder: (BuildContext context, Widget? _) {
        final List<SingleAzkar> list = category.azkarList;
        final bool finished = category.completedCount == list.length;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              category.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: <Widget>[
              IconButton(
                onPressed: () => showSettingsSheet(context),
                tooltip: 'حجم الخط والمظهر',
                icon: const Icon(Icons.format_size_rounded),
              ),
              IconButton(
                onPressed: category.progress == 0 ? null : category.reset,
                tooltip: 'إعادة تعيين الكل',
                icon: const Icon(Icons.restart_alt_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            children: <Widget>[
              Padding(
                padding: EdgeInsets.fromLTRB(side, 4, side, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: category.progress,
                        minHeight: 6,
                        color: accent,
                        backgroundColor: accent.withValues(alpha: 0.18),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      finished
                          ? 'اكتمل القسم، تقبّل الله منك'
                          : 'أتممت ${arabicNumber(category.completedCount)} '
                              'من ${arabicNumber(list.length)}',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(side, 0, side, 32),
                  itemCount: list.length,
                  itemBuilder: (BuildContext context, int index) => AzkarCard(
                    key: ValueKey<int>(list[index].id),
                    azkar: list[index],
                    color: category.color,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
