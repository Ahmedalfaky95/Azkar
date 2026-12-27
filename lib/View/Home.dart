import 'package:azkar/Controller/app_settings.dart';
import 'package:azkar/Controller/reminder_controller.dart';
import 'package:azkar/Controller/update_service.dart';
import 'package:azkar/View/Details.dart';
import 'package:azkar/View/Favorites.dart';
import 'package:azkar/View/Reminders.dart';
import 'package:azkar/View/azkar_service.dart';
import 'package:azkar/View/settings_sheet.dart';
import 'package:azkar/View/update_dialog.dart';
import 'package:azkar/model/models.dart';
import 'package:azkar/theme/app_theme.dart';
import 'package:flutter/material.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final AzkarService _service = AzkarService();
  late Future<List<AzkarCategory>> _future = _service.loadAzkarData();

  final ValueNotifier<String?> _pending =
      ReminderController.instance.pendingCategory;

  @override
  void initState() {
    super.initState();
    _pending.addListener(_openFromNotification);
    WidgetsBinding.instance
        .addPostFrameCallback((Duration _) => _openFromNotification());
    _checkForUpdate();
  }

  /// يخبر المستخدم بالإصدار الجديد إن وُجد، دون مقاطعته أثناء القراءة.
  Future<void> _checkForUpdate() async {
    final AppUpdate? update = await UpdateService.instance.checkOnOpen();
    if (update == null || !mounted) return;
    if (ModalRoute.of(context)?.isCurrent ?? true) {
      await showUpdateDialog(context, update);
    } else {
      _waitingUpdate = update;
    }
  }

  AppUpdate? _waitingUpdate;

  @override
  void dispose() {
    _pending.removeListener(_openFromNotification);
    super.dispose();
  }

  /// يفتح القسم الذي ضغط المستخدم على إشعاره.
  Future<void> _openFromNotification() async {
    final String? key = _pending.value;
    if (key == null) return;
    _pending.value = null;
    try {
      final List<AzkarCategory> categories = await _future;
      final int index =
          categories.indexWhere((AzkarCategory c) => c.key == key);
      if (index >= 0 && mounted) {
        _open(DetailsScreen(category: categories[index]));
      }
    } catch (_) {
      // تعرض الشاشة نفسها رسالة تعذّر التحميل.
    }
  }

  /// القسم المناسب للوقت الحالي.
  static String suggestedKey(int hour) {
    if (hour >= 4 && hour < 12) return 'morning';
    if (hour >= 12 && hour < 15) return 'prayer_after';
    if (hour >= 15 && hour < 21) return 'evening';
    return 'sleep';
  }

  Future<void> _open(Widget page) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (BuildContext context) => page),
    );
    // وصل خبر التحديث والمستخدم في شاشة أخرى، فيظهر بعد عودته.
    final AppUpdate? update = _waitingUpdate;
    if (update == null || !mounted) return;
    _waitingUpdate = null;
    await showUpdateDialog(context, update);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<AzkarCategory>>(
        future: _future,
        builder: (BuildContext context,
            AsyncSnapshot<List<AzkarCategory>> snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Text('تعذّر تحميل الأذكار.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => setState(() {
                      _future = _service.loadAzkarData();
                    }),
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListenableBuilder(
            listenable: AppSettings.instance,
            builder: (BuildContext context, Widget? _) =>
                _buildContent(context, snapshot.data!),
          );
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<AzkarCategory> categories) {
    final double side = contentPadding(context, maxWidth: 1100);
    final double width = MediaQuery.sizeOf(context).width - side * 2;
    // عمود واحد في الشاشات الصغيرة جدًا، وعمودان في الهواتف.
    final int columns =
        width < 230 ? 1 : (width / 200).floor().clamp(2, 5);
    // يكبر ارتفاع البطاقة مع خط النظام حتى لا يُقص العنوان.
    final double cardHeight = 76 + MediaQuery.textScalerOf(context).scale(66);
    final String suggested = suggestedKey(DateTime.now().hour);
    final AzkarCategory now = categories.firstWhere(
      (AzkarCategory c) => c.key == suggested,
      orElse: () => categories.first,
    );

    return CustomScrollView(
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: _Header(
            side: side,
            suggestion: now,
            onSuggestion: () => _open(DetailsScreen(category: now)),
            onSearch: () => _open(SearchScreen(categories: categories)),
            onFavorites: () => _open(FavoritesScreen(categories: categories)),
            onReminders: () => _open(const RemindersScreen()),
            onSettings: () => showSettingsSheet(context),
          ),
        ),
        for (final MapEntry<String, String> group
            in categoryGroups.entries) ...<Widget>[
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, 24, side, 12),
            sliver: SliverToBoxAdapter(
              child: Text(
                group.value,
                style:
                    const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: side),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: cardHeight,
              ),
              delegate: SliverChildListDelegate(<Widget>[
                for (final AzkarCategory c in categories)
                  if (c.group == group.key)
                    CategoryCard(
                      category: c,
                      onTap: () => _open(DetailsScreen(category: c)),
                    ),
              ]),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 40)),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  final double side;
  final AzkarCategory suggestion;
  final VoidCallback onSuggestion;
  final VoidCallback onSearch;
  final VoidCallback onFavorites;
  final VoidCallback onReminders;
  final VoidCallback onSettings;

  const _Header({
    required this.side,
    required this.suggestion,
    required this.onSuggestion,
    required this.onSearch,
    required this.onFavorites,
    required this.onReminders,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    final int done = suggestion.completedCount;
    final int total = suggestion.azkarList.length;
    final String status = done == 0
        ? azkarCountLabel(total)
        : done == total
            ? 'أتممتها اليوم، تقبّل الله منك'
            : 'أتممت ${arabicNumber(done)} من ${arabicNumber(total)}';

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: ColoredBox(
        color: AppTheme.cobalt,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            side,
            MediaQuery.paddingOf(context).top + 14,
            side,
            22,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        'أذكار المسلم',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onReminders,
                    tooltip: 'التذكيرات',
                    color: Colors.white,
                    icon: const Icon(Icons.notifications_rounded),
                  ),
                  IconButton(
                    onPressed: onFavorites,
                    tooltip: 'المفضلة',
                    color: Colors.white,
                    icon: const Icon(Icons.bookmarks_rounded),
                  ),
                  IconButton(
                    onPressed: onSettings,
                    tooltip: 'الإعدادات',
                    color: Colors.white,
                    icon: const Icon(Icons.tune_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Material(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: onSearch,
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(Icons.search_rounded, color: Colors.white),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'ابحث في الأذكار والأدعية',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Material(
                color: AppTheme.porcelain,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  key: const ValueKey<String>('suggestion'),
                  onTap: onSuggestion,
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          suggestion.icon,
                          size: 38,
                          color: AppTheme.bronze,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                suggestion.title,
                                style: const TextStyle(
                                  fontSize: 20,
                                  height: 1.4,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.ink,
                                ),
                              ),
                              Text(
                                status,
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                  color: AppTheme.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 40,
                          height: 40,
                          child: Stack(
                            alignment: Alignment.center,
                            children: <Widget>[
                              SizedBox.expand(
                                child: CircularProgressIndicator(
                                  value: suggestion.progress,
                                  strokeWidth: 4,
                                  color: AppTheme.bronze,
                                  backgroundColor: AppTheme.ink
                                      .withValues(alpha: 0.18),
                                ),
                              ),
                              Icon(
                                done == total
                                    ? Icons.check_rounded
                                    : Icons.arrow_forward_rounded,
                                size: 20,
                                color: AppTheme.ink,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryCard extends StatelessWidget {
  final AzkarCategory category;
  final VoidCallback onTap;

  const CategoryCard({super.key, required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color accent = AppTheme.accent(context, category.color);
    final double progress = category.progress;

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(category.icon, color: accent, size: 24),
                  ),
                  const Spacer(),
                  if (progress >= 1)
                    Icon(Icons.check_circle_rounded, color: accent, size: 24)
                  else if (progress > 0)
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 3,
                        color: accent,
                        backgroundColor: accent.withValues(alpha: 0.18),
                      ),
                    ),
                ],
              ),
              const Spacer(),
              Text(
                category.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                azkarCountLabel(category.azkarList.length),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
