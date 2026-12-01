import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/models/need_item.dart';
import '../../../shared/presentation/utils/category_style.dart';
import '../../../shared/presentation/utils/status_style.dart';
import '../../../shared/presentation/utils/wasl_format.dart';
import '../../../shared/presentation/widgets/detail_sheet.dart';
import '../../../shared/presentation/widgets/info_row.dart';
import '../../../shared/presentation/widgets/progress_meter.dart';
import '../../../shared/presentation/widgets/status_chip.dart';
import '../cubit/org_nav_cubit.dart';
import '../states/org_nav_state.dart';

class NeedDetailsSheet extends StatelessWidget {
  const NeedDetailsSheet({required this.item, super.key});

  final NeedItem item;

  static Future<void> show({required BuildContext context, required NeedItem item}) =>
      DetailSheet.show(
        context: context,
        title: item.title,
        child: NeedDetailsSheet(item: item),
      );

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StatusChip(label: ui.label(item.priority), color: StatusStyle.color(item.priority)),
            const SizedBox(width: 8),
            StatusChip(label: ui.label(item.category), color: CategoryStyle.tone(item.category)),
          ],
        ),
        const SizedBox(height: 16),
        InfoRow(label: ui.needsHousehold, value: item.householdRef),
        InfoRow(
          label: ui.needsRequired,
          value: WaslFormat.money(item.required, arabic: ui.isArabic),
        ),
        InfoRow(
          label: ui.needsCollected,
          value: WaslFormat.money(item.collected, arabic: ui.isArabic),
        ),
        InfoRow(
          label: ui.needsRemaining,
          value: WaslFormat.money(item.remaining, arabic: ui.isArabic),
        ),
        const SizedBox(height: 14),
        ProgressMeter(progress: item.progress, color: CategoryStyle.tone(item.category)),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              context.read<OrgNavCubit>().open(OrgSection.aid);
              Navigator.pop(context);
            },
            icon: const Icon(Icons.volunteer_activism_outlined),
            label: Text(ui.aidRecord),
          ),
        ),
      ],
    );
  }
}
