import 'package:flutter/material.dart';

import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/auth_text_field.dart';
import 'package:wasl/features/register/presentation/models/register_form_data.dart';
import 'package:wasl/features/register/presentation/widgets/register_section_label.dart';

/// Donor-only details: date of birth, gender, interests and visibility (REG-9).
class RegisterDonorFields extends StatefulWidget {
  const RegisterDonorFields({required this.form, super.key});

  final RegisterFormData form;

  @override
  State<RegisterDonorFields> createState() => _RegisterDonorFieldsState();
}

class _RegisterDonorFieldsState extends State<RegisterDonorFields> {
  RegisterFormData get _form => widget.form;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _form.dateOfBirth ?? DateTime(now.year - 20, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked == null || !mounted) return;

    setState(() {
      _form.dateOfBirth = picked;
      _form.dateOfBirthText.text = _formatDate(picked);
    });
  }

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final strings = context.strings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegisterSectionLabel(strings.authDonorSection),
        AuthTextField(
          controller: _form.dateOfBirthText,
          label: strings.authDateOfBirth,
          prefixIcon: Icons.cake_outlined,
          suffixIcon: Icon(
            Icons.calendar_today_rounded,
            size: screen.scale(17),
            color: AppColors.onSplashMuted.withValues(alpha: 0.7),
          ),
          readOnly: true,
          onTap: _pickDate,
          validator: (_) {
            if (_form.dateOfBirth == null) return strings.authDobRequired;
            if (_form.dateOfBirth!.isAfter(DateTime.now())) {
              return strings.authDobFuture;
            }
            return null;
          },
        ),
        SizedBox(height: screen.sp(14)),
        FormField<Gender>(
          initialValue: _form.gender,
          validator: (value) =>
              value == null ? strings.authGenderRequired : null,
          builder: (field) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.authGender,
                  style: TextStyle(
                    color: AppColors.onSplashMuted.withValues(alpha: 0.82),
                    fontSize: screen.sp(13.5),
                  ),
                ),
                SizedBox(height: screen.sp(8)),
                Wrap(
                  spacing: screen.scale(8),
                  children: [
                    for (final gender in Gender.values)
                      ChoiceChip(
                        label: Text(
                          gender == Gender.male
                              ? strings.authMale
                              : strings.authFemale,
                        ),
                        selected: field.value == gender,
                        showCheckmark: false,
                        onSelected: (_) {
                          field.didChange(gender);
                          setState(() => _form.gender = gender);
                        },
                        backgroundColor: Colors.white.withValues(alpha: 0.04),
                        selectedColor: AppColors.accent.withValues(alpha: 0.22),
                        side: BorderSide(
                          color: field.value == gender
                              ? AppColors.accent.withValues(alpha: 0.7)
                              : Colors.white.withValues(alpha: 0.12),
                        ),
                        labelStyle: TextStyle(
                          color: field.value == gender
                              ? AppColors.onSplash
                              : AppColors.onSplashMuted,
                          fontSize: screen.sp(13),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
                if (field.hasError) ...[
                  SizedBox(height: screen.sp(6)),
                  Text(
                    field.errorText!,
                    style: TextStyle(
                      color: AppColors.onSplashError,
                      fontSize: screen.sp(11.5),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
        SizedBox(height: screen.sp(16)),
        Text(
          strings.authInterests,
          style: TextStyle(
            color: AppColors.onSplashMuted.withValues(alpha: 0.82),
            fontSize: screen.sp(13.5),
          ),
        ),
        SizedBox(height: screen.sp(3)),
        Text(
          strings.authInterestsHint,
          style: TextStyle(
            color: AppColors.onSplashMuted.withValues(alpha: 0.55),
            fontSize: screen.sp(11.5),
          ),
        ),
        SizedBox(height: screen.sp(10)),
        Wrap(
          spacing: screen.scale(8),
          runSpacing: screen.scale(8),
          children: [
            for (final option in RegistrationCatalog.aidTypes)
              FilterChip(
                label: Text(option.label(strings.isArabic)),
                selected: _form.interests.contains(option.id),
                showCheckmark: false,
                onSelected: (selected) => setState(() {
                  if (selected) {
                    _form.interests.add(option.id);
                  } else {
                    _form.interests.remove(option.id);
                  }
                }),
                backgroundColor: Colors.white.withValues(alpha: 0.04),
                selectedColor: AppColors.accent.withValues(alpha: 0.2),
                side: BorderSide(
                  color: _form.interests.contains(option.id)
                      ? AppColors.accent.withValues(alpha: 0.65)
                      : Colors.white.withValues(alpha: 0.12),
                ),
                labelStyle: TextStyle(
                  color: _form.interests.contains(option.id)
                      ? AppColors.onSplash
                      : AppColors.onSplashMuted,
                  fontSize: screen.sp(12.5),
                ),
              ),
          ],
        ),
        SizedBox(height: screen.sp(8)),
        SwitchListTile(
          value: _form.showNameInDonations,
          onChanged: (value) =>
              setState(() => _form.showNameInDonations = value),
          contentPadding: EdgeInsets.zero,
          dense: true,
          activeThumbColor: AppColors.accent,
          activeTrackColor: AppColors.accent.withValues(alpha: 0.45),
          title: Text(
            strings.authShowName,
            style: TextStyle(
              color: AppColors.onSplash,
              fontSize: screen.sp(13.5),
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            strings.authShowNameHint,
            style: TextStyle(
              color: AppColors.onSplashMuted.withValues(alpha: 0.62),
              fontSize: screen.sp(11.5),
            ),
          ),
        ),
      ],
    );
  }
}

String _formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/${date.year}';
