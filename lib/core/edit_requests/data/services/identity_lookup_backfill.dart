import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/edit_requests/data/services/identity_lookup.dart';

/// Writes the `identityLookup` entries of cases registered before the
/// lookup existed (docs v1.8). New cases get theirs when they are created.
abstract interface class IdentityLookupBackfill {
  /// Best effort; never throws.
  Future<void> ensure(List<HouseholdCase> cases);
}

/// Runs once per organization on this device. Entries are written one per
/// commit: two households of the same family share a lookup document, and
/// the rules check one added entry per write.
class FirebaseIdentityLookupBackfill implements IdentityLookupBackfill {
  FirebaseIdentityLookupBackfill(this._firestore);

  static const String _keyPrefix = 'identity_lookup_backfill_v1_';
  static const int _parallel = 8;

  final FirebaseFirestore _firestore;
  bool _running = false;

  @override
  Future<void> ensure(List<HouseholdCase> cases) async {
    if (_running || cases.isEmpty) return;
    final orgId = cases.first.ownerOrgId;
    if (orgId.isEmpty) return;
    _running = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_keyPrefix$orgId';
      if (prefs.getBool(key) ?? false) return;

      final pending = [
        for (final item in cases)
          if (item.nationalIdHash.length == 64 && item.caseCode.isNotEmpty)
            item,
      ];
      var failures = 0;
      for (var i = 0; i < pending.length; i += _parallel) {
        final chunk = pending.skip(i).take(_parallel);
        final results = await Future.wait(chunk.map(_write));
        failures += results.where((ok) => !ok).length;
      }
      if (failures == 0) await prefs.setBool(key, true);
    } catch (error) {
      if (kDebugMode) debugPrint('identityLookup.backfill: $error');
    } finally {
      _running = false;
    }
  }

  Future<bool> _write(HouseholdCase item) async {
    try {
      await IdentityLookup.doc(_firestore, item.nationalIdHash).set(
        IdentityLookup.entry(
          householdId: item.id,
          ownerOrgId: item.ownerOrgId,
          caseCode: item.caseCode,
        ),
        SetOptions(merge: true),
      );
      return true;
    } on FirebaseException catch (error) {
      if (kDebugMode) {
        debugPrint('identityLookup.backfill ${item.id}: ${error.code}');
      }
      return false;
    }
  }
}

class NoopIdentityLookupBackfill implements IdentityLookupBackfill {
  const NoopIdentityLookupBackfill();

  @override
  Future<void> ensure(List<HouseholdCase> cases) async {}
}
