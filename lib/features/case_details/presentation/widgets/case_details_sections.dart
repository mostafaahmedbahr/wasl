import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/family_member.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/models/need.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/add_case_strings.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/cases_strings.dart';
import 'package:wasl/core/services/phone_dialer.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/core/widgets/info_section.dart';
import 'package:wasl/features/case_details/presentation/widgets/case_documents_grid.dart';

/// Every block of a case, in the order of the add-case steps.
///
/// Only the last four digits of the national ID exist on the document, so
/// nothing here can show the full number.
class CaseDetailsSections extends StatelessWidget {
  const CaseDetailsSections({required this.householdCase, super.key});

  final HouseholdCase householdCase;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;
    final item = householdCase;
    final notProvided = strings.addCaseNotProvided;
    String text(String? value) {
      final trimmed = value?.trim() ?? '';
      return trimmed.isEmpty ? notProvided : trimmed;
    }

    String yesNo(bool value) => value ? strings.addCaseYes : strings.addCaseNo;
    final assessment = item.assessment;
    final family = item.family;

    final sections = <Widget>[
      InfoSection(
        title: strings.addCaseReviewBasics,
        icon: Icons.badge_outlined,
        children: [
          InfoRow(
            label: strings.addCaseFullName,
            value: text(item.headFullName),
          ),
          InfoRow(
            label: strings.addCaseNationalId,
            value: item.nationalIdLast4.isEmpty
                ? notProvided
                : '••••••••••${item.nationalIdLast4}',
          ),
          _PhoneRow(
            label: strings.addCasePrimaryPhone,
            phone: item.primaryPhone,
          ),
          _PhoneRow(
            label: strings.addCaseAlternatePhone,
            phone: item.alternatePhone,
          ),
          InfoRow(
            label: strings.addCaseDateOfBirth,
            value: text(formatDisplayDate(item.dateOfBirth)),
          ),
          InfoRow(
            label: strings.addCaseMaritalStatus,
            value: item.maritalStatus.label(isArabic),
          ),
        ],
      ),
      InfoSection(
        title: strings.addCaseReviewAddress,
        icon: Icons.home_work_outlined,
        children: [
          InfoRow(
            label: strings.addCaseGovernorate,
            value: text(
              RegistrationCatalog.governorateLabel(
                item.address.governorate,
                isArabic,
              ),
            ),
          ),
          InfoRow(
            label: strings.addCaseCity,
            value: text(
              RegistrationCatalog.areaLabel(
                item.address.governorate,
                item.address.area,
                isArabic,
              ),
            ),
          ),
          InfoRow(
            label: strings.addCaseAddressDetails,
            value: text(item.address.details),
          ),
          InfoRow(
            label: strings.addCaseHousingType,
            value: item.address.housingType.label(isArabic),
          ),
          if (item.address.housingType == HousingType.rented)
            InfoRow(
              label: strings.addCaseRentAmount,
              value: _amount(item.address.rentAmount, strings),
            ),
        ],
      ),
      InfoSection(
        title: strings.addCaseReviewFamily,
        icon: Icons.groups_2_outlined,
        children: [
          for (final (label, count) in [
            (strings.addCaseFamilySize, family.size),
            (strings.addCaseWorkingCount, family.workingCount),
            (strings.addCaseChildrenCount, family.childrenCount),
            (strings.addCaseElderlyCount, family.elderlyCount),
            (strings.addCaseDisabledCount, family.disabledCount),
            (strings.addCaseStudentsCount, family.studentsCount),
          ])
            InfoRow(label: label, value: '$count'),
          if (family.members.isEmpty)
            InfoRow(
              label: strings.addCaseMembersSection,
              value: strings.addCaseNoMembers,
            )
          else
            for (final member in family.members)
              InfoRow(
                label: text(member.name),
                value: _memberSummary(member, strings),
              ),
        ],
      ),
      InfoSection(
        title: strings.addCaseReviewAssessment,
        icon: Icons.analytics_outlined,
        children: [
          InfoRow(
            label: strings.addCaseClassification,
            value: assessment.classification.label(isArabic),
          ),
          InfoRow(
            label: strings.addCaseSocialStatusDetails,
            value: text(assessment.socialStatusDetails),
          ),
          InfoRow(
            label: strings.addCaseIncomeSource,
            value: text(assessment.incomeSource),
          ),
          InfoRow(
            label: strings.addCaseMonthlyIncome,
            value: _amount(assessment.monthlyIncome, strings),
          ),
          InfoRow(
            label: strings.addCaseMonthlyExpenses,
            value: _amount(assessment.monthlyExpenses, strings),
          ),
          InfoRow(
            label: strings.caseDetailsBalance,
            value: _amount(assessment.monthlyBalance, strings),
          ),
          InfoRow(
            label: strings.addCaseHasDebts,
            value: yesNo(assessment.hasDebts),
          ),
          if (assessment.hasDebts)
            InfoRow(
              label: strings.addCaseDebtsAmount,
              value: _amount(assessment.debtsAmount, strings),
            ),
          InfoRow(
            label: strings.addCaseHasBreadwinner,
            value: yesNo(assessment.hasBreadwinner),
          ),
          InfoRow(
            label: strings.addCaseHasHealthIssues,
            value: yesNo(assessment.hasHealthIssues),
          ),
          if (assessment.hasHealthIssues)
            InfoRow(
              label: strings.addCaseHealthDetails,
              value: text(assessment.healthDetails),
            ),
          InfoRow(
            label: strings.addCaseResearcherNotes,
            value: text(assessment.notes),
          ),
          InfoRow(
            label: strings.addCaseVisitDate,
            value: text(formatDisplayDate(assessment.visitDate)),
          ),
          InfoRow(
            label: strings.addCaseVisitResult,
            value: text(assessment.visitResult),
          ),
        ],
      ),
      InfoSection(
        title: strings.addCaseReviewNeeds,
        icon: Icons.volunteer_activism_outlined,
        children: [
          if (item.needs.isEmpty)
            InfoRow(
              label: strings.addCaseReviewNeeds,
              value: strings.addCaseNoNeeds,
            )
          else
            for (final need in _byPriority(item.needs)) _NeedRow(need: need),
        ],
      ),
      InfoSection(
        title: strings.caseDetailsPreviousAid,
        icon: Icons.history_edu_outlined,
        children: [
          InfoRow(
            label: strings.addCaseReceivedAidBefore,
            value: yesNo(item.previousAid.received),
          ),
          if (item.previousAid.received) ...[
            InfoRow(
              label: strings.addCaseLastAidDate,
              value: text(formatDisplayDate(item.previousAid.lastDate)),
            ),
            InfoRow(
              label: strings.addCaseLastAidValue,
              value: _amount(item.previousAid.lastValue, strings),
            ),
            InfoRow(
              label: strings.addCaseLastAidDescription,
              value: text(item.previousAid.description),
            ),
          ],
        ],
      ),
      InfoSection(
        title: strings.addCaseReviewDocuments,
        icon: Icons.folder_copy_outlined,
        children: [CaseDocumentsGrid(documents: item.documents)],
      ),
      InfoSection(
        title: strings.caseDetailsHistory,
        icon: Icons.timeline_rounded,
        children: [
          if (item.statusHistory.isEmpty)
            InfoRow(
              label: item.status.label(isArabic),
              value: strings.caseDetailsHistoryEmpty,
            )
          else
            for (final change in item.statusHistory.reversed)
              InfoRow(
                label: formatDisplayDate(change.at),
                value: [
                  strings.caseDetailsStatusChange(
                    change.from?.label(isArabic) ?? '',
                    change.to.label(isArabic),
                  ),
                  if (change.byName.isNotEmpty) change.byName,
                  if ((change.reason ?? '').trim().isNotEmpty)
                    change.reason!.trim(),
                ].join(' · '),
              ),
        ],
      ),
      InfoSection(
        title: strings.addCaseReviewRegistration,
        icon: Icons.assignment_turned_in_outlined,
        children: [
          InfoRow(
            label: strings.caseDetailsAddedBy,
            value: text(item.employeeName),
          ),
          InfoRow(
            label: strings.caseDetailsCreatedAt,
            value: text(formatDisplayDate(item.createdAt)),
          ),
          if (item.updatedAt != null &&
              formatDisplayDate(item.updatedAt) !=
                  formatDisplayDate(item.createdAt))
            InfoRow(
              label: strings.caseDetailsUpdatedAt,
              value: formatDisplayDate(item.updatedAt),
            ),
        ],
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < sections.length; index++) ...[
          if (index > 0) SizedBox(height: 12.r),
          sections[index],
        ],
      ],
    );
  }

  static List<Need> _byPriority(List<Need> needs) =>
      [...needs]..sort((a, b) => a.priority.index.compareTo(b.priority.index));

  static String _amount(double? value, AppStrings strings) {
    if (value == null) return strings.addCaseNotProvided;
    final formatted = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2);
    return '$formatted ${strings.addCaseCurrency}';
  }

  static String _memberSummary(FamilyMember member, AppStrings strings) {
    final isArabic = strings.isArabic;
    return [
      member.relation.label(isArabic),
      if (member.age > 0) strings.caseDetailsYears(member.age),
      if (member.employment != null) member.employment!.label(isArabic),
      if (member.education != null) member.education!.label(isArabic),
      if (member.monthlyIncome != null) _amount(member.monthlyIncome, strings),
    ].join(' · ');
  }
}

/// A need with its priority as a coloured pill.
class _NeedRow extends StatelessWidget {
  const _NeedRow({required this.need});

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
      if (need.description.trim().isNotEmpty) need.description.trim(),
    ].join(' · ');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                  fontSize: 11.5.sp,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.r, vertical: 3.r),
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
    );
  }
}

/// A phone number with call and copy buttons.
class _PhoneRow extends StatelessWidget {
  const _PhoneRow({required this.label, required this.phone});

  final String label;
  final String? phone;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final number = phone?.trim() ?? '';
    if (number.isEmpty) {
      return InfoRow(label: label, value: strings.addCaseNotProvided);
    }

    return Row(
      children: [
        Expanded(
          child: InfoRow(label: label, value: _ltr(number)),
        ),
        IconButton(
          tooltip: strings.caseDetailsCallPhone,
          visualDensity: VisualDensity.compact,
          color: AppColors.primary,
          iconSize: 18.r,
          icon: const Icon(Icons.call_rounded),
          onPressed: () async {
            final opened = await sl<PhoneDialer>().dial(number);
            if (opened || !context.mounted) return;
            AppToast.error(
              context,
              message: context.stringsNow.caseDetailsCallFailed,
            );
          },
        ),
        IconButton(
          tooltip: strings.caseDetailsCopyPhone,
          visualDensity: VisualDensity.compact,
          color: AppColors.primary,
          iconSize: 18.r,
          icon: const Icon(Icons.copy_rounded),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: number));
            if (!context.mounted) return;
            AppToast.show(
              context,
              message: context.stringsNow.caseDetailsPhoneCopied,
            );
          },
        ),
      ],
    );
  }
}

/// Keeps a phone number left-to-right inside Arabic text (LRI … PDI).
String _ltr(String text) =>
    '${String.fromCharCode(0x2066)}$text${String.fromCharCode(0x2069)}';
