import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Slow rotating rings and orbiting dots drawn behind the brand mark.
class SplashOrbitPainter extends CustomPainter {
  const SplashOrbitPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * 0.43;
    final rotation = progress * math.pi * 0.7;

    for (final factor in [0.74, 1.0]) {
      canvas.drawCircle(
        center,
        radius * factor,
        Paint()
          ..color = AppColors.accent.withValues(alpha: 0.1)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    const dotCount = 40;
    for (var i = 0; i < dotCount; i++) {
      final angle = rotation + i * (math.pi * 2 / dotCount);
      final dot = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      canvas.drawCircle(
        dot,
        i % 5 == 0 ? 2.2 : 1.1,
        Paint()
          ..color = AppColors.accent.withValues(alpha: i % 5 == 0 ? 0.7 : 0.32),
      );
    }

    canvas
      ..drawArc(
        Rect.fromCircle(center: center, radius: radius * 1.06),
        -math.pi / 2 + rotation,
        1.05,
        false,
        Paint()
          ..color = AppColors.accent.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2,
      )
      ..drawArc(
        Rect.fromCircle(center: center, radius: radius * 0.82),
        math.pi / 2 - rotation,
        0.8,
        false,
        Paint()
          ..color = AppColors.secondary.withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(covariant SplashOrbitPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
