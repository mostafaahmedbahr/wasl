import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/app_role.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/staff_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// The six roles of docs 03 §2.1 with what each may do; [selected] is
/// ticked. Used by the add form and the "change role" sheet.
class StaffRoleList extends StatelessWidget {
  const StaffRoleList({
    required this.selected,
    required this.onSelected,
    this.enabled = true,
    super.key,
  });

  final OrgRole selected;
  final ValueChanged<OrgRole> onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final role in OrgRole.values)
          RadioListTile<OrgRole>(
            key: ValueKey('staff-role-${role.backendValue}'),
            contentPadding: EdgeInsets.zero,
            value: role,
            groupValue: selected,
            onChanged: enabled
                ? (value) => value == null ? null : onSelected(value)
                : null,
            title: Text(
              role.label(strings.isArabic),
              style: TextStyle(
                color: AppColors.text,
                fontWeight: FontWeight.w700,
                fontSize: 14.sp,
              ),
            ),
            subtitle: Text(
              strings.roleHint(role),
              style: TextStyle(color: AppColors.muted, fontSize: 12.sp),
            ),
          ),
      ],
    );
  }
}

/// Bottom sheet to pick a new role; null when dismissed.
Future<OrgRole?> askStaffRole(BuildContext context, OrgRole current) {
  return showModalBottomSheet<OrgRole>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.r, 0, 16.r, 16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              sheetContext.strings.staffChangeRole,
              style: TextStyle(
                color: AppColors.text,
                fontWeight: FontWeight.w800,
                fontSize: 16.sp,
              ),
            ),
            SizedBox(height: 8.r),
            StaffRoleList(
              selected: current,
              onSelected: (role) => Navigator.of(sheetContext).pop(role),
            ),
          ],
        ),
      ),
    ),
  );
}
