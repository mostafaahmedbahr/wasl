import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/core/widgets/app_image_source_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/features/add_new_case/data/models/case_draft.dart';
import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/features/edit_requests/presentation/views/edit_request_form_view.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/services/cloudinary_service.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/add_new_case/data/repos/add_new_case_repository.dart';
import 'package:wasl/core/lang/add_case_strings.dart';
import 'package:wasl/features/add_new_case/presentation/view_model/cubit/add_case_cubit.dart';
import 'package:wasl/features/add_new_case/presentation/view_model/cubit/add_case_form_cubit.dart';
import 'package:wasl/features/add_new_case/presentation/view_model/states/add_case_form_data.dart';
import 'package:wasl/features/add_new_case/presentation/view_model/states/add_case_state.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_bottom_bar.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_header.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_success_panel.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/steps/case_address_step.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/steps/case_assessment_step.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/steps/case_basics_step.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/steps/case_documents_step.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/steps/case_family_step.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/steps/case_needs_step.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/steps/case_review_step.dart';

/// Step-by-step household-case creation flow (see [CaseFormStep]).
class AddNewCaseView extends StatelessWidget {
  const AddNewCaseView({
    required this.user,
    this.repository,
    this.imageUploader,
    super.key,
  });

  final AppUser user;

  /// Optional injection for tests; the app provides the Firestore adapter.
  final AddNewCaseRepository? repository;

  /// Optional uploader injection; defaults to the Cloudinary adapter.
  final ImageUploader? imageUploader;

  /// Opens the flow as its own page (from the dashboard or the cases list).
  static Route<void> route(AppUser user) => MaterialPageRoute<void>(
    builder: (_) => Scaffold(body: AddNewCaseView(user: user)),
  );

  @override
  Widget build(BuildContext context) {
    final caseRepository = repository ?? sl<AddNewCaseRepository>();

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AddCaseCubit(
            caseRepository,
            imageUploader: imageUploader ?? sl<ImageUploader>(),
          ),
        ),
        BlocProvider(
          create: (_) => AddCaseFormCubit(employeeName: user.displayName),
        ),
      ],
      child: _AddCaseScreen(user: user),
    );
  }
}

class _AddCaseScreen extends StatefulWidget {
  const _AddCaseScreen({required this.user});

  final AppUser user;

  @override
  State<_AddCaseScreen> createState() => _AddCaseScreenState();
}

/// Stateful only to own the [ImagePicker] and the [Form] key; every UI
/// change flows through [AddCaseFormCubit] / [AddCaseCubit].
class _AddCaseScreenState extends State<_AddCaseScreen> {
  final ImagePicker _picker = ImagePicker();
  final Map<int, GlobalKey<FormState>> _formKeys = {};

  AddCaseFormCubit get _formCubit => context.read<AddCaseFormCubit>();
  AddCaseFormData get _form => _formCubit.form;

  GlobalKey<FormState> get _formKey => _formKeys.putIfAbsent(
    _formCubit.state.generation,
    GlobalKey<FormState>.new,
  );

  void _onNationalIdChanged(String value) {
    _formCubit.updateNationalId(value);
    context.read<AddCaseCubit>().checkDuplicates(value);
  }

  /// MATCH-4 / OWN-1: the family belongs to another charity; ask it.
  void _requestEdit(CaseDuplicate match) {
    final user = widget.user;
    final orgName = [
      user.organizationNameAr,
      user.organizationNameEn,
      user.displayName,
    ].firstWhere((name) => (name ?? '').trim().length >= 2, orElse: () => '')!;
    Navigator.of(context).push(
      EditRequestFormView.route(
        EditRequestDraft(
          householdId: match.id,
          caseCode: match.caseCode,
          nationalIdHash: match.nationalIdHash,
          ownerOrgId: match.ownerOrgId ?? '',
          requesterOrgName: orgName.trim(),
          note: '',
          reason: '',
        ),
      ),
    );
  }

  void _retryDuplicates() {
    context.read<AddCaseCubit>().checkDuplicates(_form.nationalId.text);
  }

  Future<void> _pickImage(CaseImageSlot slot) async {
    if (_formCubit.state.isPickingImage) return;

    final choice = await showAppImageSourceSheet(
      context,
      canRemove: _form.imageFor(slot) != null,
    );
    if (choice == null || !mounted) return;
    if (choice == AppImageSourceChoice.remove) {
      _removeImage(slot);
      return;
    }
    final source = choice.source!;
    if (!_formCubit.startPickingImage()) return;

    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 82,
        maxWidth: 1800,
      );
      if (file != null && mounted) _formCubit.setImage(slot, file);
    } catch (_) {
      if (mounted) {
        AppToast.error(
          context,
          message: context.stringsNow.addCaseImagePickFailed,
        );
      }
    } finally {
      if (mounted) _formCubit.finishPickingImage();
    }
  }

  void _removeImage(CaseImageSlot slot) => _formCubit.setImage(slot, null);

  void _goNext() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context.read<AddCaseCubit>().next();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context.read<AddCaseCubit>().submit(_form);
  }

  void _back() {
    FocusScope.of(context).unfocus();
    context.read<AddCaseCubit>().back();
  }

  void _reset() {
    _formKeys.clear();
    _formCubit.reset();
    context.read<AddCaseCubit>().reset();
  }

  @override
  Widget build(BuildContext context) {
    // Save errors and success are reported as toasts, like the rest of the
    // app; field problems stay inline under each field.
    return BlocListener<AddCaseCubit, AddCaseState>(
      listenWhen: (previous, current) =>
          (current.errorCode != null &&
              previous.errorCode != current.errorCode) ||
          (current.isSuccess && !previous.isSuccess),
      listener: (context, state) {
        final strings = context.stringsNow;
        if (state.isSuccess) {
          AppToast.show(
            context,
            message: strings.addCaseSavedToast(state.createdCase!.caseCode),
          );
        } else {
          AppToast.error(
            context,
            message: strings.addCaseError(state.errorCode),
          );
        }
      },
      child: BlocBuilder<AddCaseCubit, AddCaseState>(
        builder: (context, state) {
          // Rebuild on every form mutation as well as on flow changes.
          context.watch<AddCaseFormCubit>();
          if (state.isSuccess) {
            return CaseSuccessPanel(
              createdCase: state.createdCase!,
              fullName: _form.fullName.text,
              onAddAnother: _reset,
            );
          }

          return ColoredBox(
            color: AppColors.background,
            child: Column(
              children: [
                CaseHeader(step: state.step),
                Expanded(
                  child: AbsorbPointer(
                    absorbing: state.isSaving,
                    child: Form(
                      key: _formKey,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(14.r, 14.r, 14.r, 20.r),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              child: KeyedSubtree(
                                key: ValueKey(state.step),
                                child: _buildStep(context, state),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                CaseBottomBar(
                  onBack: _back,
                  onNext: state.isReviewStep ? _submit : _goNext,
                  isReview: state.isReviewStep,
                  isSaving: state.isSaving,
                  backEnabled: !state.isFirstStep,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStep(BuildContext context, AddCaseState state) {
    return switch (state.step) {
      CaseFormStep.basics => CaseBasicsStep(
        form: _form,
        state: state,
        onFormChanged: _formCubit.changed,
        onNationalIdChanged: _onNationalIdChanged,
        onDateOfBirthChanged: _formCubit.setDateOfBirth,
        onRetryDuplicates: _retryDuplicates,
        onRequestEdit: _requestEdit,
      ),
      CaseFormStep.address => CaseAddressStep(
        form: _form,
        onFormChanged: _formCubit.changed,
      ),
      CaseFormStep.family => CaseFamilyStep(
        form: _form,
        onFormChanged: _formCubit.changed,
      ),
      CaseFormStep.assessment => CaseAssessmentStep(
        form: _form,
        onFormChanged: _formCubit.changed,
      ),
      CaseFormStep.needs => CaseNeedsStep(
        form: _form,
        onFormChanged: _formCubit.changed,
      ),
      CaseFormStep.documents => CaseDocumentsStep(
        form: _form,
        onPickImage: _pickImage,
        onRemoveImage: _removeImage,
      ),
      CaseFormStep.review => CaseReviewStep(
        form: _form,
        onFormChanged: _formCubit.changed,
        onEditStep: context.read<AddCaseCubit>().goToStep,
      ),
    };
  }
}
