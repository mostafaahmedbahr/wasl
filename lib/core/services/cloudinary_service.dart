import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../config/app_config.dart';
import '../error/failure.dart';

/// Result of an unsigned Cloudinary image upload.
class CloudinaryUpload {
  const CloudinaryUpload({required this.url, required this.publicId});

  final String url;
  final String publicId;
}

/// Contract used by the registration cubit so tests can inject a fake.
abstract interface class OrganizationImageUploader {
  Future<CloudinaryUpload> uploadImage(XFile file);
}

/// Demo-only stand-in so the charity flow stays usable without credentials.
/// Never selected in Firebase mode.
class DemoOrganizationImageUploader implements OrganizationImageUploader {
  const DemoOrganizationImageUploader();

  @override
  Future<CloudinaryUpload> uploadImage(XFile file) async =>
      const CloudinaryUpload(
        url: 'https://placehold.co/240x240?text=WASL',
        publicId: 'demo/logo-placeholder',
      );
}

/// Uploads the charity image with an unsigned upload preset.
/// No API secret is ever shipped in the client.
class CloudinaryService implements OrganizationImageUploader {
  const CloudinaryService({http.Client? client}) : _httpClient = client;

  final http.Client? _httpClient;

  @override
  Future<CloudinaryUpload> uploadImage(XFile file) async {
    if (!AppConfig.cloudinaryConfigured) {
      throw const ValidationFailure('cloudinary_not_configured');
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/${AppConfig.cloudinaryCloudName}/image/upload',
    );
    final ownedClient = _httpClient == null;
    final client = _httpClient ?? http.Client();
    try {
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = AppConfig.cloudinaryUploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', file.path));

      final streamed = await client.send(request);
      final response = await http.Response.fromStream(streamed);
      if (response.statusCode != 200) {
        throw const BackendFailure('cloudinary_upload_failed');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const BackendFailure('cloudinary_upload_failed');
      }
      final url = decoded['secure_url'];
      final publicId = decoded['public_id'];
      if (url is! String || url.isEmpty || publicId is! String) {
        throw const BackendFailure('cloudinary_upload_failed');
      }
      return CloudinaryUpload(url: url, publicId: publicId);
    } on Failure {
      rethrow;
    } catch (_) {
      throw const BackendFailure('cloudinary_upload_failed');
    } finally {
      if (ownedClient) client.close();
    }
  }
}
