import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:wasl/core/auth/data/models/org_membership.dart';
import 'package:wasl/core/error/failure.dart';

/// Decides which organization the signed-in user works for, i.e. the
/// `ownerOrgId` of the cases they add and read.
///
/// Staff use the `orgId` custom claim set by the Admin SDK, or, without it,
/// their active `orgMemberships/{uid}` (docs v1.9). A charity account
/// (`users/{uid}.accountType == CHARITY_ORG`) without that claim is its own
/// organization, so its id is the account uid; the rules accept the same two
/// cases (`actsForOrg` / `canCreateCaseFor`). Anyone else (e.g. a donor) is
/// refused here with a [CaseFailure] that says why, instead of a bare
/// permission error from Firestore.
class CaseOrgResolver {
  const CaseOrgResolver(this._firestore);

  static const String _users = 'users';
  static const String _charityAccountType = 'CHARITY_ORG';
  static const String _staffAccountType = 'CHARITY_STAFF';

  final FirebaseFirestore _firestore;

  /// Codes: `account_suspended`, `charity_rejected`, `charity_inactive`,
  /// `not_org_member`, `case_lookup_failed`.
  Future<String> ownerOrgIdOf(User user) async {
    try {
      final token = await user.getIdTokenResult();
      final orgId = token.claims?['orgId'];
      if (orgId is String && orgId.isNotEmpty) return orgId;

      final profile = (await _firestore.collection(_users).doc(user.uid).get())
          .data();
      if (profile?['accountType'] == _charityAccountType) {
        // Same conditions as isCharityAccount in the rules.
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
      if (profile?['accountType'] == _staffAccountType) {
        if (profile?['status'] == 'suspended') {
          throw const CaseFailure('account_suspended');
        }
        final membership = OrgMembership.fromMap(
          user.uid,
          (await _firestore
                  .collection(OrgMembership.collection)
                  .doc(user.uid)
                  .get())
              .data(),
        );
        if (membership != null && membership.isActive) return membership.orgId;
      }
    } on FirebaseException {
      throw const CaseFailure('case_lookup_failed');
    }
    throw const CaseFailure('not_org_member');
  }
}
