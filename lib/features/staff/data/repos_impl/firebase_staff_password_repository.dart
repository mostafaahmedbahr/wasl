import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/staff/data/repos/staff_password_repository.dart';

/// Sets the staff member's own password, then clears the temporary flag
/// (the only field of `users/{uid}` they may change).
class FirebaseStaffPasswordRepository implements StaffPasswordRepository {
  const FirebaseStaffPasswordRepository(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Future<void> setOwnPassword(String password) async {
    final user = _auth.currentUser;
    if (user == null) throw const StaffFailure('not_signed_in');
    try {
      await user.updatePassword(password);
    } on FirebaseAuthException catch (error) {
      throw StaffFailure(switch (error.code) {
        'weak-password' => 'weak_password',
        'requires-recent-login' => 'requires_recent_login',
        _ => 'password_update_failed',
      });
    }
    try {
      await _firestore.collection('users').doc(user.uid).update({
        'passwordTemporary': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      throw StaffFailure(
        error.code == 'permission-denied'
            ? 'permission_denied'
            : 'password_update_failed',
      );
    }
  }
}
