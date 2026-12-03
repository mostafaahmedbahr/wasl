import 'package:flutter/foundation.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/utils/backend_enum.dart';
import 'package:wasl/core/utils/date_parsing.dart';

/// One person in the household besides the case head.
@immutable
class FamilyMember {
  const FamilyMember({
    required this.name,
    required this.relation,
    required this.age,
    this.education,
    this.employment,
    this.monthlyIncome,
  });

  final String name;
  final MemberRelation relation;
  final int age;
  final EducationStatus? education;
  final EmploymentStatus? employment;

  /// Personal monthly income in EGP, when known.
  final double? monthlyIncome;

  factory FamilyMember.fromMap(Map<String, dynamic> map) {
    return FamilyMember(
      name: map['name'] as String? ?? '',
      relation: enumFromBackend(
        MemberRelation.values,
        map['relation'],
        fallback: MemberRelation.other,
      ),
      age: parseInt(map['age']) ?? 0,
      education: enumFromBackendOrNull(
        EducationStatus.values,
        map['education'],
      ),
      employment: enumFromBackendOrNull(
        EmploymentStatus.values,
        map['employment'],
      ),
      monthlyIncome: parseDouble(map['monthlyIncome']),
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'name': name.trim(),
    'relation': relation.backendValue,
    'age': age,
    'education': education?.backendValue,
    'employment': employment?.backendValue,
    'monthlyIncome': monthlyIncome,
  };
}
