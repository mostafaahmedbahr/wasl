import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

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

/// Uploads images with an unsigned upload preset.
///
/// The preset only allows image uploads, and no API secret is ever shipped in
/// the client. Failures carry a specific code so the UI can say what to fix:
/// `cloudinary_not_configured` (dart-defines missing),
/// `cloudinary_preset_invalid` (wrong cloud name, or the preset is missing or
/// not unsigned), `cloudinary_file_too_large`, `cloudinary_network` and
/// `cloudinary_upload_failed`.
class CloudinaryService implements OrganizationImageUploader {
  const CloudinaryService({
    http.Client? client,
    this.cloudName = AppConfig.cloudinaryCloudName,
    this.uploadPreset = AppConfig.cloudinaryUploadPreset,
  }) : _httpClient = client;

  final http.Client? _httpClient;
  final String cloudName;
  final String uploadPreset;

  static const Duration _timeout = Duration(seconds: 60);

  bool get isConfigured => cloudName.isNotEmpty && uploadPreset.isNotEmpty;

  @override
  Future<CloudinaryUpload> uploadImage(XFile file) async {
    if (!isConfigured) {
      throw const ImageUploadFailure('cloudinary_not_configured');
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );
    final ownsClient = _httpClient == null;
    final client = _httpClient ?? http.Client();
    try {
      // Bytes rather than a file path: works on web and with content:// URIs.
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = uploadPreset
        ..files.add(
          http.MultipartFile.fromBytes(
            'file',
            await file.readAsBytes(),
            filename: file.name.isEmpty ? 'upload.jpg' : file.name,
          ),
        );

      final streamed = await client.send(request).timeout(_timeout);
      final response = await http.Response.fromStream(streamed);
      final decoded = _decode(response.body);
      if (response.statusCode != 200) {
        final message = _errorMessage(decoded);
        if (kDebugMode) {
          debugPrint(
            'Cloudinary upload failed (${response.statusCode}): $message',
          );
        }
        throw ImageUploadFailure(errorCodeFor(response.statusCode, message));
      }

      final url = decoded?['secure_url'];
      final publicId = decoded?['public_id'];
      if (url is! String || url.isEmpty || publicId is! String) {
        throw const ImageUploadFailure('cloudinary_upload_failed');
      }
      return CloudinaryUpload(url: url, publicId: publicId);
    } on Failure {
      rethrow;
    } on TimeoutException {
      throw const ImageUploadFailure('cloudinary_network');
    } on http.ClientException {
      throw const ImageUploadFailure('cloudinary_network');
    } catch (_) {
      throw const ImageUploadFailure('cloudinary_upload_failed');
    } finally {
      if (ownsClient) client.close();
    }
  }

  /// Maps Cloudinary's HTTP status and `error.message` to a stable code.
  @visibleForTesting
  static String errorCodeFor(int statusCode, String message) {
    final text = message.toLowerCase();
    if (text.contains('file size too large') || statusCode == 413) {
      return 'cloudinary_file_too_large';
    }
    if (statusCode == 401 ||
        statusCode == 403 ||
        statusCode == 404 ||
        text.contains('preset') ||
        text.contains('cloud_name') ||
        text.contains('api key')) {
      return 'cloudinary_preset_invalid';
    }
    return 'cloudinary_upload_failed';
  }

  static Map<String, dynamic>? _decode(String body) {
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  static String _errorMessage(Map<String, dynamic>? body) {
    final error = body?['error'];
    if (error is Map && error['message'] is String) {
      return error['message'] as String;
    }
    return '';
  }
}
