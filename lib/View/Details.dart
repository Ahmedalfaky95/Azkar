// details_screen.dart
import 'package:azkar/model/models.dart';
import 'package:flutter/material.dart';

class DetailsScreen extends StatefulWidget {
  final AzkarCategory category;

  const DetailsScreen({super.key, required this.category});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {

  double _calculateOverallProgress() {
    if (widget.category.azkarList.isEmpty) return 0.0;

    final int totalRequired = widget.category.azkarList.fold<int>(
      0,
      (sum, azkar) => sum + azkar.repeat,
    );
    
    final int totalCompleted = widget.category.azkarList.fold<int>(
      0,
      (sum, azkar) => sum + azkar.currentCount,
    );

    if (totalRequired == 0) return 0.0;
    
    return totalCompleted / totalRequired;
  }

  void _incrementAzkarCount(SingleAzkar azkar) {
    setState(() {
      if (azkar.currentCount < azkar.repeat) {
        azkar.currentCount++;
      }
    });
  }

  void _resetAllAzkar() {
    setState(() {
      for (var azkar in widget.category.azkarList) {
        azkar.resetCount();
      }
    });
  }

  void _resetSingleAzkar(SingleAzkar azkar) {
    setState(() {
      azkar.resetCount();
    });
  }

  @override
  Widget build(BuildContext context) {
    final double progress = _calculateOverallProgress();
    final int percentage = (progress * 100).toInt();
    
    // جعل الـ Padding الأفقي نسبيًا
    final double horizontalPadding = MediaQuery.of(context).size.width * 0.05;

    return Scaffold(
      appBar: _buildAppBar(percentage), 
      body: ListView.builder(
        // استخدام الـ Padding النسبي
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
        itemCount: widget.category.azkarList.length,
        itemBuilder: (context, index) {
          final azkar = widget.category.azkarList[index];
          return AzkarCard(
            azkar: azkar,
            onIncrement: () => _incrementAzkarCount(azkar),
            onReset: () => _resetSingleAzkar(azkar),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(int percentage) {
    // الحصول على اللون الأساسي لضمان توحيد الألوان
    final Color primaryColor = Theme.of(context).colorScheme.primary; 
    final bool isTablet = MediaQuery.of(context).size.width > 600;

    return AppBar(
      automaticallyImplyLeading: false, 
      elevation: 0,
      backgroundColor: Colors.transparent,
      title: Row(
        children: [
          // 1. زر العودة
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
            onPressed: () => Navigator.pop(context),
          ),

          // 2. اسم الفئة - داخل Expanded لحل مشكلة الـ Overflow
          Expanded( 
            child: Text(
              widget.category.title,
              style: TextStyle(
                // حجم خط متجاوب
                fontSize: isTablet ? 30 : 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
              overflow: TextOverflow.ellipsis, 
            ),
          ),
          
          const SizedBox(width: 10),

          // 3. عرض النسبة المئوية
          Text(
            '${percentage}%',
            style: TextStyle(
              // حجم خط متجاوب
              fontSize: isTablet ? 22 : 18,
              fontWeight: FontWeight.w600,
              // يستخدم اللون الجديد عند الاكتمال
              color: percentage == 100 ? primaryColor : Colors.orange, 
            ),
          ),
        ],
      ),
      actions: [
        // 4. زر "إعادة تعيين الكل" - يستخدم اللون الجديد
        TextButton.icon(
          onPressed: _resetAllAzkar,
          icon: Icon(Icons.refresh, color: primaryColor, size: isTablet ? 30 : 24),
          label: Text(
            'إعادة تعيين الكل',
            style: TextStyle(
              color: primaryColor, 
              fontWeight: FontWeight.bold,
              fontSize: isTablet ? 18 : 14,
            ),
          ),
        ),
        const SizedBox(width: 10),
      ],
      // شريط التقدم الخطي 
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(4.0),
        child: LinearProgressIndicator(
          value: _calculateOverallProgress(),
          backgroundColor: Colors.grey[300],
          // استخدام اللون الأساسي الجديد هنا
          color: primaryColor,
        ),
      ),
    );
  }
}

// تصميم بطاقة الذكر الواحد (AzkarCard Widget)
class AzkarCard extends StatelessWidget {
  final SingleAzkar azkar;
  final VoidCallback onIncrement;
  final VoidCallback onReset;

  const AzkarCard({
    super.key,
    required this.azkar,
    required this.onIncrement,
    required this.onReset,
  });

  int get remainingCount => azkar.repeat - azkar.currentCount;
  bool get isCompleted => remainingCount <= 0;

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).colorScheme.primary;
    final Color completedColor = primaryColor.withOpacity(0.4); 
    final bool isTablet = MediaQuery.of(context).size.width > 600;

    // تحديد الأحجام بشكل متجاوب
    final double cardPadding = isTablet ? 30 : 20;
    final double fontSize = isTablet ? 26 : 22;
    final double buttonSize = isTablet ? 65 : 55;
    final double iconSize = isTablet ? 32 : 28;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      // استخدام الـ Padding المتغير
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, 
        children: [
          // 1. نص الذكر الرئيسي
          Text(
            azkar.textAr,
            textAlign: TextAlign.start,
            style: TextStyle(
              // استخدام حجم الخط المتغير
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: isCompleted ? Colors.grey : Colors.black87,
              height: 1.8,
            ),
          ),
          
          if (azkar.virtueAr != null) ...[
            const SizedBox(height: 15),
            // 2. نص فضيلة الذكر
            Text(
              azkar.virtueAr!,
              textAlign: TextAlign.start,
              style: TextStyle(
                // استخدام حجم خط أصغر نسبيًا
                fontSize: isTablet ? 18 : 14,
                fontStyle: FontStyle.italic,
                color: Colors.grey[600],
              ),
            ),
          ],

          SizedBox(height: isTablet ? 30 : 25),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 1. زر إعادة تعيين العداد الفردي 
              SizedBox(
                // حجم الزر نسبي
                width: buttonSize,
                height: buttonSize,
                child: ElevatedButton(
                  onPressed: isCompleted ? onReset : null, 
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: Colors.white,
                    side: BorderSide(color: Colors.grey[300]!, width: 1.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Icon(Icons.refresh, color: Colors.black, size: iconSize),
                ),
              ),

              const SizedBox(width: 15),
              
              // 2. زر التسبيح (العداد الرئيسي) - يستخدم Expanded ليملأ المساحة
              Expanded(
                child: ElevatedButton(
                  onPressed: isCompleted ? onReset : onIncrement,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isCompleted ? completedColor : primaryColor, 
                    // زيادة الـ Padding العمودي في الشاشات الكبيرة
                    padding: EdgeInsets.symmetric(vertical: isTablet ? 20 : 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    isCompleted ? 'إعادة التعيين' : 'تسبيح',
                    style: TextStyle(
                      // حجم خط نسبي
                      fontSize: isTablet ? 22 : 18, 
                      color: Colors.white, 
                      fontWeight: FontWeight.bold
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 15),

              // 3. عرض العداد المتبقي - يستخدم حجمًا ثابتًا نسبيًا
              Container(
                // حجم العداد نسبي
                width: buttonSize,
                height: buttonSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isCompleted ? Colors.grey : primaryColor, 
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  remainingCount.toString(),
                  style: TextStyle(
                    // حجم خط نسبي
                    fontSize: isTablet ? 26 : 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}