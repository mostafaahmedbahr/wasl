import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';

/// Tagline framed by two short gold rules.
class SplashTagline extends StatelessWidget {
  const SplashTagline({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _GoldRule(width: screen.scale(18)),
        SizedBox(width: screen.sp(10)),
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.onSplashMuted,
              fontSize: screen.sp(14),
              letterSpacing: 0.4,
            ),
          ),
        ),
        SizedBox(width: screen.sp(10)),
        _GoldRule(width: screen.scale(18)),
      ],
    );
  }
}

class _GoldRule extends StatelessWidget {
  const _GoldRule({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 1,
      color: AppColors.accent.withValues(alpha: 0.55),
    );
  }
}
