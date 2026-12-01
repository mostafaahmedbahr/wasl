import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../../core/widgets/wasl_toast.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/models/donation.dart';
import '../../../shared/presentation/utils/wasl_format.dart';
import '../../../shared/presentation/widgets/detail_sheet.dart';
import '../../../shared/presentation/widgets/info_row.dart';
import '../../../shared/presentation/widgets/status_chip.dart';

class DonationDetailsSheet extends StatelessWidget {
  const DonationDetailsSheet({required this.item, super.key});

  final Donation item;

  static Future<void> show({required BuildContext context, required Donation item}) =>
      DetailSheet.show(
        context: context,
        title: uiTitle(item),
        child: DonationDetailsSheet(item: item),
      );

  static String uiTitle(Donation item) => item.caseTitle;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final steps = [
      (Icons.upload_file_outlined, ui.timelineSubmitted),
      (Icons.verified_outlined, ui.timelineApproved),
      (Icons.volunteer_activism_outlined, ui.timelineDelivered),
    ];
    final done = item.status == 'verified' ? 3 : 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          WaslFormat.money(item.amount, arabic: ui.isArabic),
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: WaslColors.primary,
          ),
        ),
        const SizedBox(height: 8),
        StatusChip(
          label: ui.label(item.status),
          color: item.status == 'verified' ? WaslColors.primary : WaslColors.accent,
        ),
        const SizedBox(height: 16),
        InfoRow(label: ui.donationNumber, value: item.id),
        InfoRow(label: ui.receiptNumber, value: item.receiptNo),
        InfoRow(label: ui.donationDate, value: item.date),
        InfoRow(label: ui.donationMethod, value: item.method),
        InfoRow(label: ui.donationCase, value: item.caseTitle),
        const SizedBox(height: 16),
        Text(
          ui.donationTimeline,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        ...List.generate(steps.length, (index) {
          final active = index < done;
          return Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: active
                    ? WaslColors.primary.withValues(alpha: 0.14)
                    : WaslColors.border,
                child: Icon(
                  steps[index].$1,
                  size: 16,
                  color: active ? WaslColors.primary : WaslColors.muted,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  steps[index].$2,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                    color: active ? WaslColors.text : WaslColors.muted,
                  ),
                ),
              ),
            ],
          );
        }),
        const SizedBox(height: 18),
        Text(
          ui.donationImpact,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          item.impact,
          style: const TextStyle(fontSize: 12.5, height: 1.6, color: WaslColors.muted),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => showWaslToast(context, ui.receiptSoon),
            icon: const Icon(Icons.receipt_long_outlined),
            label: Text(ui.downloadReceipt),
          ),
        ),
      ],
    );
  }
}
