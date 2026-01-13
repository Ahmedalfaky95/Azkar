import 'dart:async';
import 'package:azkar/Controller/MyButton.dart';
import 'package:azkar/View/Home.dart';
import 'package:flutter/material.dart';

// --------------------------------------------------------------------------
// 1. Splash Widget (شاشة البداية) - **تم تعديل هذا القسم**
// --------------------------------------------------------------------------

/// **Splash Widget**
///
/// شاشة البداية المتحركة مع شعار ينتقل من الشكل المربع إلى الدائري.
class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  _SplashState createState() => _SplashState();
}

class _SplashState extends State<Splash> with TickerProviderStateMixin {
  // **متغيرات التحكم في الودجت**
  double _topContainerDivisor = 2; 
  double _logoSizeDivisor = 1.5; 
  double _logoOpacity = 0.0; 
  double _textOpacity = 0.0; 
  
  // **التعديل هنا:** المتغير الجديد للتحكم في نصف قطر الزاوية (شكل الشعار)
  double _logoBorderRadius = 15.0; // يبدأ مربعًا بحواف مستديرة قليلاً

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  /// **دالة _initializeAnimations**
  ///
  /// تبدأ الرسوم المتحركة وتتحكم في تسلسل الحركات والانتقال.
  void _initializeAnimations() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..addListener(() {
      // تحديث شفافية النص بشكل تدريجي مع بدء الحركة
      setState(() {
        _textOpacity = 1.0;
      });
    })
      // التحكم في تسلسل الحركة والانتقال بعد انتهاء الـ Animation
      ..addStatusListener((status) {
        if (status == AnimationStatus.forward) {
          // بعد 1 ثانية (تأخير) يتم تشغيل الحركة الثانية (التحول إلى دائرة)
          Future.delayed(const Duration(milliseconds: 1000), () {
            // نحتاج إلى الوصول إلى الـ context هنا للحصول على screenWidth
            final double screenWidth = MediaQuery.of(context).size.width;

            setState(() {
              _topContainerDivisor = 1.06; // انخفاض الحاوية العلوية
              _logoSizeDivisor = 2; // تكبير الشعار
              _logoOpacity = 1; // إظهار الشعار
              
              // 💡 التعديل المتجاوب: نصف قطر الدائرة = نصف حجم الشعار المتحول
              // حجم الشعار المتحول هو: screenWidth / _logoSizeDivisor (والذي هو 2)
              _logoBorderRadius = (screenWidth / _logoSizeDivisor) / 2; // نصف القطر لجعله دائرة
            });
          });
        }
        if (status == AnimationStatus.completed) {
          // الانتقال إلى الشاشة التالية بعد اكتمال الحركة الإجمالية
          Future.delayed(const Duration(milliseconds: 1000), () {
              Navigator.pushReplacement(context, PageTransition(const SecondPage()));
          });
        }
      });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// **دالة _getResponsiveFontSize**
  double _getResponsiveFontSize(double screenWidth, double baseSize) {
    if (screenWidth < 360) return baseSize * 0.8;
    if (screenWidth > 600) return baseSize * 1.2;
    return baseSize;
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double screenWidth = screenSize.width;
    final double screenHeight = screenSize.height;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 110, 131, 110),
      body: Stack(
        children: [
          Column(
            children: [
              // 1. حاوية متحركة لتغيير ارتفاع الجزء العلوي
              AnimatedContainer(
                duration: const Duration(milliseconds: 2000),
                curve: Curves.fastLinearToSlowEaseIn,
                height: screenHeight / _topContainerDivisor,
              ),
              // 2. نص 'أذكار المسلم' يظهر تدريجياً
              AnimatedOpacity(
                duration: const Duration(milliseconds: 1000),
                opacity: _textOpacity,
                child: Text(
                  'أذكار المسلم',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    // استخدام دالة لحجم الخط المتجاوب
                    fontSize: _getResponsiveFontSize(screenWidth, 30),
                  ),
                ),
              ),
            ],
          ),
          Center(
            // 3. حاوية متحركة للشعار تظهر في المنتصف (تتغير من مربع لدائرة)
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 2000),
              curve: Curves.fastLinearToSlowEaseIn,
              opacity: _logoOpacity,
              // **الودجيت المتحرك الرئيسي:**
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 2000),
                curve: Curves.fastLinearToSlowEaseIn,
                // استخدام العرض كنسبة مئوية
                height: screenWidth / _logoSizeDivisor,
                width: screenWidth / _logoSizeDivisor,
                alignment: Alignment.center,
                // **التعديل هنا:** استخدام _logoBorderRadius المتحول
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(_logoBorderRadius), // يستخدم القيمة المتحولة
                ),
                // استخدام ClipRRect لقص الصورة بنفس شكل الـ BoxDecoration
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(_logoBorderRadius), // يستخدم القيمة المتحولة
                  child: Image.asset(
                    'images/Logo.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// --------------------------------------------------------------------------
// 2. PageTransition Class (انتقال مخصص) - (كما هو)
// --------------------------------------------------------------------------

/// **PageTransition Class**
///
/// إنشاء انتقال مخصص للصفحات باستخدام تأثير `SizeTransition` من الأسفل إلى الأعلى.
class PageTransition extends PageRouteBuilder {
  final Widget page;

  PageTransition(this.page)
      : super(
            pageBuilder: (context, animation, anotherAnimation) => page,
            transitionDuration: const Duration(milliseconds: 2000),
            transitionsBuilder: (context, animation, anotherAnimation, child) {
              animation = CurvedAnimation(
                curve: Curves.fastLinearToSlowEaseIn,
                parent: animation,
              );
              return Align(
                alignment: Alignment.bottomCenter,
                child: SizeTransition(
                  sizeFactor: animation,
                  child: page,
                  axisAlignment: 0,
                ),
              );
            },
          );
}

// --------------------------------------------------------------------------
// 3. SecondPage Widget (الشاشة الترحيبية) - (تم تحسين حجم الشعار)
// --------------------------------------------------------------------------

/// **SecondPage Widget**
///
/// الشاشة الترحيبية بعد شاشة البداية.
class SecondPage extends StatelessWidget {
  final String appDescription =
  "";

  const SecondPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final bool isSmallScreen = screenSize.width < 360;
    final bool isLargeScreen = screenSize.width > 600;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 110, 131, 110),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: _getResponsivePadding(screenSize.width),
            vertical: 20,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              // حساب الحد الأدنى للارتفاع لملء الشاشة إذا كانت المحتويات قصيرة
              minHeight: screenSize.height -
                  MediaQuery.of(context).padding.vertical -
                  40,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildLogoSection(screenSize, isSmallScreen), // الشعار الدائري
                SizedBox(height: _getResponsiveSpacing(screenSize.height)),
                _buildTextContentSection(isSmallScreen, isLargeScreen),
                SizedBox(height: _getResponsiveSpacing(screenSize.height)),
                _buildButtonSection(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// **دالة _buildLogoSection**
  ///
  /// وظيفتها: بناء ويدجت الشعار الدائري.
  Widget _buildLogoSection(Size screenSize, bool isSmallScreen) {
    // تحديد حجم الشعار بناءً على عرض الشاشة كنسبة مئوية
    final double logoSize = screenSize.width * (isSmallScreen ? 0.4 : (screenSize.width > 600 ? 0.3 : 0.5));

    return AnimatedOpacity(
      opacity: 1.0,
      duration: const Duration(milliseconds: 2000),
      child: Container(
        width: logoSize,
        height: logoSize,
        // **كما هو:** الشعار هنا دائري (CircleShape)
        decoration: const BoxDecoration(
          color: Colors.blueGrey,
          shape: BoxShape.circle,
        ),
        child: ClipOval( // قص الصورة الداخلية لتناسب الشكل الدائري
          child: Image.asset(
            'images/Logo.png',
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  /// الدوال المساعدة الأخرى (لم يتم تعديلها)
  // ...
  Widget _buildTextContentSection(bool isSmallScreen, bool isLargeScreen) {
    return Column(
      children: [
        Text(
                "الأذكار المأثورة بين يديك بسهولة ويُسر لتطمئن الروح",

          textAlign: TextAlign.center,
          style: TextStyle(
            // استخدام قيم نسبية لحجم الخط
            fontSize: isSmallScreen ? 20 : (isLargeScreen ? 30 : 25),
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ..._buildDescriptionTexts(isSmallScreen, isLargeScreen),
      ],
    );
  }

  List<Widget> _buildDescriptionTexts(bool isSmallScreen, bool isLargeScreen) {
    final double fontSize = isSmallScreen ? 16 : (isLargeScreen ? 22 : 20);
    return appDescription.split('and').map((part) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Text(
          part.trim(),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: fontSize,
            color: Colors.white70,
          ),
        ),
      );
    }).toList();
  }

  Widget _buildButtonSection(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: _getResponsiveButtonPadding(
            MediaQuery.of(context).size.width),
      ),
      child: MyButton(
        color: Colors.black,
        
        title: 'تصفح الأذكار ',
        onPressed: () {
          // الانتقال إلى شاشة Home باستخدام مؤثر SlideTransition
          Navigator.of(context).push(
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const Home(),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                const begin = Offset(1.0, 0.0);
                const end = Offset.zero;
                const curve = Curves.easeInOut;

                final tween = Tween(begin: begin, end: end);
                final offsetAnimation = animation.drive(
                  tween.chain(CurveTween(curve: curve)),
                );

                return SlideTransition(
                  position: offsetAnimation,
                  child: child,
                );
              },
            ),
          );
        },
      ),
    );
  }

  double _getResponsivePadding(double screenWidth) {
    if (screenWidth < 360) return 16;
    if (screenWidth > 600) return 40;
    return 24;
  }

  double _getResponsiveSpacing(double screenHeight) {
    if (screenHeight < 600) return 20;
    if (screenHeight > 800) return 50;
    return 30;
  }

  double _getResponsiveButtonPadding(double screenWidth) {
    if (screenWidth < 360) return 20;
    if (screenWidth > 600) return 100;
    return 50;
  }
}