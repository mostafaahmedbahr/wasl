import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';

/// Slim gradient progress bar with a gently animated caption.
class SplashLoadingIndicator extends StatelessWidget {
  const SplashLoadingIndicator({required this.progress, super.key});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final label = context.strings.splashLoading;
    final width = screen.scale(196);
    final fill = Curves.easeInOut.transform(progress.clamp(0.0, 1.0));
    final dots = '.' * ((progress * 4).floor() % 4);

    return Semantics(
      label: label,
      child: Column(
        children: [
          _ProgressBar(width: width, fill: fill),
          SizedBox(height: screen.sp(14)),
          Text(
            '$label$dots',
            style: TextStyle(
              color: AppColors.onSplashMuted.withValues(alpha: 0.7),
              fontSize: screen.sp(12),
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.width, required this.fill});

  final double width;
  final double fill;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: fill,
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.secondary, AppColors.accent],
              ),
              borderRadius: BorderRadius.circular(99),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.45),
                  blurRadius: 10,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
