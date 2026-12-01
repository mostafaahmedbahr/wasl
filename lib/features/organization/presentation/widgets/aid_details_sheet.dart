import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/wasl_toast.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/models/aid_record.dart';
import '../../../shared/presentation/utils/status_style.dart';
import '../../../shared/presentation/widgets/detail_sheet.dart';
import '../../../shared/presentation/widgets/info_row.dart';
import '../../../shared/presentation/widgets/status_chip.dart';
import '../cubit/aid_cubit.dart';

class AidDetailsSheet extends StatelessWidget {
  const AidDetailsSheet({required this.item, super.key});

  final AidRecord item;

  static Future<void> show({required BuildContext context, required AidRecord item}) =>
      DetailSheet.show(
        context: context,
        title: uiTitle(item),
        child: AidDetailsSheet(item: item),
      );

  static String uiTitle(AidRecord item) => item.value;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatusChip(label: ui.label(item.status), color: StatusStyle.color(item.status)),
        const SizedBox(height: 16),
        InfoRow(label: 'ID', value: item.id),
        InfoRow(label: ui.fieldType, value: ui.label(item.type)),
        InfoRow(label: ui.aidBeneficiaries, value: item.beneficiaries.toString()),
        InfoRow(label: ui.aidDate, value: item.date),
        InfoRow(label: ui.householdsReference, value: item.householdRef),
        const SizedBox(height: 16),
        Text(
          ui.aidDistribution,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          item.note.isEmpty ? ui.dashTrendNote : item.note,
          style: const TextStyle(fontSize: 12.5, color: Color(0xFF6B756F), height: 1.6),
        ),
        const SizedBox(height: 18),
        if (item.status != 'delivered')
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                context.read<AidCubit>().statusUpdated(item.id, 'delivered');
                showWaslToast(context, ui.label('delivered'));
                Navigator.pop(context);
              },
              icon: const Icon(Icons.check_circle_outline),
              label: Text(ui.label('delivered')),
            ),
          ),
      ],
    );
  }
}
