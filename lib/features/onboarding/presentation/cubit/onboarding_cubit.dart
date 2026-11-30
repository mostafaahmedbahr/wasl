import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/onboarding_repository.dart';
import '../states/onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._repository) : super(const OnboardingState());

  static const pageCount = 3;

  final OnboardingRepository _repository;

  void showPage(int index) {
    if (state.status != OnboardingStatus.active) return;
    final next = index.clamp(0, pageCount - 1);
    if (next == state.pageIndex) return;
    emit(state.copyWith(pageIndex: next));
  }

  void next() => showPage(state.pageIndex + 1);

  Future<void> complete() async {
    if (state.status != OnboardingStatus.active) return;
    emit(state.copyWith(status: OnboardingStatus.saving));
    await _repository.complete();
    emit(state.copyWith(status: OnboardingStatus.done));
  }
}
