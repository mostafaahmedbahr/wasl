import 'package:flutter/material.dart';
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
import 'package:wasl/features/add_new_case/presentation/models/add_case_form_data.dart';
import 'package:wasl/features/add_new_case/presentation/states/add_case_state.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_bottom_bar.dart';
import 'package:wasl/features/add_new_case/presentation/widgets/case_error_banner.dart';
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
    final caseRepository =
        repository ?? sl<AddNewCaseRepository>();

    return BlocProvider(
      create: (_) => AddCaseCubit(
        caseRepository,
        imageUploader: imageUploader ?? sl<ImageUploader>(),
      ),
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

class _AddCaseScreenState extends State<_AddCaseScreen> {
  final ImagePicker _picker = ImagePicker();
  late final AddCaseFormData _form;
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isPickingImage = false;

  @override
  void initState() {
    super.initState();
    _form = AddCaseFormData(employeeName: widget.user.displayName);
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  void _onFormChanged() {
    if (!mounted) return;
    setState(() {});
  }

  void _onNationalIdChanged(String value) {
    _form.updateNationalId(value);
    setState(() {});
    context.read<AddCaseCubit>().checkDuplicates(value);
  }

  void _onDateOfBirthChanged(DateTime? value) {
    _form.setDateOfBirth(value);
    setState(() {});
  }

  void _retryDuplicates() {
    context.read<AddCaseCubit>().checkDuplicates(_form.nationalId.text);
  }

  Future<void> _pickImage(CaseImageSlot slot) async {
    if (_isPickingImage) return;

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

    setState(() => _isPickingImage = true);
    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 82,
        maxWidth: 1800,
      );
      if (file != null && mounted) {
        _form.setImage(slot, file);
        setState(() {});
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.stringsNow.addCaseImagePickFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _isPickingImage = false);
    }
  }

  void _removeImage(CaseImageSlot slot) {
    _form.setImage(slot, null);
    setState(() {});
  }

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
    _form.reset();
    _formKey = GlobalKey<FormState>();
    context.read<AddCaseCubit>().reset();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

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
                        padding: EdgeInsets.fromLTRB(
                          screen.scale(14),
                          screen.scale(14),
                          screen.scale(14),
                          screen.scale(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (state.errorCode != null)
                              CaseErrorBanner(
                                message: context.strings.addCaseError(
                                  state.errorCode,
                                ),
                                onDismiss: context.read<AddCaseCubit>().clearError,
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
        onFormChanged: _onFormChanged,
        onNationalIdChanged: _onNationalIdChanged,
        onDateOfBirthChanged: _onDateOfBirthChanged,
        onPickImage: _pickImage,
        onRemoveImage: _removeImage,
        onRetryDuplicates: _retryDuplicates,
      ),
      CaseFormStep.address => CaseAddressStep(
        form: _form,
        onFormChanged: _onFormChanged,
      ),
      CaseFormStep.family => CaseFamilyStep(
        form: _form,
        onFormChanged: _onFormChanged,
      ),
      CaseFormStep.assessment => CaseAssessmentStep(
        form: _form,
        onFormChanged: _onFormChanged,
      ),
      CaseFormStep.needs => CaseNeedsStep(
        form: _form,
        onFormChanged: _onFormChanged,
      ),
      CaseFormStep.review => CaseReviewStep(
        form: _form,
        onFormChanged: _onFormChanged,
        onEditStep: context.read<AddCaseCubit>().goToStep,
        onPickImage: _pickImage,
        onRemoveImage: _removeImage,
      ),
    };
  }
}
