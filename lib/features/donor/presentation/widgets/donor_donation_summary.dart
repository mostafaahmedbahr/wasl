import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/utils/wasl_format.dart';

/// Slim one-line summary; the full story stays in the detail sheet.
class DonorDonationSummary extends StatelessWidget {
  const DonorDonationSummary({required this.total, required this.count, required this.verified, super.key});

  final double total;
  final int count;
  final int verified;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Column(
                children: [
                  Text(
                    WaslFormat.money(total, arabic: ui.isArabic),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: WaslColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(ui.donationsTotal, style: const TextStyle(fontSize: 10.5, color: WaslColors.muted)),
                ],
              ),
            ),
            Container(width: 1, height: 38, color: WaslColors.border),
            Expanded(
              child: Column(
                children: [
                  Text(
                    '$count',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: WaslColors.text),
                  ),
                  const SizedBox(height: 2),
                  Text(ui.donationsCount, style: const TextStyle(fontSize: 10.5, color: WaslColors.muted)),
                ],
              ),
            ),
            Container(width: 1, height: 38, color: WaslColors.border),
            Expanded(
              child: Column(
                children: [
                  Text(
                    '$verified',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: WaslColors.text),
                  ),
                  const SizedBox(height: 2),
                  Text(ui.donationsReceipts, style: const TextStyle(fontSize: 10.5, color: WaslColors.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
