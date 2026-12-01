import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../extensions/ui_context_extension.dart';
import '../models/donation.dart';
import '../utils/wasl_format.dart';
import 'status_chip.dart';

/// Receipt-first donation card; details and impact live in the detail sheet.
class DonationCard extends StatelessWidget {
  const DonationCard({
    required this.item,
    required this.onDetails,
    required this.onReceipt,
    super.key,
  });

  final Donation item;
  final VoidCallback onDetails;
  final VoidCallback onReceipt;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final verified = item.status == 'verified';

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item.caseTitle,
                    maxLines: 2,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: WaslColors.text,
                    ),
                  ),
                ),
                StatusChip(
                  label: ui.label(item.status),
                  color: verified ? WaslColors.primary : WaslColors.accent,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              WaslFormat.money(item.amount, arabic: ui.isArabic),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: WaslColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${ui.donationDate}: ${item.date}',
              style: const TextStyle(fontSize: 12, color: WaslColors.muted),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onReceipt,
                  icon: const Icon(Icons.receipt_long_outlined, size: 17),
                  label: Text(ui.downloadReceipt),
                ),
                const SizedBox(width: 6),
                TextButton(onPressed: onDetails, child: Text(ui.details)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
