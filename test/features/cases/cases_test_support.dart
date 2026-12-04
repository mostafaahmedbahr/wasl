import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/repos/org_cases_repository.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/case_details/data/models/case_donations_summary.dart';
import 'package:wasl/features/case_details/data/repos/case_details_repository.dart';
import 'package:wasl/features/cases/data/models/cases_page.dart';
import 'package:wasl/features/cases/data/repos/cases_repository.dart';

/// Serves [cases] in pages of the requested size; the cursor is the index
/// of the next item.
class FakeCasesRepository implements CasesRepository {
  FakeCasesRepository({List<HouseholdCase>? cases, this.error})
    : cases = cases ?? sampleCases();

  List<HouseholdCase> cases;
  CaseFailure? error;
  int calls = 0;

  @override
  Future<CasesPage> organizationCases({Object? after, int limit = 20}) async {
    calls++;
    if (error != null) throw error!;
    final start = after as int? ?? 0;
    final end = (start + limit).clamp(0, cases.length);
    return CasesPage(
      items: cases.sublist(start, end),
      cursor: end,
      hasMore: end < cases.length,
    );
  }

  @override
  Future<HouseholdCase?> caseById(String id) async {
    for (final item in cases) {
      if (item.id == id) return item;
    }
    return null;
  }
}

/// The shared org-cases source behind `OrgCasesStore`, paged like
/// Firestore; the cursor is the index of the next item.
class FakeOrgCasesRepository implements OrgCasesRepository {
  FakeOrgCasesRepository({List<HouseholdCase>? cases, this.error})
    : cases = cases ?? sampleCases();

  List<HouseholdCase> cases;
  CaseFailure? error;
  int pageCalls = 0;
  int byIdCalls = 0;

  @override
  String? currentUid = 'charity-1';

  @override
  Future<OrgCasesPage> page({Object? after, required int limit}) async {
    pageCalls++;
    if (error != null) throw error!;
    final start = after as int? ?? 0;
    final end = (start + limit).clamp(0, cases.length);
    return OrgCasesPage(
      items: cases.sublist(start, end),
      cursor: end,
      hasMore: end < cases.length,
    );
  }

  @override
  Future<HouseholdCase?> byId(String id) async {
    byIdCalls++;
    for (final item in cases) {
      if (item.id == id) return item;
    }
    return null;
  }
}

class FakeCaseDetailsRepository implements CaseDetailsRepository {
  FakeCaseDetailsRepository({
    this.byId = const {},
    this.error,
    this.summary = CaseDonationsSummary.none,
    this.statusError,
  });

  Map<String, HouseholdCase> byId;
  CaseFailure? error;
  CaseDonationsSummary summary;
  CaseFailure? statusError;
  int calls = 0;

  /// The last status change asked for.
  CaseStatus? lastStatus;
  String? lastReason;

  @override
  Future<CaseDonationsSummary> donationsSummary(String caseId) async => summary;

  @override
  Future<HouseholdCase> changeStatus(
    HouseholdCase item,
    CaseStatus next, {
    String? reason,
  }) async {
    if (statusError != null) throw statusError!;
    lastStatus = next;
    lastReason = reason;
    final changed = HouseholdCase.fromMap(item.id, {
      ...item.toMap(),
      'status': next.backendValue,
      'version': item.version + 1,
    });
    byId = {...byId, item.id: changed};
    return changed;
  }

  @override
  Future<HouseholdCase> caseById(String id) async {
    calls++;
    if (error != null) throw error!;
    final item = byId[id];
    if (item == null) throw const CaseFailure('case_not_found');
    return item;
  }
}

HouseholdCase householdCase({
  String id = 'h1',
  String code = 'CASE-00001',
  String name = 'محمود سعيد علي حسن',
  String status = 'new',
  String last4 = '4321',
  String phone = '+201012345678',
  String createdAt = '2026-12-01T10:00:00.000',
  Map<String, dynamic> extra = const {},
}) {
  return HouseholdCase.fromMap(id, <String, dynamic>{
    'caseCode': code,
    'ownerOrgId': 'charity-1',
    'status': status,
    'fullName': name,
    'nationalIdHash': 'a' * 64,
    'nationalIdLast4': last4,
    'primaryPhone': phone,
    'dob': '1980-05-20',
    'maritalStatus': 'married',
    'address': <String, dynamic>{
      'governorate': 'cairo',
      'area': 'nasr_city',
      'details': 'شارع مصطفى النحاس',
      'housingType': 'rented',
      'rentAmount': 1500,
    },
    'family': <String, dynamic>{
      'size': 4,
      'workingCount': 1,
      'childrenCount': 2,
      'members': [
        {'name': 'سلمى', 'relation': 'daughter', 'age': 9},
      ],
    },
    'assessment': <String, dynamic>{
      'classification': 'most_needy',
      'socialStatusDetails': 'الأب يعمل باليومية',
      'incomeSource': 'عمل حر',
      'monthlyIncome': 3000,
      'monthlyExpenses': 4500,
      'hasDebts': true,
      'debtsAmount': 2000,
    },
    'needs': [
      {
        'typeId': 'food',
        'description': 'كرتونة شهرية',
        'quantity': 1,
        'unit': 'month',
        'priority': 'normal',
      },
      {
        'typeId': 'medical',
        'description': 'علاج ضغط',
        'quantity': 1,
        'unit': 'month',
        'priority': 'urgent',
      },
    ],
    'previousAid': <String, dynamic>{
      'received': true,
      'lastValue': 500,
      'description': 'كرتونة رمضان',
    },
    'documents': <String, dynamic>{
      'idCardFrontUrl': 'https://res.cloudinary.com/demo/front.jpg',
      'idCardBackUrl': 'https://res.cloudinary.com/demo/back.jpg',
    },
    'employeeName': 'سارة',
    'createdByUid': 'charity-1',
    'createdAt': createdAt,
    ...extra,
  });
}

List<HouseholdCase> sampleCases() => [
  householdCase(),
  householdCase(
    id: 'h2',
    code: 'CASE-00002',
    name: 'فاطمة يوسف محمد',
    status: 'under_review',
    last4: '9876',
    phone: '+201155550000',
    createdAt: '2026-11-28T10:00:00.000',
  ),
  householdCase(
    id: 'h3',
    code: 'CASE-00003',
    name: 'كريم عادل',
    status: 'approved',
    last4: '1111',
    phone: '+201200000000',
    createdAt: '2026-11-20T10:00:00.000',
  ),
];
