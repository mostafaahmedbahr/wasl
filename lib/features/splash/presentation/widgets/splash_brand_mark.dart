import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
    final side = 268.r;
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
    final discSize = 132.r;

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
            blurRadius: 38.r,
            spreadRadius: 2.r,
          ),
          BoxShadow(
            color: const Color(0x99000000),
            blurRadius: 26.r,
            offset: Offset(0, 12.r),
          ),
        ],
      ),
      child: Center(child: WaslLogo(size: 88.r, radius: 0)),
    );
  }
}

class _SparkBadge extends StatelessWidget {
  const _SparkBadge();

  @override
  Widget build(BuildContext context) {
    final badgeSize = 34.r;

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
            blurRadius: 16.r,
          ),
        ],
      ),
      child: Icon(
        Icons.auto_awesome_rounded,
        size: 17.r,
        color: AppColors.accent,
      ),
    );
  }
}
