// home_screen.dart
import 'package:azkar/View/Details.dart';
import 'package:azkar/model/models.dart';
import 'package:flutter/material.dart';
import 'azkar_service.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late Future<List<AzkarCategory>> _categoriesFuture;
  final AzkarService _azkarService = AzkarService();

  @override
  void initState() {
    super.initState();
    _categoriesFuture = _azkarService.loadAzkarData();
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final bool isWide = width > 600;
            // حافة أفقية نسبية، مع حدّ أقصى لعرض المحتوى في الشاشات العريضة جدًا
            final double horizontalPadding = width > 1200
                ? (width - 1100) / 2
                : width * (isWide ? 0.05 : 0.08);
            final int columns = width > 900 ? 3 : (isWide ? 2 : 1);
            // ارتفاع ثابت للبطاقة بدل نسبة العرض، حتى لا يضيق المحتوى في أي شاشة
            final double cardHeight = isWide ? 150 : 120;

            // العنوان والقائمة داخل تمرير واحد، فلا يضيق مكان القائمة
            // في الهواتف الأفقية أو الشاشات القصيرة.
            return FutureBuilder<List<AzkarCategory>>(
              future: _categoriesFuture,
              builder: (context, snapshot) {
                final Widget header = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'أذكار المسلم',
                      style: TextStyle(
                        fontSize: isWide ? 48 : 36,
                        fontWeight: FontWeight.w800,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'اختر الفئة المناسبة لتبدأ بالذكر',
                      style: TextStyle(
                        fontSize: isWide ? 24 : 18,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                );

                Widget content;
                if (snapshot.connectionState == ConnectionState.waiting) {
                  content = const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  );
                } else if (snapshot.hasError) {
                  content = SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text('حدث خطأ في تحميل البيانات: ${snapshot.error}'),
                    ),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  content = const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: Text('لا توجد فئات أذكار لعرضها.')),
                  );
                } else {
                  final categories = snapshot.data!;
                  content = SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      mainAxisExtent: cardHeight,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          CategoryCard(category: categories[index]),
                      childCount: categories.length,
                    ),
                  );
                }

                return CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                          horizontalPadding, 30, horizontalPadding, 30),
                      sliver: SliverToBoxAdapter(child: header),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                          horizontalPadding, 0, horizontalPadding, 30),
                      sliver: content,
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class CategoryCard extends StatelessWidget {
  final AzkarCategory category;

  const CategoryCard({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.width > 600;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: category.color,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: category.color.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailsScreen(category: category),
              ),
            );
          },
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Center(
              // يصغّر المحتوى عند الحاجة بدل أن يخرج عن حدود البطاقة
              // (شاشات صغيرة جدًا أو خط نظام مكبّر).
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      category.icon,
                      size: isTablet ? 50 : 38,
                      color: category.color.withOpacity(0.8),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      category.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isTablet ? 24 : 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
