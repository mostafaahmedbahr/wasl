import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/core/validators/egypt_validators.dart';
import 'package:wasl/core/cases/data/models/case_documents.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/family_member.dart';
import 'package:wasl/core/cases/data/models/need.dart';
import 'package:wasl/core/cases/data/models/social_assessment.dart';

/// Everything the add-case form sends to the data layer.
///
/// The national ID is stored in full by product decision for this build. The
/// last four digits are duplicated for safe display in lists.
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

  static String nationalIdLast4Of(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 4 ? digits.substring(digits.length - 4) : '';
  }

  /// Single Firestore document. The repository supplies the allocated case
  /// code, the signed-in uid and a server timestamp.
  Map<String, dynamic> toDocument({
    required String caseCode,
    required String createdByUid,
    required Object createdAt,
  }) {
    return <String, dynamic>{
      'caseCode': caseCode,
      'status': CaseStatus.newCase.backendValue,
      'fullName': fullName.trim(),
      'nationalId': nationalId,
      'nationalIdLast4': nationalIdLast4,
      'primaryPhone': normalizedPrimaryPhone,
      'alternatePhone': normalizedAlternatePhone.isEmpty
          ? null
          : normalizedAlternatePhone,
      'dob': formatDateOnly(dateOfBirth),
      'maritalStatus': maritalStatus.backendValue,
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
class CaseDuplicate {
  const CaseDuplicate({
    required this.id,
    required this.caseCode,
    required this.fullName,
    required this.status,
    this.createdAt,
  });

  final String id;
  final String caseCode;
  final String fullName;
  final String status;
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
      createdAt: _parseDate(createdAt),
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value == null) return null;
    try {
      final dynamic timestamp = value;
      final date = timestamp.toDate();
      if (date is DateTime) return date;
    } catch (_) {
      // Not a Firestore Timestamp; keep the optional date empty.
    }
    return null;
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
