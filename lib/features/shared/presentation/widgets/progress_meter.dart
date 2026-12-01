import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';

class ProgressMeter extends StatelessWidget {
  const ProgressMeter({required this.progress, this.color = WaslColors.primary, super.key});

  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: progress.clamp(0.0, 1.0),
        minHeight: 7,
        backgroundColor: WaslColors.secondary.withValues(alpha: 0.18),
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}
