import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/admin/data/models/admin_enums.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';

/// Firestore-backed app-admin operations.
///
/// Writes touch only the fields `isAllowedAdminUserUpdate` in the rules
/// accepts; the rules also refuse edits to admin accounts and to oneself.
class FirebaseAdminRepository implements AdminRepository {
  const FirebaseAdminRepository(this._auth, this._firestore);

  static const String _users = 'users';
  static const String _households = 'households';
  static const int _userLimit = 500;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Future<List<AppUser>> charities() => _guard('admin_load_failed', () async {
    // No orderBy: an equality filter plus orderBy needs a composite index.
    // The list is sorted on the device instead.
    final snapshot = await _firestore
        .collection(_users)
        .where('accountType', isEqualTo: AccountType.charityOrg.backendValue)
        .limit(_userLimit)
        .get();
    return _toUsers(snapshot);
  });

  @override
  Future<void> setCharityStatus(String uid, CharityReviewStatus status) =>
      _guard('admin_update_failed', () async {
        await _firestore.collection(_users).doc(uid).update(<String, Object?>{
          'organizationProfile.status': status.backendValue,
          'organizationProfile.reviewedAt': FieldValue.serverTimestamp(),
          'organizationProfile.reviewedByUid': _adminUid,
        });
      });

  @override
  Future<List<HouseholdCase>> allCases({int limit = 100}) =>
      _guard('admin_load_failed', () async {
        final snapshot = await _firestore
            .collection(_households)
            .orderBy('createdAt', descending: true)
            .limit(limit)
            .get();
        return snapshot.docs
            .map((doc) => HouseholdCase.fromMap(doc.id, doc.data()))
            .toList(growable: false);
      });

  @override
  Future<List<AppUser>> users() => _guard('admin_load_failed', () async {
    final snapshot = await _firestore
        .collection(_users)
        .limit(_userLimit)
        .get();
    return _toUsers(snapshot);
  });

  @override
  Future<void> setAccountStatus(String uid, AccountStatus status) =>
      _guard('admin_update_failed', () async {
        await _firestore.collection(_users).doc(uid).update(<String, Object?>{
          'status': status.backendValue,
          'statusUpdatedAt': FieldValue.serverTimestamp(),
          'statusUpdatedByUid': _adminUid,
        });
      });

  String get _adminUid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AdminFailure('admin_update_failed');
    return uid;
  }

  static List<AppUser> _toUsers(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final users = snapshot.docs
        .map((doc) => AppUser.fromMap(uid: doc.id, data: doc.data()))
        .toList();
    users.sort((a, b) => _sortName(a).compareTo(_sortName(b)));
    return List.unmodifiable(users);
  }

  static String _sortName(AppUser user) =>
      (user.organizationNameAr ?? user.displayName).toLowerCase();

  static Future<T> _guard<T>(String code, Future<T> Function() run) async {
    try {
      return await run();
    } on AdminFailure {
      rethrow;
    } on FirebaseException catch (error) {
      throw AdminFailure(
        error.code == 'permission-denied' ? 'permission_denied' : code,
      );
    } catch (_) {
      throw AdminFailure(code);
    }
  }
}
