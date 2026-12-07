// Checks the send-only FCM key in dart_defines.json without notifying
// anyone: a validate_only request to a made-up token.
//
//   dart run tools/check_fcm_key.dart
//
// 400 INVALID_ARGUMENT = the key signs in and may send (the token is fake).
// 401/403 = wrong key, missing role, or the FCM API is disabled.
import 'dart:convert';
import 'dart:io';

import 'package:googleapis_auth/auth_io.dart';

Future<void> main() async {
  final defines =
      jsonDecode(File('dart_defines.json').readAsStringSync())
          as Map<String, dynamic>;
  final encoded = defines['WASL_FCM_SERVICE_ACCOUNT'] as String? ?? '';
  if (encoded.isEmpty) {
    stderr.writeln('WASL_FCM_SERVICE_ACCOUNT is missing in dart_defines.json');
    exit(1);
  }
  final json =
      jsonDecode(utf8.decode(base64.decode(encoded))) as Map<String, dynamic>;
  stdout.writeln('account: ${json['client_email']}');

  final client = await clientViaServiceAccount(
    ServiceAccountCredentials.fromJson(json),
    const ['https://www.googleapis.com/auth/firebase.messaging'],
  );
  try {
    final response = await client.post(
      Uri.parse(
        'https://fcm.googleapis.com/v1/projects/${json['project_id']}/messages:send',
      ),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'validate_only': true,
        'message': {
          'token': 'not-a-real-device-token',
          'notification': {'title': 'check', 'body': 'check'},
        },
      }),
    );
    final status =
        (jsonDecode(response.body) as Map?)?['error']?['status'] ?? 'OK';
    stdout.writeln('FCM answered: ${response.statusCode} $status');
    stdout.writeln(
      response.statusCode == 400 || response.statusCode == 200
          ? 'Key works: it can send pushes.'
          : 'Key cannot send: check the role and that the FCM API is enabled.',
    );
  } finally {
    client.close();
  }
}
