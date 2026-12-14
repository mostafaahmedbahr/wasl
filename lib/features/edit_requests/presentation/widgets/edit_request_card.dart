import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/role_permissions.dart';
import 'package:wasl/core/auth/data/services/org_access.dart';
import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/edit_requests_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/date_formatters.dart';

/// How a card is read: the owner deciding, the requester following up, or
/// the app admin deciding an overdue request.
enum EditRequestCardRole { owner, requester, admin }

/// One edit request: the case, who asked, the correction and reason, the
/// decision so far, and the actions [role] may take on it.
class EditRequestCard extends StatelessWidget {
  const EditRequestCard({
    required this.request,
    required this.role,
    required this.now,
    this.busy = false,
    this.onApprove,
    this.onReject,
    this.onClarify,
    this.onOpenCase,
    this.onResubmit,
    super.key,
  });

  final EditRequest request;
  final EditRequestCardRole role;
  final DateTime now;
  final bool busy;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onClarify;
  final VoidCallback? onOpenCase;
  final VoidCallback? onResubmit;

  Color _statusColor() => switch (request.status) {
    EditRequestStatus.newRequest => AppColors.warning,
    EditRequestStatus.approved => AppColors.primary,
    EditRequestStatus.rejected => AppColors.error,
    EditRequestStatus.clarification => AppColors.accent,
  };

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final color = _statusColor();
    // The owner's decision needs the "approve" role (ORG_ADMIN, docs v1.9);
    // the app admin decides overdue requests.
    final canDecide =
        request.isPending &&
        (role == EditRequestCardRole.admin ||
            (role == EditRequestCardRole.owner &&
                OrgAccess.can(CasePermission.approve)));
    final canResubmit =
        role == EditRequestCardRole.requester &&
        request.status == EditRequestStatus.clarification &&
        OrgAccess.can(CasePermission.create) &&
        onResubmit != null;

    return Container(
      key: ValueKey('edit-request-${request.id}'),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.editRequestCase(request.caseCode),
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.r, vertical: 3.r),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  request.status.label(strings.isArabic),
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.r),
          Text(
            [
              if (role != EditRequestCardRole.requester)
                strings.editRequestFrom(request.requesterOrgName),
              if (request.createdAt != null)
                formatDisplayDate(request.createdAt),
            ].join(' · '),
            style: TextStyle(color: AppColors.muted, fontSize: 11.5.sp),
          ),
          if (request.parentRequestId != null) ...[
            SizedBox(height: 4.r),
            Text(
              strings.editRequestResubmitted,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (request.isOverdue(now)) ...[
            SizedBox(height: 4.r),
            Text(
              strings.editRequestOverdue,
              style: TextStyle(
                color: AppColors.error,
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          SizedBox(height: 10.r),
          _Field(label: strings.editRequestNoteLabel, value: request.note),
          SizedBox(height: 8.r),
          _Field(label: strings.editRequestReasonLabel, value: request.reason),
          if (!request.isPending && request.decisionNote.isNotEmpty) ...[
            SizedBox(height: 8.r),
            _Field(
              label: request.decidedByAdmin
                  ? strings.editRequestAdminDecisionLabel
                  : strings.editRequestDecisionLabel,
              value: request.decisionNote,
            ),
          ],
          if (role == EditRequestCardRole.owner &&
              request.status == EditRequestStatus.approved) ...[
            SizedBox(height: 8.r),
            Text(
              strings.editRequestApproveHint,
              style: TextStyle(color: AppColors.muted, fontSize: 11.5.sp),
            ),
          ],
          if (canDecide || onOpenCase != null || canResubmit) ...[
            SizedBox(height: 12.r),
            if (busy)
              const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            else
              Wrap(
                spacing: 8.r,
                runSpacing: 8.r,
                children: [
                  if (canDecide)
                    FilledButton.icon(
                      key: ValueKey('edit-request-approve-${request.id}'),
                      onPressed: onApprove,
                      icon: const Icon(Icons.check_rounded),
                      label: Text(strings.editRequestApprove),
                    ),
                  if (canDecide && role == EditRequestCardRole.owner)
                    OutlinedButton(
                      key: ValueKey('edit-request-clarify-${request.id}'),
                      onPressed: onClarify,
                      child: Text(strings.editRequestClarify),
                    ),
                  if (canDecide)
                    OutlinedButton(
                      key: ValueKey('edit-request-reject-${request.id}'),
                      onPressed: onReject,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                      child: Text(strings.editRequestReject),
                    ),
                  if (onOpenCase != null)
                    TextButton(
                      onPressed: onOpenCase,
                      child: Text(strings.editRequestOpenCase),
                    ),
                  if (canResubmit)
                    FilledButton.icon(
                      key: ValueKey('edit-request-resubmit-${request.id}'),
                      onPressed: onResubmit,
                      icon: const Icon(Icons.send_rounded),
                      label: Text(strings.editRequestResubmit),
                    ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 11.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 2.r),
        Text(
          value,
          style: TextStyle(
            color: AppColors.text,
            fontSize: 13.sp,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}
