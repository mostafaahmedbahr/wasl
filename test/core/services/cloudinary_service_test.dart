import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/services/cloudinary_service.dart';

XFile _image() => XFile.fromData(
  Uint8List.fromList(const [1, 2, 3]),
  name: 'logo.png',
  mimeType: 'image/png',
);

Matcher _failsWith(String code) =>
    throwsA(isA<ImageUploadFailure>().having((f) => f.code, 'code', code));

void main() {
  test('refuses to upload without a cloud name and preset', () {
    const service = CloudinaryService(cloudName: '', uploadPreset: '');
    expect(
      service.uploadImage(_image()),
      _failsWith('cloudinary_not_configured'),
    );
  });

  test('posts to the cloud endpoint and returns the secure URL', () async {
    late http.BaseRequest sent;
    final client = MockClient((request) async {
      sent = request;
      return http.Response(
        jsonEncode({'secure_url': 'https://res/x.png', 'public_id': 'wasl/x'}),
        200,
      );
    });
    final service = CloudinaryService(
      client: client,
      cloudName: 'demo',
      uploadPreset: 'wasl_unsigned',
    );

    final upload = await service.uploadImage(_image());

    expect(
      sent.url.toString(),
      'https://api.cloudinary.com/v1_1/demo/image/upload',
    );
    expect(upload.url, 'https://res/x.png');
    expect(upload.publicId, 'wasl/x');
  });

  test('maps a missing or signed preset to cloudinary_preset_invalid', () {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'error': {
            'message': 'Upload preset must be whitelisted for unsigned uploads',
          },
        }),
        400,
      ),
    );
    final service = CloudinaryService(
      client: client,
      cloudName: 'demo',
      uploadPreset: 'signed_preset',
    );

    expect(
      service.uploadImage(_image()),
      _failsWith('cloudinary_preset_invalid'),
    );
  });

  test('maps Cloudinary errors to stable codes', () {
    expect(
      CloudinaryService.errorCodeFor(401, 'Invalid cloud_name wrong'),
      'cloudinary_preset_invalid',
    );
    expect(
      CloudinaryService.errorCodeFor(400, 'File size too large. Got 12MB.'),
      'cloudinary_file_too_large',
    );
    expect(CloudinaryService.errorCodeFor(500, ''), 'cloudinary_upload_failed');
  });

  test('network errors become cloudinary_network', () {
    final client = MockClient((_) async => throw http.ClientException('down'));
    final service = CloudinaryService(
      client: client,
      cloudName: 'demo',
      uploadPreset: 'p',
    );
    expect(service.uploadImage(_image()), _failsWith('cloudinary_network'));
  });
}
