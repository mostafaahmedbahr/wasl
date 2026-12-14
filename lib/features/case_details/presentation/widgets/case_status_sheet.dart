import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/role_permissions.dart';
import 'package:wasl/core/auth/data/services/org_access.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/case_manage_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';

/// The status picked in [askCaseStatus] and its reason, if any.
typedef CaseStatusChoice = ({CaseStatus status, String? reason});

/// Lists the steps allowed from [current] (HH-8), then asks to confirm the
/// one picked, with a reason when it needs one. Resolves to `null` when the
/// user backs out.
Future<CaseStatusChoice?> askCaseStatus(
  BuildContext context,
  CaseStatus current,
) async {
  final next = await showModalBottomSheet<CaseStatus>(
    context: context,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (_) => _StatusList(current: current),
  );
  if (next == null || !context.mounted) return null;
  return confirmCaseStatus(context, next);
}

/// Asks to confirm moving the case to [next] (with a reason when it needs
/// one), skipping the list. Resolves to `null` when the user backs out.
Future<CaseStatusChoice?> confirmCaseStatus(
  BuildContext context,
  CaseStatus next,
) {
  return showModalBottomSheet<CaseStatusChoice>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (_) => _ConfirmStatusSheet(status: next),
  );
}

IconData _iconOf(CaseStatus status) => switch (status) {
  CaseStatus.newCase => Icons.fiber_new_rounded,
  CaseStatus.underReview => Icons.manage_search_rounded,
  CaseStatus.needsCompletion => Icons.assignment_late_rounded,
  CaseStatus.accepted => Icons.how_to_reg_rounded,
  CaseStatus.rejected => Icons.block_rounded,
  CaseStatus.approved => Icons.verified_rounded,
  CaseStatus.completed => Icons.task_alt_rounded,
  CaseStatus.archived => Icons.inventory_2_rounded,
};

Color _colorOf(CaseStatus status) => switch (status) {
  CaseStatus.rejected => AppColors.error,
  CaseStatus.archived => AppColors.muted,
  CaseStatus.needsCompletion => AppColors.warning,
  _ => AppColors.primary,
};

class _StatusList extends StatelessWidget {
  const _StatusList({required this.current});

  final CaseStatus current;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;
    // Only the steps this account's role may take (docs v1.9).
    final options = CaseStatus.values.where(
      (next) =>
          current.canTransitionTo(next) &&
          OrgAccess.can(RolePermissions.forStatusChange(current, next)),
    );
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(12.r, 0, 12.r, 12.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.r),
              child: Text(
                strings.caseStatusSheetTitle,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(8.r, 2.r, 8.r, 8.r),
              child: Text(
                strings.caseStatusCurrent(current.label(isArabic)),
                style: TextStyle(color: AppColors.muted, fontSize: 12.5.sp),
              ),
            ),
            for (final status in options)
              ListTile(
                key: ValueKey('status-${status.backendValue}'),
                leading: Icon(_iconOf(status), color: _colorOf(status)),
                title: Text(
                  status.label(isArabic),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(strings.caseStatusHint(status)),
                onTap: () => Navigator.of(context).pop(status),
              ),
          ],
        ),
      ),
    );
  }
}

class _ConfirmStatusSheet extends StatefulWidget {
  const _ConfirmStatusSheet({required this.status});

  final CaseStatus status;

  @override
  State<_ConfirmStatusSheet> createState() => _ConfirmStatusSheetState();
}

/// Stateful only to own the text controller and the form key.
class _ConfirmStatusSheetState extends State<_ConfirmStatusSheet> {
  final TextEditingController _reason = TextEditingController();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_form.currentState?.validate() ?? false)) return;
    final reason = _reason.text.trim();
    Navigator.of(
      context,
    ).pop((status: widget.status, reason: reason.isEmpty ? null : reason));
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final status = widget.status;
    final color = _colorOf(status);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        18.r,
        0,
        18.r,
        18.r + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.caseStatusConfirmTitle(status.label(strings.isArabic)),
              style: TextStyle(
                color: AppColors.text,
                fontSize: 17.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 6.r),
            Text(
              strings.caseStatusHint(status),
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 12.5.sp,
                height: 1.5,
              ),
            ),
            if (status.isClosed) ...[
              SizedBox(height: 8.r),
              Text(
                strings.caseStatusClosesPublic,
                style: TextStyle(
                  color: AppColors.warning,
                  fontSize: 12.5.sp,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            SizedBox(height: 14.r),
            AppTextField(
              key: const ValueKey('case-status-reason'),
              tone: AppInputTone.light,
              controller: _reason,
              label: status.needsReason
                  ? strings.caseStatusReason
                  : strings.caseStatusReasonOptional,
              prefixIcon: Icons.edit_note_rounded,
              maxLines: 4,
              minLines: 2,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                final size = (value ?? '').trim().length;
                final tooShort = status.needsReason
                    ? size < CaseStatus.reasonMin
                    : size > 0 && size < CaseStatus.reasonMin;
                return tooShort || size > CaseStatus.reasonMax
                    ? strings.caseStatusReasonInvalid(
                        CaseStatus.reasonMin,
                        CaseStatus.reasonMax,
                      )
                    : null;
              },
            ),
            SizedBox(height: 14.r),
            FilledButton.icon(
              key: const ValueKey('case-status-confirm'),
              style: FilledButton.styleFrom(
                backgroundColor: color,
                padding: EdgeInsets.symmetric(vertical: 12.r),
              ),
              onPressed: _submit,
              icon: Icon(_iconOf(status)),
              label: Text(strings.caseStatusConfirm),
            ),
          ],
        ),
      ),
    );
  }
}
