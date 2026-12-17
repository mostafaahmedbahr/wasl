import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/org_profile_strings.dart';
import 'package:wasl/core/location/data/models/device_location.dart';
import 'package:wasl/core/location/presentation/widgets/current_location_button.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/validators/egypt_validators.dart';
import 'package:wasl/core/validators/input_validators.dart';
import 'package:wasl/core/widgets/inputs/app_dropdown_field.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/features/org_profile/data/models/org_profile.dart';
import 'package:wasl/features/org_profile/presentation/widgets/org_profile_logo_card.dart';

/// The editable charity profile. Stateful only to own the text controllers,
/// the form key and the dropdown/coordinate selections.
class OrgProfileForm extends StatefulWidget {
  const OrgProfileForm({
    required this.initial,
    required this.logoUrl,
    required this.isUploadingLogo,
    required this.isSaving,
    required this.onPickLogo,
    required this.onRemoveLogo,
    required this.onSave,
    super.key,
  });

  final OrgProfile initial;
  final String? logoUrl;
  final bool isUploadingLogo;
  final bool isSaving;
  final VoidCallback onPickLogo;
  final VoidCallback onRemoveLogo;
  final void Function(OrgProfile profile, String? newPhone) onSave;

  @override
  State<OrgProfileForm> createState() => _OrgProfileFormState();
}

class _OrgProfileFormState extends State<OrgProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _displayName = TextEditingController(
    text: widget.initial.displayName,
  );
  late final _nameAr = TextEditingController(text: widget.initial.nameAr);
  late final _nameEn = TextEditingController(text: widget.initial.nameEn);
  late final _about = TextEditingController(text: widget.initial.about);
  late final _contactEmail = TextEditingController(
    text: widget.initial.contactEmail,
  );
  late final _website = TextEditingController(text: widget.initial.websiteUrl);
  late final _contactPhone = TextEditingController(
    text: widget.initial.contactPhone,
  );
  late final _phone = TextEditingController();
  late final _address = TextEditingController(
    text: widget.initial.addressDetails,
  );
  late final _bankAccount = TextEditingController(
    text: widget.initial.bankAccountNumber,
  );
  late String? _governorate = widget.initial.governorate;
  late String? _area = widget.initial.area;
  late String? _bankId = widget.initial.bankId;
  late double? _latitude = widget.initial.latitude;
  late double? _longitude = widget.initial.longitude;

  @override
  void dispose() {
    for (final controller in [
      _displayName,
      _nameAr,
      _nameEn,
      _about,
      _contactEmail,
      _website,
      _contactPhone,
      _phone,
      _address,
      _bankAccount,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _applyLocation(DeviceLocation location) {
    setState(() {
      if (location.hasAddress) _address.text = location.address!;
      _latitude = location.latitude;
      _longitude = location.longitude;
      if (location.governorateId != null && location.cityId != null) {
        _governorate = location.governorateId;
        _area = location.cityId;
      }
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final phone = _phone.text.trim();
    widget.onSave(
      OrgProfile(
        displayName: _displayName.text,
        nameAr: _nameAr.text,
        nameEn: _nameEn.text,
        about: _about.text,
        contactEmail: _contactEmail.text,
        contactPhone: _contactPhone.text,
        websiteUrl: _website.text,
        addressDetails: _address.text,
        governorate: _governorate,
        area: _area,
        latitude: _latitude,
        longitude: _longitude,
        bankId: _bankId,
        bankAccountNumber: normalizeBankAccountNumber(_bankAccount.text),
      ),
      phone.isEmpty ? null : phone,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final optional = ' (${strings.authOptional})';
    final busy = widget.isSaving || widget.isUploadingLogo;
    final areas = RegistrationCatalog.areasFor(_governorate);

    String? required(String? value, String message) =>
        (value ?? '').trim().length < 2 ? message : null;

    return Form(
      key: _formKey,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16.r, 12.r, 16.r, 32.r),
        children: [
          OrgProfileLogoCard(
            url: widget.logoUrl,
            isUploading: widget.isUploadingLogo,
            onPick: widget.onPickLogo,
            onRemove: widget.onRemoveLogo,
          ),
          _Section(
            title: strings.orgProfileIdentitySection,
            children: [
              AppTextField(
                controller: _nameAr,
                tone: AppInputTone.light,
                label: strings.authOrgNameAr,
                prefixIcon: Icons.apartment_rounded,
                validator: (v) => required(v, strings.authOrgNameRequired),
              ),
              AppTextField(
                controller: _nameEn,
                tone: AppInputTone.light,
                label: '${strings.authOrgNameEn}$optional',
                prefixIcon: Icons.translate_rounded,
                ltr: true,
              ),
              AppTextField(
                controller: _displayName,
                tone: AppInputTone.light,
                label: strings.orgProfileAccountName,
                prefixIcon: Icons.badge_outlined,
                validator: (v) => required(v, strings.authNameRequired),
              ),
              AppTextField(
                controller: _about,
                tone: AppInputTone.light,
                label: '${strings.orgProfileAbout}$optional',
                hint: strings.orgProfileAboutHint,
                prefixIcon: Icons.notes_rounded,
                maxLines: 5,
                minLines: 3,
                validator: (v) =>
                    (v ?? '').trim().length > OrgProfile.aboutMaxLength
                    ? strings.orgProfileAboutTooLong(OrgProfile.aboutMaxLength)
                    : null,
              ),
            ],
          ),
          _Section(
            title: strings.orgProfileContactSection,
            children: [
              AppTextField(
                controller: _phone,
                tone: AppInputTone.light,
                label: '${strings.orgProfilePhoneNew}$optional',
                helperText: widget.initial.phoneMasked == null
                    ? null
                    : strings.orgProfilePhoneCurrent(
                        widget.initial.phoneMasked!,
                      ),
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                ltr: true,
                validator: (v) {
                  final phone = (v ?? '').trim();
                  if (phone.isEmpty) return null;
                  return isEgyptianMobile(phone)
                      ? null
                      : strings.authPhoneInvalid;
                },
              ),
              AppTextField(
                key: const ValueKey('org-contact-phone'),
                controller: _contactPhone,
                tone: AppInputTone.light,
                label: '${strings.orgProfileContactPhone}$optional',
                hint: '01xxxxxxxxx',
                helperText: strings.orgProfileContactPhoneHelp,
                prefixIcon: Icons.support_agent_rounded,
                keyboardType: TextInputType.phone,
                ltr: true,
                validator: (v) {
                  final phone = (v ?? '').trim();
                  if (phone.isEmpty) return null;
                  return isEgyptianMobile(phone)
                      ? null
                      : strings.authPhoneInvalid;
                },
              ),
              AppTextField(
                controller: _contactEmail,
                tone: AppInputTone.light,
                label: '${strings.authOrgContactEmail}$optional',
                prefixIcon: Icons.alternate_email_rounded,
                keyboardType: TextInputType.emailAddress,
                ltr: true,
                validator: (v) {
                  final email = (v ?? '').trim();
                  if (email.isEmpty) return null;
                  return looksLikeEmail(email)
                      ? null
                      : strings.authContactEmailInvalid;
                },
              ),
              AppTextField(
                controller: _website,
                tone: AppInputTone.light,
                label: '${strings.authWebsiteUrl}$optional',
                hint: strings.authWebsiteUrlHint,
                prefixIcon: Icons.link_rounded,
                keyboardType: TextInputType.url,
                ltr: true,
                validator: (v) {
                  final url = (v ?? '').trim();
                  if (url.isEmpty) return null;
                  return looksLikeHttpUrl(url) ? null : strings.authInvalidUrl;
                },
              ),
            ],
          ),
          _Section(
            title: strings.orgProfileLocationSection,
            children: [
              AppDropdownField<String>(
                key: ValueKey('gov-$_governorate'),
                initialValue: _governorate,
                tone: AppInputTone.light,
                label: strings.authGovernorate,
                prefixIcon: Icons.map_outlined,
                items: [
                  for (final option in RegistrationCatalog.governorates)
                    DropdownMenuItem(
                      value: option.id,
                      child: Text(option.label(strings.isArabic)),
                    ),
                ],
                onChanged: (value) => setState(() {
                  if (value == _governorate) return;
                  _governorate = value;
                  _area = null;
                }),
                validator: (v) =>
                    v == null ? strings.authGovernorateRequired : null,
              ),
              AppDropdownField<String>(
                key: ValueKey('city-$_governorate-$_area'),
                initialValue: _area,
                tone: AppInputTone.light,
                label: strings.authCity,
                prefixIcon: Icons.location_city_rounded,
                enabled: _governorate != null,
                items: [
                  for (final option in areas)
                    DropdownMenuItem(
                      value: option.id,
                      child: Text(option.label(strings.isArabic)),
                    ),
                ],
                onChanged: (value) => setState(() => _area = value),
                validator: (v) => v == null ? strings.authCityRequired : null,
              ),
              AppTextField(
                controller: _address,
                tone: AppInputTone.light,
                label: strings.authOrgAddress,
                prefixIcon: Icons.place_outlined,
                maxLines: 2,
                minLines: 2,
                validator: (v) => (v ?? '').trim().isEmpty && _latitude == null
                    ? strings.authOrgAddressRequired
                    : null,
              ),
              CurrentLocationButton(
                tone: AppInputTone.light,
                onLocated: _applyLocation,
              ),
              if (_latitude != null)
                _Hint(
                  icon: Icons.check_circle_rounded,
                  text: strings.orgProfileLocationSaved,
                ),
            ],
          ),
          _Section(
            title: strings.orgProfileBankSection,
            children: [
              _Hint(icon: Icons.sync_rounded, text: strings.orgProfileBankNote),
              AppDropdownField<String>(
                initialValue: _bankId,
                tone: AppInputTone.light,
                label: '${strings.authBankName}$optional',
                prefixIcon: Icons.account_balance_outlined,
                items: [
                  for (final bank in RegistrationCatalog.banks)
                    DropdownMenuItem(
                      value: bank.id,
                      child: Text(bank.label(strings.isArabic)),
                    ),
                ],
                onChanged: (value) => setState(() => _bankId = value),
                validator: (v) =>
                    v == null &&
                        normalizeBankAccountNumber(_bankAccount.text).isNotEmpty
                    ? strings.authBankRequired
                    : null,
              ),
              AppTextField(
                controller: _bankAccount,
                tone: AppInputTone.light,
                label: '${strings.authBankAccountNumber}$optional',
                prefixIcon: Icons.account_balance_wallet_outlined,
                keyboardType: TextInputType.number,
                ltr: true,
                validator: (v) {
                  final digits = normalizeBankAccountNumber(v ?? '');
                  if (digits.isEmpty) {
                    return _bankId == null
                        ? null
                        : strings.authBankAccountRequired;
                  }
                  return isValidBankAccountNumber(digits)
                      ? null
                      : strings.authBankAccountInvalid;
                },
              ),
            ],
          ),
          _Hint(
            icon: Icons.verified_user_outlined,
            text: strings.orgProfileReviewNote,
          ),
          SizedBox(height: 16.r),
          FilledButton.icon(
            onPressed: busy ? null : _submit,
            icon: widget.isSaving
                ? SizedBox(
                    width: 18.r,
                    height: 18.r,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save_rounded),
            label: Text(strings.orgProfileSave),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 14.r),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(
              color: AppColors.text,
              fontSize: 14.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          for (final child in children) ...[SizedBox(height: 12.r), child],
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10.r),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16.r, color: AppColors.primary),
          SizedBox(width: 6.r),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 12.sp,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
