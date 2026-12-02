import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/features/onboarding/presentation/cubit/onboarding_cubit.dart';

void main() {
  group('OnboardingCubit', () {
    test('moves forward and stops at the last page', () {
      final cubit = OnboardingCubit(pageCount: 3);

      cubit.next();
      expect(cubit.state.index, 1);
      expect(cubit.state.isLast, isFalse);

      cubit.next();
      expect(cubit.state.index, 2);
      expect(cubit.state.isLast, isTrue);

      cubit.next();
      expect(cubit.state.index, 2);

      cubit.close();
    });

    test('moves back and stops at the first page', () {
      final cubit = OnboardingCubit(pageCount: 3);

      cubit.back();
      expect(cubit.state.index, 0);
      expect(cubit.state.isFirst, isTrue);

      cubit.goTo(2);
      cubit.back();
      expect(cubit.state.index, 1);

      cubit.close();
    });

    test('completes once and replay resets to the first page', () {
      final cubit = OnboardingCubit(pageCount: 3)..goTo(2);

      cubit.complete();
      expect(cubit.state.isComplete, isTrue);

      cubit.next();
      expect(cubit.state.index, 2);

      cubit.replay();
      expect(cubit.state.isComplete, isFalse);
      expect(cubit.state.index, 0);

      cubit.close();
    });
  });
}
