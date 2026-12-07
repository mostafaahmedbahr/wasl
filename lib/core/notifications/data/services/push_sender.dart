import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

import 'package:wasl/core/config/app_config.dart';

/// One push to send: who gets it and what it says.
@immutable
class PushMessage {
  const PushMessage({
    required this.tokens,
    required this.title,
    required this.body,
    required this.tag,
  });

  final List<String> tokens;
  final String title;
  final String body;

  /// Same value as the in-app notification key: on Android a later alert
  /// with this tag replaces the push instead of showing twice.
  final String tag;
}

/// Sends pushes through FCM.
abstract interface class PushSender {
  /// Whether sending is set up in this build.
  bool get isConfigured;

  /// Sends [message] to each token; returns how many FCM accepted. Never
  /// throws: a push is a bonus on top of the in-app notification center.
  Future<int> send(PushMessage message);
}

/// FCM HTTP v1, signed with a **send-only** service account whose JSON is
/// passed at build time (`WASL_FCM_SERVICE_ACCOUNT`, base64). There is no
/// server (no Cloud Functions), so the key ships inside the app: the account
/// must have only the "Firebase Cloud Messaging API Admin" role, so a leaked
/// key can send pushes and nothing else. See docs/push-notifications.md.
class FcmPushSender implements PushSender {
  FcmPushSender({String? serviceAccountBase64})
    : _encoded = serviceAccountBase64 ?? AppConfig.fcmServiceAccount;

  static const String _scope =
      'https://www.googleapis.com/auth/firebase.messaging';

  final String _encoded;
  AutoRefreshingAuthClient? _client;
  String? _projectId;

  @override
  bool get isConfigured => _encoded.isNotEmpty;

  Future<AutoRefreshingAuthClient?> _authClient() async {
    if (_client != null) return _client;
    if (!isConfigured) return null;
    final json =
        jsonDecode(utf8.decode(base64.decode(_encoded.trim())))
            as Map<String, dynamic>;
    _projectId = json['project_id'] as String?;
    _client = await clientViaServiceAccount(
      ServiceAccountCredentials.fromJson(json),
      const [_scope],
    );
    return _client;
  }

  @override
  Future<int> send(PushMessage message) async {
    if (message.tokens.isEmpty) return 0;
    try {
      final client = await _authClient();
      final projectId = _projectId;
      if (client == null || projectId == null) return 0;
      final url = Uri.parse(
        'https://fcm.googleapis.com/v1/projects/$projectId/messages:send',
      );
      final results = await Future.wait([
        for (final token in message.tokens.toSet())
          _sendOne(client, url, token, message),
      ]);
      return results.where((sent) => sent).length;
    } catch (error) {
      if (kDebugMode) debugPrint('push.send: $error');
      return 0;
    }
  }

  Future<bool> _sendOne(
    http.Client client,
    Uri url,
    String token,
    PushMessage message,
  ) async {
    try {
      final response = await client.post(
        url,
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({
          'message': {
            'token': token,
            'notification': {'title': message.title, 'body': message.body},
            'data': {'key': message.tag},
            'android': {
              'priority': 'HIGH',
              'notification': {
                'tag': message.tag,
                'channel_id': AppConfig.notificationChannelId,
              },
            },
            'apns': {
              'headers': {'apns-collapse-id': message.tag},
            },
          },
        }),
      );
      // 404/400 UNREGISTERED: the app was removed from that phone.
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
