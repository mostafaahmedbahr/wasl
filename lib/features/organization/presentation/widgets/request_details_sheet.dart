import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/wasl_toast.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/models/modification_request.dart';
import '../../../shared/presentation/utils/status_style.dart';
import '../../../shared/presentation/widgets/detail_sheet.dart';
import '../../../shared/presentation/widgets/info_row.dart';
import '../../../shared/presentation/widgets/status_chip.dart';
import '../cubit/requests_cubit.dart';

class RequestDetailsSheet extends StatelessWidget {
  const RequestDetailsSheet({required this.item, super.key});

  final ModificationRequest item;

  static Future<void> show({
    required BuildContext context,
    required ModificationRequest item,
  }) =>
      DetailSheet.show(
        context: context,
        title: item.field,
        child: RequestDetailsSheet(item: item),
      );

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final cubit = context.read<RequestsCubit>();
    final canDecide = item.direction == 'incoming' && item.status == 'pending';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatusChip(
          label: ui.label(item.status),
          color: StatusStyle.color(item.status),
        ),
        const SizedBox(height: 16),
        InfoRow(label: 'ID', value: item.id),
        InfoRow(label: ui.householdsReference, value: item.householdRef),
        InfoRow(label: ui.requestsRequester, value: item.requester),
        InfoRow(label: ui.requestsField, value: item.field),
        InfoRow(label: ui.requestsOldValue, value: item.oldValue),
        InfoRow(label: ui.requestsNewValue, value: item.newValue),
        InfoRow(label: ui.donationDate, value: item.date),
        if (canDecide) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    cubit.decide(item.id, 'rejected');
                    showWaslToast(context, ui.requestsRejectedToast);
                    Navigator.pop(context);
                  },
                  child: Text(ui.requestsReject),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    cubit.decide(item.id, 'approved');
                    showWaslToast(context, ui.requestsApprovedToast);
                    Navigator.pop(context);
                  },
                  child: Text(ui.requestsApprove),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
