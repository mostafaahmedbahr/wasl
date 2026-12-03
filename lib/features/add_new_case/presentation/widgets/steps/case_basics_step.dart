import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/core/widgets/inputs/app_dropdown_field.dart';
import 'package:wasl/core/widgets/inputs/app_date_field.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/validators/egypt_validators.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/features/add_new_case/data/models/case_enums.dart';
import 'package:wasl/features/add_new_case/presentation/add_case_strings.dart';
import 'package:wasl/features/add_new_case/presentation/models/add_case_form_data.dart';
import 'package:wasl/features/add_new_case/presentation/states/add_case_state.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_duplicate_banner.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_form_card.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_image_field.dart';

/// Stage 1: identity, contact details, birth date and ID images.
class CaseBasicsStep extends StatelessWidget {
  const CaseBasicsStep({
    required this.form,
    required this.state,
    required this.onFormChanged,
    required this.onNationalIdChanged,
    required this.onDateOfBirthChanged,
    required this.onPickImage,
    required this.onRemoveImage,
    required this.onRetryDuplicates,
    super.key,
  });

  final AddCaseFormData form;
  final AddCaseState state;
  final VoidCallback onFormChanged;
  final ValueChanged<String> onNationalIdChanged;
  final ValueChanged<DateTime?> onDateOfBirthChanged;
  final ValueChanged<CaseImageSlot> onPickImage;
  final ValueChanged<CaseImageSlot> onRemoveImage;
  final VoidCallback onRetryDuplicates;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return CaseFormCard(
      title: strings.addCaseBasicsTitle,
      subtitle: strings.addCaseBasicsSubtitle,
      icon: Icons.badge_outlined,
      children: [
        AppTextField(
          tone: AppInputTone.light,
          controller: form.fullName,
          label: strings.addCaseFullName,
          hint: strings.addCaseFullNameHint,
          prefixIcon: Icons.person_outline_rounded,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          validator: (value) {
            final name = value?.trim() ?? '';
            if (name.isEmpty) return strings.addCaseFullNameRequired;
            if (name.split(RegExp(r'\s+')).length < 4) {
              return strings.addCaseFullNameQuadRequired;
            }
            return null;
          },
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              tone: AppInputTone.light,
              controller: form.nationalId,
              label: strings.addCaseNationalId,
              hint: strings.addCaseNationalIdHint,
              prefixIcon: Icons.credit_card_outlined,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              ltr: true,
              onChanged: onNationalIdChanged,
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return strings.addCaseNationalIdRequired;
                if (!isValidEgyptianNationalId(text)) {
                  return strings.addCaseNationalIdInvalid;
                }
                return null;
              },
            ),
            SizedBox(height: 8.r),
            CaseDuplicateBanner(
              status: state.duplicateStatus,
              duplicates: state.duplicates,
              errorCode: state.duplicateErrorCode,
              onRetry: onRetryDuplicates,
            ),
          ],
        ),
        CaseResponsiveRow(
          first: AppTextField(
            tone: AppInputTone.light,
            controller: form.primaryPhone,
            label: strings.addCasePrimaryPhone,
            hint: strings.addCasePrimaryPhoneHint,
            prefixIcon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            ltr: true,
            validator: (value) {
              final phone = value?.trim() ?? '';
              if (phone.isEmpty) return strings.addCasePrimaryPhoneRequired;
              if (!isEgyptianMobile(phone)) return strings.addCasePhoneInvalid;
              return null;
            },
          ),
          second: AppTextField(
            tone: AppInputTone.light,
            controller: form.alternatePhone,
            label:
                '${strings.addCaseAlternatePhone} (${strings.addCaseOptional})',
            prefixIcon: Icons.phone_iphone_rounded,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            ltr: true,
            validator: (value) {
              final phone = value?.trim() ?? '';
              if (phone.isEmpty) return null;
              if (!isEgyptianMobile(phone)) {
                return strings.addCaseAlternatePhoneInvalid;
              }
              return null;
            },
          ),
        ),
        CaseResponsiveRow(
          first: AppDateField(
            tone: AppInputTone.light,
            label: strings.addCaseDateOfBirth,
            value: form.dateOfBirth,
            hint: 'DD/MM/YYYY',
            helperText: form.dateOfBirthExtracted
                ? strings.addCaseDateOfBirthExtracted
                : null,
            lastDate: DateTime.now(),
            onChanged: onDateOfBirthChanged,
            validator: (value) {
              if (value == null) return strings.addCaseDateOfBirthRequired;
              return null;
            },
          ),
          second: AppDropdownField<MaritalStatus>(
            tone: AppInputTone.light,
            syncWithValue: true,
            label: strings.addCaseMaritalStatus,
            initialValue: form.maritalStatus,
            prefixIcon: Icons.family_restroom_rounded,
            hint: strings.addCaseMaritalStatus,
            items: [
              for (final status in MaritalStatus.values)
                DropdownMenuItem(
                  value: status,
                  child: Text(status.label(strings.isArabic)),
                ),
            ],
            onChanged: (value) {
              form.maritalStatus = value;
              onFormChanged();
            },
            validator: (value) =>
                value == null ? strings.addCaseMaritalRequired : null,
          ),
        ),
        CaseSubsectionTitle(strings.addCaseIdCardSection),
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
        CaseImageFormField(
          label: '${strings.addCasePersonalPhoto} (${strings.addCaseOptional})',
          hint: strings.addCaseImageHint,
          file: form.personalPhoto,
          aspectRatio: 1.9,
          onPick: () => onPickImage(CaseImageSlot.personalPhoto),
          onRemove: () => onRemoveImage(CaseImageSlot.personalPhoto),
        ),
      ],
    );
  }
}
