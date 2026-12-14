import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/core/utils/date_parsing.dart';
import 'package:wasl/core/validators/egypt_validators.dart';
import 'package:wasl/core/validators/egypt_validators.dart' as egypt;
import 'package:wasl/core/cases/data/models/case_documents.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/family_member.dart';
import 'package:wasl/core/cases/data/models/need.dart';
import 'package:wasl/core/cases/data/models/social_assessment.dart';

/// Everything the add-case form sends to the data layer.
///
/// [nationalId] is the raw value typed by the user and only lives in memory.
/// [toDocument] stores its keyed hash and last four digits, never the raw
/// number (docs/04-identity-matching.md).
class CaseDraft {
  const CaseDraft({
    required this.fullName,
    required this.nationalId,
    required this.primaryPhone,
    required this.dateOfBirth,
    required this.maritalStatus,
    required this.governorate,
    required this.area,
    required this.housingType,
    required this.familySize,
    required this.workingCount,
    required this.childrenCount,
    required this.elderlyCount,
    required this.disabledCount,
    required this.studentsCount,
    required this.classification,
    required this.detailedSocialStatus,
    required this.incomeSource,
    required this.monthlyIncome,
    required this.monthlyExpenses,
    required this.hasDebts,
    required this.hasBreadwinner,
    required this.hasHealthIssues,
    required this.receivedAidBefore,
    required this.employeeName,
    required this.documents,
    required this.needs,
    this.alternatePhone,
    this.addressDetails,
    this.rentAmount,
    this.debtsAmount,
    this.healthDetails,
    this.researcherNotes,
    this.visitDate,
    this.visitResult,
    this.familyMembers = const <FamilyMember>[],
    this.lastAidDate,
    this.lastAidValue,
    this.lastAidDescription,
  });

  final String fullName;
  final String nationalId;
  final String primaryPhone;
  final String? alternatePhone;
  final DateTime dateOfBirth;
  final MaritalStatus maritalStatus;

  final String governorate;
  final String area;
  final String? addressDetails;
  final HousingType housingType;
  final double? rentAmount;

  final int familySize;
  final int workingCount;
  final int childrenCount;
  final int elderlyCount;
  final int disabledCount;
  final int studentsCount;
  final List<FamilyMember> familyMembers;

  final CaseClassification classification;
  final String detailedSocialStatus;
  final String incomeSource;
  final double monthlyIncome;
  final double monthlyExpenses;
  final bool hasDebts;
  final double? debtsAmount;
  final bool hasBreadwinner;
  final bool hasHealthIssues;
  final String? healthDetails;
  final String? researcherNotes;
  final DateTime? visitDate;
  final String? visitResult;

  final List<Need> needs;
  final bool receivedAidBefore;
  final DateTime? lastAidDate;
  final double? lastAidValue;
  final String? lastAidDescription;

  final CaseDocumentUrls documents;
  final String employeeName;

  SocialAssessment get assessment => SocialAssessment(
    classification: classification,
    socialStatusDetails: detailedSocialStatus,
    incomeSource: incomeSource,
    monthlyIncome: monthlyIncome,
    monthlyExpenses: monthlyExpenses,
    hasDebts: hasDebts,
    debtsAmount: debtsAmount,
    hasBreadwinner: hasBreadwinner,
    hasHealthIssues: hasHealthIssues,
    healthDetails: healthDetails,
    notes: researcherNotes,
    visitDate: visitDate,
    visitResult: visitResult,
  );

  String get nationalIdLast4 => nationalIdLast4Of(nationalId);

  String get normalizedPrimaryPhone => normalizeEgyptianPhone(primaryPhone);

  String get normalizedAlternatePhone =>
      alternatePhone == null ? '' : normalizeEgyptianPhone(alternatePhone!);

  static String nationalIdLast4Of(String value) => egypt.nationalIdLast4(value);

  /// The fields a charity may change after registering the case (HH-7):
  /// contact, address, family, assessment, needs and previous aid.
  Map<String, dynamic> editableFields() => <String, dynamic>{
    'primaryPhone': normalizedPrimaryPhone,
    'alternatePhone': normalizedAlternatePhone.isEmpty
        ? null
        : normalizedAlternatePhone,
    'address': <String, dynamic>{
      'governorate': governorate,
      'area': area,
      'details': addressDetails?.trim() ?? '',
      'housingType': housingType.backendValue,
      'rentAmount': rentAmount,
    },
    'family': <String, dynamic>{
      'size': familySize,
      'workingCount': workingCount,
      'childrenCount': childrenCount,
      'elderlyCount': elderlyCount,
      'disabledCount': disabledCount,
      'studentsCount': studentsCount,
      'members': familyMembers
          .map((member) => member.toMap())
          .toList(growable: false),
    },
    'assessment': assessment.toMap(),
    'needs': needs.map((need) => need.toMap()).toList(growable: false),
    'previousAid': <String, dynamic>{
      'received': receivedAidBefore,
      'lastDate': formatDateOnly(lastAidDate),
      'lastValue': lastAidValue,
      'description': lastAidDescription?.trim() ?? '',
    },
  };

  /// Single Firestore document. The repository supplies the allocated case
  /// code, the signed-in uid and a server timestamp.
  ///
  /// [nationalIdHash] comes from `NationalIdHasher`; [ownerOrgId] is the
  /// creator's organization (from the `orgId` custom claim) and drives the
  /// Firestore isolation rules.
  Map<String, dynamic> toDocument({
    required String caseCode,
    required String createdByUid,
    required String ownerOrgId,
    required String nationalIdHash,
    required String nationalIdKeyVersion,
    required Object createdAt,
  }) {
    return <String, dynamic>{
      'caseCode': caseCode,
      'ownerOrgId': ownerOrgId,
      'status': CaseStatus.newCase.backendValue,
      'fullName': fullName.trim(),
      'nationalIdHash': nationalIdHash,
      'nationalIdKeyVersion': nationalIdKeyVersion,
      'nationalIdLast4': nationalIdLast4,
      'dob': formatDateOnly(dateOfBirth),
      'maritalStatus': maritalStatus.backendValue,
      ...editableFields(),
      'documents': documents.toMap(),
      'employeeName': employeeName.trim(),
      'createdByUid': createdByUid,
      'createdAt': createdAt,
      'updatedAt': createdAt,
      'version': 1,
    };
  }
}

/// Lightweight duplicate result shown under the national-ID field.
///
/// Built from the matched document's display fields only; the hash itself is
/// never shown.
class CaseDuplicate {
  const CaseDuplicate({
    required this.id,
    required this.caseCode,
    required this.fullName,
    required this.status,
    this.nationalIdLast4 = '',
    this.ownerOrgId,
    this.createdAt,
    this.ownedByOtherOrg = false,
    this.nationalIdHash = '',
  });

  /// A household of another charity, found through `identityLookup`. Only
  /// [id], [caseCode], [ownerOrgId] and [nationalIdHash] are known: the
  /// household itself is not readable (MATCH-4).
  factory CaseDuplicate.otherOrg({
    required String householdId,
    required String caseCode,
    required String ownerOrgId,
    required String nationalIdHash,
  }) => CaseDuplicate(
    id: householdId,
    caseCode: caseCode,
    fullName: '',
    status: '',
    ownerOrgId: ownerOrgId,
    ownedByOtherOrg: true,
    nationalIdHash: nationalIdHash,
  );

  final bool ownedByOtherOrg;
  final String nationalIdHash;

  final String id;
  final String caseCode;
  final String fullName;
  final String status;
  final String nationalIdLast4;
  final String? ownerOrgId;
  final DateTime? createdAt;

  factory CaseDuplicate.fromMap({
    required String id,
    required Map<String, dynamic> data,
  }) {
    final createdAt = data['createdAt'];
    return CaseDuplicate(
      id: id,
      caseCode: (data['caseCode'] as String?) ?? '',
      fullName: (data['fullName'] as String?) ?? '',
      status: (data['status'] as String?) ?? CaseStatus.newCase.backendValue,
      nationalIdLast4: (data['nationalIdLast4'] as String?) ?? '',
      ownerOrgId: data['ownerOrgId'] as String?,
      createdAt: parseFlexibleDate(createdAt),
    );
  }
}

class CreatedCase {
  const CreatedCase({
    required this.id,
    required this.caseCode,
    required this.status,
    this.createdAt,
  });

  final String id;
  final String caseCode;
  final CaseStatus status;
  final DateTime? createdAt;
}
