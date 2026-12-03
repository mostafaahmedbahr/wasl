import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/register/presentation/cubit/register_form_cubit.dart';
import 'package:wasl/features/register/presentation/models/register_form_data.dart';
import 'package:wasl/features/register/presentation/states/register_form_state.dart';
import 'package:wasl/features/register/presentation/widgets/register_section_label.dart';

/// Donor-only details: date of birth, gender, interests and visibility (REG-9).
class RegisterDonorFields extends StatelessWidget {
  const RegisterDonorFields({required this.form, super.key});

  final RegisterFormData form;

  Future<void> _pickDate(BuildContext context, DateTime? current) async {
    final cubit = context.read<RegisterFormCubit>();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime(now.year - 20, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked == null) return;

    form.dateOfBirthText.text = _formatDate(picked);
    cubit.setDateOfBirth(picked);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final cubit = context.read<RegisterFormCubit>();
    final selections = context.watch<RegisterFormCubit>().state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegisterSectionLabel(strings.authDonorSection),
        AppTextField(
          controller: form.dateOfBirthText,
          label: strings.authDateOfBirth,
          prefixIcon: Icons.cake_outlined,
          suffixIcon: Icon(
            Icons.calendar_today_rounded,
            size: 17.r,
            color: AppColors.onSplashMuted.withValues(alpha: 0.7),
          ),
          readOnly: true,
          onTap: () => _pickDate(context, selections.dateOfBirth),
          validator: (_) {
            final dob = cubit.state.dateOfBirth;
            if (dob == null) return strings.authDobRequired;
            if (dob.isAfter(DateTime.now())) return strings.authDobFuture;
            return null;
          },
        ),
        SizedBox(height: 14.sp),
        _GenderField(selected: selections.gender, onSelect: cubit.selectGender),
        SizedBox(height: 16.sp),
        _InterestsField(selections: selections, cubit: cubit),
        SizedBox(height: 8.sp),
        SwitchListTile(
          value: selections.showNameInDonations,
          onChanged: cubit.setShowNameInDonations,
          contentPadding: EdgeInsets.zero,
          dense: true,
          activeThumbColor: AppColors.accent,
          activeTrackColor: AppColors.accent.withValues(alpha: 0.45),
          title: Text(
            strings.authShowName,
            style: TextStyle(
              color: AppColors.onSplash,
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            strings.authShowNameHint,
            style: TextStyle(
              color: AppColors.onSplashMuted.withValues(alpha: 0.62),
              fontSize: 11.5.sp,
            ),
          ),
        ),
      ],
    );
  }
}

class _GenderField extends StatelessWidget {
  const _GenderField({required this.selected, required this.onSelect});

  final Gender? selected;
  final ValueChanged<Gender> onSelect;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return FormField<Gender>(
      initialValue: selected,
      validator: (value) => value == null ? strings.authGenderRequired : null,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.authGender,
              style: TextStyle(
                color: AppColors.onSplashMuted.withValues(alpha: 0.82),
                fontSize: 13.5.sp,
              ),
            ),
            SizedBox(height: 8.sp),
            Wrap(
              spacing: 8.r,
              children: [
                for (final gender in Gender.values)
                  _choiceChip(
                    label: gender == Gender.male
                        ? strings.authMale
                        : strings.authFemale,
                    selected: field.value == gender,
                    onSelected: () {
                      field.didChange(gender);
                      onSelect(gender);
                    },
                  ),
              ],
            ),
            if (field.hasError) ...[
              SizedBox(height: 6.sp),
              Text(
                field.errorText!,
                style: TextStyle(
                  color: AppColors.onSplashError,
                  fontSize: 11.5.sp,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _choiceChip({
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
      backgroundColor: Colors.white.withValues(alpha: 0.04),
      selectedColor: AppColors.accent,
      side: BorderSide(
        color: selected
            ? AppColors.accent
            : Colors.white.withValues(alpha: 0.12),
      ),
      labelStyle: TextStyle(
        color: selected ? AppColors.onAccent : AppColors.onSplashMuted,
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _InterestsField extends StatelessWidget {
  const _InterestsField({required this.selections, required this.cubit});

  final RegisterFormState selections;
  final RegisterFormCubit cubit;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.authInterests,
          style: TextStyle(
            color: AppColors.onSplashMuted.withValues(alpha: 0.82),
            fontSize: 13.5.sp,
          ),
        ),
        SizedBox(height: 3.sp),
        Text(
          strings.authInterestsHint,
          style: TextStyle(
            color: AppColors.onSplashMuted.withValues(alpha: 0.55),
            fontSize: 11.5.sp,
          ),
        ),
        SizedBox(height: 10.sp),
        Wrap(
          spacing: 8.r,
          runSpacing: 8.r,
          children: [
            for (final option in RegistrationCatalog.aidTypes)
              _interestChip(
                label: option.label(strings.isArabic),
                selected: selections.interests.contains(option.id),
                onSelected: (selected) =>
                    cubit.toggleInterest(option.id, selected: selected),
              ),
          ],
        ),
      ],
    );
  }

  Widget _interestChip({
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
  }) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: onSelected,
      backgroundColor: Colors.white.withValues(alpha: 0.04),
      selectedColor: AppColors.accent,
      side: BorderSide(
        color: selected
            ? AppColors.accent
            : Colors.white.withValues(alpha: 0.12),
      ),
      labelStyle: TextStyle(
        color: selected ? AppColors.onAccent : AppColors.onSplashMuted,
        fontSize: 12.5.sp,
      ),
    );
  }
}

String _formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/${date.year}';
