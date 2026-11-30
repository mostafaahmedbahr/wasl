import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';

/// Slim gradient progress bar with an animated ellipsis on its caption.
class SplashLoadingIndicator extends StatelessWidget {
  const SplashLoadingIndicator({
    required this.progress,
    required this.label,
    required this.scale,
    super.key,
  });

  final double progress;
  final String label;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final width = 196.0 * scale;
    final fill = Curves.easeInOut.transform(progress.clamp(0.0, 1.0));

    return Semantics(
      label: label,
      child: Column(
        children: [
          _ProgressBar(width: width, fill: fill),
          SizedBox(height: 14 * scale),
          Text(
            '$label${'.' * ((progress * 4).floor() % 4)}',
            style: TextStyle(
              color: const Color(0xFFE8F0E4).withValues(alpha: 0.7),
              fontSize: 12 * scale,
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
        child: Container(
          width: width * fill,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [WaslColors.secondary, WaslColors.accent],
            ),
            borderRadius: BorderRadius.circular(99),
            boxShadow: [
              BoxShadow(
                color: WaslColors.accent.withValues(alpha: 0.45),
                blurRadius: 10,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
