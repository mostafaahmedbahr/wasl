import 'package:flutter/foundation.dart';

@immutable
/// Uploaded document URLs for one household case.
class CaseDocumentUrls {
  const CaseDocumentUrls({
    this.idCardFrontUrl,
    this.idCardBackUrl,
    this.personalPhotoUrl,
    this.medicalDocumentUrl,
    this.socialResearchUrl,
  });

  final String? idCardFrontUrl;
  final String? idCardBackUrl;
  final String? personalPhotoUrl;
  final String? medicalDocumentUrl;
  final String? socialResearchUrl;

  bool get hasIdCard =>
      (idCardFrontUrl ?? '').isNotEmpty && (idCardBackUrl ?? '').isNotEmpty;

  factory CaseDocumentUrls.fromMap(Map<String, dynamic> map) {
    String? read(String key) => map[key] as String?;
    return CaseDocumentUrls(
      idCardFrontUrl: read('idCardFrontUrl'),
      idCardBackUrl: read('idCardBackUrl'),
      personalPhotoUrl: read('personalPhotoUrl'),
      medicalDocumentUrl: read('medicalDocumentUrl'),
      socialResearchUrl: read('socialResearchUrl'),
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'idCardFrontUrl': idCardFrontUrl,
    'idCardBackUrl': idCardBackUrl,
    'personalPhotoUrl': personalPhotoUrl,
    'medicalDocumentUrl': medicalDocumentUrl,
    'socialResearchUrl': socialResearchUrl,
  };
}
