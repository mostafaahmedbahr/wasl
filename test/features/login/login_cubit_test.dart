import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/features/login/presentation/cubit/login_cubit.dart';
import 'package:wasl/features/login/presentation/states/login_state.dart';

import '../../support/auth_test_harness.dart';

void main() {
  group('LoginCubit', () {
    test('restore falls back to the form without a session', () async {
      final cubit = LoginCubit(FakeAuthRepository());

      await cubit.restore();

      expect(cubit.state.status, LoginStatus.idle);
      expect(cubit.state.user, isNull);
      await cubit.close();
    });

    test('restore exposes an existing session', () async {
      final repository = FakeAuthRepository(
        session: const AppUser(
          uid: 'uid-1',
          email: 'sara@example.com',
          displayName: 'سارة أحمد',
          accountType: AccountType.donor,
        ),
      );
      final cubit = LoginCubit(repository);

      await cubit.restore();

      expect(cubit.state.isAuthenticated, isTrue);
      expect(cubit.state.user?.email, 'sara@example.com');
      await cubit.close();
    });

    test('sign-in emits authenticated on success', () async {
      final repository = FakeAuthRepository();
      final cubit = LoginCubit(repository);

      await cubit.signIn(email: 'sara@example.com', password: 'secret1');

      expect(cubit.state.isAuthenticated, isTrue);
      expect(cubit.state.user?.displayName, 'سارة أحمد');
      expect(repository.signInCalls, 1);
      await cubit.close();
    });

    test('sign-in surfaces the repository error code', () async {
      final cubit = LoginCubit(
        FakeAuthRepository(errorCode: 'invalid_credentials'),
      );

      await cubit.signIn(email: 'sara@example.com', password: 'nope');

      expect(cubit.state.status, LoginStatus.failure);
      expect(cubit.state.errorCode, 'invalid_credentials');
      await cubit.close();
    });

    test('sign-out clears the session', () async {
      final repository = FakeAuthRepository();
      final cubit = LoginCubit(repository);
      await cubit.signIn(email: 'sara@example.com', password: 'secret1');

      await cubit.signOut();

      expect(repository.signedOut, isTrue);
      expect(cubit.state.isAuthenticated, isFalse);
      expect(cubit.state.user, isNull);
      await cubit.close();
    });
  });
}
