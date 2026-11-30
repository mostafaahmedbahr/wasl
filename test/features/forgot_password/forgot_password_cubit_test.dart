import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/features/forgot_password/presentation/cubit/forgot_password_cubit.dart';
import 'package:wasl/features/forgot_password/presentation/states/forgot_password_state.dart';
import 'package:wasl/features/login/data/repos_impl/in_memory_auth_repository.dart';

void main() {
  test('valid email reports that the reset link was sent', () async {
    final cubit = ForgotPasswordCubit(InMemoryAuthRepository());
    addTearDown(cubit.close);

    await cubit.submit(email: ' donor@wasl.eg ');

    expect(cubit.state.status, ForgotPasswordStatus.success);
    expect(cubit.state.email, 'donor@wasl.eg');
  });

  test('invalid email is rejected', () async {
    final cubit = ForgotPasswordCubit(InMemoryAuthRepository());
    addTearDown(cubit.close);

    await cubit.submit(email: 'not-an-email');

    expect(cubit.state.status, ForgotPasswordStatus.failure);
    expect(cubit.state.errorCode, 'invalid-email');
  });
}
