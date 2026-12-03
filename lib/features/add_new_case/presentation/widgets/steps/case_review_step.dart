import 'package:flutter/material.dart';

import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/add_new_case/data/case_validators.dart';
import 'package:wasl/features/add_new_case/data/models/case_enums.dart';
import 'package:wasl/features/add_new_case/presentation/add_case_strings.dart';
import 'package:wasl/features/add_new_case/presentation/models/add_case_form_data.dart';
import 'package:wasl/features/add_new_case/presentation/states/add_case_state.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_form_card.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_image_field.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_review_section.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_text_field.dart';

/// Stage 6: document attachments, employee data and final review.
class CaseReviewStep extends StatelessWidget {
  const CaseReviewStep({
    required this.form,
    required this.onFormChanged,
    required this.onEditStep,
    required this.onPickImage,
    required this.onRemoveImage,
    super.key,
  });

  final AddCaseFormData form;
  final VoidCallback onFormChanged;
  final ValueChanged<CaseFormStep> onEditStep;
  final ValueChanged<CaseImageSlot> onPickImage;
  final ValueChanged<CaseImageSlot> onRemoveImage;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;
    final screen = context.screen;
    final governorate = RegistrationCatalog.governorateLabel(
      form.governorate,
      isArabic,
    );
    final city = RegistrationCatalog.areaLabel(
      form.governorate,
      form.city,
      isArabic,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CaseFormCard(
          title: strings.addCaseDocumentsSection,
          subtitle: strings.addCaseReviewSubtitle,
          icon: Icons.folder_copy_outlined,
          children: [
            CaseResponsiveRow(
              first: CaseImageFormField(
                label: strings.addCaseIdFront,
                hint: strings.addCaseImageHint,
                file: form.idCardFront,
                required: true,
                onPick: () => onPickImage(CaseImageSlot.idFront),
                onRemove: () => onRemoveImage(CaseImageSlot.idFront),
                validator: (value) =>
                    value == null ? strings.addCaseImageRequired : null,
              ),
              second: CaseImageFormField(
                label: strings.addCaseIdBack,
                hint: strings.addCaseImageHint,
                file: form.idCardBack,
                required: true,
                onPick: () => onPickImage(CaseImageSlot.idBack),
                onRemove: () => onRemoveImage(CaseImageSlot.idBack),
                validator: (value) =>
                    value == null ? strings.addCaseImageRequired : null,
              ),
            ),
            CaseResponsiveRow(
              first: CaseImageFormField(
                label:
                    '${strings.addCasePersonalPhoto} (${strings.addCaseOptional})',
                hint: strings.addCaseImageHint,
                file: form.personalPhoto,
                onPick: () => onPickImage(CaseImageSlot.personalPhoto),
                onRemove: () => onRemoveImage(CaseImageSlot.personalPhoto),
              ),
              second: CaseImageFormField(
                label:
                    '${strings.addCaseMedicalDocument} (${strings.addCaseOptional})',
                hint: strings.addCaseImageHint,
                file: form.medicalDocument,
                onPick: () => onPickImage(CaseImageSlot.medicalDocument),
                onRemove: () => onRemoveImage(CaseImageSlot.medicalDocument),
              ),
            ),
            CaseImageFormField(
              label:
                  '${strings.addCaseSocialResearch} (${strings.addCaseOptional})',
              hint: strings.addCaseImageHint,
              file: form.socialResearch,
              aspectRatio: 2.1,
              onPick: () => onPickImage(CaseImageSlot.socialResearch),
              onRemove: () => onRemoveImage(CaseImageSlot.socialResearch),
            ),
          ],
        ),
        SizedBox(height: screen.scale(12)),
        CaseReviewSection(
          title: strings.addCaseReviewBasics,
          icon: Icons.badge_outlined,
          onEdit: () => onEditStep(CaseFormStep.basics),
          children: [
            CaseReviewRow(
              label: strings.addCaseFullName,
              value: _value(form.fullName.text, strings.addCaseNotProvided),
            ),
            CaseReviewRow(
              label: strings.addCaseNationalId,
              value: _value(
                maskedNationalId(form.nationalId.text),
                strings.addCaseNotProvided,
              ),
            ),
            CaseReviewRow(
              label: strings.addCasePrimaryPhone,
              value: _value(
                form.primaryPhone.text,
                strings.addCaseNotProvided,
              ),
            ),
            CaseReviewRow(
              label: strings.addCaseAlternatePhone,
              value: _value(
                form.alternatePhone.text,
                strings.addCaseNotProvided,
              ),
            ),
            CaseReviewRow(
              label: strings.addCaseDateOfBirth,
              value: _value(
                formatDisplayDate(form.dateOfBirth),
                strings.addCaseNotProvided,
              ),
            ),
            CaseReviewRow(
              label: strings.addCaseMaritalStatus,
              value:
                  form.maritalStatus?.label(isArabic) ??
                  strings.addCaseNotProvided,
            ),
          ],
        ),
        SizedBox(height: screen.scale(12)),
        CaseReviewSection(
          title: strings.addCaseReviewAddress,
          icon: Icons.home_work_outlined,
          onEdit: () => onEditStep(CaseFormStep.address),
          children: [
            CaseReviewRow(
              label: strings.addCaseGovernorate,
              value: _value(governorate, strings.addCaseNotProvided),
            ),
            CaseReviewRow(
              label: strings.addCaseCity,
              value: _value(city, strings.addCaseNotProvided),
            ),
            CaseReviewRow(
              label: strings.addCaseAddressDetails,
              value: _value(
                form.addressDetails.text,
                strings.addCaseNotProvided,
              ),
            ),
            CaseReviewRow(
              label: strings.addCaseHousingType,
              value:
                  form.housingType?.label(isArabic) ??
                  strings.addCaseNotProvided,
            ),
            if (form.housingType == HousingType.rented)
              CaseReviewRow(
                label: strings.addCaseRentAmount,
                value: _amount(form.rentAmount.text, strings),
              ),
          ],
        ),
        SizedBox(height: screen.scale(12)),
        CaseReviewSection(
          title: strings.addCaseReviewFamily,
          icon: Icons.groups_2_outlined,
          onEdit: () => onEditStep(CaseFormStep.family),
          children: [
            CaseReviewRow(
              label: strings.addCaseFamilySize,
              value: _value(form.familySize.text, strings.addCaseNotProvided),
            ),
            CaseReviewRow(
              label: strings.addCaseWorkingCount,
              value: _value(
                form.workingCount.text,
                strings.addCaseNotProvided,
              ),
            ),
            CaseReviewRow(
              label: strings.addCaseChildrenCount,
              value: _value(
                form.childrenCount.text,
                strings.addCaseNotProvided,
              ),
            ),
            CaseReviewRow(
              label: strings.addCaseElderlyCount,
              value: _value(
                form.elderlyCount.text,
                strings.addCaseNotProvided,
              ),
            ),
            CaseReviewRow(
              label: strings.addCaseDisabledCount,
              value: _value(
                form.disabledCount.text,
                strings.addCaseNotProvided,
              ),
            ),
            CaseReviewRow(
              label: strings.addCaseStudentsCount,
              value: _value(
                form.studentsCount.text,
                strings.addCaseNotProvided,
              ),
            ),
            if (form.members.isEmpty)
              CaseReviewRow(
                label: strings.addCaseMembersSection,
                value: strings.addCaseNoMembers,
              )
            else
              for (var index = 0; index < form.members.length; index++)
                CaseReviewRow(
                  label: '${strings.addCaseMemberNumber} ${index + 1}',
                  value: _memberSummary(form.members[index], strings),
                ),
          ],
        ),
        SizedBox(height: screen.scale(12)),
        CaseReviewSection(
          title: strings.addCaseReviewAssessment,
          icon: Icons.analytics_outlined,
          onEdit: () => onEditStep(CaseFormStep.assessment),
          children: [
            CaseReviewRow(
              label: strings.addCaseClassification,
              value:
                  form.classification?.label(isArabic) ??
                  strings.addCaseNotProvided,
            ),
            CaseReviewRow(
              label: strings.addCaseSocialStatusDetails,
              value: _value(
                form.socialStatusDetails.text,
                strings.addCaseNotProvided,
              ),
            ),
            CaseReviewRow(
              label: strings.addCaseIncomeSource,
              value: _value(
                form.incomeSource.text,
                strings.addCaseNotProvided,
              ),
            ),
            CaseReviewRow(
              label: strings.addCaseMonthlyIncome,
              value: _amount(form.monthlyIncome.text, strings),
            ),
            CaseReviewRow(
              label: strings.addCaseMonthlyExpenses,
              value: _amount(form.monthlyExpenses.text, strings),
            ),
            CaseReviewRow(
              label: strings.addCaseHasDebts,
              value: form.hasDebts ? strings.addCaseYes : strings.addCaseNo,
            ),
            if (form.hasDebts)
              CaseReviewRow(
                label: strings.addCaseDebtsAmount,
                value: _amount(form.debtsAmount.text, strings),
              ),
            CaseReviewRow(
              label: strings.addCaseHasBreadwinner,
              value: form.hasBreadwinner
                  ? strings.addCaseYes
                  : strings.addCaseNo,
            ),
            CaseReviewRow(
              label: strings.addCaseHasHealthIssues,
              value: form.hasHealthIssues
                  ? strings.addCaseYes
                  : strings.addCaseNo,
            ),
            if (form.hasHealthIssues)
              CaseReviewRow(
                label: strings.addCaseHealthDetails,
                value: _value(
                  form.healthDetails.text,
                  strings.addCaseNotProvided,
                ),
              ),
            CaseReviewRow(
              label: strings.addCaseResearcherNotes,
              value: _value(
                form.researcherNotes.text,
                strings.addCaseNotProvided,
              ),
            ),
            CaseReviewRow(
              label: strings.addCaseVisitDate,
              value: _value(
                formatDisplayDate(form.visitDate),
                strings.addCaseNotProvided,
              ),
            ),
            CaseReviewRow(
              label: strings.addCaseVisitResult,
              value: _value(
                form.visitResult.text,
                strings.addCaseNotProvided,
              ),
            ),
          ],
        ),
        SizedBox(height: screen.scale(12)),
        CaseReviewSection(
          title: strings.addCaseReviewNeeds,
          icon: Icons.volunteer_activism_outlined,
          onEdit: () => onEditStep(CaseFormStep.needs),
          children: [
            if (form.needs.isEmpty)
              CaseReviewRow(
                label: strings.addCaseReviewNeeds,
                value: strings.addCaseNoNeeds,
              )
            else
              for (var index = 0; index < form.needs.length; index++)
                CaseReviewRow(
                  label: '${strings.addCaseNeedNumber} ${index + 1}',
                  value: _needSummary(form.needs[index], strings),
                ),
            CaseReviewRow(
              label: strings.addCaseReceivedAidBefore,
              value: form.receivedAidBefore
                  ? strings.addCaseYes
                  : strings.addCaseNo,
            ),
            if (form.receivedAidBefore) ...[
              CaseReviewRow(
                label: strings.addCaseLastAidDate,
                value: _value(
                  formatDisplayDate(form.lastAidDate),
                  strings.addCaseNotProvided,
                ),
              ),
              CaseReviewRow(
                label: strings.addCaseLastAidValue,
                value: _amount(form.lastAidValue.text, strings),
              ),
              CaseReviewRow(
                label: strings.addCaseLastAidDescription,
                value: _value(
                  form.lastAidDescription.text,
                  strings.addCaseNotProvided,
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: screen.scale(12)),
        CaseReviewSection(
          title: strings.addCaseReviewRegistration,
          icon: Icons.assignment_turned_in_outlined,
          children: [
            CaseTextField(
              controller: form.employeeName,
              label: strings.addCaseEmployeeName,
              prefixIcon: Icons.person_pin_outlined,
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if ((value ?? '').trim().isEmpty) {
                  return strings.addCaseEmployeeRequired;
                }
                return null;
              },
            ),
            CaseReviewRow(
              label: strings.addCaseRegistrationDate,
              value: formatDisplayDate(DateTime.now()),
            ),
            CaseReviewRow(
              label: strings.addCaseSuccessStatusLabel,
              value: CaseStatus.newCase.label(isArabic),
            ),
            CaseReviewRow(
              label: strings.addCaseSuccessCodeLabel,
              value: strings.addCaseAutoCodeHint,
            ),
          ],
        ),
        SizedBox(height: screen.scale(12)),
        _ReviewConfirmation(form: form),
      ],
    );
  }

  String _value(String? value, String fallback) {
    final text = value?.trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  String _amount(String? value, AppStrings strings) {
    final amount = parseAmount(value);
    if (amount == null) return strings.addCaseNotProvided;
    final formatted = amount == amount.roundToDouble()
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);
    return '$formatted ${strings.addCaseCurrency}';
  }

  String _memberSummary(FamilyMemberInput member, AppStrings strings) {
    final parts = <String>[
      member.relation?.label(strings.isArabic) ?? '',
      if ((member.age.text).trim().isNotEmpty) '${member.age.text} سنة',
      if (member.employment != null)
        member.employment!.label(strings.isArabic),
      if (member.education != null)
        member.education!.label(strings.isArabic),
    ].where((part) => part.isNotEmpty).toList(growable: false);
    return parts.isEmpty ? strings.addCaseNotProvided : parts.join(' · ');
  }

  String _needSummary(NeedInput need, AppStrings strings) {
    final type = RegistrationCatalog.aidTypeLabel(need.typeId, strings.isArabic);
    final quantity = need.quantity.text.trim();
    final unit = need.unit?.label(strings.isArabic) ?? '';
    final priority = need.priority?.label(strings.isArabic) ?? '';
    return [
      if (type.isNotEmpty) type,
      if (quantity.isNotEmpty) '$quantity $unit'.trim(),
      if (priority.isNotEmpty) priority,
      if (need.description.text.trim().isNotEmpty) need.description.text.trim(),
    ].join(' · ');
  }
}

class _ReviewConfirmation extends StatelessWidget {
  const _ReviewConfirmation({required this.form});

  final AddCaseFormData form;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final screen = context.screen;

    return FormField<bool>(
      initialValue: form.reviewConfirmed,
      validator: (value) =>
          value == true ? null : strings.addCaseReviewConfirmError,
      builder: (field) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(screen.scale(16)),
            border: Border.all(
              color: field.hasError
                  ? AppColors.error
                  : Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          // Wrap CheckboxListTile in Material to fix ink splash visibility
          child: Material(
            color: Colors.transparent,
            child: CheckboxListTile.adaptive(
            value: field.value ?? false,
            onChanged: (value) {
              final checked = value ?? false;
              form.reviewConfirmed = checked;
              field.didChange(checked);
            },
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: AppColors.primary,
            contentPadding: EdgeInsets.symmetric(
              horizontal: screen.scale(10),
              vertical: screen.scale(2),
            ),
            title: Text(
              strings.addCaseReviewConfirm,
              style: TextStyle(
                color: AppColors.text,
                fontSize: screen.sp(12),
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: field.hasError
                ? Padding(
                    padding: EdgeInsets.only(top: screen.scale(4)),
                    child: Text(
                      field.errorText ?? '',
                      style: TextStyle(
                        color: AppColors.error,
                        fontSize: screen.sp(11),
                      ),
                    ),
                  )
                : null,
          ),
          ));
      },
    );
  }
}
