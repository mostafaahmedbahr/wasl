import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';

/// Soft colour washes that drift slowly behind the splash content.
class SplashAmbientGlows extends StatelessWidget {
  const SplashAmbientGlows({required this.progress, super.key});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final drift = math.sin(progress * math.pi * 2) * 12;

    return ExcludeSemantics(
      child: Stack(
        children: [
          Positioned(
            top: -100 + drift,
            right: -80,
            child: _SplashGlow(color: WaslColors.accent, size: 320),
          ),
          Positioned(
            bottom: -120 - drift,
            left: -90,
            child: _SplashGlow(color: WaslColors.secondary, size: 360),
          ),
          Positioned(
            bottom: 80,
            right: -130 + drift,
            child: _SplashGlow(color: WaslColors.primary, size: 280),
          ),
        ],
      ),
    );
  }
}

class _SplashGlow extends StatelessWidget {
  const _SplashGlow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withValues(alpha: 0.2), color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}
