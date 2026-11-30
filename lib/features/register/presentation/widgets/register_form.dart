import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../cubit/register_cubit.dart';

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmController;

  @override
  void initState() {
    super.initState();
    final state = context.read<RegisterCubit>().state;
    _nameController = TextEditingController(text: state.displayName);
    _emailController = TextEditingController(text: state.email);
    _passwordController = TextEditingController();
    _confirmController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final state = context.watch<RegisterCubit>().state;
    final cubit = context.read<RegisterCubit>();

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            decoration: InputDecoration(
              labelText: strings.displayName,
              prefixIcon: const Icon(Icons.person_outline),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? strings.requiredName
                : null,
            onChanged: cubit.displayNameChanged,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(
              labelText: strings.email,
              prefixIcon: const Icon(Icons.email_outlined),
            ),
            validator: (value) => value == null || !value.contains('@')
                ? strings.invalidEmail
                : null,
            onChanged: cubit.emailChanged,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: state.obscurePassword,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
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
                onPressed: cubit.passwordVisibilityToggled,
              ),
            ),
            validator: (value) => value == null || value.length < 6
                ? strings.weakPassword
                : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _confirmController,
            obscureText: state.obscureConfirm,
            autofillHints: const [AutofillHints.newPassword],
            decoration: InputDecoration(
              labelText: strings.confirmPassword,
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                tooltip: state.obscureConfirm
                    ? strings.showPassword
                    : strings.hidePassword,
                icon: Icon(state.obscureConfirm
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                onPressed: cubit.confirmVisibilityToggled,
              ),
            ),
            validator: (value) => value != _passwordController.text
                ? strings.passwordMismatch
                : null,
          ),
          if (state.errorCode != null) ...[
            const SizedBox(height: 12),
            Text(
              strings.authError(state.errorCode!),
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
                    cubit.submit(
                      displayName: _nameController.text,
                      email: _emailController.text,
                      password: _passwordController.text,
                      confirmPassword: _confirmController.text,
                    );
                  },
            child: state.isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(strings.createAccount),
          ),
        ],
      ),
    );
  }
}
