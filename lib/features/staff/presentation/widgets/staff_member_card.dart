import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/org_membership.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/staff_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_card.dart';

/// One staff member: name, email, role, and the charity's actions on them.
class StaffMemberCard extends StatelessWidget {
  const StaffMemberCard({
    required this.member,
    required this.busy,
    required this.onChangeRole,
    required this.onToggleActive,
    super.key,
  });

  final OrgMembership member;
  final bool busy;
  final VoidCallback onChangeRole;
  final VoidCallback onToggleActive;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final active = member.isActive;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20.r,
                backgroundColor: (active ? AppColors.primary : AppColors.muted)
                    .withValues(alpha: 0.14),
                child: Icon(
                  Icons.badge_outlined,
                  color: active ? AppColors.primary : AppColors.muted,
                ),
              ),
              SizedBox(width: 12.r),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.displayName,
                      style: TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5.sp,
                      ),
                    ),
                    Text(
                      member.email,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(color: AppColors.muted, fontSize: 12.sp),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.r, vertical: 4.r),
                decoration: BoxDecoration(
                  color: (active ? AppColors.secondary : AppColors.error)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  active
                      ? member.role.label(strings.isArabic)
                      : strings.staffInactive,
                  style: TextStyle(
                    color: active ? AppColors.primary : AppColors.error,
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5.sp,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.r),
          Row(
            children: [
              if (active) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    key: ValueKey('staff-role-${member.uid}'),
                    onPressed: busy ? null : onChangeRole,
                    icon: const Icon(Icons.tune_rounded),
                    label: Text(strings.staffChangeRole),
                  ),
                ),
                SizedBox(width: 10.r),
              ],
              Expanded(
                child: OutlinedButton.icon(
                  key: ValueKey('staff-toggle-${member.uid}'),
                  onPressed: busy ? null : onToggleActive,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: active
                        ? AppColors.error
                        : AppColors.primary,
                  ),
                  icon: busy
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          active
                              ? Icons.block_rounded
                              : Icons.check_circle_outline_rounded,
                        ),
                  label: Text(
                    active ? strings.staffDeactivate : strings.staffActivate,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
