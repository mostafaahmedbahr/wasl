import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/add_new_case/data/case_validators.dart';
import 'package:wasl/features/add_new_case/data/models/case_enums.dart';
import 'package:wasl/features/add_new_case/presentation/add_case_strings.dart';
import 'package:wasl/features/add_new_case/presentation/models/add_case_form_data.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_dropdown_field.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_form_card.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_text_field.dart';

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
              padding: EdgeInsets.symmetric(
                horizontal: context.screen.scale(6),
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: Icon(
              Icons.person_add_alt_1_rounded,
              size: context.screen.scale(15),
            ),
            label: Text(
              strings.addCaseAddMember,
              style: TextStyle(
                fontSize: context.screen.sp(11),
                fontWeight: FontWeight.w700,
              ),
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
              fontSize: context.screen.sp(11.5),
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
    return CaseTextField(
      controller: controller,
      label: label,
      prefixIcon: icon,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      ltr: true,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: validator ??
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
    final screen = context.screen;
    final isArabic = strings.isArabic;

    // Wrap in Material to fix ListTile background/ink splash visibility
    // when ListTile descendants are added inside this card
    return Material(
      color: Colors.transparent,
      child: Container(
      margin: EdgeInsets.only(top: screen.scale(10)),
      padding: EdgeInsets.all(screen.scale(12)),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(screen.scale(16)),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: screen.scale(24),
                height: screen.scale(24),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: screen.sp(11),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SizedBox(width: screen.scale(8)),
              Expanded(
                child: Text(
                  '${strings.addCaseMemberNumber} ${index + 1}',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: screen.sp(12.5),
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
                  size: screen.scale(18),
                  color: AppColors.error,
                ),
              ),
            ],
          ),
          SizedBox(height: screen.scale(8)),
          CaseTextField(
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
          SizedBox(height: screen.scale(10)),
          CaseResponsiveRow(
            first: CaseDropdownField<MemberRelation>(
              label: strings.addCaseRelation,
              value: member.relation,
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
            second: CaseTextField(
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
          SizedBox(height: screen.scale(10)),
          CaseResponsiveRow(
            first: CaseDropdownField<EducationStatus>(
              label: strings.addCaseEducation,
              value: member.education,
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
            second: CaseDropdownField<EmploymentStatus>(
              label: strings.addCaseEmployment,
              value: member.employment,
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
      ));
  }
}
