import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../extensions/ui_context_extension.dart';
import '../models/donor_case.dart';
import '../utils/category_style.dart';
import '../utils/wasl_format.dart';
import 'progress_meter.dart';
import 'status_chip.dart';

/// Calm case card: only the deciding facts, the story lives in the details sheet.
class DonorCaseCard extends StatelessWidget {
  const DonorCaseCard({required this.item, required this.onTap, super.key});

  final DonorCase item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final tone = CategoryStyle.tone(item.category);
    final raised = WaslFormat.money(item.raised, arabic: ui.isArabic);
    final target = WaslFormat.money(item.target, arabic: ui.isArabic);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: tone.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(CategoryStyle.icon(item.category), color: tone),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      item.title,
                      maxLines: 2,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: WaslColors.text,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(Icons.location_on_outlined, size: 15, color: WaslColors.muted),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      item.city,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: WaslColors.muted),
                    ),
                  ),
                  if (item.urgent)
                    StatusChip(label: ui.casesUrgentOnly, color: WaslColors.error),
                ],
              ),
              const SizedBox(height: 18),
              ProgressMeter(progress: item.progress, color: tone),
              const SizedBox(height: 10),
              Text(
                '$raised / $target',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: WaslColors.text,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.daysLeft} ${ui.caseDaysLeft}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, color: WaslColors.muted),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: onTap,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(ui.details, style: const TextStyle(fontSize: 12)),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_back_ios_new, size: 13),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
