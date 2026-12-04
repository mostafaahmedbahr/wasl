import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/core/widgets/app_error_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/location/data/models/device_location.dart';
import 'package:wasl/core/location/presentation/widgets/current_location_button.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/validators/input_validators.dart';
import 'package:wasl/features/register/presentation/cubit/register_cubit.dart';
import 'package:wasl/features/register/presentation/cubit/register_form_cubit.dart';
import 'package:wasl/features/register/presentation/models/register_form_data.dart';
import 'package:wasl/features/register/presentation/states/register_state.dart';
import 'package:wasl/features/register/presentation/widgets/register_donor_fields.dart';
import 'package:wasl/features/register/presentation/widgets/register_login_prompt.dart';
import 'package:wasl/features/register/presentation/widgets/register_organization_logo.dart';
import 'package:wasl/features/register/presentation/widgets/register_section_label.dart';
import 'package:wasl/features/register/presentation/widgets/register_terms_field.dart';
import '../../../../core/widgets/auth_panel.dart';
import '../../../../core/widgets/auth_primary_button.dart';

/// Third sign-up step: organization details (logo, name, email, address) for
/// charity organizers, or personal donation details (date of birth, gender,
/// interests, terms) for individual donors (REG-3, REG-6).
class RegisterDetailsStep extends StatelessWidget {
  const RegisterDetailsStep({
    required this.form,
    required this.state,
    required this.onContinue,
    required this.onSubmit,
    required this.onChangeType,
    required this.onLogin,
    super.key,
  });

  final RegisterFormData form;
  final RegisterState state;
  final VoidCallback onContinue;
  final VoidCallback onSubmit;
  final VoidCallback onChangeType;
  final VoidCallback onLogin;

  Future<void> _pickLogo(BuildContext context) async {
    final cubit = context.read<RegisterCubit>();
    if (cubit.state.isUploadingImage) return;

    final XFile? file;
    try {
      file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
      );
    } catch (_) {
      // PlatformException when photo access is denied or the plugin fails.
      cubit.logoPickFailed();
      return;
    }
    if (file == null) return;
    await cubit.uploadOrganizationLogo(file);
  }

  /// Fills the address from the device location and stores its coordinates;
  /// a matched governorate and city also update the dropdown selections.
  void _applyLocation(BuildContext context, DeviceLocation location) {
    final formCubit = context.read<RegisterFormCubit>();
    if (location.hasAddress) form.organizationAddress.text = location.address!;
    formCubit.setLocation(
      latitude: location.latitude,
      longitude: location.longitude,
    );

    // Only a full governorate + city match replaces the account-step
    // choice; a governorate alone would clear the city and block submit.
    final governorateId = location.governorateId;
    final cityId = location.cityId;
    if (governorateId == null || cityId == null) return;
    formCubit
      ..selectGovernorate(governorateId)
      ..selectArea(cityId);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Column(
      key: const ValueKey('register-details'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.authStepOf(state.stepNumber, state.totalSteps),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.accent,
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        SizedBox(height: 6.sp),
        Text(
          strings.authExtraTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplash,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 6.sp),
        Text(
          strings.authExtraSubtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplashMuted.withValues(alpha: 0.8),
            fontSize: 13,
            height: 1.5,
          ),
        ),
        SizedBox(height: 18.sp),
        AuthPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.isCharity) ...[
                // Organization Logo
                RegisterOrganizationLogo(
                  url: state.organizationLogoUrl,
                  isUploading: state.isUploadingImage,
                  errorCode: state.logoErrorCode,
                  onPick: () => _pickLogo(context),
                  onRemove: context
                      .read<RegisterCubit>()
                      .removeOrganizationLogo,
                  onDismissError: context
                      .read<RegisterCubit>()
                      .dismissLogoError,
                ),
                SizedBox(height: 16.sp),
                RegisterSectionLabel(strings.authCharitySection),
                AppTextField(
                  controller: form.organizationNameAr,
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
                SizedBox(height: 12.sp),
                AppTextField(
                  controller: form.organizationNameEn,
                  label: '${strings.authOrgNameEn} (${strings.authOptional})',
                  prefixIcon: Icons.translate_rounded,
                  ltr: true,
                  textCapitalization: TextCapitalization.words,
                ),
                SizedBox(height: 12.sp),
                // Public contact address of the charity (organizationProfile
                // .contactEmail). Separate from the sign-in email entered in
                // the account step, which it must never overwrite.
                AppTextField(
                  controller: form.organizationContactEmail,
                  label:
                      '${strings.authOrgContactEmail} (${strings.authOptional})',
                  hint: strings.authOrgContactEmailHint,
                  prefixIcon: Icons.alternate_email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  ltr: true,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty) return null;
                    if (!looksLikeEmail(email)) {
                      return strings.authContactEmailInvalid;
                    }
                    return null;
                  },
                ),
                SizedBox(height: 12.sp),
                AppTextField(
                  controller: form.organizationAddress,
                  label: strings.authOrgAddress,
                  hint: strings.authOrgAddressHint,
                  prefixIcon: Icons.place_outlined,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 2,
                  minLines: 2,
                  validator: (value) {
                    // REG-10: a written address or device coordinates.
                    final hasAddress = (value ?? '').trim().isNotEmpty;
                    final hasLocation = context
                        .read<RegisterFormCubit>()
                        .state
                        .hasLocation;
                    if (!hasAddress && !hasLocation) {
                      return strings.authOrgAddressRequired;
                    }
                    return null;
                  },
                ),
                CurrentLocationButton(
                  onLocated: (location) => _applyLocation(context, location),
                ),
              ],
              if (!state.isCharity) ...[
                RegisterDonorFields(form: form),
                RegisterTermsField(
                  initialValue: context
                      .read<RegisterFormCubit>()
                      .state
                      .termsAccepted,
                  onChanged: context.read<RegisterFormCubit>().setTermsAccepted,
                ),
              ],

              if (state.errorCode != null) ...[
                SizedBox(height: 12.sp),
                AppErrorBanner(message: strings.authError(state.errorCode)),
              ],
              SizedBox(height: 16.sp),
              if (state.isCharity) ...[
                AuthPrimaryButton(
                  label: strings.authContinue,
                  icon: Icons.arrow_forward_rounded,
                  onPressed: onContinue,
                ),
              ],
              if (!state.isCharity) ...[
                AuthPrimaryButton(
                  label: strings.authSubmit,
                  isLoading: state.isSubmitting,
                  onPressed: onSubmit,
                  icon: Icons.person_add_alt_1_rounded,
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: 16.sp),
        RegisterLoginPrompt(onPressed: onLogin),
      ],
    );
  }
}
