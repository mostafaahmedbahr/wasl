import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/staff_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/validators/input_validators.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/core/widgets/obscure_toggle_builder.dart';
import 'package:wasl/features/staff/data/repos/staff_password_repository.dart';
import 'package:wasl/features/staff/presentation/view_model/cubit/set_password_cubit.dart';
import 'package:wasl/features/staff/presentation/view_model/states/set_password_state.dart';

/// Shown in place of the app while a staff member still has the temporary
/// password the charity gave them (docs v1.9). [onDone] receives the user
/// without the flag; [onSignOut] leaves without changing it.
class SetPasswordView extends StatelessWidget {
  const SetPasswordView({
    required this.user,
    required this.onDone,
    this.onSignOut,
    this.repository,
    super.key,
  });

  final AppUser user;
  final ValueChanged<AppUser> onDone;
  final VoidCallback? onSignOut;
  final StaffPasswordRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          SetPasswordCubit(repository ?? sl<StaffPasswordRepository>()),
      child: _SetPasswordScreen(
        user: user,
        onDone: onDone,
        onSignOut: onSignOut,
      ),
    );
  }
}

class _SetPasswordScreen extends StatefulWidget {
  const _SetPasswordScreen({
    required this.user,
    required this.onDone,
    required this.onSignOut,
  });

  final AppUser user;
  final ValueChanged<AppUser> onDone;
  final VoidCallback? onSignOut;

  @override
  State<_SetPasswordScreen> createState() => _SetPasswordScreenState();
}

/// Stateful only to own the text controllers and the form key.
class _SetPasswordScreenState extends State<_SetPasswordScreen> {
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_form.currentState?.validate() ?? false)) return;
    context.read<SetPasswordCubit>().save(_password.text);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocConsumer<SetPasswordCubit, SetPasswordState>(
      listener: (context, state) {
        if (state.status == SetPasswordStatus.saved) {
          _password.clear();
          _confirm.clear();
          widget.onDone(widget.user.copyWith(passwordTemporary: false));
        } else if (state.status == SetPasswordStatus.failure) {
          AppToast.error(context, message: strings.staffError(state.errorCode));
        }
      },
      builder: (context, state) {
        final saving = state.isSaving;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Text(strings.staffSetPasswordTitle),
            actions: [
              if (widget.onSignOut != null)
                TextButton(
                  key: const ValueKey('set-password-sign-out'),
                  onPressed: saving ? null : widget.onSignOut,
                  child: Text(strings.staffSignOut),
                ),
            ],
          ),
          body: Form(
            key: _form,
            child: ListView(
              padding: EdgeInsets.all(16.r),
              children: [
                Text(
                  strings.staffSetPasswordIntro(
                    widget.user.orgDisplayName ?? '',
                  ),
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 13.sp,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 16.r),
                ObscureToggleBuilder(
                  builder: (context, obscure, toggle) => AppTextField(
                    key: const ValueKey('set-password-new'),
                    tone: AppInputTone.light,
                    controller: _password,
                    label: strings.staffNewPassword,
                    helperText: strings.authPasswordRequirements,
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: obscure,
                    onToggleObscure: toggle,
                    ltr: true,
                    enabled: !saving,
                    validator: (value) => isStrongPassword(value ?? '')
                        ? null
                        : strings.authPasswordValidator,
                  ),
                ),
                SizedBox(height: 12.r),
                ObscureToggleBuilder(
                  builder: (context, obscure, toggle) => AppTextField(
                    key: const ValueKey('set-password-confirm'),
                    tone: AppInputTone.light,
                    controller: _confirm,
                    label: strings.staffConfirmPassword,
                    prefixIcon: Icons.lock_reset_rounded,
                    obscureText: obscure,
                    onToggleObscure: toggle,
                    ltr: true,
                    enabled: !saving,
                    validator: (value) => value == _password.text
                        ? null
                        : strings.authPasswordMismatch,
                  ),
                ),
                SizedBox(height: 20.r),
                FilledButton.icon(
                  key: const ValueKey('set-password-submit'),
                  onPressed: saving ? null : _submit,
                  icon: saving
                      ? SizedBox(
                          width: 16.r,
                          height: 16.r,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_rounded),
                  label: Text(strings.staffSavePassword),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
