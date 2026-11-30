import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/services/permissions.dart';
import 'package:wasl/features/login/data/repos_impl/in_memory_auth_repository.dart';
import 'package:wasl/features/login/presentation/cubit/login_cubit.dart';
import 'package:wasl/features/login/presentation/states/login_state.dart';

void main() {
  test('valid demo credentials authenticate with the right role', () async {
    final repository = InMemoryAuthRepository();
    final cubit = LoginCubit(repository);
    addTearDown(cubit.close);

    await cubit.submit(email: ' staff@wasl.eg ', password: 'Staff123!');

    expect(cubit.state.status, LoginStatus.authenticated);
    expect(cubit.state.user?.orgRole, OrgRole.orgStaff);
    expect(cubit.state.user?.organizationApproved, isTrue);
    expect(cubit.state.email, 'staff@wasl.eg');
  });

  test('invalid password is rejected without exposing an account', () async {
    final repository = InMemoryAuthRepository();
    final cubit = LoginCubit(repository);
    addTearDown(cubit.close);

    await cubit.submit(email: 'org@wasl.eg', password: 'wrong');

    expect(cubit.state.status, LoginStatus.failure);
    expect(cubit.state.errorCode, 'invalid_credentials');
    expect(cubit.state.user, isNull);
  });

  test('empty fields are rejected before calling the repository', () async {
    final repository = InMemoryAuthRepository();
    final cubit = LoginCubit(repository);
    addTearDown(cubit.close);

    await cubit.submit(email: ' ', password: '');

    expect(cubit.state.status, LoginStatus.failure);
    expect(cubit.state.errorCode, 'empty_fields');
  });

  test('sign out clears the authenticated user', () async {
    final repository = InMemoryAuthRepository();
    final cubit = LoginCubit(repository);
    addTearDown(cubit.close);

    await cubit.submit(email: 'donor@wasl.eg', password: 'Donor123!');
    expect(cubit.state.user?.globalRole, GlobalRole.donor);

    await cubit.signOut();
    expect(cubit.state.user, isNull);
    expect(cubit.state.status, LoginStatus.unauthenticated);
  });

  test('password visibility toggles without changing auth state', () {
    final repository = InMemoryAuthRepository();
    final cubit = LoginCubit(repository);
    addTearDown(cubit.close);

    expect(cubit.state.obscurePassword, isTrue);
    cubit.obscurePasswordToggled();
    expect(cubit.state.obscurePassword, isFalse);
  });
}
