import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/auth_button.dart';
import '../../../../core/widgets/auth_text_field.dart';
import '../cubit/login_cubit.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(
      text: context.read<LoginCubit>().state.email,
    );
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final state = context.watch<LoginCubit>().state;
    final cubit = context.read<LoginCubit>();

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
          const SizedBox(height: 16),
          AuthTextField(
            controller: _passwordController,
            label: strings.password,
            icon: Icons.lock_outlined,
            obscureText: state.obscurePassword,
            autofillHints: const [AutofillHints.password],
            validator: (value) => value == null || value.isEmpty
                ? strings.requiredPassword
                : null,
            suffix: IconButton(
              tooltip: state.obscurePassword
                  ? strings.showPassword
                  : strings.hidePassword,
              onPressed: cubit.obscurePasswordToggled,
              icon: Icon(
                state.obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
                color: const Color(0xB3D7E3D6),
              ),
            ),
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
                    strings.loginError(state.errorCode!),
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
            label: strings.signIn,
            isLoading: state.isLoading,
            onPressed: () {
              if (!_formKey.currentState!.validate()) return;
              cubit.submit(
                email: _emailController.text,
                password: _passwordController.text,
              );
            },
          ),
        ],
      ),
    );
  }
}
