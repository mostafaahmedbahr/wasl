import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/lang/app_strings.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../../core/widgets/auth_backdrop.dart';
import '../../../../core/widgets/auth_card.dart';
import '../../../../core/widgets/wasl_logo.dart';
import '../../../forgot_password/presentation/views/forgot_password_view.dart';
import '../../../register/presentation/views/register_view.dart';
import '../widgets/login_form.dart';

/// Premium sign-in surface, shared visual language with splash/onboarding.
class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Scaffold(
      backgroundColor: const Color(0xFF04100B),
      body: AuthBackdrop(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;
              if (wide) {
                return Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(48, 26, 24, 32),
                        child: _BrandColumn(strings: strings),
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(28, 20, 48, 32),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 440),
                            child: _LoginPanel(strings: strings),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _BrandBar(strings: strings),
                      const SizedBox(height: 34),
                      _Hero(strings: strings),
                      const SizedBox(height: 28),
                      const _LoginPanel(),
                      const SizedBox(height: 24),
                      const _Tagline(),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BrandBar extends StatelessWidget {
  const _BrandBar({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: WaslColors.accent.withValues(alpha: 0.7)),
          ),
          child: const ClipOval(child: WaslLogo(size: 38)),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'W A S L',
              style: TextStyle(
                color: WaslColors.accent.withValues(alpha: 0.9),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 2.8,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              strings.tagline,
              style: const TextStyle(color: Color(0xB3D7E3D6), fontSize: 11),
            ),
          ],
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.verified_user_outlined,
                size: 15,
                color: WaslColors.secondary,
              ),
              const SizedBox(width: 7),
              Text(
                strings.authTrusted,
                style: const TextStyle(
                  color: Color(0xD9D7E3D6),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.authWelcome,
          style: const TextStyle(
            color: Color(0xFFFFF7E4),
            fontSize: 30,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          strings.authSubtitle,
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

class _BrandColumn extends StatelessWidget {
  const _BrandColumn({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _BrandBar(strings: strings),
        const SizedBox(height: 58),
        _Hero(strings: strings),
        const SizedBox(height: 34),
        _ArtCard(strings: strings),
        const SizedBox(height: 24),
        const _Tagline(),
      ],
    );
  }
}

class _ArtCard extends StatelessWidget {
  const _ArtCard({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.35,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/onboarding_giving.png',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const ColoredBox(color: Color(0xFF0B2519)),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x0005100B), Color(0xCC05100B)],
                ),
              ),
            ),
            Positioned.directional(
              textDirection: Directionality.of(context),
              bottom: 18,
              start: 20,
              child: Row(
                children: [
                  const Icon(
                    Icons.volunteer_activism_outlined,
                    size: 18,
                    color: WaslColors.accent,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    strings.authPrivacyNote,
                    style: const TextStyle(
                      color: Color(0xE6FFF7E4),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginPanel extends StatelessWidget {
  const _LoginPanel({this.strings});

  final AppStrings? strings;

  @override
  Widget build(BuildContext context) {
    final copy = strings ?? context.strings;

    return AuthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            copy.loginTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFFFF7E4),
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            copy.loginHint,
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
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ForgotPasswordView(),
                ),
              ),
              child: Text(
                copy.forgotPassword,
                style: const TextStyle(
                  color: WaslColors.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                copy.haveAccount,
                style: const TextStyle(
                  color: Color(0xAFD7E3D6),
                  fontSize: 12.5,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RegisterView(),
                  ),
                ),
                child: Text(
                  copy.createAccount,
                  style: const TextStyle(
                    color: WaslColors.accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Tagline extends StatelessWidget {
  const _Tagline();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 22, height: 1, color: WaslColors.accent),
        const SizedBox(width: 10),
        Text(
          context.strings.tagline,
          style: TextStyle(
            color: WaslColors.accent.withValues(alpha: 0.8),
            fontSize: 11,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }
}
