import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/auth_button.dart';
import '../../../../core/widgets/auth_text_field.dart';
import '../../../../core/widgets/wasl_toast.dart';
import '../cubit/login_cubit.dart';
import '../states/login_state.dart';

/// Email + password sign-in card. Validation is live per field and the
/// keyboard/submit actions move the user forward through the fields.
class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  static final RegExp _emailRegExp = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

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
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _emailError(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return context.strings.requiredEmail;
    if (!_emailRegExp.hasMatch(email)) return context.strings.invalidEmail;
    return null;
  }

  String? _passwordError(String? value) =>
      (value ?? '').isEmpty ? context.strings.requiredPassword : null;

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      _focusFirstInvalid();
      return;
    }
    final cubit = context.read<LoginCubit>();
    cubit.submit(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  void _focusFirstInvalid() {
    if (_emailError(_emailController.text) != null) {
      _emailFocusNode.requestFocus();
      return;
    }
    if (_passwordError(_passwordController.text) != null) {
      _passwordFocusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final state = context.watch<LoginCubit>().state;
    final cubit = context.read<LoginCubit>();

    return BlocListener<LoginCubit, LoginState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == LoginStatus.authenticated) {
          showWaslToast(context, strings.loginSuccess);
        } else if (state.status == LoginStatus.failure &&
            state.errorCode != null) {
          showWaslToast(
            context,
            strings.loginError(state.errorCode!),
            isError: true,
          );
        }
      },
      child: Form(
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
              focusNode: _emailFocusNode,
              textInputAction: TextInputAction.next,
              onFieldSubmitted: (_) => _passwordFocusNode.requestFocus(),
              onChanged: cubit.emailChanged,
              validator: _emailError,
            ),
            const SizedBox(height: 16),
            AuthTextField(
              controller: _passwordController,
              label: strings.password,
              icon: Icons.lock_outlined,
              obscureText: state.obscurePassword,
              autofillHints: const [AutofillHints.password],
              focusNode: _passwordFocusNode,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: _passwordError,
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
            const SizedBox(height: 26),
            AuthButton(
              label: strings.signIn,
              isLoading: state.isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
