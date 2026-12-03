import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/cases/data/models/case_documents.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/models/need.dart';
import 'package:wasl/core/security/national_id_hasher.dart';
import 'package:wasl/features/add_new_case/data/models/case_draft.dart';

CaseDraft _draft() => CaseDraft(
  fullName: 'فاطمة علي حسن',
  nationalId: '29001011234567',
  primaryPhone: '+20 101 234 5678',
  dateOfBirth: DateTime(1990, 1, 1),
  maritalStatus: MaritalStatus.widowed,
  governorate: 'cairo',
  area: 'nasr_city',
  housingType: HousingType.rented,
  rentAmount: 900,
  familySize: 4,
  workingCount: 0,
  childrenCount: 3,
  elderlyCount: 0,
  disabledCount: 0,
  studentsCount: 2,
  classification: CaseClassification.mostNeedy,
  detailedSocialStatus: 'أرملة',
  incomeSource: 'معاش',
  monthlyIncome: 1200,
  monthlyExpenses: 2500,
  hasDebts: false,
  hasBreadwinner: false,
  hasHealthIssues: false,
  receivedAidBefore: false,
  employeeName: 'موظف',
  documents: const CaseDocumentUrls(),
  needs: const [
    Need(
      type: NeedType.food,
      description: 'كرتونة',
      quantity: 1,
      unit: NeedUnit.month,
      priority: NeedPriority.urgent,
    ),
  ],
);

void main() {
  test('toDocument stores the hash, last four and owner org, never the raw '
      'national ID', () {
    final hash = NationalIdHasher(pepper: 'p').hash('29001011234567');
    final document = _draft().toDocument(
      caseCode: 'CASE-00001',
      createdByUid: 'u1',
      ownerOrgId: 'org-1',
      nationalIdHash: hash,
      nationalIdKeyVersion: NationalIdHasher.keyVersion,
      createdAt: DateTime(2026),
    );

    expect(document.containsKey('nationalId'), isFalse);
    expect(
      document.values.whereType<String>(),
      isNot(contains('29001011234567')),
    );
    expect(document['nationalIdHash'], hash);
    expect(document['nationalIdKeyVersion'], NationalIdHasher.keyVersion);
    expect(document['nationalIdLast4'], '4567');
    expect(document['ownerOrgId'], 'org-1');
    expect(document['status'], 'new');
    expect(document['primaryPhone'], '01012345678');

    final household = HouseholdCase.fromMap('h1', document);
    expect(household.nationalIdHash, hash);
    expect(household.assessment.classification, CaseClassification.mostNeedy);
    expect(household.needs.single.type, NeedType.food);
  });

  test('CaseDuplicate reads display fields only', () {
    final duplicate = CaseDuplicate.fromMap(
      id: 'h1',
      data: {
        'caseCode': 'CASE-00007',
        'fullName': 'فاطمة',
        'status': 'under_review',
        'nationalIdLast4': '4567',
        'ownerOrgId': 'org-2',
        'createdAt': '2026-02-03T10:00:00.000',
      },
    );
    expect(duplicate.caseCode, 'CASE-00007');
    expect(duplicate.nationalIdLast4, '4567');
    expect(duplicate.ownerOrgId, 'org-2');
    expect(duplicate.createdAt, DateTime(2026, 2, 3, 10));
  });
}
