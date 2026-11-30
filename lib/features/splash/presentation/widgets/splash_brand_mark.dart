import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../../core/widgets/wasl_logo.dart';
import 'splash_motion.dart';
import 'splash_orbit_painter.dart';

/// Logo disc with its animated orbit and finishing spark badge.
class SplashBrandMark extends StatelessWidget {
  const SplashBrandMark({
    required this.progress,
    required this.scale,
    super.key,
  });

  final double progress;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final side = 268.0 * scale;
    final reveal = splashWindow(progress, 0, 0.45);

    return SizedBox(
      width: side,
      height: side,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ExcludeSemantics(
            child: CustomPaint(
              size: Size.square(side),
              painter: SplashOrbitPainter(progress: progress),
            ),
          ),
          Transform.scale(
            scale: 0.88 + 0.12 * reveal,
            child: _LogoDisc(scale: scale),
          ),
          Positioned(
            right: side * 0.1,
            bottom: side * 0.17,
            child: Opacity(
              opacity: splashWindow(progress, 0.42, 0.76),
              child: _SparkBadge(scale: scale),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoDisc extends StatelessWidget {
  const _LogoDisc({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 132 * scale,
      height: 132 * scale,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFEDF4E7)],
        ),
        border: Border.all(
          color: WaslColors.accent.withValues(alpha: 0.55),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: WaslColors.accent.withValues(alpha: 0.28),
            blurRadius: 38 * scale,
            spreadRadius: 2 * scale,
          ),
          BoxShadow(
            color: const Color(0x99000000),
            blurRadius: 26 * scale,
            offset: Offset(0, 12 * scale),
          ),
        ],
      ),
      child: Center(child: WaslLogo(size: 88 * scale)),
    );
  }
}

class _SparkBadge extends StatelessWidget {
  const _SparkBadge({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34 * scale,
      height: 34 * scale,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF143824),
        border: Border.all(color: WaslColors.accent.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: WaslColors.accent.withValues(alpha: 0.3),
            blurRadius: 16,
          ),
        ],
      ),
      child: Icon(
        Icons.auto_awesome_rounded,
        size: 17 * scale,
        color: WaslColors.accent,
      ),
    );
  }
}
