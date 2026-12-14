import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wasl/core/auth/data/auth_error_mapper.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/org_membership.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/login/data/models/login_credentials.dart';
import 'package:wasl/features/login/data/repos/login_repository.dart';

/// Firebase-backed sign-in adapter.
///
/// A session is only valid when its linked `users/{uid}` profile exists; a
/// missing profile signs the credential out so the form is shown again, and a
/// suspended account (`status == suspended`, set by the app admin) is signed
/// out with `account_suspended`. A staff account (docs v1.9) also needs an
/// active `orgMemberships/{uid}`, else `staff_access_revoked`.
class FirebaseLoginRepository implements LoginRepository {
  const FirebaseLoginRepository(this._auth, this._firestore);

  static const String _users = 'users';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Future<AppUser?> currentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final profile = await _readProfile(user.uid);
      if (profile == null) {
        await _signOutQuietly();
        return null;
      }
      if (profile.isSuspended) {
        // Signed out, and the login form says why (docs v1.9).
        await _signOutQuietly();
        throw const AuthFailure('account_suspended');
      }
      return profile;
    } on AuthFailure {
      // Suspended account, revoked staff, or a staff member whose charity
      // is suspended: start signed out with the reason.
      await _signOutQuietly();
      rethrow;
    } catch (_) {
      // A restored session must never block the login form.
      return null;
    }
  }

  @override
  Future<AppUser> signIn(LoginCredentials credentials) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: credentials.normalizedEmail,
        password: credentials.password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('invalid_credentials');
      }

      final AppUser? profile;
      try {
        profile = await _readProfile(user.uid);
      } on AuthFailure {
        await _signOutQuietly();
        rethrow;
      }
      if (profile == null) {
        await _signOutQuietly();
        throw const AuthFailure('profile_missing');
      }
      if (profile.isSuspended) {
        await _signOutQuietly();
        throw const AuthFailure('account_suspended');
      }
      return profile;
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(AuthErrorMapper.fromAuth(error.code));
    } on FirebaseException catch (error) {
      await _signOutQuietly();
      throw AuthFailure(AuthErrorMapper.fromFirestore(error.code));
    } on AuthFailure {
      rethrow;
    } catch (_) {
      await _signOutQuietly();
      throw const AuthFailure('unknown');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(AuthErrorMapper.fromAuth(error.code));
    } catch (_) {
      throw const AuthFailure('sign_out_failed');
    }
  }

  Future<AppUser?> _readProfile(String uid) async {
    final snapshot = await _firestore.collection(_users).doc(uid).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) return null;
    final user = AppUser.fromMap(uid: uid, data: data);
    return user.isStaff && !user.isSuspended ? _withMembership(user) : user;
  }

  /// A staff account works only while its charity keeps it active
  /// (docs v1.9); its role and charity name come from the membership.
  Future<AppUser> _withMembership(AppUser user) async {
    final membership = OrgMembership.fromMap(
      user.uid,
      (await _firestore
              .collection(OrgMembership.collection)
              .doc(user.uid)
              .get())
          .data(),
    );
    if (membership == null ||
        !membership.isActive ||
        membership.orgId != user.staffOrgId) {
      throw const AuthFailure('staff_access_revoked');
    }
    // The rules let staff read their charity's profile only while the
    // charity is usable (not suspended, rejected or turned off), so a
    // refusal here means the charity is stopped (docs 07 Q10).
    final Map<String, dynamic>? org;
    try {
      org = (await _firestore.collection(_users).doc(membership.orgId).get())
          .data();
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') {
        throw const AuthFailure('charity_suspended');
      }
      rethrow;
    }
    final profile = org?['organizationProfile'];
    final liveName = profile is Map ? profile['nameAr'] : null;
    return user.copyWith(
      staffOrgName: liveName is String && liveName.trim().isNotEmpty
          ? liveName.trim()
          : membership.orgName,
      staffRole: membership.role,
    );
  }

  Future<void> _signOutQuietly() async {
    try {
      await _auth.signOut();
    } catch (_) {
      // The caller already has a user-facing error to show.
    }
  }
}
