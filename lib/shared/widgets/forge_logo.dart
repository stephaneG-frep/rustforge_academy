import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Logo original de RustForge Academy : une enclume stylisée surmontée
/// d'une étincelle, encadrée par un engrenage — sans lien avec le
/// branding officiel de Rust.
class ForgeLogo extends StatelessWidget {
  const ForgeLogo({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ForgeLogoPainter()),
    );
  }
}

class _ForgeLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final gearPaint = Paint()
      ..color = AppColors.steel
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, gearPaint);

    // Dents d'engrenage.
    const teeth = 8;
    final toothPaint = Paint()..color = AppColors.steel;
    for (var i = 0; i < teeth; i++) {
      final angle = (2 * math.pi / teeth) * i;
      final toothCenter = Offset(
        center.dx + radius * 0.92 * math.cos(angle),
        center.dy + radius * 0.92 * math.sin(angle),
      );
      canvas.drawCircle(toothCenter, radius * 0.11, toothPaint);
    }

    // Cœur cuivre.
    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: [AppColors.copperLight, AppColors.copperDark],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.62));
    canvas.drawCircle(center, radius * 0.62, corePaint);

    // Enclume stylisée (forme trapézoïdale simplifiée).
    final anvilPaint = Paint()..color = AppColors.charcoal;
    final w = radius * 0.7;
    final h = radius * 0.28;
    final anvilRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy + radius * 0.12),
      width: w,
      height: h,
    );
    final anvilRRect = RRect.fromRectAndRadius(anvilRect, Radius.circular(h * 0.3));
    canvas.drawRRect(anvilRRect, anvilPaint);

    final pied = Rect.fromCenter(
      center: Offset(center.dx, center.dy + radius * 0.12 + h * 0.75),
      width: w * 0.28,
      height: h * 0.55,
    );
    canvas.drawRect(pied, anvilPaint);

    // Étincelle orange brûlé au-dessus de l'enclume.
    final sparkPaint = Paint()..color = AppColors.emberLight;
    final sparkCenter = Offset(center.dx, center.dy - radius * 0.28);
    _drawSpark(canvas, sparkCenter, radius * 0.18, sparkPaint);
  }

  void _drawSpark(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 4; i++) {
      final angle = (math.pi / 2) * i;
      final tip = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      final nextAngle = (math.pi / 2) * (i + 1);
      final valley = Offset(
        center.dx + r * 0.35 * math.cos(angle + math.pi / 4),
        center.dy + r * 0.35 * math.sin(angle + math.pi / 4),
      );
      if (i == 0) {
        path.moveTo(tip.dx, tip.dy);
      } else {
        path.lineTo(tip.dx, tip.dy);
      }
      path.lineTo(valley.dx, valley.dy);
      final nextTip = Offset(
        center.dx + r * math.cos(nextAngle),
        center.dy + r * math.sin(nextAngle),
      );
      path.lineTo(nextTip.dx, nextTip.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
