import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/features/onboarding/data/repos_impl/in_memory_onboarding_repository.dart';
import 'package:wasl/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:wasl/features/onboarding/presentation/states/onboarding_state.dart';

void main() {
  test('onboarding cubit advances pages and persists completion', () async {
    final repository = InMemoryOnboardingRepository();
    final cubit = OnboardingCubit(repository);

    expect(cubit.state.pageIndex, 0);

    cubit.next();
    expect(cubit.state.pageIndex, 1);

    cubit.showPage(2);
    expect(cubit.state.pageIndex, 2);

    cubit.next();
    expect(cubit.state.pageIndex, 2);

    await cubit.complete();

    expect(repository.completed, isTrue);
    expect(cubit.state.status, OnboardingStatus.done);

    await cubit.close();
  });
}
