import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/location/data/repos/location_repository.dart';
import 'package:wasl/core/location/presentation/cubit/location_cubit.dart';
import 'package:wasl/core/services/cloudinary_service.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/core/widgets/auth_page.dart';
import 'package:wasl/core/widgets/auth_top_bar.dart';
import 'package:wasl/features/bottom_nav/presentation/views/bottom_nav_view.dart';
import 'package:wasl/features/login/presentation/views/login_view.dart';
import 'package:wasl/features/register/data/repos/register_repository.dart';
import 'package:wasl/features/register/presentation/cubit/register_cubit.dart';
import 'package:wasl/features/register/presentation/cubit/register_form_cubit.dart';
import 'package:wasl/features/register/presentation/models/register_form_data.dart';
import 'package:wasl/features/register/presentation/states/register_state.dart';
import 'package:wasl/features/register/presentation/widgets/register_account_step.dart';
import 'package:wasl/features/register/presentation/widgets/register_details_step.dart';
import 'package:wasl/features/register/presentation/widgets/register_stepper.dart';
import 'package:wasl/features/register/presentation/widgets/register_type_step.dart';

import '../widgets/register_confirmation_step.dart';

/// Sign-up: account type (REG-1), account (REG-2), details (REG-3), and for
/// charities a confirmation step (REG-4). See [registerStepsFor].
class RegisterView extends StatelessWidget {
  const RegisterView({
    this.repository,
    this.imageUploader,
    this.locationRepository,
    super.key,
  });

  /// Optional injection for tests; the app provides the Firebase adapter.
  final RegisterRepository? repository;

  /// Optional logo uploader injection; defaults to the Cloudinary adapter.
  final OrganizationImageUploader? imageUploader;

  /// Optional device-location source for the charity address.
  final LocationRepository? locationRepository;

  @override
  Widget build(BuildContext context) {
    final authRepository = repository ?? sl<RegisterRepository>();

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => RegisterFormCubit()),
        BlocProvider(
          create: (_) =>
              LocationCubit(locationRepository ?? sl<LocationRepository>()),
        ),
        BlocProvider(
          create: (_) => RegisterCubit(
            authRepository,
            imageUploader: imageUploader ?? sl<OrganizationImageUploader>(),
          ),
        ),
      ],
      child: _RegisterScreen(repository: authRepository),
    );
  }
}

class _RegisterScreen extends StatefulWidget {
  const _RegisterScreen({required this.repository});

  final RegisterRepository repository;

  @override
  State<_RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<_RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _form = RegisterFormData();

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  void _goToLogin() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    navigator.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginView()),
    );
  }

  void _back() {
    final state = context.read<RegisterCubit>().state;
    if (state.isFirstStep) {
      _goToLogin();
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<RegisterCubit>().back();
  }

  bool _validateCurrentStep() => _formKey.currentState?.validate() ?? false;

  void _continueToAccount() {
    if (!_validateCurrentStep()) return;
    FocusScope.of(context).unfocus();
    context.read<RegisterCubit>().continueToAccount();
  }

  void _continueToDetails() {
    if (!_validateCurrentStep()) return;
    FocusScope.of(context).unfocus();
    context.read<RegisterCubit>().continueToDetails();
  }

  void _continueToConfirmation() {
    if (!_validateCurrentStep()) return;
    FocusScope.of(context).unfocus();
    context.read<RegisterCubit>().continueToConfirmation();
  }

  void _submit() {
    final state = context.read<RegisterCubit>().state;
    if (!_validateCurrentStep()) return;

    final accountType = state.accountType;
    if (accountType == null) return;
    final selections = context.read<RegisterFormCubit>().state;
    if (selections.governorate == null || selections.area == null) return;

    FocusScope.of(context).unfocus();
    context.read<RegisterCubit>().submit(
      _form.toDraft(
        accountType,
        selections,
        isArabic: context.stringsNow.isArabic,
        organizationLogoUrl: state.organizationLogoUrl,
        organizationLogoPublicId: state.organizationLogoPublicId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterCubit, RegisterState>(
      listenWhen: (previous, current) =>
          previous.isAuthenticated != current.isAuthenticated,
      listener: (context, state) {
        if (state.isAuthenticated) {
          // The form stays mounted behind the success panel.
          _form.clearPasswords();
          AppToast.show(
            context,
            message: context.stringsNow.authRegisterSuccess,
          );
        } else {
          // A signed-out account must not leave another person's data behind.
          _form.reset();
          context.read<RegisterFormCubit>().reset();
        }
      },
      child: BlocBuilder<RegisterCubit, RegisterState>(
        builder: (context, state) {
          if (state.isAuthenticated) {
            return BottomNavView(
              user: state.user!,
              onSignOut: context.read<RegisterCubit>().signOut,
              isSigningOut: state.isSigningOut,
              signOutErrorCode: state.errorCode,
            );
          }

          return AuthPage(
            child: Column(
              children: [
                AuthTopBar(onBack: _back),
                SizedBox(height: 16.sp),
                RegisterStepper(steps: state.steps, currentStep: state.step),
                SizedBox(height: 18.sp),
                Form(
                  key: _formKey,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: switch (state.step) {
                      RegisterStep.accountType => RegisterTypeStep(
                        selected: state.accountType,
                        onSelect: context
                            .read<RegisterCubit>()
                            .selectAccountType,
                        onContinue: _continueToAccount,
                        onLogin: _goToLogin,
                      ),
                      RegisterStep.account => RegisterAccountStep(
                        form: _form,
                        onContinue: _continueToDetails,
                        onLogin: _goToLogin,
                      ),
                      RegisterStep.details => RegisterDetailsStep(
                        form: _form,
                        state: state,
                        onContinue: _continueToConfirmation,
                        onSubmit: _submit,
                        onChangeType: context
                            .read<RegisterCubit>()
                            .backToAccountType,
                        onLogin: _goToLogin,
                      ),
                      RegisterStep.confirmation => RegisterConfirmationStep(
                        form: _form,
                        state: state,
                        onContinue: _continueToConfirmation,
                        onSubmit: _submit,
                        onChangeType: context
                            .read<RegisterCubit>()
                            .backToAccountType,
                        onLogin: _goToLogin,
                      ),
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
