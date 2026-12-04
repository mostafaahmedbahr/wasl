import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/family_member.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/models/need.dart';
import 'package:wasl/core/cases/data/models/social_assessment.dart';
import 'package:wasl/core/cases/presentation/widgets/case_status_badge.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/add_case_strings.dart';
import 'package:wasl/core/lang/cases_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/features/case_details/presentation/widgets/case_details_format.dart';

/// Household counts as small tiles, three per row.
class CountGrid extends StatelessWidget {
  const CountGrid({required this.counts, super.key});

  final List<(String, int, IconData)> counts;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = 8.r;
        final width = (constraints.maxWidth - gap * 2) / 3;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (label, value, icon) in counts)
              Container(
                width: width,
                padding: EdgeInsets.symmetric(vertical: 10.r, horizontal: 6.r),
                decoration: BoxDecoration(
                  color: value > 0
                      ? AppColors.primary.withValues(alpha: 0.06)
                      : AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Column(
                  children: [
                    Icon(
                      icon,
                      size: 16.r,
                      color: value > 0 ? AppColors.primary : AppColors.muted,
                    ),
                    SizedBox(height: 4.r),
                    Text(
                      '$value',
                      style: TextStyle(
                        color: value > 0 ? AppColors.text : AppColors.muted,
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    SizedBox(height: 2.r),
                    Text(
                      label,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 10.sp,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// One family member: relation icon, name, and age · work · education.
class MemberTile extends StatelessWidget {
  const MemberTile({required this.member, super.key});

  final FamilyMember member;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;
    final details = [
      member.relation.label(isArabic),
      if (member.age > 0) strings.caseDetailsYears(member.age),
      if (member.employment != null) member.employment!.label(isArabic),
      if (member.education != null) member.education!.label(isArabic),
      if (member.monthlyIncome != null)
        formatCaseAmount(member.monthlyIncome, strings),
    ].join(' · ');

    return Row(
      children: [
        Container(
          width: 34.r,
          height: 34.r,
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.18),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.person_outline_rounded,
            size: 18.r,
            color: AppColors.primary,
          ),
        ),
        SizedBox(width: 10.r),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                member.name.trim().isEmpty
                    ? strings.addCaseNotProvided
                    : member.name.trim(),
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                details,
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 11.sp,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Income, expenses and the monthly balance (red when negative), with a bar
/// showing how much of the income the expenses use.
class FinanceSummary extends StatelessWidget {
  const FinanceSummary({required this.assessment, super.key});

  final SocialAssessment assessment;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final income = assessment.monthlyIncome;
    final expenses = assessment.monthlyExpenses;
    final balance = assessment.monthlyBalance;
    final ratio = income <= 0 ? 1.0 : (expenses / income).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _Money(
              label: strings.caseDetailsIncomeShort,
              value: formatCaseAmount(income, strings),
              color: AppColors.primary,
            ),
            SizedBox(width: 8.r),
            _Money(
              label: strings.caseDetailsExpensesShort,
              value: formatCaseAmount(expenses, strings),
              color: AppColors.warning,
            ),
            SizedBox(width: 8.r),
            _Money(
              label: strings.caseDetailsBalance,
              value: formatCaseAmount(balance, strings),
              color: balance < 0 ? AppColors.error : AppColors.primary,
              emphasized: true,
            ),
          ],
        ),
        SizedBox(height: 10.r),
        ClipRRect(
          borderRadius: BorderRadius.circular(6.r),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6.r,
            backgroundColor: AppColors.primary.withValues(alpha: 0.12),
            color: balance < 0 ? AppColors.error : AppColors.warning,
          ),
        ),
      ],
    );
  }
}

class _Money extends StatelessWidget {
  const _Money({
    required this.label,
    required this.value,
    required this.color,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.r, horizontal: 8.r),
        decoration: BoxDecoration(
          color: color.withValues(alpha: emphasized ? 0.1 : 0.05),
          borderRadius: BorderRadius.circular(14.r),
          border: emphasized
              ? Border.all(color: color.withValues(alpha: 0.3))
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.muted, fontSize: 10.sp),
            ),
            SizedBox(height: 4.r),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A need on a card tinted by its priority.
class NeedCard extends StatelessWidget {
  const NeedCard({required this.need, super.key});

  final Need need;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;
    final color = switch (need.priority) {
      NeedPriority.urgent => AppColors.error,
      NeedPriority.medium => AppColors.warning,
      NeedPriority.normal => AppColors.primary,
    };
    final quantity = need.quantity == need.quantity.roundToDouble()
        ? need.quantity.toStringAsFixed(0)
        : need.quantity.toString();
    final details = [
      '$quantity ${need.unit.label(isArabic)}',
      if (need.estimatedCost != null)
        formatCaseAmount(need.estimatedCost, strings),
      if (need.description.trim().isNotEmpty) need.description.trim(),
    ].join(' · ');
    final icon = switch (need.type) {
      NeedType.financial => Icons.payments_outlined,
      NeedType.food => Icons.lunch_dining_outlined,
      NeedType.medical => Icons.medical_services_outlined,
      NeedType.education => Icons.school_outlined,
      NeedType.housing => Icons.home_outlined,
      NeedType.appliances => Icons.kitchen_outlined,
      NeedType.clothing => Icons.checkroom_outlined,
      NeedType.emergency => Icons.emergency_outlined,
      NeedType.other => Icons.category_outlined,
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: ColoredBox(
        color: color.withValues(alpha: 0.05),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4.r, color: color),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(10.r),
                  child: Row(
                    children: [
                      Icon(icon, color: color, size: 20.r),
                      SizedBox(width: 10.r),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              need.type.label(isArabic),
                              style: TextStyle(
                                color: AppColors.text,
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              details,
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 11.sp,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.r,
                          vertical: 3.r,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          need.priority.label(isArabic),
                          style: TextStyle(
                            color: color,
                            fontSize: 10.5.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Vertical timeline: the registration, then every recorded status change
/// (newest last).
class StatusTimeline extends StatelessWidget {
  const StatusTimeline({required this.householdCase, super.key});

  final HouseholdCase householdCase;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;
    final item = householdCase;
    final entries = <(String, String, String, Color)>[
      (
        strings.caseDetailsCreated,
        [
          if (item.employeeName.trim().isNotEmpty)
            '${strings.caseDetailsAddedBy}: ${item.employeeName.trim()}',
        ].join(),
        formatDisplayDate(item.createdAt),
        AppColors.primary,
      ),
      for (final change in item.statusHistory)
        (
          strings.caseDetailsStatusChange(
            change.from?.label(isArabic) ?? '',
            change.to.label(isArabic),
          ),
          [
            if (change.byName.isNotEmpty) change.byName,
            if ((change.reason ?? '').trim().isNotEmpty) change.reason!.trim(),
          ].join(' · '),
          formatDisplayDate(change.at),
          caseStatusColor(change.to),
        ),
    ];

    return Column(
      children: [
        for (var i = 0; i < entries.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 20.r,
                  child: Column(
                    children: [
                      SizedBox(height: 3.r),
                      Container(
                        width: 12.r,
                        height: 12.r,
                        decoration: BoxDecoration(
                          color: entries[i].$4,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: entries[i].$4.withValues(alpha: 0.25),
                            width: 3,
                            strokeAlign: BorderSide.strokeAlignOutside,
                          ),
                        ),
                      ),
                      if (i < entries.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: EdgeInsets.symmetric(vertical: 3.r),
                            color: AppColors.border,
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(width: 10.r),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i < entries.length - 1 ? 14.r : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                entries[i].$1,
                                style: TextStyle(
                                  color: AppColors.text,
                                  fontSize: 12.5.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              entries[i].$3,
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 10.5.sp,
                              ),
                            ),
                          ],
                        ),
                        if (entries[i].$2.isNotEmpty)
                          Text(
                            entries[i].$2,
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 11.sp,
                              height: 1.4,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
