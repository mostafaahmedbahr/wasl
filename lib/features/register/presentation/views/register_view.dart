import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/dependencies.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../../core/widgets/auth_back_button.dart';
import '../../../../core/widgets/auth_backdrop.dart';
import '../../../../core/widgets/auth_button.dart';
import '../../../../core/widgets/auth_card.dart';
import '../../../../core/widgets/wasl_toast.dart';
import '../../../login/data/repos/auth_repository.dart';
import '../cubit/register_cubit.dart';
import '../state/register_draft.dart';
import '../states/register_state.dart';
import '../widgets/account_type_selector.dart';
import '../widgets/charity_donation_details_form.dart';
import '../widgets/charity_details_form.dart';
import '../widgets/register_form.dart';

/// Multi-step sign-up: type → shared details → charity identity → donation
/// details (charity only).
class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _draft = RegisterDraft();

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final useFirebase = context.read<AuthMode>().useFirebase;
    return BlocProvider<RegisterCubit>(
      create: (_) => RegisterCubit(
        context.read<AuthRepository>(),
        imageUploader: useFirebase || AppConfig.cloudinaryConfigured
            ? const CloudinaryService()
            : const DemoOrganizationImageUploader(),
      ),
      child: _RegisterScreen(draft: _draft),
    );
  }
}

class _RegisterScreen extends StatelessWidget {
  const _RegisterScreen({required this.draft});

  final RegisterDraft draft;

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterCubit, RegisterState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        final strings = context.stringsNow;
        if (state.status == RegisterStatus.success) {
          showWaslToast(context, strings.registrationSuccess);
          // AuthGate listens to the same repository stream and switches to the
          // signed-in surface once credentials are created.
          Navigator.of(context).maybePop();
        } else if (state.status == RegisterStatus.failure &&
            state.errorCode != null) {
          showWaslToast(
            context,
            strings.registerError(state.errorCode!),
            isError: true,
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF04100B),
        body: AuthBackdrop(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: BlocBuilder<RegisterCubit, RegisterState>(
                  builder: (context, state) {
                    final strings = context.strings;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const AuthBackButton(),
                            const SizedBox(width: 14),
                            Text(
                              strings.registerTitle,
                              style: const TextStyle(
                                color: Color(0xB3D7E3D6),
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 36),
                        Text(
                          strings.createAccount,
                          style: const TextStyle(
                            color: Color(0xFFFFF7E4),
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          strings.registerHint,
                          style: const TextStyle(
                            color: Color(0xB8D7E3D6),
                            fontSize: 14,
                            height: 1.65,
                          ),
                        ),
                        const SizedBox(height: 28),
                        AuthCard(
                          child: switch (state.step) {
                            RegisterStep.accountType => _AccountTypeStep(
                              state: state,
                            ),
                            RegisterStep.details => RegisterForm(draft: draft),
                            RegisterStep.charityDetails => CharityDetailsForm(
                              draft: draft,
                            ),
                            RegisterStep.charityDonationDetails =>
                              CharityDonationDetailsForm(draft: draft),
                          },
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              strings.haveAccount,
                              style: const TextStyle(
                                color: Color(0xAFD7E3D6),
                                fontSize: 12.5,
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).maybePop(),
                              child: Text(
                                strings.backToSignIn,
                                style: const TextStyle(
                                  color: WaslColors.accent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountTypeStep extends StatelessWidget {
  const _AccountTypeStep({required this.state});

  final RegisterState state;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final cubit = context.read<RegisterCubit>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountTypeSelector(
          selected: state.accountType,
          onSelected: cubit.accountTypeSelected,
        ),
        const SizedBox(height: 24),
        AuthButton(
          label: strings.continueLabel,
          icon: Icons.arrow_forward_rounded,
          onPressed: cubit.continueToDetails,
        ),
      ],
    );
  }
}
