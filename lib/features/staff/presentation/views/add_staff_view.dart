import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/org_membership.dart';
import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/staff_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/validators/input_validators.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/core/widgets/obscure_toggle_builder.dart';
import 'package:wasl/features/staff/data/models/new_staff_member.dart';
import 'package:wasl/features/staff/data/repos/staff_repository.dart';
import 'package:wasl/features/staff/presentation/view_model/cubit/add_staff_cubit.dart';
import 'package:wasl/features/staff/presentation/view_model/states/add_staff_state.dart';
import 'package:wasl/features/staff/presentation/widgets/staff_role_sheet.dart';

/// Opens a staff account: name, email, temporary password and role. Pops
/// the new membership once it exists.
class AddStaffView extends StatelessWidget {
  const AddStaffView({required this.repository, super.key});

  final StaffRepository repository;

  static Route<OrgMembership> route({required StaffRepository repository}) =>
      MaterialPageRoute<OrgMembership>(
        builder: (_) => AddStaffView(repository: repository),
      );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddStaffCubit(repository),
      child: const _AddStaffScreen(),
    );
  }
}

class _AddStaffScreen extends StatefulWidget {
  const _AddStaffScreen();

  @override
  State<_AddStaffScreen> createState() => _AddStaffScreenState();
}

/// Stateful only to own the text controllers and the form key.
class _AddStaffScreenState extends State<_AddStaffScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_form.currentState?.validate() ?? false)) return;
    context.read<AddStaffCubit>().submit(
      displayName: _name.text,
      email: _email.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocConsumer<AddStaffCubit, AddStaffState>(
      listener: (context, state) {
        final created = state.created;
        if (state.status == AddStaffStatus.saved && created != null) {
          AppToast.show(context, message: strings.staffCreated(created.email));
          _password.clear();
          Navigator.of(context).pop(created);
        } else if (state.status == AddStaffStatus.failure) {
          AppToast.error(context, message: strings.staffError(state.errorCode));
        }
      },
      builder: (context, state) {
        final saving = state.isSaving;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(title: Text(strings.staffAdd)),
          body: Form(
            key: _form,
            child: ListView(
              padding: EdgeInsets.all(16.r),
              children: [
                Text(
                  strings.staffFormIntro,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12.5.sp,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 16.r),
                AppTextField(
                  key: const ValueKey('staff-name'),
                  tone: AppInputTone.light,
                  controller: _name,
                  label: strings.staffNameLabel,
                  prefixIcon: Icons.person_outline_rounded,
                  enabled: !saving,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    final length = (value ?? '').trim().length;
                    return length < NewStaffMember.nameMin ||
                            length > NewStaffMember.nameMax
                        ? strings.staffNameInvalid
                        : null;
                  },
                ),
                SizedBox(height: 12.r),
                AppTextField(
                  key: const ValueKey('staff-email'),
                  tone: AppInputTone.light,
                  controller: _email,
                  label: strings.staffEmailLabel,
                  prefixIcon: Icons.alternate_email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  ltr: true,
                  enabled: !saving,
                  validator: (value) => looksLikeEmail(value ?? '')
                      ? null
                      : strings.authEmailInvalid,
                ),
                SizedBox(height: 12.r),
                ObscureToggleBuilder(
                  builder: (context, obscure, toggle) => AppTextField(
                    key: const ValueKey('staff-password'),
                    tone: AppInputTone.light,
                    controller: _password,
                    label: strings.staffPasswordLabel,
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
                SizedBox(height: 18.r),
                Text(
                  strings.staffRoleLabel,
                  style: TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w800,
                    fontSize: 14.sp,
                  ),
                ),
                StaffRoleList(
                  selected: state.role,
                  enabled: !saving,
                  onSelected: context.read<AddStaffCubit>().pickRole,
                ),
                SizedBox(height: 16.r),
                FilledButton.icon(
                  key: const ValueKey('staff-submit'),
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
                      : const Icon(Icons.person_add_alt_1_rounded),
                  label: Text(strings.staffCreate),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
