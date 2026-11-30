import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../../core/widgets/auth_button.dart';
import '../../../../core/widgets/auth_text_field.dart';
import '../../data/registration_catalog.dart';
import '../cubit/register_cubit.dart';
import '../state/register_draft.dart';
import '../states/register_state.dart';

/// Final charity step: optional publication number, bank details and link.
/// Kept on its own page so the charity identity/address step stays short.
class CharityDonationDetailsForm extends StatefulWidget {
  const CharityDonationDetailsForm({required this.draft, super.key});

  final RegisterDraft draft;

  @override
  State<CharityDonationDetailsForm> createState() =>
      _CharityDonationDetailsFormState();
}

class _CharityDonationDetailsFormState
    extends State<CharityDonationDetailsForm> {
  final _formKey = GlobalKey<FormState>();
  RegisterDraft get _draft => widget.draft;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegisterCubit, RegisterState>(
      builder: (context, state) {
        final strings = context.strings;
        final cubit = context.read<RegisterCubit>();
        final isArabic = strings.isArabic;

        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.donationDetailsTitle,
                style: const TextStyle(
                  color: Color(0xFFFFF7E4),
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                strings.donationDetailsHint,
                style: const TextStyle(
                  color: Color(0xAFD7E3D6),
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              AuthTextField(
                controller: _draft.publicationNumber,
                label: '${strings.publicationNumber} (${strings.optional})',
                icon: Icons.confirmation_number_outlined,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),
              _BankDropdown(
                value: _draft.bankId,
                label: '${strings.bankName} (${strings.optional})',
                isArabic: isArabic,
                onChanged: (value) => setState(() => _draft.bankId = value),
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _draft.bankAccountNumber,
                label: '${strings.bankAccountNumber} (${strings.optional})',
                icon: Icons.account_balance_wallet_outlined,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
                  if (digits.isEmpty) return null;
                  return digits.length >= 8 ? null : strings.invalidBankAccount;
                },
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _draft.websiteUrl,
                label: '${strings.websiteOrFacebook} (${strings.optional})',
                icon: Icons.link_outlined,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
                validator: (value) {
                  final text = (value ?? '').trim();
                  if (text.isEmpty) return null;
                  final uri = Uri.tryParse(text);
                  if (uri == null ||
                      !uri.hasScheme ||
                      (uri.scheme != 'http' && uri.scheme != 'https') ||
                      uri.host.isEmpty) {
                    return strings.invalidUrl;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 6),
              Text(
                strings.bankDataHint,
                style: const TextStyle(color: Color(0x8FD7E3D6), fontSize: 11),
              ),
              const SizedBox(height: 22),
              AuthButton(
                label: strings.createAccount,
                isLoading: state.isLoading,
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  cubit.submit(_draft.toRequest(state, isArabic: isArabic));
                },
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: state.isLoading ? null : cubit.backToCharityDetails,
                icon: const Icon(Icons.arrow_back_rounded, size: 16),
                label: Text(strings.backToCharityDetails),
                style: TextButton.styleFrom(foregroundColor: WaslColors.accent),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BankDropdown extends StatelessWidget {
  const _BankDropdown({
    required this.value,
    required this.label,
    required this.isArabic,
    required this.onChanged,
  });

  final String? value;
  final String label;
  final bool isArabic;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      key: ValueKey<String>('bank-$value'),
      initialValue: value,
      isExpanded: true,
      items: [
        for (final bank in RegistrationCatalog.banks)
          DropdownMenuItem<String>(
            value: bank.id,
            child: Text(
              bank.label(isArabic),
              style: const TextStyle(color: Color(0xFFFFF7E4)),
            ),
          ),
      ],
      onChanged: onChanged,
      icon: const Icon(
        Icons.account_balance_outlined,
        color: WaslColors.accent,
        size: 20,
      ),
      style: const TextStyle(color: Color(0xFFFFF7E4), fontSize: 15),
      dropdownColor: const Color(0xFF0B1D15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xB3D7E3D6), fontSize: 14),
        floatingLabelStyle: const TextStyle(
          color: WaslColors.accent,
          fontWeight: FontWeight.w700,
        ),
        prefixIcon: const Icon(
          Icons.business_outlined,
          size: 20,
          color: WaslColors.accent,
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
