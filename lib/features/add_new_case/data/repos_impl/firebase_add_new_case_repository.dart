import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/services/case_change_notifier.dart';
import 'package:wasl/core/cases/data/services/case_org_resolver.dart';
import 'package:wasl/core/edit_requests/data/services/identity_lookup.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/security/national_id_hasher.dart';
import 'package:wasl/core/utils/date_parsing.dart';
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
  const FirebaseAddNewCaseRepository(
    this._auth,
    this._firestore,
    this._hasher,
    this._orgResolver, [
    this._changes,
  ]);

  static const String _households = 'households';
  static const String _counterDocument = 'caseCounters/global';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final NationalIdHasher _hasher;
  final CaseOrgResolver _orgResolver;
  final CaseChangeNotifier? _changes;

  @override
  Future<List<CaseDuplicate>> findDuplicates(String nationalId) async {
    if (normalizeNationalId(nationalId).length != 14) {
      return const <CaseDuplicate>[];
    }
    final user = _auth.currentUser;
    if (user == null) throw const CaseFailure('not_signed_in');
    final ownerOrgId = await _ownerOrgIdOf(user);
    final hash = _hasher.hash(nationalId);

    // Rules only let members read their own org's households, so the
    // query covers the caller's organization; households of other
    // charities come from identityLookup (docs v1.8), which only approved
    // charities may read.
    final List<CaseDuplicate> own;
    try {
      final snapshot = await _firestore
          .collection(_households)
          .where('ownerOrgId', isEqualTo: ownerOrgId)
          .where('nationalIdHash', isEqualTo: hash)
          .limit(5)
          .get();
      own = snapshot.docs
          .map((doc) => CaseDuplicate.fromMap(id: doc.id, data: doc.data()))
          .toList(growable: false);
    } on FirebaseException {
      throw const CaseFailure('case_lookup_failed');
    } catch (_) {
      throw const CaseFailure('case_lookup_failed');
    }
    return [...own, ...await _otherOrgMatches(hash, ownerOrgId)];
  }

  Future<List<CaseDuplicate>> _otherOrgMatches(
    String hash,
    String ownerOrgId,
  ) async {
    try {
      final lookup = await IdentityLookup.doc(_firestore, hash).get();
      return [
        for (final match in IdentityLookup.parse(lookup.data()))
          if (match.ownerOrgId.isNotEmpty && match.ownerOrgId != ownerOrgId)
            CaseDuplicate.otherOrg(
              householdId: match.householdId,
              caseCode: match.caseCode,
              ownerOrgId: match.ownerOrgId,
              nationalIdHash: hash,
            ),
      ];
    } on FirebaseException {
      // A charity not approved yet may not read the lookup: it simply sees
      // no cross-charity matches.
      return const [];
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
        transaction.set(
          IdentityLookup.doc(_firestore, nationalIdHash),
          IdentityLookup.entry(
            householdId: caseRef.id,
            ownerOrgId: ownerOrgId,
            caseCode: code,
          ),
          SetOptions(merge: true),
        );

        return code;
      });

      _changes?.caseChanged(caseRef.id);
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

  @override
  Future<void> updateCase(HouseholdCase original, CaseDraft draft) async {
    final user = _auth.currentUser;
    if (user == null) throw const CaseFailure('not_signed_in');
    final caseRef = _firestore.collection(_households).doc(original.id);
    try {
      await _firestore.runTransaction<void>((transaction) async {
        final snapshot = await transaction.get(caseRef);
        final data = snapshot.data();
        if (data == null) throw const CaseFailure('case_not_found');
        final version = parseInt(data['version']) ?? 1;
        if (version != original.version) {
          throw const CaseFailure('case_changed');
        }
        transaction.update(caseRef, <String, dynamic>{
          ...draft.editableFields(),
          'updatedAt': FieldValue.serverTimestamp(),
          'updatedByUid': user.uid,
          'version': version + 1,
        });
      });
    } on CaseFailure {
      rethrow;
    } on FirebaseException catch (error) {
      throw CaseFailure(
        error.code == 'permission-denied'
            ? 'permission_denied'
            : 'case_update_failed',
      );
    }
    _changes?.caseChanged(original.id);
  }

  /// See [CaseOrgResolver]; a failed profile read is reported as a failed
  /// write, as before.
  Future<String> _ownerOrgIdOf(User user) async {
    try {
      return await _orgResolver.ownerOrgIdOf(user);
    } on CaseFailure catch (failure) {
      if (failure.code == 'case_lookup_failed') {
        throw const CaseFailure('case_write_failed');
      }
      rethrow;
    }
  }
}
