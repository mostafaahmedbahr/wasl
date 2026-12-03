import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/validators/input_validators.dart';
import '../../../../core/auth/presentation/auth_strings.dart';
import '../models/register_form_data.dart';

/// Widget for organization website URL field.
class RegisterWebsiteUrl extends StatelessWidget {
  const RegisterWebsiteUrl({required this.form, super.key});

  final RegisterFormData form;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return AppTextField(
      controller: form.organizationWebsiteUrl,
      label: '${strings.authWebsiteUrl} (${strings.authOptional})',
      hint: strings.authWebsiteUrlHint,
      prefixIcon: Icons.link_rounded,
      keyboardType: TextInputType.url,
      textInputAction: TextInputAction.done,
      ltr: true,
      validator: (value) {
        final text = (value ?? '').trim();
        if (text.isEmpty) return null;
        return looksLikeHttpUrl(text) ? null : strings.authInvalidUrl;
      },
    );
  }
}
