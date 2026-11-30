import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/wasl_background.dart';
import '../../../../core/widgets/wasl_logo.dart';
import '../../../login/presentation/cubit/login_cubit.dart';
import '../../../login/presentation/states/login_state.dart';

/// Short branded entry screen. It waits for auth state to settle plus a minimum
/// display time, then replaces itself with the widget built by [nextBuilder].
class SplashView extends StatefulWidget {
  const SplashView({required this.nextBuilder, super.key});

  final WidgetBuilder nextBuilder;

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  static const _minimumDisplay = Duration(milliseconds: 900);

  Timer? _minimumTimer;
  StreamSubscription<LoginState>? _authSubscription;
  bool _minimumElapsed = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _minimumTimer = Timer(_minimumDisplay, () {
      _minimumElapsed = true;
      _navigateWhenReady();
    });
    _authSubscription = context.read<LoginCubit>().stream.listen((_) {
      _navigateWhenReady();
    });
  }

  void _navigateWhenReady() {
    if (_navigated || !_minimumElapsed || !mounted) return;
    if (context.read<LoginCubit>().state.status == LoginStatus.initial) return;
    _navigated = true;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: widget.nextBuilder));
  }

  @override
  void dispose() {
    _minimumTimer?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Scaffold(
      body: WaslBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const WaslLogo(size: 96),
              const SizedBox(height: 20),
              Text(
                strings.appName,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                strings.tagline,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: 120,
                child: TweenAnimationBuilder<double>(
                  duration: Duration(milliseconds: 1000),
                  tween: Tween<double>(begin: 0, end: 1),
                  builder: (context, value, _) =>
                      LinearProgressIndicator(value: value),
                ),
              ),
              const SizedBox(height: 12),
              Text(strings.splashLoading),
            ],
          ),
        ),
      ),
    );
  }
}
