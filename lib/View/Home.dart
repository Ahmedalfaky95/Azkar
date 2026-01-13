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
    // الحصول على اللون الأساسي من الثيم
    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      body: SafeArea(
        // استخدام LayoutBuilder للحصول على أبعاد الودجت وتطبيق التخطيط المتجاوب
        child: LayoutBuilder(
          builder: (context, constraints) {
            // استخدام حافة أقل في الشاشات الضيقة جدًا وأكثر في الشاشات العريضة
            final double horizontalPadding = constraints.maxWidth * (constraints.maxWidth > 600 ? 0.05 : 0.08);

            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding, 
                vertical: 30.0
              ),
              child: Column(
                // محاذاة عناصر العمود إلى البداية (يمين الشاشة في RTL)
                crossAxisAlignment: CrossAxisAlignment.start, 
                children: [
                  
                  // 1. نص العنوان الرئيسي: "أذكار المسلم"
                  Text(
                    'أذكار المسلم',
                    style: TextStyle(
                      // حجم خط متجاوب
                      fontSize: constraints.maxWidth > 600 ? 48 : 36, 
                      fontWeight: FontWeight.w800, 
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 5),
                  
                  // 2. نص الوصف: "اختر الفئة المناسبة..."
                  Text(
                    'اختر الفئة المناسبة لتبدأ بالذكر',
                    style: TextStyle(
                      // حجم خط متجاوب
                      fontSize: constraints.maxWidth > 600 ? 24 : 18, 
                      color: Colors.grey[700], 
                    ),
                  ),
                  
                  const SizedBox(height: 30),

                  // قائمة الفئات
                  Expanded(
                    child: FutureBuilder<List<AzkarCategory>>(
                      future: _categoriesFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        } else if (snapshot.hasError) {
                          return Center(child: Text('حدث خطأ في تحميل البيانات: ${snapshot.error}'));
                        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return const Center(child: Text('لا توجد فئات أذكار لعرضها.'));
                        } else {
                          final categories = snapshot.data!;
                          
                          // تحديد ما إذا كانت الشاشة كبيرة (Tablet/Desktop)
                          final bool isTablet = constraints.maxWidth > 600; 
                          final double cardAspectRatio = 2.5; // نسبة ثابتة للبطاقة

                          if (isTablet) {
                            // التخطيط للأجهزة اللوحية (GridView)
                            return GridView.builder(
                              itemCount: categories.length,
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: constraints.maxWidth > 900 ? 3 : 2, // 2 أو 3 أعمدة
                                crossAxisSpacing: 20,
                                mainAxisSpacing: 20,
                                childAspectRatio: cardAspectRatio, 
                              ),
                              itemBuilder: (context, index) {
                                final category = categories[index];
                                return CategoryCard(category: category);
                              },
                            );
                          } else {
                            // التخطيط للهواتف (ListView)
                            return ListView.builder(
                              itemCount: categories.length,
                              itemBuilder: (context, index) {
                                final category = categories[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 20),
                                  child: CategoryCard(category: category),
                                );
                              },
                            );
                          }
                        }
                      },
                    ),
                  ),
                ],
              ),
            );
          }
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
    
    // استخدام AspectRatio لضمان التناسب في الارتفاع
    return AspectRatio(
      aspectRatio: 2.5, // 2.5:1 (العرض إلى الارتفاع)
      child: Container(
        width: double.infinity,
        // تم حذف الـ Margin هنا ونقله إلى الـ ListView/GridView لضمان التنسيق الصحيح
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
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    category.icon,
                    // حجم أيقونة متجاوب
                    size: isTablet ? 50 : 38,
                    color: category.color.withOpacity(0.8),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    category.title,
                    style: TextStyle(
                      // حجم نص متجاوب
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
    );
  }
}