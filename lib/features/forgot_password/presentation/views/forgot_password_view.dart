import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../../core/widgets/auth_back_button.dart';
import '../../../../core/widgets/auth_backdrop.dart';
import '../../../../core/widgets/auth_button.dart';
import '../../../../core/widgets/auth_card.dart';
import '../../../../core/widgets/wasl_toast.dart';
import '../../../login/data/repos/auth_repository.dart';
import '../cubit/forgot_password_cubit.dart';
import '../states/forgot_password_state.dart';
import '../widgets/forgot_password_form.dart';

/// Password reset request screen with a distinct success confirmation state.
class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ForgotPasswordCubit>(
      create: (_) => ForgotPasswordCubit(context.read<AuthRepository>()),
      child: BlocListener<ForgotPasswordCubit, ForgotPasswordState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          final strings = context.stringsNow;
          if (state.status == ForgotPasswordStatus.success) {
            showWaslToast(context, strings.passwordResetSent);
          } else if (state.status == ForgotPasswordStatus.failure &&
              state.errorCode != null) {
            showWaslToast(
              context,
              strings.authError(state.errorCode!),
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
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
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
                                strings.resetTitle,
                                style: const TextStyle(
                                  color: Color(0xB3D7E3D6),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 38),
                          _Hero(state: state),
                          const SizedBox(height: 28),
                          state.status == ForgotPasswordStatus.success
                              ? const _Success()
                              : const AuthCard(child: ForgotPasswordForm()),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.state});

  final ForgotPasswordState state;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final succeeded = state.status == ForgotPasswordStatus.success;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          succeeded ? strings.resetCheckInbox : strings.resetTitle,
          style: const TextStyle(
            color: Color(0xFFFFF7E4),
            fontSize: 30,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          succeeded ? strings.authPrivacyNote : strings.resetHint,
          style: const TextStyle(
            color: Color(0xB8D7E3D6),
            fontSize: 14,
            height: 1.65,
          ),
        ),
      ],
    );
  }
}

class _Success extends StatelessWidget {
  const _Success();

  @override
  Widget build(BuildContext context) {
    final copy = context.strings;

    return AuthCard(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: WaslColors.accent.withValues(alpha: 0.12),
              border: Border.all(
                color: WaslColors.accent.withValues(alpha: 0.4),
              ),
            ),
            child: const Icon(
              Icons.mark_email_read_outlined,
              size: 46,
              color: WaslColors.accent,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            copy.resetCheckInbox,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFFFF7E4),
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            copy.resetLinkSent,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xB8D7E3D6),
              fontSize: 13.5,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 26),
          AuthButton(
            label: copy.backToSignIn,
            icon: Icons.arrow_back_rounded,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
