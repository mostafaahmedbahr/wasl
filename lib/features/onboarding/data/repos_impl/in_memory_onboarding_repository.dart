import '../repos/onboarding_repository.dart';

/// Deterministic onboarding store for widget tests and local previews.
final class InMemoryOnboardingRepository implements OnboardingRepository {
  InMemoryOnboardingRepository({this.completed = false});

  bool completed;

  @override
  Future<bool> isCompleted() async => completed;

  @override
  Future<void> complete() async => completed = true;
}
