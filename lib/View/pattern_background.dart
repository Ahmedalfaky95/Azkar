import 'dart:math' as math;

import 'package:flutter/material.dart';

/// زخرفة هندسية خفيفة من النجمة الثمانية، تُرسم فوق خلفية الترويسة.
class StarPatternPainter extends CustomPainter {
  final Color color;
  final double cell;

  const StarPatternPainter({required this.color, this.cell = 56});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final double r = cell * 0.5;
    for (double y = 0; y <= size.height + cell; y += cell) {
      for (double x = 0; x <= size.width + cell; x += cell) {
        final Path star = Path();
        for (int i = 0; i < 16; i++) {
          final double radius = i.isEven ? r : r * 0.765;
          final double angle = i * math.pi / 8;
          final Offset p = Offset(
            x + radius * math.cos(angle),
            y + radius * math.sin(angle),
          );
          i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(star..close(), paint);
      }
    }
  }

  @override
  bool shouldRepaint(StarPatternPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.cell != cell;
}
