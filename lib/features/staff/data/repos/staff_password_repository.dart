/// A staff member replacing the temporary password the charity gave them
/// (docs v1.9).
abstract interface class StaffPasswordRepository {
  /// Sets [password] on the signed-in account and clears
  /// `users/{uid}.passwordTemporary`.
  Future<void> setOwnPassword(String password);
}
