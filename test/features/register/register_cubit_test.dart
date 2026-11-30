import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/services/permissions.dart';
import 'package:wasl/features/login/data/repos_impl/in_memory_auth_repository.dart';
import 'package:wasl/features/register/presentation/cubit/register_cubit.dart';
import 'package:wasl/features/register/presentation/states/register_state.dart';

void main() {
  test('register creates a donor account in demo mode', () async {
    final repository = InMemoryAuthRepository();
    final cubit = RegisterCubit(repository);
    addTearDown(cubit.close);

    await cubit.submit(
      displayName: 'مستخدم جديد',
      email: 'new@wasl.eg',
      password: 'Pass123!',
      confirmPassword: 'Pass123!',
    );

    expect(cubit.state.status, RegisterStatus.success);
    final user = await repository.currentUser();
    expect(user?.email, 'new@wasl.eg');
    expect(user?.displayName, 'مستخدم جديد');
    expect(user?.globalRole, GlobalRole.donor);
  });

  test('mismatched passwords are rejected before calling the repository',
      () async {
    final repository = InMemoryAuthRepository();
    final cubit = RegisterCubit(repository);
    addTearDown(cubit.close);

    await cubit.submit(
      displayName: 'User',
      email: 'new@wasl.eg',
      password: 'Pass123!',
      confirmPassword: 'Different1!',
    );

    expect(cubit.state.status, RegisterStatus.failure);
    expect(cubit.state.errorCode, 'password_mismatch');
    expect(await repository.currentUser(), isNull);
  });

  test('existing demo email is reported as already used', () async {
    final repository = InMemoryAuthRepository();
    final cubit = RegisterCubit(repository);
    addTearDown(cubit.close);

    await cubit.submit(
      displayName: 'Duplicate',
      email: 'donor@wasl.eg',
      password: 'Pass123!',
      confirmPassword: 'Pass123!',
    );

    expect(cubit.state.errorCode, 'email-already-in-use');
  });
}
