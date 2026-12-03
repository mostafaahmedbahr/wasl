import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';

/// Soft colour washes that drift slowly behind the splash content.
class SplashAmbientGlows extends StatelessWidget {
  const SplashAmbientGlows({required this.progress, super.key});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final drift = math.sin(progress * math.pi * 2) * 12.r;

    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: (-100).r + drift,
            right: (-80).r,
            child: _Glow(color: AppColors.accent, size: 320.r),
          ),
          Positioned(
            bottom: (-120).r - drift,
            left: (-90).r,
            child: _Glow(color: AppColors.secondary, size: 360.r),
          ),
          Positioned(
            bottom: 80.r,
            right: (-130).r + drift,
            child: _Glow(color: AppColors.primary, size: 280.r),
          ),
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
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: 0.2), color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}
