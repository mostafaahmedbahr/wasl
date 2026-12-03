import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/auth_error_banner.dart';
import 'package:wasl/features/register/presentation/cubit/register_cubit.dart';
import 'package:wasl/features/register/presentation/models/register_form_data.dart';
import 'package:wasl/features/register/presentation/states/register_state.dart';
import 'package:wasl/features/register/presentation/widgets/register_donor_fields.dart';
import 'package:wasl/features/register/presentation/widgets/register_login_prompt.dart';
import 'package:wasl/features/register/presentation/widgets/register_organization_logo.dart';
import 'package:wasl/features/register/presentation/widgets/register_section_label.dart';
import 'package:wasl/features/register/presentation/widgets/register_terms_field.dart';
import '../../../../core/widgets/auth_panel.dart';
import '../../../../core/widgets/auth_primary_button.dart';
import '../../../../core/widgets/auth_text_field.dart';

/// Third sign-up step: organization details (logo, name, email, address) for
/// charity organizers, or personal donation details (date of birth, gender,
/// interests, terms) for individual donors (REG-3, REG-6).
class RegisterDetailsStep extends StatefulWidget {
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

  @override
  State<RegisterDetailsStep> createState() => _RegisterDetailsStepState();
}

class _RegisterDetailsStepState extends State<RegisterDetailsStep> {
  RegisterFormData get _form => widget.form;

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
      // Logo uploaded successfully
    }
  }

  bool looksLikeEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final strings = context.strings;
    // Charity organizers collect organization data (logo + registry details);
    // individual donors collect their own personal data instead.
    final bool isCharity = widget.state.isCharity;

    return Column(
      key: const ValueKey('register-details'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.authStepOf(3, RegisterState.totalSteps),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.accent,
            fontSize: screen.sp(12),
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        SizedBox(height: screen.sp(6)),
        Text(
          strings.authExtraTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplash,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: screen.sp(6)),
        Text(
          strings.authExtraSubtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.onSplashMuted.withValues(alpha: 0.8),
            fontSize: 13,
            height: 1.5,
          ),
        ),
        SizedBox(height: screen.sp(18)),
        AuthPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.state.isCharity) ...[
                // Organization Logo
                RegisterOrganizationLogo(
                  url: widget.state.organizationLogoUrl,
                  isUploading: widget.state.isUploadingImage,
                  onPick: _pickLogo,
                ),
                SizedBox(height: screen.sp(16)),
                RegisterSectionLabel(strings.authCharitySection),
                AuthTextField(
                  controller: _form.organizationNameAr,
                  label: strings.authOrgNameAr,
                  hint: strings.authOrgNameArHint,
                  prefixIcon: Icons.apartment_rounded,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) return strings.authOrgNameRequired;
                    return null;
                  },
                ),
                SizedBox(height: screen.sp(12)),
                AuthTextField(
                  controller: _form.organizationNameEn,
                  label: '${strings.authOrgNameEn} (${strings.authOptional})',
                  prefixIcon: Icons.translate_rounded,
                  ltr: true,
                  textCapitalization: TextCapitalization.words,
                ),
                SizedBox(height: screen.sp(12)),
                AuthTextField(
                  controller: _form.email,
                  label: strings.authEmail,
                  hint: strings.authEmailHint,
                  prefixIcon: Icons.alternate_email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  ltr: true,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty) return strings.authEmailRequired;
                    if (!looksLikeEmail(email)) return strings.authEmailInvalid;
                    return null;
                  },
                ),
                SizedBox(height: screen.sp(12)),
                AuthTextField(
                  controller: _form.organizationAddress,
                  label: strings.authOrgAddress,
                  hint: strings.authOrgAddressHint,
                  prefixIcon: Icons.place_outlined,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 2,
                  minLines: 2,
                  validator: (value) {
                    final hasAddress = (value ?? '').trim().isNotEmpty;
                    if (!hasAddress) return strings.authOrgAddressRequired;
                    return null;
                  },
                ),
              ],
              if (!widget.state.isCharity) ...[
                RegisterDonorFields(form: _form),
                RegisterTermsField(
                  initialValue: _form.termsAccepted,
                  onChanged: (value) => setState(() => _form.termsAccepted = value),
                ),
              ],

              if (widget.state.errorCode != null) ...[
                SizedBox(height: screen.sp(12)),
                AuthErrorBanner(
                  message: strings.authError(widget.state.errorCode),
                ),
              ],
              SizedBox(height: screen.sp(16)),
              if (widget.state.isCharity) ...[
                AuthPrimaryButton(
                  label: strings.authContinue,
                  icon: Icons.arrow_forward_rounded,
                  onPressed: widget.onContinue,
                ),
              ],
              if (!widget.state.isCharity) ...[
                AuthPrimaryButton(
                  label: strings.authSubmit,
                  isLoading: widget.state.isSubmitting,
                  onPressed: widget.onSubmit,
                  icon: Icons.person_add_alt_1_rounded,
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: screen.sp(16)),
        RegisterLoginPrompt(onPressed: widget.onLogin),
      ],
    );
  }
}
