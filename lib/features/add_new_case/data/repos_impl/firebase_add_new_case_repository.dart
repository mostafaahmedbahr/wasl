import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/security/national_id_hasher.dart';
import 'package:wasl/core/validators/egypt_validators.dart';
import 'package:wasl/features/add_new_case/data/models/case_draft.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/features/add_new_case/data/repos/add_new_case_repository.dart';

/// Firestore-backed case creation.
///
/// The current build has no Cloud Functions, so the rules allow an org member
/// (or a charity account, as its own organization) to create a `households`
/// document for their own organization. A counter
/// document allocates the sequential case code inside the same transaction as
/// the case write. National IDs are matched and stored only as
/// [NationalIdHasher] hashes (client-side stopgap, see that class).
class FirebaseAddNewCaseRepository implements AddNewCaseRepository {
  const FirebaseAddNewCaseRepository(this._auth, this._firestore, this._hasher);

  static const String _households = 'households';
  static const String _counterDocument = 'caseCounters/global';
  static const String _users = 'users';
  static const String _charityAccountType = 'CHARITY_ORG';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final NationalIdHasher _hasher;

  @override
  Future<List<CaseDuplicate>> findDuplicates(String nationalId) async {
    if (normalizeNationalId(nationalId).length != 14) {
      return const <CaseDuplicate>[];
    }
    final user = _auth.currentUser;
    if (user == null) throw const CaseFailure('not_signed_in');
    final ownerOrgId = await _ownerOrgIdOf(user);
    final hash = _hasher.hash(nationalId);

    // Rules only let members read their own org's households, and a query
    // must match the rules, so this checks duplicates inside the caller's
    // organization. Cross-org matching needs the trusted searchIdentity
    // function (docs/04-identity-matching.md).
    try {
      final snapshot = await _firestore
          .collection(_households)
          .where('ownerOrgId', isEqualTo: ownerOrgId)
          .where('nationalIdHash', isEqualTo: hash)
          .limit(5)
          .get();

      return snapshot.docs
          .map((doc) => CaseDuplicate.fromMap(id: doc.id, data: doc.data()))
          .toList(growable: false);
    } on FirebaseException {
      throw const CaseFailure('case_lookup_failed');
    } catch (_) {
      throw const CaseFailure('case_lookup_failed');
    }
  }

  @override
  Future<CreatedCase> createCase(CaseDraft draft) async {
    final user = _auth.currentUser;
    if (user == null) throw const CaseFailure('not_signed_in');

    final ownerOrgId = await _ownerOrgIdOf(user);
    final nationalIdHash = _hasher.hash(draft.nationalId);
    final caseRef = _firestore.collection(_households).doc();
    final counterRef = _firestore.doc(_counterDocument);

    try {
      final caseCode = await _firestore.runTransaction<String>((
        transaction,
      ) async {
        final counter = await transaction.get(counterRef);
        final current = (counter.data()?['value'] as num?)?.toInt() ?? 0;
        final next = current + 1;
        final code = 'CASE-${next.toString().padLeft(5, '0')}';

        transaction.set(counterRef, <String, dynamic>{
          'value': next,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        transaction.set(
          caseRef,
          draft.toDocument(
            caseCode: code,
            createdByUid: user.uid,
            ownerOrgId: ownerOrgId,
            nationalIdHash: nationalIdHash,
            nationalIdKeyVersion: NationalIdHasher.keyVersion,
            createdAt: FieldValue.serverTimestamp(),
          ),
        );

        return code;
      });

      return CreatedCase(
        id: caseRef.id,
        caseCode: caseCode,
        status: CaseStatus.newCase,
        createdAt: DateTime.now(),
      );
    } on FirebaseException catch (error) {
      if (kDebugMode) {
        // Shows in the run console; enough to tell which rule refused.
        debugPrint(
          'createCase failed: ${error.code} ${error.message} '
          '(uid=${user.uid}, ownerOrgId=$ownerOrgId)',
        );
      }
      throw CaseFailure(
        error.code == 'permission-denied'
            ? 'permission_denied'
            : 'case_write_failed',
      );
    } catch (_) {
      throw const CaseFailure('case_write_failed');
    }
  }

  /// The organization a new case belongs to.
  ///
  /// Staff use the `orgId` custom claim set by the Admin SDK. A charity
  /// account (`users/{uid}.accountType == CHARITY_ORG`) without that claim is
  /// its own organization, so its id is the account uid; the rules accept the
  /// same two cases. Anyone else (e.g. a donor) is rejected early.
  Future<String> _ownerOrgIdOf(User user) async {
    try {
      final token = await user.getIdTokenResult();
      final orgId = token.claims?['orgId'];
      if (orgId is String && orgId.isNotEmpty) return orgId;

      final profile = (await _firestore.collection(_users).doc(user.uid).get())
          .data();
      if (profile?['accountType'] == _charityAccountType) {
        // Same conditions as isCharityAccount in the rules, checked first so
        // the user is told why instead of a bare permission error.
        if (profile?['status'] == 'suspended') {
          throw const CaseFailure('account_suspended');
        }
        final organization = profile?['organizationProfile'];
        if (organization is Map && organization['status'] == 'rejected') {
          throw const CaseFailure('charity_rejected');
        }
        if (organization is Map && organization['isActive'] == false) {
          throw const CaseFailure('charity_inactive');
        }
        return user.uid;
      }
    } on FirebaseException {
      throw const CaseFailure('case_write_failed');
    }
    throw const CaseFailure('not_org_member');
  }
}
