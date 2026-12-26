import 'dart:async';

import 'package:azkar/Controller/MyButton.dart';
import 'package:azkar/Controller/app_settings.dart';
import 'package:azkar/View/Home.dart';
import 'package:azkar/View/pattern_background.dart';
import 'package:azkar/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// شاشة البداية: يظهر الشعار والاسم ثم ينتقل التطبيق تلقائيًا.
/// تظهر الشاشة الترحيبية في أول تشغيل فقط.
class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  static const Duration _morph = Duration(milliseconds: 2000);

  // يبدأ الشعار مربعًا بحواف مستديرة، ثم يتحول إلى دائرة وينزل الاسم أسفله.
  bool _textVisible = false;
  bool _moved = false;
  final List<Timer> _timers = <Timer>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      if (mounted) setState(() => _textVisible = true);
    });
    _timers
      ..add(Timer(const Duration(milliseconds: 700), () {
        if (mounted) setState(() => _moved = true);
      }))
      ..add(Timer(const Duration(milliseconds: 3000), _openNext));
  }

  void _openNext() {
    if (!mounted) return;
    final Widget next =
        AppSettings.instance.welcomeSeen ? const Home() : const SecondPage();
    Navigator.of(context).pushReplacement(FadeRoute(next));
  }

  @override
  void dispose() {
    for (final Timer timer in _timers) {
      timer.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double shortest = MediaQuery.sizeOf(context).shortestSide;
    final double logoSize = shortest / (_moved ? 2 : 1.5);
    final double radius = _moved ? logoSize / 2 : 15;

    return Scaffold(
      body: _PatternBackground(
        child: SafeArea(
          child: Stack(
            children: <Widget>[
              AnimatedAlign(
                duration: _morph,
                curve: Curves.fastLinearToSlowEaseIn,
                alignment:
                    _moved ? const Alignment(0, 0.9) : const Alignment(0, 0.1),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 700),
                  opacity: _textVisible ? 1 : 0,
                  child: Text(
                    'أذكار المسلم',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: shortest < 360 ? 24 : 30,
                    ),
                  ),
                ),
              ),
              Center(
                child: AnimatedOpacity(
                  duration: _morph,
                  curve: Curves.fastLinearToSlowEaseIn,
                  opacity: _moved ? 1 : 0,
                  child: AnimatedContainer(
                    duration: _morph,
                    curve: Curves.fastLinearToSlowEaseIn,
                    width: logoSize,
                    height: logoSize,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(radius),
                    ),
                    child: Image.asset('images/Logo.png', fit: BoxFit.contain),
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

/// انتقال بتلاشٍ هادئ بين الشاشات.
class FadeRoute extends PageRouteBuilder<void> {
  FadeRoute(Widget page)
      : super(
          transitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (BuildContext context, Animation<double> animation,
                  Animation<double> secondaryAnimation) =>
              page,
          transitionsBuilder: (BuildContext context,
                  Animation<double> animation,
                  Animation<double> secondaryAnimation,
                  Widget child) =>
              FadeTransition(opacity: animation, child: child),
        );
}

/// الشاشة الترحيبية (أول تشغيل).
class SecondPage extends StatelessWidget {
  const SecondPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _PatternBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) =>
                SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 24,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const _RoundLogo(size: 160),
                          const SizedBox(height: 28),
                          const Text(
                            'الأذكار المأثورة بين يديك بسهولة ويُسر لتطمئن الروح',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              height: 1.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'كل ذكر مع مصدره ودرجته، ويعمل التطبيق دون إنترنت وبلا إعلانات.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 16,
                              height: 1.7,
                            ),
                          ),
                          const SizedBox(height: 32),
                          MyButton(
                            title: 'تصفح الأذكار',
                            onPressed: () {
                              AppSettings.instance.markWelcomeSeen();
                              Navigator.of(context)
                                  .pushReplacement(FadeRoute(const Home()));
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PatternBackground extends StatelessWidget {
  const _PatternBackground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppTheme.cobalt,
      child: CustomPaint(
        painter: StarPatternPainter(
          color: Colors.white.withValues(alpha: 0.05),
          cell: 72,
        ),
        child: SizedBox.expand(child: child),
      ),
    );
  }
}

/// الشعار الدائري كما هو، دون إطار أو تصغير.
class _RoundLogo extends StatelessWidget {
  const _RoundLogo({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: ColoredBox(
        color: Colors.white,
        child: Image.asset(
          'images/Logo.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
