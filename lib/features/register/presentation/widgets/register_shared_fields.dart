import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/core/widgets/inputs/app_dropdown_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/validators/egypt_validators.dart';
import 'package:wasl/core/validators/input_validators.dart';
import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/widgets/obscure_toggle_builder.dart';
import 'package:wasl/features/register/presentation/cubit/register_form_cubit.dart';
import 'package:wasl/features/register/presentation/models/register_form_data.dart';
import 'package:wasl/features/register/presentation/states/register_form_state.dart';
import 'package:wasl/features/register/presentation/widgets/register_password_requirements.dart';

/// Shared sign-up fields: identity, location and credentials (REG-3).
class RegisterSharedFields extends StatelessWidget {
  const RegisterSharedFields({required this.form, super.key});

  final RegisterFormData form;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final cubit = context.read<RegisterFormCubit>();
    final selections = context.watch<RegisterFormCubit>().state;

    return Column(
      children: [
        AppTextField(
          controller: form.displayName,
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
        SizedBox(height: 12.sp),
        AppTextField(
          controller: form.email,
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
        SizedBox(height: 12.sp),
        AppTextField(
          controller: form.phone,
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
        SizedBox(height: 12.sp),
        _LocationFields(selections: selections, cubit: cubit),
        SizedBox(height: 12.sp),
        ObscureToggleBuilder(
          builder: (context, obscure, toggle) => AppTextField(
            controller: form.password,
            label: strings.authPassword,
            hint: strings.authPasswordHint,
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: obscure,
            onToggleObscure: toggle,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            ltr: true,
            onChanged: cubit.passwordChanged,
            validator: (value) {
              if ((value ?? '').isEmpty) return strings.authPasswordRequired;
              if (!isStrongPassword(value!)) {
                return strings.authPasswordValidator;
              }
              return null;
            },
          ),
        ),
        SizedBox(height: 4.sp),
        RegisterPasswordRequirements(password: selections.password),
        SizedBox(height: 12.sp),
        ObscureToggleBuilder(
          builder: (context, obscure, toggle) => AppTextField(
            controller: form.confirmPassword,
            label: strings.authConfirmPassword,
            prefixIcon: Icons.lock_reset_rounded,
            obscureText: obscure,
            onToggleObscure: toggle,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            ltr: true,
            validator: (value) {
              if ((value ?? '').isEmpty) return strings.authPasswordRequired;
              if (value != form.password.text) {
                return strings.authPasswordMismatch;
              }
              return null;
            },
          ),
        ),
      ],
    );
  }
}

/// Governorate → area dropdown pair driven by [RegisterFormCubit].
class _LocationFields extends StatelessWidget {
  const _LocationFields({required this.selections, required this.cubit});

  final RegisterFormState selections;
  final RegisterFormCubit cubit;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final areas = RegistrationCatalog.areasFor(selections.governorate);

    return Column(
      children: [
        AppDropdownField<String>(
          initialValue: selections.governorate,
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
          onChanged: cubit.selectGovernorate,
          validator: (value) =>
              value == null ? strings.authGovernorateRequired : null,
        ),
        SizedBox(height: 12.sp),
        AppDropdownField<String>(
          key: ValueKey('city-${selections.governorate ?? 'none'}'),
          initialValue: selections.area,
          label: strings.authCity,
          hint: strings.authCityHint,
          prefixIcon: Icons.location_city_rounded,
          enabled: selections.governorate != null,
          items: [
            for (final option in areas)
              DropdownMenuItem<String>(
                value: option.id,
                child: Text(option.label(strings.isArabic)),
              ),
          ],
          onChanged: cubit.selectArea,
          validator: (value) => value == null ? strings.authCityRequired : null,
        ),
      ],
    );
  }
}
