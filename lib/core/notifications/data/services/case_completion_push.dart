import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/services/case_org_resolver.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/notifications_strings.dart';
import 'package:wasl/core/notifications/data/models/app_notification.dart';
import 'package:wasl/core/notifications/data/services/push_sender.dart';

/// Pushes "aid delivered" to the donors of one case when its charity closes
/// it as completed (HH-9). Only donors with a **confirmed** donation to that
/// case get it, in the language their app last used.
abstract interface class CaseCompletionPush {
  /// Best effort; returns how many phones FCM accepted. Never throws: the
  /// status change already succeeded and donors still see it in the app.
  Future<int> notifyDonors(HouseholdCase item, {String caseTitle = ''});
}

class FirebaseCaseCompletionPush implements CaseCompletionPush {
  const FirebaseCaseCompletionPush(
    this._auth,
    this._firestore,
    this._orgResolver,
    this._sender,
  );

  /// Firestore's limit for `whereIn`.
  static const int _whereInLimit = 30;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final CaseOrgResolver _orgResolver;
  final PushSender _sender;

  @override
  Future<int> notifyDonors(HouseholdCase item, {String caseTitle = ''}) async {
    final user = _auth.currentUser;
    if (user == null || !_sender.isConfigured) return 0;
    try {
      final orgId = await _orgResolver.ownerOrgIdOf(user);
      // The orgId filter is what the donations read rule checks.
      final donations = await _firestore
          .collection('donations')
          .where('orgId', isEqualTo: orgId)
          .where('caseId', isEqualTo: item.id)
          .where('status', isEqualTo: DonationStatus.confirmed.backendValue)
          .get();
      final donorUids = {
        for (final doc in donations.docs)
          if (doc.data()['donorUid'] case final String uid when uid.isNotEmpty)
            uid,
      }.toList();
      if (donorUids.isEmpty) return 0;

      final tokensByLang = <String, List<String>>{};
      for (var i = 0; i < donorUids.length; i += _whereInLimit) {
        final chunk = donorUids.sublist(
          i,
          (i + _whereInLimit).clamp(0, donorUids.length),
        );
        final snapshot = await _firestore
            .collection('pushTokens')
            .where(FieldPath.documentId, whereIn: chunk)
            .get();
        for (final doc in snapshot.docs) {
          final lang = doc.data()['lang'] == 'en' ? 'en' : 'ar';
          tokensByLang.putIfAbsent(lang, () => []).addAll([
            for (final token in (doc.data()['tokens'] as List? ?? const []))
              if (token is String && token.isNotEmpty) token,
          ]);
        }
      }

      // Same key and text as the in-app notification the donor's app makes.
      final notification = AppNotification(
        key: 'case:${item.id}:completed',
        kind: AppNotificationKind.caseCompleted,
        createdAt: DateTime.now(),
        caseCode: item.caseCode,
        caseTitle: caseTitle,
      );
      var sent = 0;
      for (final entry in tokensByLang.entries) {
        final strings = AppStrings(Locale(entry.key));
        sent += await _sender.send(
          PushMessage(
            tokens: entry.value,
            title: strings.notificationTitle(notification),
            body: strings.notificationBody(notification),
            tag: notification.key,
          ),
        );
      }
      return sent;
    } catch (error) {
      if (kDebugMode) debugPrint('push.caseCompleted: $error');
      return 0;
    }
  }
}

/// Used when Firebase is unavailable, and in tests.
class NoopCaseCompletionPush implements CaseCompletionPush {
  const NoopCaseCompletionPush();

  @override
  Future<int> notifyDonors(HouseholdCase item, {String caseTitle = ''}) async =>
      0;
}
