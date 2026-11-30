/// User-facing failures. Messages never contain backend internals or personal data.
sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => message;
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class AuthenticationFailure extends Failure {
  const AuthenticationFailure(super.message);
}

final class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

final class BackendFailure extends Failure {
  const BackendFailure(super.message);
}
