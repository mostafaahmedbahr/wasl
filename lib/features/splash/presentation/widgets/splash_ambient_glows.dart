import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';

/// Soft colour washes that drift slowly behind the splash content.
class SplashAmbientGlows extends StatelessWidget {
  const SplashAmbientGlows({required this.progress, super.key});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final drift = math.sin(progress * math.pi * 2) * screen.scale(12);

    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: screen.scale(-100) + drift,
            right: screen.scale(-80),
            child: _Glow(color: AppColors.accent, size: screen.scale(320)),
          ),
          Positioned(
            bottom: screen.scale(-120) - drift,
            left: screen.scale(-90),
            child: _Glow(color: AppColors.secondary, size: screen.scale(360)),
          ),
          Positioned(
            bottom: screen.scale(80),
            right: screen.scale(-130) + drift,
            child: _Glow(color: AppColors.primary, size: screen.scale(280)),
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
