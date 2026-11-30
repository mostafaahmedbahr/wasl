import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/wasl_colors.dart';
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

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(
              labelText: strings.email,
              prefixIcon: const Icon(Icons.email_outlined),
            ),
            validator: (value) => value == null || !value.contains('@')
                ? strings.invalidEmail
                : null,
            onChanged: (value) => context.read<LoginCubit>().emailChanged(value),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: state.obscurePassword,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(
              labelText: strings.password,
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                tooltip: state.obscurePassword
                    ? strings.showPassword
                    : strings.hidePassword,
                icon: Icon(state.obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                onPressed: () =>
                    context.read<LoginCubit>().obscurePasswordToggled(),
              ),
            ),
            validator: (value) => value == null || value.isEmpty
                ? strings.requiredPassword
                : null,
          ),
          if (state.errorCode != null) ...[
            const SizedBox(height: 12),
            Text(
              strings.loginError(state.errorCode!),
              style: const TextStyle(color: WaslColors.error),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: state.isLoading
                ? null
                : () {
                    if (!_formKey.currentState!.validate()) return;
                    context.read<LoginCubit>().submit(
                          email: _emailController.text,
                          password: _passwordController.text,
                        );
                  },
            child: state.isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(strings.signIn),
          ),
        ],
      ),
    );
  }
}
