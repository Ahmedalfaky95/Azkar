import 'package:azkar/Controller/app_settings.dart';
import 'package:azkar/View/Details.dart';
import 'package:azkar/View/azkar_card.dart';
import 'package:azkar/View/azkar_service.dart';
import 'package:azkar/model/models.dart';
import 'package:flutter/material.dart';

/// الأذكار التي حفظها المستخدم في المفضلة.
class FavoritesScreen extends StatelessWidget {
  final List<AzkarCategory> categories;

  const FavoritesScreen({super.key, required this.categories});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المفضلة')),
      body: ListenableBuilder(
        listenable: AppSettings.instance,
        builder: (BuildContext context, Widget? _) => MatchList(
          matches: <AzkarMatch>[
            for (final AzkarCategory c in categories)
              for (final SingleAzkar a in c.azkarList)
                if (AppSettings.instance.isFavorite(a.id)) AzkarMatch(c, a),
          ],
          emptyIcon: Icons.bookmark_border_rounded,
          emptyText: 'اضغط علامة الحفظ في أي ذكر ليظهر هنا.',
        ),
      ),
    );
  }
}

/// البحث في نصوص الأذكار وعناوينها ومصادرها.
class SearchScreen extends StatefulWidget {
  final List<AzkarCategory> categories;

  const SearchScreen({super.key, required this.categories});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<AzkarMatch> _matches = const <AzkarMatch>[];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String query) {
    setState(() => _matches = AzkarService.search(widget.categories, query));
  }

  @override
  Widget build(BuildContext context) {
    final bool hasQuery = _controller.text.trim().length >= 2;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: _search,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'ابحث في الأذكار والأدعية',
            border: InputBorder.none,
          ),
        ),
        actions: <Widget>[
          if (_controller.text.isNotEmpty)
            IconButton(
              tooltip: 'مسح',
              icon: const Icon(Icons.close_rounded),
              onPressed: () {
                _controller.clear();
                _search('');
              },
            ),
        ],
      ),
      body: ListenableBuilder(
        listenable: AppSettings.instance,
        builder: (BuildContext context, Widget? _) => MatchList(
          matches: _matches,
          emptyIcon: Icons.search_rounded,
          emptyText: hasQuery
              ? 'لا توجد نتائج. جرّب كلمة أخرى من نص الذكر.'
              : 'اكتب كلمة من الذكر، ولا حاجة إلى التشكيل.',
        ),
      ),
    );
  }
}

class MatchList extends StatelessWidget {
  final List<AzkarMatch> matches;
  final IconData emptyIcon;
  final String emptyText;

  const MatchList({
    super.key,
    required this.matches,
    required this.emptyIcon,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    final Color muted = Theme.of(context).colorScheme.onSurfaceVariant;
    if (matches.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(emptyIcon, size: 44, color: muted),
              const SizedBox(height: 14),
              Text(
                emptyText,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, height: 1.7, color: muted),
              ),
            ],
          ),
        ),
      );
    }
    final double side = contentPadding(context);
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(side, 8, side, 32),
      itemCount: matches.length,
      itemBuilder: (BuildContext context, int index) => AzkarCard(
        key: ValueKey<int>(matches[index].azkar.id),
        azkar: matches[index].azkar,
        color: matches[index].category.color,
        categoryTitle: matches[index].category.title,
      ),
    );
  }
}
