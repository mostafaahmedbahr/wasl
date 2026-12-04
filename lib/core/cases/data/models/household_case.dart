import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/case_documents.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/case_status_change.dart';
import 'package:wasl/core/cases/data/models/family_member.dart';
import 'package:wasl/core/cases/data/models/need.dart';
import 'package:wasl/core/cases/data/models/previous_aid.dart';
import 'package:wasl/core/cases/data/models/social_assessment.dart';
import 'package:wasl/core/utils/backend_enum.dart';
import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/core/utils/date_parsing.dart';

/// Where the household lives. Ids come from `EgyptLocations`.
@immutable
class HouseholdAddress {
  const HouseholdAddress({
    required this.governorate,
    required this.area,
    required this.housingType,
    this.details = '',
    this.rentAmount,
  });

  final String governorate;
  final String area;
  final String details;
  final HousingType housingType;
  final double? rentAmount;

  factory HouseholdAddress.fromMap(Map<String, dynamic> map) {
    return HouseholdAddress(
      governorate: map['governorate'] as String? ?? '',
      area: map['area'] as String? ?? '',
      details: map['details'] as String? ?? '',
      housingType: enumFromBackend(
        HousingType.values,
        map['housingType'],
        fallback: HousingType.other,
      ),
      rentAmount: parseDouble(map['rentAmount']),
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'governorate': governorate,
    'area': area,
    'details': details.trim(),
    'housingType': housingType.backendValue,
    'rentAmount': rentAmount,
  };
}

/// Household counts plus the listed members.
@immutable
class HouseholdComposition {
  const HouseholdComposition({
    required this.size,
    this.workingCount = 0,
    this.childrenCount = 0,
    this.elderlyCount = 0,
    this.disabledCount = 0,
    this.studentsCount = 0,
    this.members = const <FamilyMember>[],
  });

  final int size;
  final int workingCount;
  final int childrenCount;
  final int elderlyCount;
  final int disabledCount;
  final int studentsCount;
  final List<FamilyMember> members;

  factory HouseholdComposition.fromMap(Map<String, dynamic> map) {
    return HouseholdComposition(
      size: parseInt(map['size']) ?? 1,
      workingCount: parseInt(map['workingCount']) ?? 0,
      childrenCount: parseInt(map['childrenCount']) ?? 0,
      elderlyCount: parseInt(map['elderlyCount']) ?? 0,
      disabledCount: parseInt(map['disabledCount']) ?? 0,
      studentsCount: parseInt(map['studentsCount']) ?? 0,
      members: _mapList(map['members'], FamilyMember.fromMap),
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'size': size,
    'workingCount': workingCount,
    'childrenCount': childrenCount,
    'elderlyCount': elderlyCount,
    'disabledCount': disabledCount,
    'studentsCount': studentsCount,
    'members': members.map((m) => m.toMap()).toList(growable: false),
  };
}

/// A household case (`households/{id}`) as read back from Firestore.
///
/// The raw national ID is never part of this model: only the keyed hash and
/// the last four digits (docs/04-identity-matching.md).
@immutable
class HouseholdCase {
  const HouseholdCase({
    required this.id,
    required this.caseCode,
    required this.ownerOrgId,
    required this.status,
    required this.headFullName,
    required this.nationalIdHash,
    required this.nationalIdLast4,
    required this.primaryPhone,
    required this.maritalStatus,
    required this.address,
    required this.family,
    required this.assessment,
    required this.createdByUid,
    this.dateOfBirth,
    this.alternatePhone,
    this.needs = const <Need>[],
    this.documents = const CaseDocumentUrls(),
    this.previousAid = const PreviousAid(),
    this.statusHistory = const <CaseStatusChange>[],
    this.employeeName = '',
    this.createdAt,
    this.updatedAt,
    this.version = 1,
  });

  final String id;
  final String caseCode;
  final String ownerOrgId;
  final CaseStatus status;

  final String headFullName;
  final String nationalIdHash;
  final String nationalIdLast4;
  final DateTime? dateOfBirth;
  final String primaryPhone;
  final String? alternatePhone;
  final MaritalStatus maritalStatus;

  final HouseholdAddress address;
  final HouseholdComposition family;
  final SocialAssessment assessment;
  final List<Need> needs;
  final CaseDocumentUrls documents;
  final PreviousAid previousAid;
  final List<CaseStatusChange> statusHistory;

  final String employeeName;
  final String createdByUid;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Optimistic-concurrency counter, incremented on every update.
  final int version;

  factory HouseholdCase.fromMap(String id, Map<String, dynamic> map) {
    return HouseholdCase(
      id: id,
      caseCode: map['caseCode'] as String? ?? '',
      ownerOrgId: map['ownerOrgId'] as String? ?? '',
      status: CaseStatus.fromBackend(map['status']),
      headFullName: map['fullName'] as String? ?? '',
      nationalIdHash: map['nationalIdHash'] as String? ?? '',
      nationalIdLast4: map['nationalIdLast4'] as String? ?? '',
      dateOfBirth: parseFlexibleDate(map['dob']),
      primaryPhone: map['primaryPhone'] as String? ?? '',
      alternatePhone: map['alternatePhone'] as String?,
      maritalStatus: enumFromBackend(
        MaritalStatus.values,
        map['maritalStatus'],
        fallback: MaritalStatus.single,
      ),
      address: HouseholdAddress.fromMap(_map(map['address'])),
      family: HouseholdComposition.fromMap(_map(map['family'])),
      assessment: SocialAssessment.fromMap(_map(map['assessment'])),
      needs: _mapList(map['needs'], Need.fromMap),
      documents: CaseDocumentUrls.fromMap(_map(map['documents'])),
      previousAid: PreviousAid.fromMap(_map(map['previousAid'])),
      statusHistory: _mapList(map['statusHistory'], CaseStatusChange.fromMap),
      employeeName: map['employeeName'] as String? ?? '',
      createdByUid: map['createdByUid'] as String? ?? '',
      createdAt: parseFlexibleDate(map['createdAt']),
      updatedAt: parseFlexibleDate(map['updatedAt']),
      version: parseInt(map['version']) ?? 1,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'caseCode': caseCode,
    'ownerOrgId': ownerOrgId,
    'status': status.backendValue,
    'fullName': headFullName,
    'nationalIdHash': nationalIdHash,
    'nationalIdLast4': nationalIdLast4,
    'dob': formatDateOnly(dateOfBirth),
    'primaryPhone': primaryPhone,
    'alternatePhone': alternatePhone,
    'maritalStatus': maritalStatus.backendValue,
    'address': address.toMap(),
    'family': family.toMap(),
    'assessment': assessment.toMap(),
    'needs': needs.map((n) => n.toMap()).toList(growable: false),
    'documents': documents.toMap(),
    'statusHistory': statusHistory
        .map((c) => c.toMap())
        .toList(growable: false),
    'employeeName': employeeName,
    'createdByUid': createdByUid,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    'version': version,
  };
}

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const <String, dynamic>{};

List<T> _mapList<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value is! List) return List<T>.unmodifiable(const []);
  return List<T>.unmodifiable([
    for (final item in value)
      if (item is Map) parse(Map<String, dynamic>.from(item)),
  ]);
}
