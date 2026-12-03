import 'package:flutter/material.dart';

import 'package:wasl/core/auth/data/auth_validators.dart';
import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/widgets/auth_dropdown_field.dart';
import 'package:wasl/core/widgets/auth_text_field.dart';
import 'package:wasl/features/register/presentation/models/register_form_data.dart';

import '../../../../core/theme/app_colors.dart';

/// Shared sign-up fields: identity, location and credentials (REG-3).
class RegisterSharedFields extends StatefulWidget {
  const RegisterSharedFields({required this.form, super.key});

  final RegisterFormData form;

  @override
  State<RegisterSharedFields> createState() => _RegisterSharedFieldsState();
}

class _RegisterSharedFieldsState extends State<RegisterSharedFields> {
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isPasswordValid = false;

  RegisterFormData get _form => widget.form;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final strings = context.strings;
    final areas = RegistrationCatalog.areasFor(_form.governorate);

    return Column(
      children: [
        AuthTextField(
          controller: _form.displayName,
          label: strings.authFullName,
          hint: strings.authFullNameHint,
          prefixIcon: Icons.person_outline_rounded,
          keyboardType: TextInputType.name,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          textCapitalization: TextCapitalization.words,
          validator: (value) {
            if ((value ?? '').trim().isEmpty) return strings.authNameRequired;
            return null;
          },
        ),
        SizedBox(height: screen.sp(12)),
        AuthTextField(
          controller: _form.email,
          label: strings.authEmail,
          hint: strings.authEmailHint,
          prefixIcon: Icons.alternate_email_rounded,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          ltr: true,
          validator: (value) {
            final email = value?.trim() ?? '';
            if (email.isEmpty) return strings.authEmailRequired;
            if (!looksLikeEmail(email)) return strings.authEmailInvalid;
            return null;
          },
        ),
        SizedBox(height: screen.sp(12)),
        AuthTextField(
          controller: _form.phone,
          label: strings.authPhone,
          hint: strings.authPhoneHint,
          prefixIcon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.telephoneNumber],
          ltr: true,
          validator: (value) {
            final phone = value?.trim() ?? '';
            if (phone.isEmpty) return strings.authPhoneRequired;
            if (!isEgyptianMobile(phone)) return strings.authPhoneInvalid;
            return null;
          },
        ),
        SizedBox(height: screen.sp(12)),
        AuthDropdownField<String>(
          initialValue: _form.governorate,
          label: strings.authGovernorate,
          hint: strings.authGovernorate,
          prefixIcon: Icons.map_outlined,
          items: [
            for (final option in RegistrationCatalog.governorates)
              DropdownMenuItem<String>(
                value: option.id,
                child: Text(option.label(strings.isArabic)),
              ),
          ],
          onChanged: (value) => setState(() {
            _form.governorate = value;
            _form.area = null;
          }),
          validator: (value) =>
              value == null ? strings.authGovernorateRequired : null,
        ),
        SizedBox(height: screen.sp(12)),
        AuthDropdownField<String>(
          key: ValueKey('city-${_form.governorate ?? 'none'}'),
          initialValue: _form.area,
          label: strings.authCity,
          hint: strings.authCityHint,
          prefixIcon: Icons.location_city_rounded,
          enabled: _form.governorate != null,
          items: [
            for (final option in areas)
              DropdownMenuItem<String>(
                value: option.id,
                child: Text(option.label(strings.isArabic)),
              ),
          ],
          onChanged: (value) => setState(() => _form.area = value),
          validator: (value) => value == null ? strings.authCityRequired : null,
        ),
        SizedBox(height: screen.sp(12)),
        AuthTextField(
          controller: _form.password,
          label: strings.authPassword,
          hint: strings.authPasswordHint,
          prefixIcon: Icons.lock_outline_rounded,
          obscureText: _obscurePassword,
          onToggleObscure: () =>
              setState(() => _obscurePassword = !_obscurePassword),
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
          ltr: true,
          onChanged: (value) {
            setState(() {
              _isPasswordValid = isStrongPassword(value!);
            });
          },
          validator: (value) {
            if ((value ?? '').isEmpty) return strings.authPasswordRequired;
            if (!isStrongPassword(value!)) {
              return strings.authPasswordValidator;
            }
            return null;
          },
        ),
        SizedBox(height: screen.sp(4)),
        // Individual password requirements
        _PasswordRequirements(
          isPasswordValid: _isPasswordValid,
          password: _form.password.text,
        ),
        SizedBox(height: screen.sp(12)),
        AuthTextField(
          controller: _form.confirmPassword,
          label: strings.authConfirmPassword,
          prefixIcon: Icons.lock_reset_rounded,
          obscureText: _obscureConfirm,
          onToggleObscure: () =>
              setState(() => _obscureConfirm = !_obscureConfirm),
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
          ltr: true,
          validator: (value) {
            if ((value ?? '').isEmpty) return strings.authPasswordRequired;
            if (value != _form.password.text) {
              return strings.authPasswordMismatch;
            }
            return null;
          },
        ),
      ],
    );
  }

  @override
  void dispose() {
    // Controllers are disposed by RegisterFormData.dispose()
    // which is called from _RegisterScreenState.dispose()
    super.dispose();
  }
}

/// Widget that displays password requirements as individual items.
// Each requirement shows a condition and a green check when satisfied.
class _PasswordRequirements extends StatelessWidget {
  const _PasswordRequirements({
    required this.isPasswordValid,
    required this.password,
  });

  final bool isPasswordValid;
  final String password;

  // Strong password requirements (matching isStrongPassword regex):
  static final List<_Requirement> _requirements = <_Requirement>[
    _Requirement(
      labelKey: 'req_min_length',
      // At least 8 characters
      test: (p) => p.length >= 8,
    ),
    _Requirement(
      labelKey: 'req_uppercase',
      // At least 1 uppercase letter
      test: (p) =>   RegExp(r'[A-Z]').hasMatch(p),
    ),
    _Requirement(
      labelKey: 'req_lowercase',
      // At least 1 lowercase letter
      test: (p) =>   RegExp(r'[a-z]').hasMatch(p),
    ),
    _Requirement(
      labelKey: 'req_number',
      // At least 1 number
      test: (p) =>   RegExp(r'[0-9]').hasMatch(p),
    ),
    _Requirement(
      labelKey: 'req_special',
      // At least 1 special character
      test: (p) =>   RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(p),
    ),
  ];

  Color _getRequirementColor(int index) {
    if (isPasswordValid) return AppColors.accent;
    final met = _requirements.take(index + 1).every((r) => r.test(password));
    // Show green when this specific requirement is met, gray otherwise
    if (_requirements[index].test(password)) {
      return AppColors.accent;
    }
    return AppColors.onSplashMuted.withValues(alpha: 0.6);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;
    final screen = context.screen;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(_requirements.length, (index) {
        final req = _requirements[index];
        final color = _getRequirementColor(index);
        final passed = req.test(password);
        return Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Row(
            children: [
              // Check icon: green when passed, otherwise empty
              Icon(
                passed ? Icons.check_circle_rounded : Icons.cancel_rounded,
                size: 14,
                color: passed ? AppColors.accent : AppColors.onSplashMuted.withValues(alpha: 0.4),
              ),
              const SizedBox(width: 4),
              // Requirement text
              Expanded(
                child: Text(
                  // Use intl or manual translation based on language
                  isArabic
                      ? _arabicLabel(req.labelKey)
                      : _englishLabel(req.labelKey),
                  style: TextStyle(
                    color: color,
                    fontSize: screen.sp(10),
                    height: 1.5,
                    decoration: passed ? TextDecoration.none : null,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  String _arabicLabel(String key) {
    switch (key) {
      case 'req_min_length':
        return '8 أحرف على الأقل';
      case 'req_uppercase':
        return 'حرف كبير';
      case 'req_lowercase':
        return 'حرف صغير';
      case 'req_number':
        return 'رقم';
      case 'req_special':
        return 'رمز خاص';
      default:
        return '';
    }
  }

  String _englishLabel(String key) {
    switch (key) {
      case 'req_min_length':
        return 'At least 8 characters';
      case 'req_uppercase':
        return '1 uppercase letter';
      case 'req_lowercase':
        return '1 lowercase letter';
      case 'req_number':
        return '1 number';
      case 'req_special':
        return '1 special character';
      default:
        return '';
    }
  }
}

// A single password requirement with a test function.
class _Requirement {
  const _Requirement({required this.labelKey, required this.test});
  final String labelKey;
  final bool Function(String) test;
}