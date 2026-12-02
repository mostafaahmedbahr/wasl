import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import 'splash_state.dart';

/// Runs the work that must finish before the app becomes interactive and
/// exposes it as a small, testable state machine.
///
/// Frame-by-frame progress stays in the view's [AnimationController]; keeping
/// the splash lifecycle here avoids rebuilding the tree 60 times a second.
class SplashCubit extends Cubit<SplashState> {
  SplashCubit({this.bootstrap, this.minimumDuration = AppConfig.splashDuration})
    : super(const SplashState());

  /// Optional work that must finish before the app becomes interactive.
  final Future<void> Function()? bootstrap;

  /// Minimum time the brand intro stays visible.
  final Duration minimumDuration;

  /// Waits for the bootstrap work and the minimum brand dwell time in
  /// parallel, then reports readiness.
  Future<void> start() async {
    if (state.status != SplashStatus.initializing) return;

    try {
      await Future.wait<void>([
        Future<void>.delayed(minimumDuration),
        if (bootstrap != null) bootstrap!(),
      ]);
      if (isClosed) return;
      emit(const SplashState(status: SplashStatus.ready));
    } catch (error, stackTrace) {
      debugPrint('Splash bootstrap failed: $error\n$stackTrace');
      if (isClosed) return;
      emit(const SplashState(status: SplashStatus.failure));
    }
  }

  Future<void> retry() async {
    if (isClosed) return;
    emit(const SplashState());
    await start();
  }
}
