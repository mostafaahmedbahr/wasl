import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/admin_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/core/widgets/app_selectable_chip.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/features/admin/presentation/view_model/states/admin_list_state.dart';

/// White rounded card for one row of an admin list.
class AdminCard extends StatelessWidget {
  const AdminCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.text.withValues(alpha: 0.04),
            blurRadius: 14.r,
            offset: Offset(0, 6.r),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Small coloured pill for a status or account type.
class AdminBadge extends StatelessWidget {
  const AdminBadge({required this.label, required this.color, super.key});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.r, vertical: 3.r),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10.5.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Status colours used across the admin screens.
abstract final class AdminColors {
  static const Color pending = Color(0xFFB7791F);
  static const Color approved = AppColors.primary;
  static const Color rejected = AppColors.error;
  static const Color neutral = AppColors.muted;
}

/// Horizontally scrolling single-choice filter chips.
class AdminFilterChips<T> extends StatelessWidget {
  const AdminFilterChips({
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    super.key,
  });

  final List<T> options;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final option in options) ...[
            AppSelectableChip(
              tone: AppInputTone.light,
              label: labelOf(option),
              selected: option == selected,
              fontSize: 12,
              onTap: () => onSelected(option),
            ),
            SizedBox(width: 8.r),
          ],
        ],
      ),
    );
  }
}

/// Asks before a destructive admin action; resolves to `true` on confirm.
Future<bool> confirmAdminAction(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(dialogContext.strings.adminCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.error),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Shows an [AdminNotice] as a toast.
void showAdminNotice(BuildContext context, AdminNotice notice) {
  final strings = context.stringsNow;
  final message = switch (notice.kind) {
    AdminNoticeKind.charityApproved => strings.adminCharityApprovedToast(
      notice.subject,
    ),
    AdminNoticeKind.charityRejected => strings.adminCharityRejectedToast(
      notice.subject,
    ),
    AdminNoticeKind.userSuspended => strings.adminUserSuspendedToast(
      notice.subject,
    ),
    AdminNoticeKind.userReactivated => strings.adminUserReactivatedToast(
      notice.subject,
    ),
    AdminNoticeKind.updateFailed => strings.adminError(notice.errorCode),
  };
  if (notice.isError) {
    AppToast.error(context, message: message);
  } else {
    AppToast.show(context, message: message);
  }
}

/// Text style for the secondary lines of a row.
TextStyle adminMetaStyle() =>
    TextStyle(color: AppColors.muted, fontSize: 11.5.sp, height: 1.4);
