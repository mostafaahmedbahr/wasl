import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/presentation/widgets/case_status_badge.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/cases_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/core/widgets/app_card.dart';

/// One case in a list: code, head of household, status, place, family size,
/// classification and the date it was added. [charityName] adds the owning
/// charity (the app admin sees every charity's cases).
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
    final item = householdCase;
    final place = [
      RegistrationCatalog.governorateLabel(
        item.address.governorate,
        strings.isArabic,
      ),
      RegistrationCatalog.areaLabel(
        item.address.governorate,
        item.address.area,
        strings.isArabic,
      ),
    ].where((part) => part.isNotEmpty).join(' · ');

    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.caseCode,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
                SizedBox(height: 2.r),
                Text(
                  item.headFullName,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4.r),
                if (charityName != null)
                  _Meta(icon: Icons.apartment_rounded, text: charityName!),
                if (place.isNotEmpty)
                  _Meta(icon: Icons.place_outlined, text: place),
                _Meta(
                  icon: Icons.groups_2_outlined,
                  text: [
                    strings.casesFamilySize(item.family.size),
                    item.assessment.classification.label(strings.isArabic),
                  ].join(' · '),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.r),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CaseStatusBadge(status: item.status),
              SizedBox(height: 6.r),
              Text(
                formatDisplayDate(item.createdAt),
                style: appMetaTextStyle(),
              ),
              if (onTap != null) ...[
                SizedBox(height: 6.r),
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
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 2.r),
      child: Row(
        children: [
          Icon(icon, size: 14.r, color: AppColors.muted),
          SizedBox(width: 4.r),
          Expanded(child: Text(text, style: appMetaTextStyle())),
        ],
      ),
    );
  }
}
