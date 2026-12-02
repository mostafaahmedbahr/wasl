import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../../core/widgets/auth_card.dart';
import 'login_form.dart';

/// Auth card: title, hint, the sign-in form and the account footer row.
class LoginPanel extends StatelessWidget {
  const LoginPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return AuthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            strings.loginTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: WaslColors.authText,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            strings.loginHint,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xAFD7E3D6),
              fontSize: 13,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 26),
          const LoginForm(),
          const SizedBox(height: 12),
          const SizedBox(height: 2),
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
            ],
          ),
        ],
      ),
    );
  }
}
