import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// One household that carries a hashed national id, as listed in
/// `identityLookup/{nationalIdHash}`.
@immutable
class IdentityMatch {
  const IdentityMatch({
    required this.householdId,
    required this.ownerOrgId,
    required this.caseCode,
  });

  final String householdId;
  final String ownerOrgId;
  final String caseCode;
}

/// `identityLookup/{nationalIdHash}`: `owners` maps each household id to
/// its `{ownerOrgId, caseCode}` (docs v1.8). It lets an approved charity
/// learn that a family is already registered elsewhere, without reading
/// the household itself. Only the household's owner writes its entry.
abstract final class IdentityLookup {
  static const String collection = 'identityLookup';

  static DocumentReference<Map<String, dynamic>> doc(
    FirebaseFirestore firestore,
    String nationalIdHash,
  ) => firestore.collection(collection).doc(nationalIdHash);

  /// Write with `SetOptions(merge: true)`, alone or in the same transaction
  /// that creates the household.
  static Map<String, dynamic> entry({
    required String householdId,
    required String ownerOrgId,
    required String caseCode,
  }) => <String, dynamic>{
    'owners': <String, dynamic>{
      householdId: <String, dynamic>{
        'ownerOrgId': ownerOrgId,
        'caseCode': caseCode,
      },
    },
    'lastHouseholdId': householdId,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  static List<IdentityMatch> parse(Map<String, dynamic>? data) {
    final owners = data?['owners'];
    if (owners is! Map) return const [];
    return [
      for (final entry in owners.entries)
        if (entry.key is String && entry.value is Map)
          IdentityMatch(
            householdId: entry.key as String,
            ownerOrgId: (entry.value as Map)['ownerOrgId'] as String? ?? '',
            caseCode: (entry.value as Map)['caseCode'] as String? ?? '',
          ),
    ];
  }
}
