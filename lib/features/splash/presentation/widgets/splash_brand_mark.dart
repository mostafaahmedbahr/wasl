import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/wasl_logo.dart';
import 'splash_motion.dart';
import 'splash_orbit_painter.dart';

/// Logo disc with its animated orbit and finishing spark badge.
class SplashBrandMark extends StatelessWidget {
  const SplashBrandMark({required this.progress, super.key});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final side = context.screen.scale(268);
    final reveal = splashWindow(progress, 0, 0.45);

    return SizedBox.square(
      dimension: side,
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
            child: const _LogoDisc(),
          ),
          Positioned(
            right: side * 0.1,
            bottom: side * 0.17,
            child: Opacity(
              opacity: splashWindow(progress, 0.42, 0.76),
              child: const _SparkBadge(),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoDisc extends StatelessWidget {
  const _LogoDisc();

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final discSize = screen.scale(132);

    return Container(
      width: discSize,
      height: discSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFEDF4E7)],
        ),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.55)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.28),
            blurRadius: screen.scale(38),
            spreadRadius: screen.scale(2),
          ),
          BoxShadow(
            color: const Color(0x99000000),
            blurRadius: screen.scale(26),
            offset: Offset(0, screen.scale(12)),
          ),
        ],
      ),
      child: Center(child: WaslLogo(size: screen.scale(88), radius: 0)),
    );
  }
}

class _SparkBadge extends StatelessWidget {
  const _SparkBadge();

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final badgeSize = screen.scale(34);

    return Container(
      width: badgeSize,
      height: badgeSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF143824),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.3),
            blurRadius: screen.scale(16),
          ),
        ],
      ),
      child: Icon(
        Icons.auto_awesome_rounded,
        size: screen.scale(17),
        color: AppColors.accent,
      ),
    );
  }
}
