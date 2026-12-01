import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';

/// One slim summary strip instead of three heavy stat cards.
class DonorImpactStats extends StatelessWidget {
  const DonorImpactStats({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final items = [
      (ui.homeTotalDonated, '6,450', Icons.volunteer_activism_outlined),
      (ui.homeCasesSupported, '5', Icons.favorite_outline),
      (ui.homeFamiliesReached, '18', Icons.family_restroom_outlined),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0)
                Container(width: 1, height: 42, color: WaslColors.border),
              Expanded(
                child: Column(
                  children: [
                    Icon(items[i].$3, color: WaslColors.primary, size: 20),
                    const SizedBox(height: 8),
                    Text(
                      items[i].$2,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: WaslColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      items[i].$1,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 10.5, color: WaslColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
