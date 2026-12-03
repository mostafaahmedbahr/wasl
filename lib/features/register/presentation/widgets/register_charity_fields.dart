import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocode/geocode.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/auth/data/auth_validators.dart';
import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/auth_dropdown_field.dart';
import 'package:wasl/core/widgets/auth_text_field.dart';
import 'package:wasl/features/register/presentation/cubit/register_cubit.dart';
import 'package:wasl/features/register/presentation/models/register_form_data.dart';
import 'package:wasl/features/register/presentation/states/register_state.dart';
import 'package:wasl/features/register/presentation/widgets/register_charity_note.dart';
import 'package:wasl/features/register/presentation/widgets/register_organization_logo.dart';
import 'package:wasl/features/register/presentation/widgets/register_section_label.dart';

/// Charity-only details: identity, logo, address/location, donation details
/// and the active/inactive flag (REG-8, REG-10).
class RegisterCharityFields extends StatefulWidget {
  const RegisterCharityFields({
    required this.form,
    required this.state,
    super.key,
  });

  final RegisterFormData form;
  final RegisterState state;

  @override
  State<RegisterCharityFields> createState() => _RegisterCharityFieldsState();
}

class _RegisterCharityFieldsState extends State<RegisterCharityFields> {
  String? _statusMessage;
  bool _statusMessageIsError = false;

  RegisterFormData get _form => widget.form;

  void _showStatus(String message, {bool isError = false}) {
    if (!mounted) return;
    setState(() {
      _statusMessage = message;
      _statusMessageIsError = isError;
    });
  }

  Future<void> _pickLogo() async {
    final cubit = context.read<RegisterCubit>();
    if (cubit.state.isUploadingImage) return;

    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null || !mounted) return;

    await cubit.uploadOrganizationLogo(file);
    if (!mounted) return;
    final state = cubit.state;
    if (state.errorCode == null && state.organizationLogoUrl != null) {
      _showStatus(context.stringsNow.authLogoUploaded);
    }
  }

  Future<void> _useCurrentLocation() async {
    final strings = context.stringsNow;
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showStatus(strings.authLocationUnavailable, isError: true);
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showStatus(strings.authLocationDenied, isError: true);
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _form.organizationLatitude = position.latitude;
        _form.organizationLongitude = position.longitude;
      });

      var address =
          '${position.latitude.toStringAsFixed(5)}, '
          '${position.longitude.toStringAsFixed(5)}';
      try {
        final resolved = await GeoCode().reverseGeocoding(
          latitude: position.latitude,
          longitude: position.longitude,
        );
        final parts = <String>[
          resolved.streetAddress ?? '',
          resolved.city ?? '',
          resolved.region ?? '',
          resolved.countryName ?? '',
        ]..removeWhere((part) => part.trim().isEmpty);
        if (parts.isNotEmpty) address = parts.join(', ');
      } catch (_) {
        // Coordinates remain valid when reverse geocoding is unavailable.
      }

      if (!mounted) return;
      setState(() => _form.organizationAddress.text = address);
      _showStatus(strings.authLocationFilled);
    } catch (_) {
      _showStatus(strings.authLocationUnavailable, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final strings = context.strings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegisterOrganizationLogo(
          url: widget.state.organizationLogoUrl,
          isUploading: widget.state.isUploadingImage,
          onPick: _pickLogo,
        ),
        RegisterSectionLabel(strings.authCharitySection),
        AuthTextField(
          controller: _form.organizationNameAr,
          label: strings.authOrgNameAr,
          hint: strings.authOrgNameArHint,
          prefixIcon: Icons.apartment_rounded,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          validator: (value) {
            if ((value ?? '').trim().isEmpty) {
              return strings.authOrgNameRequired;
            }
            return null;
          },
        ),
        SizedBox(height: screen.sp(12)),
        AuthTextField(
          controller: _form.organizationNameEn,
          label: '${strings.authOrgNameEn} (${strings.authOptional})',
          prefixIcon: Icons.translate_rounded,
          textInputAction: TextInputAction.next,
          ltr: true,
          textCapitalization: TextCapitalization.words,
        ),
        SizedBox(height: screen.sp(12)),
        AuthTextField(
          controller: _form.organizationContactEmail,
          label: '${strings.authOrgContactEmail} (${strings.authOptional})',
          prefixIcon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          ltr: true,
          validator: (value) {
            final email = value?.trim() ?? '';
            if (email.isNotEmpty && !looksLikeEmail(email)) {
              return strings.authContactEmailInvalid;
            }
            return null;
          },
        ),
        SizedBox(height: screen.sp(12)),
        AuthTextField(
          controller: _form.organizationAddress,
          label: strings.authOrgAddress,
          hint: strings.authOrgAddressHint,
          prefixIcon: Icons.place_outlined,
          textCapitalization: TextCapitalization.sentences,
          maxLines: 2,
          minLines: 2,
          validator: (value) {
            final hasAddress = (value ?? '').trim().isNotEmpty;
            if (!hasAddress && !_form.hasLocation) {
              return strings.authAddressOrLocationRequired;
            }
            return null;
          },
        ),
        SizedBox(height: screen.sp(8)),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed:
                widget.state.isSubmitting || widget.state.isUploadingImage
                ? null
                : _useCurrentLocation,
            icon: Icon(Icons.my_location_rounded, size: screen.scale(16)),
            label: Text(strings.authUseCurrentLocation),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.accent,
              side: BorderSide(color: AppColors.accent.withValues(alpha: 0.5)),
              minimumSize: Size(0, screen.scale(38)),
              textStyle: TextStyle(
                fontSize: screen.sp(12),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        if (_statusMessage != null) ...[
          SizedBox(height: screen.sp(6)),
          Text(
            _statusMessage!,
            style: TextStyle(
              color: _statusMessageIsError
                  ? AppColors.onSplashError
                  : AppColors.secondary,
              fontSize: screen.sp(11.5),
            ),
          ),
        ],
        SizedBox(height: screen.sp(12)),
        AuthTextField(
          controller: _form.organizationWebsiteUrl,
          label: '${strings.authWebsiteUrl} (${strings.authOptional})',
          hint: strings.authWebsiteUrlHint,
          prefixIcon: Icons.link_rounded,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.next,
          ltr: true,
          validator: (value) {
            final text = (value ?? '').trim();
            if (text.isEmpty) return null;
            return looksLikeHttpUrl(text) ? null : strings.authInvalidUrl;
          },
        ),
        RegisterSectionLabel(strings.authDonationSection),
        AuthDropdownField<String>(
          key: ValueKey('bank-${_form.organizationBankId ?? 'none'}'),
          initialValue: _form.organizationBankId,
          label: '${strings.authBankName} (${strings.authOptional})',
          hint: strings.authBankName,
          prefixIcon: Icons.account_balance_outlined,
          items: [
            for (final bank in RegistrationCatalog.banks)
              DropdownMenuItem<String>(
                value: bank.id,
                child: Text(bank.label(strings.isArabic)),
              ),
          ],
          onChanged: (value) =>
              setState(() => _form.organizationBankId = value),
          validator: (value) {
            final digits = normalizeBankAccountNumber(
              _form.organizationBankAccountNumber.text,
            );
            if (value == null && digits.isNotEmpty) {
              return strings.authBankRequired;
            }
            return null;
          },
        ),
        SizedBox(height: screen.sp(12)),
        AuthTextField(
          controller: _form.organizationBankAccountNumber,
          label: '${strings.authBankAccountNumber} (${strings.authOptional})',
          prefixIcon: Icons.account_balance_wallet_outlined,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          ltr: true,
          validator: (value) {
            final digits = normalizeBankAccountNumber(value ?? '');
            if (digits.isEmpty) {
              return _form.organizationBankId == null
                  ? null
                  : strings.authBankAccountRequired;
            }
            return isValidBankAccountNumber(digits)
                ? null
                : strings.authBankAccountInvalid;
          },
        ),
        SizedBox(height: screen.sp(14)),
        SwitchListTile(
          value: _form.organizationIsActive,
          onChanged: (value) =>
              setState(() => _form.organizationIsActive = value),
          contentPadding: EdgeInsets.zero,
          dense: true,
          activeThumbColor: AppColors.accent,
          activeTrackColor: AppColors.accent.withValues(alpha: 0.45),
          title: Text(
            '${strings.authStatusTitle}: '
            '${_form.organizationIsActive ? strings.authStatusActive : strings.authStatusInactive}',
            style: TextStyle(
              color: AppColors.onSplash,
              fontSize: screen.sp(13.5),
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            strings.authStatusHint,
            style: TextStyle(
              color: AppColors.onSplashMuted.withValues(alpha: 0.62),
              fontSize: screen.sp(11.5),
            ),
          ),
        ),
        SizedBox(height: screen.sp(8)),
        RegisterCharityNote(text: strings.authBankDataHint),
        SizedBox(height: screen.sp(8)),
        RegisterCharityNote(text: strings.authCharityNote),
      ],
    );
  }
}
