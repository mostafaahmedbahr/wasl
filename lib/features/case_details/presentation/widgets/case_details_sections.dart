import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/add_case_strings.dart';
import 'package:wasl/core/lang/cases_strings.dart';
import 'package:wasl/core/services/phone_dialer.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/core/widgets/info_section.dart';
import 'package:wasl/features/case_details/presentation/widgets/case_details_format.dart';
import 'package:wasl/features/case_details/presentation/widgets/case_details_parts.dart';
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
    final needs = [...item.needs]
      ..sort((a, b) => a.priority.index.compareTo(b.priority.index));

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
              value: formatCaseAmount(item.address.rentAmount, strings),
            ),
        ],
      ),
      InfoSection(
        title: strings.addCaseReviewFamily,
        icon: Icons.groups_2_outlined,
        children: [
          CountGrid(
            counts: [
              (strings.addCaseFamilySize, family.size, Icons.groups_2_rounded),
              (
                strings.addCaseWorkingCount,
                family.workingCount,
                Icons.work_outline_rounded,
              ),
              (
                strings.addCaseChildrenCount,
                family.childrenCount,
                Icons.child_care_rounded,
              ),
              (
                strings.addCaseElderlyCount,
                family.elderlyCount,
                Icons.elderly_rounded,
              ),
              (
                strings.addCaseDisabledCount,
                family.disabledCount,
                Icons.accessible_rounded,
              ),
              (
                strings.addCaseStudentsCount,
                family.studentsCount,
                Icons.school_outlined,
              ),
            ],
          ),
          if (family.members.isEmpty)
            InfoRow(
              label: strings.addCaseMembersSection,
              value: strings.addCaseNoMembers,
            )
          else
            for (final member in family.members) MemberTile(member: member),
        ],
      ),
      InfoSection(
        title: strings.caseDetailsFinance,
        icon: Icons.account_balance_wallet_outlined,
        children: [
          FinanceSummary(assessment: assessment),
          InfoRow(
            label: strings.addCaseClassification,
            value: assessment.classification.label(isArabic),
          ),
          InfoRow(
            label: strings.addCaseIncomeSource,
            value: text(assessment.incomeSource),
          ),
          InfoRow(
            label: strings.addCaseHasDebts,
            value: assessment.hasDebts
                ? '${strings.addCaseYes} · '
                      '${formatCaseAmount(assessment.debtsAmount, strings)}'
                : strings.addCaseNo,
          ),
          InfoRow(
            label: strings.addCaseHasBreadwinner,
            value: yesNo(assessment.hasBreadwinner),
          ),
        ],
      ),
      InfoSection(
        title: strings.addCaseReviewAssessment,
        icon: Icons.analytics_outlined,
        children: [
          InfoRow(
            label: strings.addCaseSocialStatusDetails,
            value: text(assessment.socialStatusDetails),
          ),
          InfoRow(
            label: strings.addCaseHasHealthIssues,
            value: assessment.hasHealthIssues
                ? text(assessment.healthDetails)
                : strings.addCaseNo,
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
          if (needs.isEmpty)
            InfoRow(
              label: strings.addCaseReviewNeeds,
              value: strings.addCaseNoNeeds,
            )
          else
            for (final need in needs) NeedCard(need: need),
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
              value: formatCaseAmount(item.previousAid.lastValue, strings),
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
        children: [StatusTimeline(householdCase: item)],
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
        _RoundAction(
          tooltip: strings.caseDetailsCallPhone,
          icon: Icons.call_rounded,
          onPressed: () async {
            final opened = await sl<PhoneDialer>().dial(number);
            if (opened || !context.mounted) return;
            AppToast.error(
              context,
              message: context.stringsNow.caseDetailsCallFailed,
            );
          },
        ),
        SizedBox(width: 6.r),
        _RoundAction(
          tooltip: strings.caseDetailsCopyPhone,
          icon: Icons.copy_rounded,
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

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.primary.withValues(alpha: 0.08),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Padding(
            padding: EdgeInsets.all(8.r),
            child: Icon(icon, size: 16.r, color: AppColors.primary),
          ),
        ),
      ),
    );
  }
}

/// Keeps a phone number left-to-right inside Arabic text (LRI … PDI).
String _ltr(String text) =>
    '${String.fromCharCode(0x2066)}$text${String.fromCharCode(0x2069)}';
