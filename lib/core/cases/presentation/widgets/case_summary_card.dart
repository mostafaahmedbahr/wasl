import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/presentation/widgets/case_avatar.dart';
import 'package:wasl/core/cases/presentation/widgets/case_status_badge.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/cases_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/date_formatters.dart';

/// Number of needs marked urgent on [item].
int urgentNeedsOf(HouseholdCase item) =>
    item.needs.where((need) => need.priority == NeedPriority.urgent).length;

/// One case in a list: an initials avatar in the status colour, the head of
/// household with the status, the case code and classification, then place,
/// family size and date. Urgent needs get a red flag. [charityName] adds the
/// owning charity (the app admin sees every charity's cases).
class CaseSummaryCard extends StatelessWidget {
  const CaseSummaryCard({
    required this.householdCase,
    this.charityName,
    this.onTap,
    super.key,
  });

  final HouseholdCase householdCase;
  final String? charityName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;
    final item = householdCase;
    final statusColor = caseStatusColor(item.status);
    final urgent = urgentNeedsOf(item);
    final place = [
      RegistrationCatalog.governorateLabel(item.address.governorate, isArabic),
      RegistrationCatalog.areaLabel(
        item.address.governorate,
        item.address.area,
        isArabic,
      ),
    ].where((part) => part.isNotEmpty).join('، ');
    final radius = BorderRadius.circular(20.r);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: radius,
        border: Border.all(color: AppColors.border.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: AppColors.splashMiddle.withValues(alpha: 0.05),
            blurRadius: 12.r,
            offset: Offset(0, 4.r),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(14.r, 14.r, 14.r, 12.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CaseAvatar(name: item.headFullName, color: statusColor),
                    SizedBox(width: 12.r),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.headFullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.text,
                              fontSize: 14.5.sp,
                              fontWeight: FontWeight.w800,
                              height: 1.3,
                            ),
                          ),
                          SizedBox(height: 6.r),
                          Wrap(
                            spacing: 6.r,
                            runSpacing: 6.r,
                            children: [
                              _Tag(
                                text: item.caseCode,
                                color: AppColors.primary,
                                ltr: true,
                              ),
                              _Tag(
                                text: item.assessment.classification.label(
                                  isArabic,
                                ),
                                color: AppColors.muted,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.r),
                    CaseStatusBadge(status: item.status),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 11.r),
                  child: Divider(
                    height: 1,
                    color: AppColors.border.withValues(alpha: 0.7),
                  ),
                ),
                if (charityName != null) ...[
                  _Meta(icon: Icons.apartment_rounded, text: charityName!),
                  SizedBox(height: 6.r),
                ],
                Row(
                  children: [
                    if (place.isNotEmpty)
                      Expanded(
                        child: _Meta(icon: Icons.place_outlined, text: place),
                      )
                    else
                      const Spacer(),
                    SizedBox(width: 8.r),
                    _Meta(
                      icon: Icons.calendar_today_outlined,
                      text: formatDisplayDate(item.createdAt),
                    ),
                  ],
                ),
                SizedBox(height: 6.r),
                Row(
                  children: [
                    Expanded(
                      child: _Meta(
                        icon: Icons.groups_2_outlined,
                        text: strings.casesFamilySize(item.family.size),
                      ),
                    ),
                    if (urgent > 0)
                      _Tag(
                        text: strings.casesUrgentNeeds(urgent),
                        color: AppColors.error,
                        icon: Icons.priority_high_rounded,
                      ),
                    if (onTap != null) ...[
                      SizedBox(width: 4.r),
                      Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.chevron_left_rounded
                            : Icons.chevron_right_rounded,
                        color: AppColors.muted,
                        size: 20.r,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.text,
    required this.color,
    this.icon,
    this.ltr = false,
  });

  final String text;
  final Color color;
  final IconData? icon;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.r, vertical: 3.r),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12.r, color: color),
            SizedBox(width: 2.r),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: ltr ? TextDirection.ltr : null,
              style: TextStyle(
                color: color,
                fontSize: 10.5.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: ltr ? 0.4 : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14.r, color: AppColors.primary.withValues(alpha: 0.7)),
        SizedBox(width: 5.r),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 11.5.sp,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}
