import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/cases/data/models/aid_record.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/case_status_change.dart';
import 'package:wasl/core/cases/data/models/family_member.dart';
import 'package:wasl/core/cases/data/models/field_visit.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/models/need.dart';
import 'package:wasl/core/cases/data/models/social_assessment.dart';

void main() {
  group('CaseStatus', () {
    test('round-trips every backend value', () {
      for (final status in CaseStatus.values) {
        expect(CaseStatus.fromBackend(status.backendValue), status);
      }
      expect(CaseStatus.fromBackend('unknown'), CaseStatus.newCase);
    });

    test('follows the lifecycle state machine', () {
      expect(
        CaseStatus.newCase.canTransitionTo(CaseStatus.underReview),
        isTrue,
      );
      expect(
        CaseStatus.underReview.canTransitionTo(CaseStatus.needsCompletion),
        isTrue,
      );
      expect(CaseStatus.accepted.canTransitionTo(CaseStatus.approved), isTrue);
      expect(CaseStatus.approved.canTransitionTo(CaseStatus.completed), isTrue);
      expect(CaseStatus.newCase.canTransitionTo(CaseStatus.approved), isFalse);
      expect(CaseStatus.archived.allowedNext, isEmpty);
      expect(CaseStatus.archived.isFinal, isTrue);
    });
  });

  test('NeedType maps the legacy rent id to housing', () {
    expect(NeedType.fromBackend('rent'), NeedType.housing);
    expect(NeedType.fromBackend('food'), NeedType.food);
    expect(NeedType.fromBackend(null), NeedType.other);
  });

  test('CaseStatusChange round-trips and validates transitions', () {
    final change = CaseStatusChange(
      from: CaseStatus.underReview,
      to: CaseStatus.accepted,
      byUid: 'u1',
      byName: 'مراجع',
      at: DateTime(2026, 1, 2),
      reason: 'مستوفية',
    );
    final copy = CaseStatusChange.fromMap(change.toMap());
    expect(copy.from, CaseStatus.underReview);
    expect(copy.to, CaseStatus.accepted);
    expect(copy.at, DateTime(2026, 1, 2));
    expect(copy.reason, 'مستوفية');
    expect(copy.isValidTransition, isTrue);

    final jump = CaseStatusChange(
      from: CaseStatus.newCase,
      to: CaseStatus.completed,
      byUid: 'u1',
      byName: 'x',
      at: DateTime(2026),
    );
    expect(jump.isValidTransition, isFalse);
  });

  test('FamilyMember round-trips with optional fields', () {
    const member = FamilyMember(
      name: 'منى',
      relation: MemberRelation.daughter,
      age: 12,
      education: EducationStatus.primary,
      employment: EmploymentStatus.student,
      monthlyIncome: 0,
    );
    final copy = FamilyMember.fromMap(member.toMap());
    expect(copy.name, 'منى');
    expect(copy.relation, MemberRelation.daughter);
    expect(copy.education, EducationStatus.primary);
    expect(copy.employment, EmploymentStatus.student);

    final sparse = FamilyMember.fromMap(const {'name': 'x', 'age': 3.0});
    expect(sparse.relation, MemberRelation.other);
    expect(sparse.age, 3);
    expect(sparse.education, isNull);
  });

  test('Need round-trips and keeps the legacy typeId key', () {
    const need = Need(
      type: NeedType.medical,
      description: 'أنسولين',
      quantity: 2,
      unit: NeedUnit.month,
      priority: NeedPriority.urgent,
      estimatedCost: 1500,
      notes: 'شهري',
    );
    final map = need.toMap();
    expect(map['typeId'], 'medical');
    final copy = Need.fromMap(map);
    expect(copy.type, NeedType.medical);
    expect(copy.estimatedCost, 1500);
    expect(copy.priority, NeedPriority.urgent);
  });

  test('SocialAssessment round-trips the stored assessment shape', () {
    final assessment = SocialAssessment(
      classification: CaseClassification.mostNeedy,
      socialStatusDetails: 'أرملة تعول 3',
      incomeSource: 'معاش',
      monthlyIncome: 1200,
      monthlyExpenses: 2500,
      hasDebts: true,
      debtsAmount: 4000,
      hasBreadwinner: false,
      hasHealthIssues: false,
      visitDate: DateTime(2026, 3, 4),
      visitResult: 'مستحقة',
    );
    final copy = SocialAssessment.fromMap(assessment.toMap());
    expect(copy.classification, CaseClassification.mostNeedy);
    expect(copy.monthlyBalance, -1300);
    expect(copy.visitDate, DateTime(2026, 3, 4));
    expect(copy.visitResult, 'مستحقة');
    expect(copy.healthDetails, isNull);
  });

  test('AidRecord round-trips and marks corrections', () {
    final record = AidRecord(
      caseId: 'c1',
      orgId: 'o1',
      type: NeedType.food,
      quantity: 1,
      value: 600,
      date: DateTime(2026, 5, 1),
      deliveredByUid: 'u2',
      deliveryMethod: DeliveryMethod.inPerson,
      proofUrl: 'https://example.com/p.jpg',
      supersedes: 'a0',
    );
    final copy = AidRecord.fromMap(record.toMap(), id: 'a1');
    expect(copy.id, 'a1');
    expect(copy.type, NeedType.food);
    expect(copy.deliveryMethod, DeliveryMethod.inPerson);
    expect(copy.value, 600);
    expect(copy.isCorrection, isTrue);
  });

  test('FieldVisit round-trips attachments', () {
    final visit = FieldVisit(
      caseId: 'c1',
      date: DateTime(2026, 6, 1),
      researcherUid: 'r1',
      researcherName: 'باحث',
      result: 'تم التحقق',
      recommendations: 'دعم شهري',
      attachments: const ['https://example.com/a.jpg'],
    );
    final copy = FieldVisit.fromMap(visit.toMap(), id: 'v1');
    expect(copy.id, 'v1');
    expect(copy.researcherName, 'باحث');
    expect(copy.attachments, ['https://example.com/a.jpg']);
  });

  test('HouseholdCase reads a stored case document', () {
    final map = <String, dynamic>{
      'caseCode': 'WSL-000001',
      'ownerOrgId': 'org-1',
      'status': 'under_review',
      'fullName': 'فاطمة علي',
      'nationalIdHash': 'abc',
      'nationalIdLast4': '4567',
      'dob': '1990-01-01',
      'primaryPhone': '01012345678',
      'maritalStatus': 'widowed',
      'address': {
        'governorate': 'cairo',
        'area': 'nasr_city',
        'details': '',
        'housingType': 'rented',
        'rentAmount': 900,
      },
      'family': {
        'size': 4,
        'childrenCount': 3,
        'members': [
          {'name': 'أحمد', 'relation': 'son', 'age': 9},
        ],
      },
      'assessment': {'classification': 'poor', 'monthlyIncome': 1000},
      'needs': [
        {
          'typeId': 'food',
          'quantity': 1,
          'unit': 'month',
          'priority': 'urgent',
        },
      ],
      'version': 3,
    };

    final household = HouseholdCase.fromMap('h1', map);
    expect(household.status, CaseStatus.underReview);
    expect(household.ownerOrgId, 'org-1');
    expect(household.dateOfBirth, DateTime(1990, 1, 1));
    expect(household.address.rentAmount, 900);
    expect(household.family.members.single.relation, MemberRelation.son);
    expect(household.needs.single.type, NeedType.food);
    expect(household.version, 3);

    final again = HouseholdCase.fromMap('h1', household.toMap());
    expect(again.toMap(), household.toMap());
    expect(again.toMap().containsKey('nationalId'), isFalse);
  });
}
