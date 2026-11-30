/// Stores whether the first-run onboarding has already been completed.
abstract interface class OnboardingRepository {
  Future<bool> isCompleted();

  Future<void> complete();
}
