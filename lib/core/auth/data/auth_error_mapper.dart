/// Maps Firebase exception codes to stable app error codes.
///
/// The presentation layer turns these codes into localized copy, so features
/// share the vocabulary without depending on Firebase.
abstract final class AuthErrorMapper {
  static String fromAuth(String code) => switch (code) {
    'invalid-email' => 'invalid_email',
    'user-disabled' => 'user_disabled',
    'email-already-in-use' => 'email_in_use',
    'weak-password' => 'weak_password',
    'operation-not-allowed' => 'operation_not_allowed',
    'too-many-requests' => 'too_many_requests',
    'network-request-failed' => 'network',
    'requires-recent-login' => 'requires_recent_login',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'invalid_credentials',
    _ => 'unknown',
  };

  static String fromFirestore(String code) => switch (code) {
    'permission-denied' => 'permission_denied',
    'unavailable' || 'deadline-exceeded' => 'network',
    'not-found' => 'profile_missing',
    _ => 'backend',
  };
}
