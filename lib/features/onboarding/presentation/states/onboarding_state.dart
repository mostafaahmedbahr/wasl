enum OnboardingStatus { active, saving, done }

final class OnboardingState {
  const OnboardingState({
    this.pageIndex = 0,
    this.status = OnboardingStatus.active,
  });

  final int pageIndex;
  final OnboardingStatus status;

  OnboardingState copyWith({int? pageIndex, OnboardingStatus? status}) =>
      OnboardingState(
        pageIndex: pageIndex ?? this.pageIndex,
        status: status ?? this.status,
      );
}
