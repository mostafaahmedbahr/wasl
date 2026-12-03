import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// Terms and privacy acceptance, validated as part of the form.
class RegisterTermsField extends StatelessWidget {
  const RegisterTermsField({
    required this.initialValue,
    required this.onChanged,
    super.key,
  });

  final bool initialValue;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return FormField<bool>(
      initialValue: initialValue,
      validator: (value) => value == true ? null : strings.authTermsRequired,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Wrap CheckboxListTile in Material to fix ink splash visibility
            Material(
              color: Colors.transparent,
              child: CheckboxListTile(
                value: field.value ?? false,
                onChanged: (value) {
                  field.didChange(value);
                  onChanged(value ?? false);
                },
                contentPadding: EdgeInsets.zero,
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.accent,
                checkColor: AppColors.onAccent,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                title: Text(
                  strings.authTerms,
                  style: TextStyle(
                    color: AppColors.onSplashMuted.withValues(alpha: 0.9),
                    fontSize: 12.5.sp,
                    height: 1.4,
                  ),
                ),
              ),
            ),
            if (field.hasError) ...[
              SizedBox(height: 4.sp),
              Text(
                field.errorText!,
                style: TextStyle(
                  color: AppColors.onSplashError,
                  fontSize: 11.5.sp,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
