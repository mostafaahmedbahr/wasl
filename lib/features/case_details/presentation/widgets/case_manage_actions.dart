import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/role_permissions.dart';
import 'package:wasl/core/auth/data/services/org_access.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/case_manage_strings.dart';
import 'package:wasl/core/lang/public_cases_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/money_format.dart';
import 'package:wasl/features/case_details/data/models/case_donations_summary.dart';

/// The owning charity's actions on a case (docs v1.6): edit it, move its
/// status, publish it, and a nudge to close it once donations cover it.
class CaseManageActions extends StatelessWidget {
  const CaseManageActions({
    required this.householdCase,
    required this.summary,
    required this.isSaving,
    required this.onEdit,
    required this.onChangeStatus,
    required this.onPublish,
    this.onMarkDelivered,
    super.key,
  });

  final HouseholdCase householdCase;
  final CaseDonationsSummary summary;
  final bool isSaving;
  final VoidCallback onEdit;
  final VoidCallback onChangeStatus;
  final VoidCallback onPublish;

  /// Moves the case to `completed` (aid delivered); shown on the funded
  /// banner while that step is allowed.
  final VoidCallback? onMarkDelivered;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final status = householdCase.status;
    final publicCase = summary.publicCase;
    final showFunding =
        publicCase != null && !publicCase.isClosed && !status.isClosed;
    final collected = formatMoney(summary.funding.collectedAmount);
    // What this account's role allows (docs v1.9); the rules check it too.
    final canEdit = !status.isFinal && OrgAccess.can(CasePermission.edit);
    final canMove = status.allowedNext.any(
      (next) => OrgAccess.can(RolePermissions.forStatusChange(status, next)),
    );
    final canPublish =
        !status.isClosed && OrgAccess.can(CasePermission.approve);
    final canDeliver =
        status.canTransitionTo(CaseStatus.completed) &&
        OrgAccess.can(CasePermission.disburse);
    final required = formatMoney(summary.requiredAmount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showFunding && summary.isFunded)
          _Banner(
            key: const ValueKey('case-funded-banner'),
            text: strings.caseFundedBanner(collected, required),
            action: canDeliver ? onMarkDelivered : null,
            actionLabel: strings.caseMarkDeliveredAction,
            isSaving: isSaving,
          )
        else if (showFunding)
          Padding(
            padding: EdgeInsets.only(bottom: 10.r),
            child: Text(
              strings.caseFundingLine(collected, required),
              style: TextStyle(color: AppColors.muted, fontSize: 12.5.sp),
            ),
          ),
        Row(
          children: [
            if (canEdit)
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('case-edit'),
                  onPressed: isSaving ? null : onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(strings.caseEditAction),
                ),
              ),
            if (canEdit && canMove) SizedBox(width: 10.r),
            if (canMove)
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('case-status'),
                  onPressed: isSaving ? null : onChangeStatus,
                  icon: isSaving
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.swap_horiz_rounded),
                  label: Text(strings.caseStatusAction),
                ),
              ),
          ],
        ),
        if (canPublish) ...[
          SizedBox(height: 10.r),
          FilledButton.icon(
            key: const ValueKey('case-publish'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.onAccent,
              padding: EdgeInsets.symmetric(vertical: 12.r),
            ),
            onPressed: isSaving ? null : onPublish,
            icon: const Icon(Icons.campaign_rounded),
            label: Text(
              summary.hasPublicCase
                  ? strings.publishEditAction
                  : strings.publishAction,
            ),
          ),
        ],
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.text,
    required this.actionLabel,
    required this.isSaving,
    this.action,
    super.key,
  });

  final String text;
  final String actionLabel;
  final bool isSaving;
  final VoidCallback? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.r),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.celebration_rounded,
                color: AppColors.primary,
                size: 20.r,
              ),
              SizedBox(width: 8.r),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 12.5.sp,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (action != null) ...[
            SizedBox(height: 10.r),
            FilledButton.icon(
              key: const ValueKey('case-mark-delivered'),
              onPressed: isSaving ? null : action,
              icon: const Icon(Icons.task_alt_rounded),
              label: Text(actionLabel),
            ),
          ],
        ],
      ),
    );
  }
}
