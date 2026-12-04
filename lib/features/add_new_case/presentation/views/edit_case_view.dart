import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/add_case_strings.dart';
import 'package:wasl/core/lang/case_manage_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/validators/egypt_validators.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/features/add_new_case/data/repos/add_new_case_repository.dart';
import 'package:wasl/features/add_new_case/presentation/view_model/cubit/edit_case_cubit.dart';
import 'package:wasl/features/add_new_case/presentation/view_model/states/add_case_form_data.dart';
import 'package:wasl/features/add_new_case/presentation/view_model/states/edit_case_state.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_form_card.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/steps/case_address_step.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/steps/case_assessment_step.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/steps/case_family_step.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/steps/case_needs_step.dart';

/// Edits a registered case with the registration form's stages (HH-7).
/// Pops `true` once saved.
class EditCaseView extends StatelessWidget {
  const EditCaseView({required this.householdCase, this.repository, super.key});

  final HouseholdCase householdCase;

  /// Optional injection for tests; the app resolves from `sl`.
  final AddNewCaseRepository? repository;

  static Route<bool> route(
    HouseholdCase householdCase, {
    AddNewCaseRepository? repository,
  }) => MaterialPageRoute<bool>(
    builder: (_) =>
        EditCaseView(householdCase: householdCase, repository: repository),
  );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EditCaseCubit(
        repository ?? sl<AddNewCaseRepository>(),
        householdCase,
      ),
      child: const _EditCaseScreen(),
    );
  }
}

class _EditCaseScreen extends StatefulWidget {
  const _EditCaseScreen();

  @override
  State<_EditCaseScreen> createState() => _EditCaseScreenState();
}

/// Stateful only to own the [Form] key; every change flows through
/// [EditCaseCubit].
class _EditCaseScreenState extends State<_EditCaseScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();

  void _save() {
    if (!(_form.currentState?.validate() ?? false)) {
      AppToast.error(context, message: context.stringsNow.caseEditInvalid);
      return;
    }
    context.read<EditCaseCubit>().save();
  }

  void _onNotice(BuildContext context, EditCaseState state) {
    final strings = context.stringsNow;
    switch (state.notice!) {
      case EditCaseNotice.saved:
        AppToast.show(context, message: strings.caseEditSavedToast);
        Navigator.of(context).pop(true);
      case EditCaseNotice.failed:
        AppToast.error(
          context,
          message: strings.caseManageError(state.errorCode),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final cubit = context.read<EditCaseCubit>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(strings.caseEditTitle),
        backgroundColor: AppColors.background,
      ),
      body: BlocConsumer<EditCaseCubit, EditCaseState>(
        listenWhen: (previous, current) =>
            current.notice != null &&
            previous.noticeSerial != current.noticeSerial,
        listener: _onNotice,
        builder: (context, state) {
          final form = cubit.form;
          // A Column, not a ListView: every field must be built so the
          // form validates all of them.
          return Form(
            key: _form,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(14.r, 8.r, 14.r, 32.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Locked(
                    name: form.fullName.text,
                    last4: cubit.original.nationalIdLast4,
                    code: cubit.original.caseCode,
                  ),
                  SizedBox(height: 12.r),
                  _ContactCard(form: form),
                  SizedBox(height: 12.r),
                  CaseAddressStep(form: form, onFormChanged: cubit.changed),
                  SizedBox(height: 12.r),
                  CaseFamilyStep(form: form, onFormChanged: cubit.changed),
                  SizedBox(height: 12.r),
                  CaseAssessmentStep(form: form, onFormChanged: cubit.changed),
                  SizedBox(height: 12.r),
                  CaseNeedsStep(form: form, onFormChanged: cubit.changed),
                  SizedBox(height: 20.r),
                  FilledButton.icon(
                    key: const ValueKey('edit-case-save'),
                    style: FilledButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14.r),
                    ),
                    onPressed: state.isSaving ? null : _save,
                    icon: state.isSaving
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_rounded),
                    label: Text(strings.caseEditSave),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Identity fields, shown but not editable.
class _Locked extends StatelessWidget {
  const _Locked({required this.name, required this.last4, required this.code});

  final String name;
  final String last4;
  final String code;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lock_outline_rounded,
            color: AppColors.primary,
            size: 18.r,
          ),
          SizedBox(width: 8.r),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$name · $code · ••••$last4',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.r),
                Text(
                  strings.caseEditLocked,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12.sp,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.form});

  final AddCaseFormData form;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return CaseFormCard(
      title: strings.caseEditContactTitle,
      icon: Icons.phone_outlined,
      children: [
        CaseResponsiveRow(
          first: AppTextField(
            key: const ValueKey('edit-case-phone'),
            tone: AppInputTone.light,
            controller: form.primaryPhone,
            label: strings.addCasePrimaryPhone,
            hint: strings.addCasePrimaryPhoneHint,
            prefixIcon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            ltr: true,
            validator: (value) {
              final phone = value?.trim() ?? '';
              if (phone.isEmpty) return strings.addCasePrimaryPhoneRequired;
              if (!isEgyptianMobile(phone)) return strings.addCasePhoneInvalid;
              return null;
            },
          ),
          second: AppTextField(
            tone: AppInputTone.light,
            controller: form.alternatePhone,
            label:
                '${strings.addCaseAlternatePhone} (${strings.addCaseOptional})',
            prefixIcon: Icons.phone_iphone_rounded,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            ltr: true,
            validator: (value) {
              final phone = value?.trim() ?? '';
              if (phone.isEmpty) return null;
              if (!isEgyptianMobile(phone)) {
                return strings.addCaseAlternatePhoneInvalid;
              }
              return null;
            },
          ),
        ),
      ],
    );
  }
}
