import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/auth_button.dart';
import '../../../../core/widgets/auth_text_field.dart';
import '../cubit/forgot_password_cubit.dart';

class ForgotPasswordForm extends StatefulWidget {
  const ForgotPasswordForm({super.key});

  @override
  State<ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<ForgotPasswordForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(
      text: context.read<ForgotPasswordCubit>().state.email,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final state = context.watch<ForgotPasswordCubit>().state;
    final cubit = context.read<ForgotPasswordCubit>();

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextField(
            controller: _emailController,
            label: strings.email,
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            validator: (value) => value == null || !value.contains('@')
                ? strings.invalidEmail
                : null,
            onChanged: cubit.emailChanged,
          ),
          if (state.errorCode != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 16,
                  color: Color(0xFFFFB4AB),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.authError(state.errorCode!),
                    style: const TextStyle(
                      color: Color(0xFFFFB4AB),
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 26),
          AuthButton(
            label: strings.sendResetLink,
            isLoading: state.isLoading,
            onPressed: () {
              if (!_formKey.currentState!.validate()) return;
              cubit.submit(email: _emailController.text);
            },
          ),
        ],
      ),
    );
  }
}
