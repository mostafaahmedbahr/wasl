import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/auth/presentation/auth_strings.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/cubit/lang_cubit.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/wasl_logo.dart';

/// Compact brand row with an optional back button and language toggle.
class AuthTopBar extends StatelessWidget {
  const AuthTopBar({this.onBack, super.key});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;
    final strings = context.strings;

    return Row(
      children: [
        if (onBack != null) ...[
          _BackButton(onPressed: onBack!),
          SizedBox(width: screen.sp(8)),
        ],
        WaslLogo(size: screen.scale(34), radius: screen.scale(10)),
        SizedBox(width: screen.sp(10)),
        Text(
          strings.appName,
          style: TextStyle(
            color: AppColors.onSplash,
            fontSize: screen.sp(15),
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
        const Spacer(),
        OutlinedButton(
          onPressed: () => context.read<LangCubit>().toggle(),
          style: OutlinedButton.styleFrom(
            minimumSize: Size(0, screen.scale(36)),
            padding: EdgeInsets.symmetric(horizontal: screen.scale(12)),
            foregroundColor: AppColors.onSplash,
            side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
            textStyle: TextStyle(
              fontSize: screen.sp(12.5),
              fontWeight: FontWeight.w600,
            ),
          ),
          child: Text(strings.authSwitchLanguage),
        ),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final screen = context.screen;

    return IconButton(
      onPressed: onPressed,
      tooltip: context.strings.back,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.06),
        foregroundColor: AppColors.onSplash,
        minimumSize: Size(screen.scale(40), screen.scale(40)),
      ),
      icon: Icon(Icons.arrow_back_rounded, size: screen.scale(19)),
    );
  }
}
