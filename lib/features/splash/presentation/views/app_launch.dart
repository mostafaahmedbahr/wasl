import 'package:flutter/material.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/services/onboarding_store.dart';
import 'package:wasl/features/login/data/repos/login_repository.dart';
import 'package:wasl/features/login/presentation/views/login_view.dart';
import 'package:wasl/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:wasl/features/splash/presentation/views/splash_view.dart';

/// First screen of the app. While the splash plays it checks, in parallel,
/// whether the intro was already seen and whether a session is saved, then
/// goes straight to the right place:
///
/// * first launch → intro → sign-in (or the app shell when signed in);
/// * later launches → sign-in, or the app shell directly when signed in.
///
/// No separate "checking session" screen appears after the intro.
class AppLaunch extends StatefulWidget {
  const AppLaunch({
    this.store,
    this.repository,
    this.splashDuration,
    super.key,
  });

  /// Optional injections for tests; the app uses `sl`.
  final OnboardingStore? store;
  final LoginRepository? repository;
  final Duration? splashDuration;

  @override
  State<AppLaunch> createState() => _AppLaunchState();
}

class _AppLaunchState extends State<AppLaunch> {
  late final OnboardingStore _store = widget.store ?? sl<OnboardingStore>();
  late final LoginRepository _repository =
      widget.repository ?? sl<LoginRepository>();

  bool _onboardingSeen = false;
  AppUser? _user;

  Future<void> _bootstrap() async {
    final (seen, user) = await (_store.isSeen(), _restoreUser()).wait;
    _onboardingSeen = seen;
    _user = user;
  }

  Future<AppUser?> _restoreUser() async {
    try {
      return await _repository.currentUser();
    } catch (_) {
      // Same as the login screen: a failed restore means "signed out".
      return null;
    }
  }

  Widget _signIn() => LoginView(
    repository: widget.repository,
    restoredSession: RestoredSession(_user),
  );

  @override
  Widget build(BuildContext context) {
    return SplashView(
      bootstrap: _bootstrap,
      duration: widget.splashDuration ?? SplashView.defaultDuration,
      nextBuilder: (_) => _onboardingSeen
          ? _signIn()
          : OnboardingView(
              onFinished: _store.markSeen,
              nextBuilder: (_) => _signIn(),
            ),
    );
  }
}
