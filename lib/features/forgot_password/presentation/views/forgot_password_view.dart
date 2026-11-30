import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/cubit/theme_cubit.dart';
import '../../../../core/widgets/wasl_logo.dart';
import '../../../login/data/repos/auth_repository.dart';
import '../cubit/forgot_password_cubit.dart';
import '../states/forgot_password_state.dart';
import '../widgets/forgot_password_form.dart';

class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocProvider<ForgotPasswordCubit>(
      create: (_) => ForgotPasswordCubit(context.read<AuthRepository>()),
      child: Scaffold(
        appBar: AppBar(
          leading: const Padding(
            padding: EdgeInsetsDirectional.only(start: 12),
            child: WaslLogo(size: 32),
          ),
          title: Text(strings.resetTitle),
          actions: [
            IconButton(
              tooltip: strings.switchTheme,
              icon: const Icon(Icons.brightness_6_outlined),
              onPressed: () => context.read<ThemeCubit>().toggle(),
            ),
          ],
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
                builder: (context, state) {
                  if (state.status == ForgotPasswordStatus.success) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Icon(
                              Icons.mark_email_read_outlined,
                              size: 56,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              strings.resetLinkSent,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 24),
                            FilledButton.icon(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.arrow_back_outlined),
                              label: Text(strings.backToSignIn),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            strings.resetTitle,
                            style: Theme.of(context).textTheme.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            strings.resetHint,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const ForgotPasswordForm(),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
