import 'package:flutter_bloc/flutter_bloc.dart';

import 'onboarding_state.dart';

/// Owns the carousel position and the finished state.
class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit({required int pageCount})
    : super(OnboardingState(pageCount: pageCount));

  void goTo(int index) {
    if (state.isComplete) return;

    final target = index.clamp(0, state.pageCount - 1).toInt();
    if (target == state.index) return;
    emit(state.copyWith(index: target));
  }

  void next() => goTo(state.index + 1);

  void back() => goTo(state.index - 1);

  void complete() {
    if (state.isComplete) return;
    emit(state.copyWith(isComplete: true));
  }

  void replay() {
    if (!state.isComplete) return;
    emit(OnboardingState(pageCount: state.pageCount));
  }
}
