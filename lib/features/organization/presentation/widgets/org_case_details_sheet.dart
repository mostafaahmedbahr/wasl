import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/wasl_toast.dart';
import '../../../shared/presentation/extensions/ui_context_extension.dart';
import '../../../shared/presentation/models/organization_case.dart';
import '../../../shared/presentation/utils/status_style.dart';
import '../../../shared/presentation/widgets/detail_sheet.dart';
import '../../../shared/presentation/widgets/info_row.dart';
import '../../../shared/presentation/widgets/status_chip.dart';
import '../cubit/org_cases_cubit.dart';

class OrgCaseDetailsSheet extends StatelessWidget {
  const OrgCaseDetailsSheet({required this.item, super.key});

  final OrganizationCase item;

  static Future<void> show({required BuildContext context, required OrganizationCase item}) =>
      DetailSheet.show(
        context: context,
        title: item.title,
        child: OrgCaseDetailsSheet(item: item),
      );

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final steps = ['new', 'review', 'approved', 'published'];
    final current = steps.indexOf(item.status);
    final cubit = context.read<OrgCasesCubit>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          children: steps
              .map(
                (step) => StatusChip(
                  label: ui.label(step),
                  color: steps.indexOf(step) <= current
                      ? StatusStyle.color(step)
                      : const Color(0xFFC9CEC7),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),
        InfoRow(label: 'ID', value: item.id),
        InfoRow(label: ui.orgCaseHousehold, value: item.householdRef),
        InfoRow(label: ui.fieldCategory, value: ui.label(item.category)),
        InfoRow(label: ui.orgCaseNeeds, value: item.needsCount.toString()),
        InfoRow(label: ui.orgCaseCreated, value: item.createdAt),
        InfoRow(label: ui.orgCaseOwner, value: item.owner),
        const SizedBox(height: 18),
        if (item.status == 'new' || item.status == 'review' || item.status == 'approved')
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                final next = switch (item.status) {
                  'new' => 'review',
                  'review' => 'approved',
                  _ => 'published',
                };
                cubit.statusUpdated(item.id, next);
                showWaslToast(
                  context,
                  next == 'published' ? ui.orgCasePublishedToast : ui.orgCaseReviewToast,
                );
                Navigator.pop(context);
              },
              icon: const Icon(Icons.arrow_forward_outlined),
              label: Text(
                item.status == 'new'
                    ? ui.statusReview
                    : item.status == 'review'
                        ? ui.requestsApprove
                        : ui.orgCasePublish,
              ),
            ),
          ),
      ],
    );
  }
}
