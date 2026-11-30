import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/lang/app_strings.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../../core/widgets/auth_button.dart';
import '../../../../core/widgets/auth_text_field.dart';
import '../../../login/data/models/sign_up_request.dart';
import '../../data/registration_catalog.dart';
import '../cubit/register_cubit.dart';
import '../state/register_draft.dart';
import '../states/register_state.dart';

/// Step 2: fields shared by both types, plus the donor extras. Charity users
/// continue to a dedicated step 3 (REG-6).
class RegisterForm extends StatefulWidget {
  const RegisterForm({required this.draft, super.key});

  final RegisterDraft draft;

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  RegisterDraft get _draft => widget.draft;

  Future<void> _continue(RegisterState state, bool isArabic) async {
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<RegisterCubit>();
    final request = _draft.toRequest(state, isArabic: isArabic);
    if (state.isCharity) {
      cubit.continueToCharityDetails(request);
    } else {
      await cubit.submit(request);
    }
  }

  Future<void> _pickDateOfBirth(RegisterState state, Locale locale) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: state.dateOfBirth ?? DateTime(now.year - 25),
      firstDate: DateTime(1900),
      lastDate: now,
      locale: locale,
    );
    if (picked != null && mounted) {
      _draft.dateOfBirth.text = '${picked.day}/${picked.month}/${picked.year}';
      context.read<RegisterCubit>().dateOfBirthChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegisterCubit, RegisterState>(
      builder: (context, state) {
        final strings = context.strings;
        final cubit = context.read<RegisterCubit>();
        final isArabic = strings.isArabic;
        final typeLabel = state.isDonor
            ? strings.accountTypeDonor
            : strings.accountTypeCharity;

        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: WaslColors.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: WaslColors.accent.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      typeLabel,
                      style: const TextStyle(
                        color: WaslColors.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: state.isLoading ? null : cubit.backToAccountType,
                    child: Text(
                      strings.changeAccountType,
                      style: const TextStyle(
                        color: WaslColors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              AuthTextField(
                controller: _draft.displayName,
                label: strings.displayName,
                icon: Icons.person_outline,
                autofillHints: const [AutofillHints.name],
                textInputAction: TextInputAction.next,
                validator: (value) => value == null || value.trim().isEmpty
                    ? strings.requiredName
                    : null,
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _draft.email,
                label: strings.email,
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                validator: (value) => value == null || !value.contains('@')
                    ? strings.invalidEmail
                    : null,
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _draft.password,
                label: strings.password,
                icon: Icons.lock_outlined,
                obscureText: state.obscurePassword,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.next,
                validator: (value) => value == null || value.length < 6
                    ? strings.weakPassword
                    : null,
                suffix: IconButton(
                  tooltip: state.obscurePassword
                      ? strings.showPassword
                      : strings.hidePassword,
                  onPressed: cubit.passwordVisibilityToggled,
                  icon: Icon(
                    state.obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: const Color(0xB3D7E3D6),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _draft.confirmPassword,
                label: strings.confirmPassword,
                icon: Icons.lock_reset_outlined,
                obscureText: state.obscureConfirmPassword,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.next,
                validator: (value) => value != _draft.password.text
                    ? strings.passwordMismatch
                    : null,
                suffix: IconButton(
                  tooltip: state.obscureConfirmPassword
                      ? strings.showPassword
                      : strings.hidePassword,
                  onPressed: cubit.confirmPasswordVisibilityToggled,
                  icon: Icon(
                    state.obscureConfirmPassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: const Color(0xB3D7E3D6),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _RegisterDropdown(
                value: _draft.governorateId.isEmpty
                    ? null
                    : _draft.governorateId,
                label: strings.governorate,
                icon: Icons.map_outlined,
                items: [
                  for (final option in RegistrationCatalog.governorates)
                    DropdownMenuItem<String>(
                      value: option.id,
                      child: Text(
                        option.label(isArabic),
                        style: const TextStyle(color: Color(0xFFFFF7E4)),
                      ),
                    ),
                ],
                onChanged: (value) => setState(() {
                  _draft.governorateId = value ?? '';
                  _draft.areaId = null;
                }),
                validator: (value) => value == null || value.isEmpty
                    ? strings.requiredGovernorate
                    : null,
              ),
              const SizedBox(height: 14),
              _RegisterDropdown(
                key: ValueKey<String>('area-${_draft.governorateId}'),
                value: _draft.areaId,
                label: strings.area,
                icon: Icons.location_city_outlined,
                enabled: _draft.governorateId.isNotEmpty,
                items: [
                  for (final option
                      in RegistrationCatalog.areasByGovernorate[_draft
                              .governorateId] ??
                          const <CatalogOption>[])
                    DropdownMenuItem<String>(
                      value: option.id,
                      child: Text(
                        option.label(isArabic),
                        style: const TextStyle(color: Color(0xFFFFF7E4)),
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _draft.areaId = value),
                validator: (value) => value == null || value.isEmpty
                    ? strings.requiredArea
                    : null,
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _draft.phone,
                label: strings.phone,
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
                textInputAction: TextInputAction.next,
                validator: (value) {
                  final digits = value?.replaceAll(RegExp(r'\D'), '') ?? '';
                  if (digits.isEmpty) return strings.requiredPhone;
                  if (!RegExp(r'^(20)?01[0-25]\d{8}$').hasMatch(digits)) {
                    return strings.invalidPhone;
                  }
                  return null;
                },
              ),
              if (state.isDonor) ...[
                const SizedBox(height: 22),
                _DonorFields(
                  state: state,
                  strings: strings,
                  draft: _draft,
                  onPickDate: () => _pickDateOfBirth(state, strings.locale),
                ),
              ],
              const SizedBox(height: 12),
              _TermsField(
                strings: strings,
                accepted: state.termsAccepted,
                onChanged: cubit.termsAcceptedChanged,
              ),
              const SizedBox(height: 22),
              AuthButton(
                label: state.isCharity
                    ? strings.continueLabel
                    : strings.createAccount,
                isLoading: state.isLoading,
                onPressed: () => _continue(state, isArabic),
              ),
              const SizedBox(height: 14),
              Text(
                strings.registerNote,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0x8FD7E3D6),
                  fontSize: 11.5,
                  height: 1.5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DonorFields extends StatelessWidget {
  const _DonorFields({
    required this.state,
    required this.strings,
    required this.draft,
    required this.onPickDate,
  });

  final RegisterState state;
  final AppStrings strings;
  final RegisterDraft draft;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RegisterCubit>();
    if (state.dateOfBirth == null && draft.dateOfBirth.text.isNotEmpty) {
      draft.dateOfBirth.clear();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthTextField(
          controller: draft.dateOfBirth,
          label: strings.dateOfBirth,
          icon: Icons.cake_outlined,
          readOnly: true,
          onTap: onPickDate,
          validator: (_) {
            if (state.dateOfBirth == null) return strings.requiredDateOfBirth;
            return state.dateOfBirth!.isAfter(DateTime.now())
                ? strings.invalidDateOfBirth
                : null;
          },
        ),
        const SizedBox(height: 12),
        Text(
          strings.gender,
          style: const TextStyle(
            color: Color(0xD9D7E3D6),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: Text(strings.male),
              selected: state.gender == Gender.male,
              onSelected: (_) => cubit.genderChanged(Gender.male),
              selectedColor: WaslColors.accent.withValues(alpha: 0.22),
              backgroundColor: Colors.white.withValues(alpha: 0.05),
              side: BorderSide(
                color: state.gender == Gender.male
                    ? WaslColors.accent
                    : Colors.white.withValues(alpha: 0.14),
              ),
              labelStyle: TextStyle(
                color: state.gender == Gender.male
                    ? WaslColors.accent
                    : const Color(0xFFE6F0E7),
                fontSize: 12,
                fontWeight: state.gender == Gender.male
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
            ),
            ChoiceChip(
              label: Text(strings.female),
              selected: state.gender == Gender.female,
              onSelected: (_) => cubit.genderChanged(Gender.female),
              selectedColor: WaslColors.accent.withValues(alpha: 0.22),
              backgroundColor: Colors.white.withValues(alpha: 0.05),
              side: BorderSide(
                color: state.gender == Gender.female
                    ? WaslColors.accent
                    : Colors.white.withValues(alpha: 0.14),
              ),
              labelStyle: TextStyle(
                color: state.gender == Gender.female
                    ? WaslColors.accent
                    : const Color(0xFFE6F0E7),
                fontSize: 12,
                fontWeight: state.gender == Gender.female
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          strings.donorInterests,
          style: const TextStyle(
            color: Color(0xD9D7E3D6),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final option in RegistrationCatalog.aidTypes)
              FilterChip(
                label: Text(option.label(strings.isArabic)),
                selected: state.selectedInterests.contains(option.id),
                onSelected: (_) => cubit.interestToggled(option.id),
                backgroundColor: Colors.white.withValues(alpha: 0.05),
                selectedColor: WaslColors.accent.withValues(alpha: 0.22),
                checkmarkColor: WaslColors.accent,
                side: BorderSide(
                  color: state.selectedInterests.contains(option.id)
                      ? WaslColors.accent
                      : Colors.white.withValues(alpha: 0.14),
                ),
                labelStyle: TextStyle(
                  color: state.selectedInterests.contains(option.id)
                      ? WaslColors.accent
                      : const Color(0xFFE6F0E7),
                  fontSize: 12,
                  fontWeight: state.selectedInterests.contains(option.id)
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.transparent,
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: state.showNameInDonations,
            onChanged: cubit.showNameInDonationsChanged,
            activeThumbColor: WaslColors.accent,
            activeTrackColor: WaslColors.secondary.withValues(alpha: 0.5),
            title: Text(
              strings.showNameInDonations,
              style: const TextStyle(
                color: Color(0xFFFFF7E4),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              strings.showNameInDonationsHint,
              style: const TextStyle(color: Color(0xAFD7E3D6), fontSize: 11.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _TermsField extends StatelessWidget {
  const _TermsField({
    required this.strings,
    required this.accepted,
    required this.onChanged,
  });

  final AppStrings strings;
  final bool accepted;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return FormField<bool>(
      initialValue: accepted,
      validator: (value) => value == true ? null : strings.requiredTerms,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: Colors.transparent,
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: accepted,
              onChanged: (value) {
                final next = value ?? false;
                field.didChange(next);
                onChanged(next);
              },
              activeColor: WaslColors.accent,
              checkColor: const Color(0xFF06130D),
              title: Text(
                strings.termsAccepted,
                style: const TextStyle(
                  color: Color(0xD9D7E3D6),
                  fontSize: 12.5,
                ),
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ),
          if (field.hasError)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: Text(
                field.errorText ?? '',
                style: const TextStyle(color: Color(0xFFFFB4AB), fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}

class _RegisterDropdown extends StatelessWidget {
  const _RegisterDropdown({
    required this.value,
    required this.items,
    required this.label,
    required this.icon,
    required this.onChanged,
    required this.validator,
    this.enabled = true,
    super.key,
  });

  final String? value;
  final List<DropdownMenuItem<String>> items;
  final String label;
  final IconData icon;
  final ValueChanged<String?> onChanged;
  final String? Function(String?) validator;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      key: key,
      initialValue: value,
      items: items,
      onChanged: enabled ? onChanged : null,
      validator: validator,
      isExpanded: true,
      icon: Icon(icon, color: WaslColors.accent, size: 20),
      style: const TextStyle(color: Color(0xFFFFF7E4), fontSize: 15),
      dropdownColor: const Color(0xFF0B1D15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xB3D7E3D6), fontSize: 14),
        floatingLabelStyle: const TextStyle(
          color: WaslColors.accent,
          fontWeight: FontWeight.w700,
        ),
        prefixIcon: Icon(
          icon,
          size: 20,
          color: WaslColors.accent.withValues(alpha: 0.85),
        ),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.06),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: _border(Colors.white.withValues(alpha: 0.14)),
        enabledBorder: _border(Colors.white.withValues(alpha: 0.14)),
        focusedBorder: _border(WaslColors.accent, width: 1.6),
        errorBorder: _border(const Color(0xFFFFB4AB)),
        focusedErrorBorder: _border(const Color(0xFFFFB4AB), width: 1.6),
        errorStyle: const TextStyle(color: Color(0xFFFFB4AB), fontSize: 12),
      ),
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
}
