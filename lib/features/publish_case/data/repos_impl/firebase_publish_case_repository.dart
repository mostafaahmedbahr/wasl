import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/cases/data/services/case_org_resolver.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/publish_case/data/models/publish_case_models.dart';
import 'package:wasl/features/publish_case/data/repos/publish_case_repository.dart';

/// Writes `publicCases/{householdId}` from the app. The rules re-check that
/// the charity is approved, owns the case, and writes only the listed,
/// non-identifying fields.
class FirebasePublishCaseRepository implements PublishCaseRepository {
  const FirebasePublishCaseRepository(
    this._auth,
    this._firestore,
    this._orgResolver,
  );

  static const String _publicCases = 'publicCases';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CaseOrgResolver _orgResolver;

  @override
  Future<PublishCaseContext> load(HouseholdCase householdCase) async {
    final user = _auth.currentUser;
    if (user == null) throw const CaseFailure('not_signed_in');
    final orgId = await _orgResolver.ownerOrgIdOf(user);

    try {
      // The charity's profile: its own for a charity account, its charity's
      // for staff (docs v1.9).
      final profile = (await _firestore.collection('users').doc(orgId).get())
          .data();
      final organization = profile?['organizationProfile'];
      final org = organization is Map
          ? Map<String, dynamic>.from(organization)
          : const <String, dynamic>{};
      // Staff of an org with claims publish as members; a charity account
      // must be approved by the app admin.
      final isCharityAccount = orgId == user.uid;
      final existing = await _publicCase(householdCase.id).get();

      return PublishCaseContext(
        householdCase: householdCase,
        isApproved: org.isEmpty
            ? !isCharityAccount
            : org['status'] == 'approved',
        orgName: _text(org['nameAr']).isNotEmpty
            ? _text(org['nameAr'])
            : _text(profile?['displayName']),
        orgLogoUrl: _text(org['logoUrl']).isEmpty
            ? null
            : _text(org['logoUrl']),
        bankName: _text(org['bankName']),
        bankAccountNumber: _text(org['bankAccountNumber']),
        existing: existing.exists
            ? PublicCase.fromMap(existing.id, existing.data()!)
            : null,
      );
    } on FirebaseException catch (error) {
      _log('load', error);
      throw CaseFailure(_code(error, 'case_lookup_failed'));
    }
  }

  @override
  Future<PublicCase> publish(
    PublishCaseContext context,
    PublishCaseDraft draft,
  ) async {
    if (!context.isApproved) throw const CaseFailure('charity_not_approved');
    final user = _auth.currentUser;
    if (user == null) throw const CaseFailure('not_signed_in');
    final householdCase = context.householdCase;
    final ref = _publicCase(householdCase.id);
    final payment = PublicCasePayment(
      bankName: context.bankName,
      bankAccountNumber: context.bankAccountNumber,
      note: draft.paymentNote,
    ).toMap();

    final content = <String, dynamic>{
      'orgName': context.orgName,
      'orgLogoUrl': context.orgLogoUrl,
      'title': draft.title.trim(),
      'story': draft.story.trim(),
      'category': draft.category.backendValue,
      'requiredAmount': draft.requiredAmount,
      'payment': payment,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    try {
      if (context.existing != null) {
        await ref.update(content);
      } else {
        await ref.set(<String, dynamic>{
          ...content,
          'ownerOrgId': householdCase.ownerOrgId,
          'governorate': householdCase.address.governorate,
          'area': householdCase.address.area,
          'status': PublicCaseStatus.published.backendValue,
          'publishedByUid': user.uid,
          'publishedAt': FieldValue.serverTimestamp(),
        });
      }
      final saved = await ref.get();
      return PublicCase.fromMap(saved.id, saved.data()!);
    } on FirebaseException catch (error) {
      _log('publish', error);
      throw CaseFailure(_code(error, 'publish_failed'));
    }
  }

  @override
  Future<PublicCase> setStatus(
    PublicCase publicCase,
    PublicCaseStatus status,
  ) async {
    final ref = _publicCase(publicCase.id);
    try {
      await ref.update(<String, dynamic>{
        'status': status.backendValue,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      final saved = await ref.get();
      return PublicCase.fromMap(saved.id, saved.data()!);
    } on FirebaseException catch (error) {
      _log('setStatus', error);
      throw CaseFailure(_code(error, 'publish_failed'));
    }
  }

  DocumentReference<Map<String, dynamic>> _publicCase(String id) =>
      _firestore.collection(_publicCases).doc(id);

  static String _text(Object? value) => value is String ? value.trim() : '';

  static String _code(FirebaseException error, String fallback) =>
      error.code == 'permission-denied' ? 'permission_denied' : fallback;

  static void _log(String operation, FirebaseException error) {
    if (kDebugMode) {
      debugPrint('publishCase.$operation: ${error.code} ${error.message}');
    }
  }
}
