import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/wasl_colors.dart';

/// Deep emerald canvas with gold orbits, shared by all authentication screens.
///
/// Keeps the login and reset flows visually consistent with the splash and
/// onboarding experience instead of the generic light Material card.
class AuthBackdrop extends StatelessWidget {
  const AuthBackdrop({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            WaslColors.authBackground,
            const Color(0xFF0B2519),
            const Color(0xFF05130D),
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          const Positioned.fill(child: _Orbits()),
          const Positioned(
            top: -150,
            right: -110,
            child: _Glow(color: WaslColors.accent, size: 380),
          ),
          const Positioned(
            bottom: -170,
            left: -120,
            child: _Glow(color: WaslColors.secondary, size: 420),
          ),
          child,
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: 0.20), color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

class _Orbits extends StatelessWidget {
  const _Orbits();

  @override
  Widget build(BuildContext context) =>
      const IgnorePointer(child: CustomPaint(painter: _OrbitPainter()));
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.78, size.height * 0.34);
    final radius = math.min(size.width, size.height) * 0.42;

    for (final factor in [0.62, 1.0, 1.38]) {
      canvas.drawCircle(
        center,
        radius * factor,
        Paint()
          ..color = WaslColors.accent.withValues(alpha: 0.10)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    const dots = 36;
    for (var i = 0; i < dots; i++) {
      final angle = i * math.pi * 2 / dots;
      final point = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      canvas.drawCircle(
        point,
        i % 6 == 0 ? 2.2 : 1.1,
        Paint()..color = WaslColors.accent.withValues(alpha: 0.45),
      );
    }

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 1.16),
      -math.pi / 2,
      0.85,
      false,
      Paint()
        ..color = WaslColors.accent.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter oldDelegate) => false;
}
