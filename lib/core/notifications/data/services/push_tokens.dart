import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';

/// Keeps the donor's FCM token in `pushTokens/{uid}`, so a charity can push
/// "aid delivered" to the donors of a case even when their app is closed.
abstract interface class PushTokenRegistry {
  /// Saves this device's token (and [languageCode], for the alert's text)
  /// for a donor [user], and keeps it up to date while signed in.
  Future<void> register(AppUser user, String languageCode);

  /// Removes this device's token before sign-out, so the next account on
  /// this phone does not get the previous donor's alerts.
  Future<void> unregister();
}

/// `pushTokens/{uid}` = `{ tokens: [..], lang, updatedAt }`.
class FirebasePushTokenRegistry implements PushTokenRegistry {
  FirebasePushTokenRegistry(this._auth, this._firestore, this._messaging);

  /// A donor's devices; the oldest token is dropped past this.
  static const int maxTokens = 5;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseMessaging _messaging;

  StreamSubscription<String>? _refresh;
  String? _uid;
  String? _token;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _firestore.collection('pushTokens').doc(uid);

  @override
  Future<void> register(AppUser user, String languageCode) async {
    if (!user.isDonor || _auth.currentUser?.uid != user.uid) return;
    try {
      await _messaging.requestPermission();
      final token = await _messaging.getToken();
      if (token == null) return;
      _uid = user.uid;
      _token = token;
      await _save(user.uid, token, languageCode);

      await _refresh?.cancel();
      _refresh = _messaging.onTokenRefresh.listen((fresh) {
        final old = _token;
        _token = fresh;
        unawaited(_save(user.uid, fresh, languageCode, replacing: old));
      });
    } catch (error) {
      // No Google Play services, permission denied, offline: the in-app
      // notification center still works.
      if (kDebugMode) debugPrint('push.register: $error');
    }
  }

  Future<void> _save(
    String uid,
    String token,
    String languageCode, {
    String? replacing,
  }) async {
    final doc = _doc(uid);
    await _firestore.runTransaction<void>((transaction) async {
      final current = await transaction.get(doc);
      final tokens = [
        for (final saved in (current.data()?['tokens'] as List? ?? const []))
          if (saved is String && saved != token && saved != replacing) saved,
        token,
      ];
      transaction.set(doc, <String, dynamic>{
        'tokens': tokens.length > maxTokens
            ? tokens.sublist(tokens.length - maxTokens)
            : tokens,
        'lang': languageCode == 'en' ? 'en' : 'ar',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> unregister() async {
    final uid = _uid;
    final token = _token;
    await _refresh?.cancel();
    _refresh = null;
    _uid = null;
    _token = null;
    if (uid == null || token == null) return;
    try {
      await _doc(uid).update(<String, dynamic>{
        'tokens': FieldValue.arrayRemove([token]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await _messaging.deleteToken();
    } catch (error) {
      if (kDebugMode) debugPrint('push.unregister: $error');
    }
  }
}

/// Used when Firebase is unavailable, and in tests.
class NoopPushTokenRegistry implements PushTokenRegistry {
  const NoopPushTokenRegistry();

  @override
  Future<void> register(AppUser user, String languageCode) async {}

  @override
  Future<void> unregister() async {}
}
