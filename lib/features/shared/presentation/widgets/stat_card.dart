import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../models/stat_item.dart';

class StatCard extends StatelessWidget {
  const StatCard({required this.item, super.key});

  final StatItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: WaslColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: item.tone.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(item.icon, color: item.tone, size: 22),
          ),
          const SizedBox(height: 14),
          Text(
            item.value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: WaslColors.text,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            item.label,
            style: const TextStyle(fontSize: 12, color: WaslColors.muted),
          ),
        ],
      ),
    );
  }
}
