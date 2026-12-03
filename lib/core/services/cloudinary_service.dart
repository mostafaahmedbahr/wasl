import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/config/app_config.dart';
import 'package:wasl/core/error/failure.dart';

/// Result of an unsigned Cloudinary image upload.
class CloudinaryUpload {
  const CloudinaryUpload({required this.url, required this.publicId});

  final String url;
  final String publicId;
}

/// Generic image upload contract so features and tests can inject a fake.
abstract interface class ImageUploader {
  Future<CloudinaryUpload> uploadImage(XFile file);
}

/// Backwards-compatible name used by the registration flow.
abstract interface class OrganizationImageUploader implements ImageUploader {}

/// Uploads the organization logo with an unsigned upload preset.
///
/// The preset only allows image uploads, and no API secret is ever shipped in
/// the client.
class CloudinaryService implements OrganizationImageUploader {
  const CloudinaryService({http.Client? client}) : _httpClient = client;

  final http.Client? _httpClient;

  @override
  Future<CloudinaryUpload> uploadImage(XFile file) async {
    if (!AppConfig.cloudinaryConfigured) {
      throw const ImageUploadFailure('cloudinary_not_configured');
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/${AppConfig.cloudinaryCloudName}/image/upload',
    );
    final ownsClient = _httpClient == null;
    final client = _httpClient ?? http.Client();
    try {
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = AppConfig.cloudinaryUploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', file.path));

      final streamed = await client.send(request);
      final response = await http.Response.fromStream(streamed);
      if (response.statusCode != 200) {
        throw const ImageUploadFailure('cloudinary_upload_failed');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const ImageUploadFailure('cloudinary_upload_failed');
      }
      final url = decoded['secure_url'];
      final publicId = decoded['public_id'];
      if (url is! String || url.isEmpty || publicId is! String) {
        throw const ImageUploadFailure('cloudinary_upload_failed');
      }
      return CloudinaryUpload(url: url, publicId: publicId);
    } on Failure {
      rethrow;
    } catch (_) {
      throw const ImageUploadFailure('cloudinary_upload_failed');
    } finally {
      if (ownsClient) client.close();
    }
  }
}
