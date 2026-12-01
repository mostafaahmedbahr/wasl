import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../../../../core/widgets/wasl_toast.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/models/donor_case.dart';
import '../../../shared/presentation/utils/category_style.dart';
import '../../../shared/presentation/utils/wasl_format.dart';
import '../../../shared/presentation/widgets/detail_sheet.dart';
import '../../../shared/presentation/widgets/info_row.dart';
import '../../../shared/presentation/widgets/progress_meter.dart';
import '../../../shared/presentation/widgets/status_chip.dart';

class DonorCaseDetailsSheet extends StatelessWidget {
  const DonorCaseDetailsSheet({required this.item, super.key});

  final DonorCase item;

  static Future<void> show({required BuildContext context, required DonorCase item}) =>
      DetailSheet.show(
        context: context,
        title: item.title,
        child: DonorCaseDetailsSheet(item: item),
      );

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final tone = CategoryStyle.tone(item.category);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StatusChip(label: ui.label(item.category), color: tone),
            const SizedBox(width: 8),
            if (item.urgent) StatusChip(label: ui.casesUrgentOnly, color: WaslColors.error),
          ],
        ),
        const SizedBox(height: 14),
        InfoRow(label: '${ui.navCases} #${item.id}', value: item.organization),
        InfoRow(label: ui.householdsCity, value: item.city),
        InfoRow(
          label: ui.caseTarget,
          value: WaslFormat.money(item.target, arabic: ui.isArabic),
        ),
        InfoRow(
          label: ui.caseFamilies,
          value: item.families.toString(),
        ),
        const SizedBox(height: 12),
        ProgressMeter(progress: item.progress, color: tone),
        const SizedBox(height: 14),
        Text(
          ui.caseStory,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          item.story,
          style: const TextStyle(fontSize: 12.5, height: 1.7, color: WaslColors.muted),
        ),
        const SizedBox(height: 16),
        Text(
          ui.caseNeedList,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: item.needs
              .map(
                (need) => Chip(
                  label: Text(need),
                  backgroundColor: tone.withValues(alpha: 0.10),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => showWaslToast(context, ui.donateSoon),
            icon: const Icon(Icons.volunteer_activism_outlined),
            label: Text(ui.donateNow),
          ),
        ),
      ],
    );
  }
}
