import 'package:wasl/core/widgets/app_error_banner.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/services/cloudinary_service.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/add_new_case/data/repos/add_new_case_repository.dart';
import 'package:wasl/features/add_new_case/presentation/add_case_strings.dart';
import 'package:wasl/features/add_new_case/presentation/cubit/add_case_cubit.dart';
import 'package:wasl/features/add_new_case/presentation/cubit/add_case_form_cubit.dart';
import 'package:wasl/features/add_new_case/presentation/models/add_case_form_data.dart';
import 'package:wasl/features/add_new_case/presentation/states/add_case_state.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_bottom_bar.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_header.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_success_panel.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/steps/case_address_step.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/steps/case_assessment_step.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/steps/case_basics_step.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/steps/case_family_step.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/steps/case_needs_step.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/steps/case_review_step.dart';

/// Six-stage household-case creation flow.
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
      child: const _AddCaseScreen(),
    );
  }
}

class _AddCaseScreen extends StatefulWidget {
  const _AddCaseScreen();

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

  void _retryDuplicates() {
    context.read<AddCaseCubit>().checkDuplicates(_form.nationalId.text);
  }

  Future<void> _pickImage(CaseImageSlot slot) async {
    if (_formCubit.state.isPickingImage) return;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final strings = sheetContext.strings;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                color: Colors.transparent,
                child: ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: Text(strings.addCaseTakePhoto),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(ImageSource.camera),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: Text(strings.addCaseChooseGallery),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(ImageSource.gallery),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (source == null || !mounted) return;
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.stringsNow.addCaseImagePickFailed)),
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
    return BlocListener<AddCaseCubit, AddCaseState>(
      listenWhen: (previous, current) =>
          current.errorCode != null && previous.errorCode != current.errorCode,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.stringsNow.addCaseError(state.errorCode)),
          ),
        );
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
                            if (state.errorCode != null)
                              AppErrorBanner(
                                tone: AppInputTone.light,
                                margin: EdgeInsets.only(bottom: 12.r),
                                message: context.strings.addCaseError(
                                  state.errorCode,
                                ),
                                onDismiss: context
                                    .read<AddCaseCubit>()
                                    .clearError,
                              ),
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
        onPickImage: _pickImage,
        onRemoveImage: _removeImage,
        onRetryDuplicates: _retryDuplicates,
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
      CaseFormStep.review => CaseReviewStep(
        form: _form,
        onFormChanged: _formCubit.changed,
        onEditStep: context.read<AddCaseCubit>().goToStep,
        onPickImage: _pickImage,
        onRemoveImage: _removeImage,
      ),
    };
  }
}
