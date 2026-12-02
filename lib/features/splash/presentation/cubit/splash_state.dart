import 'package:flutter/foundation.dart';

/// Lifecycle of the launch screen.
enum SplashStatus { initializing, ready, failure }

@immutable
class SplashState {
  const SplashState({this.status = SplashStatus.initializing});

  final SplashStatus status;

  bool get isReady => status == SplashStatus.ready;
  bool get hasFailed => status == SplashStatus.failure;
}
