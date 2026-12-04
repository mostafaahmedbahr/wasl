import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/services/cloudinary_service.dart';
import 'package:wasl/features/org_profile/data/models/org_profile.dart';
import 'package:wasl/features/org_profile/data/repos/org_profile_repository.dart';

/// Writes `users/{uid}` (rule `isAllowedCharitySelfUpdate`) and, for an
/// approved charity, refreshes the copied org fields on its open
/// `publicCases` in the same batch.
class FirebaseOrgProfileRepository implements OrgProfileRepository {
  const FirebaseOrgProfileRepository(
    this._auth,
    this._firestore,
    this._uploader,
  );

  /// A batch holds 500 writes; one is the profile itself.
  static const int _maxCasesPerBatch = 450;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final ImageUploader _uploader;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  @override
  Future<OrgProfile> load() async {
    final user = _auth.currentUser;
    if (user == null) throw const ProfileFailure('not_signed_in');
    try {
      final snapshot = await _userDoc(user.uid).get();
      return OrgProfile.fromUserDocument(snapshot.data() ?? const {});
    } on FirebaseException catch (error) {
      _log('load', error);
      throw ProfileFailure(_code(error, 'profile_load_failed'));
    }
  }

  @override
  Future<AppUser> save(OrgProfile profile, {String? newPhone}) async {
    final user = _auth.currentUser;
    if (user == null) throw const ProfileFailure('not_signed_in');

    try {
      final openCases = profile.isApproved
          ? await _openPublicCases(user.uid)
          : const <DocumentReference<Map<String, dynamic>>>[];

      var batch = _firestore.batch()
        ..update(_userDoc(user.uid), {
          ...profile.toUserUpdate(newPhone: newPhone),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      var writes = 1;
      for (final ref in openCases) {
        if (writes >= _maxCasesPerBatch) {
          await batch.commit();
          batch = _firestore.batch();
          writes = 0;
        }
        batch.update(ref, _publicCaseUpdate(profile));
        writes++;
      }
      await batch.commit();

      final saved = await _userDoc(user.uid).get();
      return AppUser.fromMap(uid: user.uid, data: saved.data() ?? const {});
    } on FirebaseException catch (error) {
      _log('save', error);
      throw ProfileFailure(_code(error, 'profile_save_failed'));
    }
  }

  @override
  Future<({String url, String publicId})> uploadLogo(XFile file) async {
    final upload = await _uploader.uploadImage(file);
    return (url: upload.url, publicId: upload.publicId);
  }

  /// Closed cases are final (the rules refuse edits), so only published and
  /// paused ones are refreshed. Filtering the few closed ones here avoids a
  /// composite index.
  Future<List<DocumentReference<Map<String, dynamic>>>> _openPublicCases(
    String orgId,
  ) async {
    final snapshot = await _firestore
        .collection('publicCases')
        .where('ownerOrgId', isEqualTo: orgId)
        .get();
    return [
      for (final doc in snapshot.docs)
        if (doc.data()['status'] != 'closed') doc.reference,
    ];
  }

  static Map<String, Object?> _publicCaseUpdate(OrgProfile profile) {
    final bankName = profile.toUserUpdate()['organizationProfile.bankName'];
    return <String, Object?>{
      'orgName': profile.publicName,
      'orgLogoUrl': profile.logoUrl,
      'payment.bankName': bankName,
      'payment.bankAccountNumber': profile.bankAccountNumber.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  static String _code(FirebaseException error, String fallback) =>
      error.code == 'permission-denied' ? 'permission_denied' : fallback;

  static void _log(String operation, FirebaseException error) {
    if (kDebugMode) {
      debugPrint('orgProfile.$operation: ${error.code} ${error.message}');
    }
  }
}
