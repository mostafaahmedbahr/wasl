import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/core/widgets/inputs/app_dropdown_field.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/validators/input_validators.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/lang/add_case_strings.dart';
import 'package:wasl/features/add_new_case/presentation/view_model/states/add_case_form_data.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_form_card.dart';

/// Stage 3: household counts and optional member details.
class CaseFamilyStep extends StatelessWidget {
  const CaseFamilyStep({
    required this.form,
    required this.onFormChanged,
    super.key,
  });

  final AddCaseFormData form;
  final VoidCallback onFormChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;

    return CaseFormCard(
      title: strings.addCaseFamilyTitle,
      subtitle: strings.addCaseFamilySubtitle,
      icon: Icons.groups_2_outlined,
      children: [
        CaseResponsiveRow(
          first: _countField(
            context,
            controller: form.familySize,
            label: strings.addCaseFamilySize,
            icon: Icons.people_alt_outlined,
            validator: (value) {
              final count = parseCount(value);
              if (count == null) return strings.addCaseCountRequired;
              if (count < 1) return strings.addCaseFamilySizeMin;
              return null;
            },
          ),
          second: _countField(
            context,
            controller: form.workingCount,
            label: strings.addCaseWorkingCount,
            icon: Icons.work_outline_rounded,
          ),
        ),
        CaseResponsiveRow(
          first: _countField(
            context,
            controller: form.childrenCount,
            label: strings.addCaseChildrenCount,
            icon: Icons.child_care_rounded,
          ),
          second: _countField(
            context,
            controller: form.elderlyCount,
            label: strings.addCaseElderlyCount,
            icon: Icons.elderly_rounded,
          ),
        ),
        CaseResponsiveRow(
          first: _countField(
            context,
            controller: form.disabledCount,
            label: strings.addCaseDisabledCount,
            icon: Icons.accessible_rounded,
          ),
          second: _countField(
            context,
            controller: form.studentsCount,
            label: strings.addCaseStudentsCount,
            icon: Icons.school_outlined,
          ),
        ),
        CaseSubsectionTitle(
          strings.addCaseMembersSection,
          trailing: TextButton.icon(
            onPressed: () {
              form.addMember();
              onFormChanged();
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.symmetric(horizontal: 6.r),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: Icon(Icons.person_add_alt_1_rounded, size: 15.r),
            label: Text(
              strings.addCaseAddMember,
              style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        if (form.members.isEmpty)
          Text(
            isArabic
                ? 'يمكنك ترك بيانات الأفراد فارغة، أو إضافة كل فرد باسمه وصلة قرابته.'
                : 'You can leave member details empty or add each member with their relation.',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 11.5.sp,
              height: 1.5,
            ),
          )
        else
          for (var index = 0; index < form.members.length; index++)
            _MemberCard(
              key: ObjectKey(form.members[index]),
              index: index,
              member: form.members[index],
              onChanged: onFormChanged,
              onRemove: () {
                form.removeMember(index);
                onFormChanged();
              },
            ),
      ],
    );
  }

  Widget _countField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required IconData icon,
    FormFieldValidator<String>? validator,
  }) {
    final strings = context.strings;
    return AppTextField(
      tone: AppInputTone.light,
      controller: controller,
      label: label,
      prefixIcon: icon,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      ltr: true,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator:
          validator ??
          (value) {
            final count = parseCount(value);
            if (count == null) return strings.addCaseCountRequired;
            if (count < 0) return strings.addCaseCountInvalid;
            final familySize = parseCount(form.familySize.text);
            if (familySize != null && count > familySize) {
              return strings.addCaseCountExceedsFamily;
            }
            return null;
          },
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.index,
    required this.member,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final int index;
  final FamilyMemberInput member;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;

    // The Material paints the card so ink from any tile inside stays visible.
    return Padding(
      padding: EdgeInsets.only(top: 10.r),
      child: Material(
        color: AppColors.surfaceMuted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
          side: const BorderSide(color: AppColors.border),
        ),
        child: Padding(
          padding: EdgeInsets.all(12.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 24.r,
                    height: 24.r,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.r),
                  Expanded(
                    child: Text(
                      '${strings.addCaseMemberNumber} ${index + 1}',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onRemove,
                    tooltip: strings.addCaseRemove,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 18.r,
                      color: AppColors.error,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.r),
              AppTextField(
                tone: AppInputTone.light,
                controller: member.name,
                label: strings.addCaseMemberName,
                prefixIcon: Icons.person_outline_rounded,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return strings.addCaseMemberNameRequired;
                  }
                  return null;
                },
              ),
              SizedBox(height: 10.r),
              CaseResponsiveRow(
                first: AppDropdownField<MemberRelation>(
                  tone: AppInputTone.light,
                  syncWithValue: true,
                  label: strings.addCaseRelation,
                  initialValue: member.relation,
                  prefixIcon: Icons.family_restroom_rounded,
                  hint: strings.addCaseRelation,
                  items: [
                    for (final relation in MemberRelation.values)
                      DropdownMenuItem(
                        value: relation,
                        child: Text(relation.label(isArabic)),
                      ),
                  ],
                  onChanged: (value) {
                    member.relation = value;
                    onChanged();
                  },
                  validator: (value) =>
                      value == null ? strings.addCaseRelationRequired : null,
                ),
                second: AppTextField(
                  tone: AppInputTone.light,
                  controller: member.age,
                  label: strings.addCaseAge,
                  prefixIcon: Icons.cake_outlined,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  ltr: true,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    final age = parseCount(value);
                    if (age == null) return strings.addCaseAgeRequired;
                    if (age < 0 || age > 120) return strings.addCaseAgeInvalid;
                    return null;
                  },
                ),
              ),
              SizedBox(height: 10.r),
              CaseResponsiveRow(
                first: AppDropdownField<EducationStatus>(
                  tone: AppInputTone.light,
                  syncWithValue: true,
                  label: strings.addCaseEducation,
                  initialValue: member.education,
                  prefixIcon: Icons.school_outlined,
                  hint: strings.addCaseOptional,
                  items: [
                    for (final education in EducationStatus.values)
                      DropdownMenuItem(
                        value: education,
                        child: Text(education.label(isArabic)),
                      ),
                  ],
                  onChanged: (value) {
                    member.education = value;
                    onChanged();
                  },
                ),
                second: AppDropdownField<EmploymentStatus>(
                  tone: AppInputTone.light,
                  syncWithValue: true,
                  label: strings.addCaseEmployment,
                  initialValue: member.employment,
                  prefixIcon: Icons.work_outline_rounded,
                  hint: strings.addCaseOptional,
                  items: [
                    for (final employment in EmploymentStatus.values)
                      DropdownMenuItem(
                        value: employment,
                        child: Text(employment.label(isArabic)),
                      ),
                  ],
                  onChanged: (value) {
                    member.employment = value;
                    onChanged();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
