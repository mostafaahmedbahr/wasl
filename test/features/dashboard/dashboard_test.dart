import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/cases/data/models/public_case_item.dart';
import 'package:wasl/core/cases/data/services/org_cases_store.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/edit_requests/data/repos/edit_requests_repository.dart';
import 'package:wasl/core/edit_requests/data/services/identity_lookup_backfill.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/add_new_case/presentation/views/add_new_case_view.dart';
import 'package:wasl/features/bottom_nav/data/models/bottom_nav_item.dart';
import 'package:wasl/features/case_details/data/repos/case_details_repository.dart';
import 'package:wasl/features/dashboard/data/models/dashboard_ready_case.dart';
import 'package:wasl/features/dashboard/data/models/dashboard_summary.dart';
import 'package:wasl/features/dashboard/data/repos/dashboard_funding_repository.dart';
import 'package:wasl/features/dashboard/presentation/views/dashboard_view.dart';

import '../../support/auth_test_harness.dart';
import '../cases/cases_test_support.dart';

final _now = DateTime(2026, 12, 4);

const _charity = AppUser(
  uid: 'charity-1',
  email: 'khair@example.com',
  displayName: 'أحمد علي',
  accountType: AccountType.charityOrg,
  organizationNameAr: 'جمعية رسالة الخير',
  organizationNameEn: 'Resala Charity',
  organizationStatus: 'approved',
);

OrgCasesStore _store(List<HouseholdCase> cases, {Stream<String>? changes}) =>
    OrgCasesStore(FakeOrgCasesRepository(cases: cases), changes: changes);

PublicCaseItem _publicItem(
  String id, {
  num required = 1000,
  num collected = 1000,
  PublicCaseStatus status = PublicCaseStatus.published,
  String title = 'سقف بيت أسرة',
  DateTime? publishedAt,
}) => PublicCaseItem(
  publicCase: PublicCase(
    id: id,
    ownerOrgId: 'charity-1',
    orgName: 'جمعية رسالة الخير',
    title: title,
    story: 'قصة الحالة كما كتبتها الجمعية للمتبرعين.',
    category: NeedType.values.first,
    governorate: 'cairo',
    area: 'shubra',
    requiredAmount: required,
    status: status,
    publishedAt: publishedAt,
  ),
  funding: CaseFunding(collectedAmount: collected, confirmedCount: 2),
);

class _FakeFunding implements DashboardFundingRepository {
  _FakeFunding(this.items);

  final List<PublicCaseItem> items;
  final List<String> asked = [];

  @override
  Future<List<PublicCaseItem>> openPublicCases(String orgId) async {
    asked.add(orgId);
    return items;
  }
}

class _FakeEditRequests implements EditRequestsRepository {
  _FakeEditRequests(this.items);

  final List<EditRequest> items;

  @override
  Future<List<EditRequest>> incoming() async => items;

  @override
  Future<List<EditRequest>> sent() async => const [];

  @override
  Future<List<EditRequest>> overdue() async => const [];

  @override
  Future<void> submit(EditRequestDraft draft) async {}

  @override
  Future<EditRequest> decide(
    EditRequest request,
    EditRequestStatus status, {
    String note = '',
    bool asAdmin = false,
  }) async => request;
}

class _FakeBackfill implements IdentityLookupBackfill {
  final List<List<HouseholdCase>> calls = [];

  @override
  Future<void> ensure(List<HouseholdCase> cases) async => calls.add(cases);
}

EditRequest _editRequest(String id, EditRequestStatus status) => EditRequest(
  id: id,
  householdId: 'h1',
  caseCode: 'CASE-00001',
  nationalIdHash: 'a' * 64,
  ownerOrgId: 'charity-1',
  requesterOrgId: 'charity-2',
  requesterOrgName: 'جمعية النور',
  requesterUid: 'charity-2',
  note: 'التليفون اتغير',
  reason: 'بلاغ',
  status: status,
);

Future<void> _pump(WidgetTester tester, Widget view) async {
  tester.view.physicalSize = const Size(390 * 3, 2400 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await pumpAuthApp(tester, Scaffold(body: view));
}

void main() {
  group('DashboardSummary', () {
    test('computes KPIs, status pipeline, top needs and attention queue', () {
      final cases = [
        ...sampleCases(),
        householdCase(
          id: 'h4',
          code: 'CASE-00004',
          name: 'علي حسن',
          status: 'needs_completion',
          createdAt: '2026-12-03T10:00:00.000',
          extra: {
            'needs': [
              {
                'typeId': 'medical',
                'description': 'أدوية',
                'quantity': 1,
                'unit': 'month',
                'priority': 'urgent',
                'estimatedCost': 1200,
              },
              {
                'typeId': 'housing',
                'description': 'إيجار',
                'quantity': 1,
                'unit': 'month',
                'priority': 'urgent',
                'estimatedCost': 2000,
              },
            ],
          },
        ),
      ];

      final summary = DashboardSummary.build(cases, now: _now);

      expect(summary.totalCases, 4);
      // new + under_review + needs_completion
      expect(summary.waitingReviewCount, 3);
      // approved
      expect(summary.approvedActiveCount, 1);
      expect(summary.urgentCasesCount, 4);
      expect(summary.totalBeneficiaries, 16);
      // h1 (Dec 1) and h4 (Dec 3) are in Dec 2026
      expect(summary.thisMonthCasesCount, 2);
      expect(summary.estimatedNeedsCost, 3200);
      expect(summary.statusCounts, {
        CaseStatus.newCase: 1,
        CaseStatus.underReview: 1,
        CaseStatus.needsCompletion: 1,
        CaseStatus.approved: 1,
      });
      // h4 has 2 urgent needs so it ranks first in attentionCases.
      expect(summary.attentionCases.first.id, 'h4');
      // Recent cases are ordered newest first.
      expect(summary.recentCases.first.id, 'h4');
      expect(summary.topNeeds.first.type, NeedType.medical);
      expect(summary.topNeeds.first.urgentCount, 4);
    });

    test('handles an empty list cleanly', () {
      final summary = DashboardSummary.build(const [], now: _now);

      expect(summary.isEmpty, isTrue);
      expect(summary.totalCases, 0);
      expect(summary.attentionCases, isEmpty);
      expect(summary.recentCases, isEmpty);
      expect(summary.topNeeds, isEmpty);
    });
  });

  group('DashboardReadyCase.pick', () {
    test('keeps funded, open cases that can still be completed', () {
      // h2 is under_review, h3 is approved (sampleCases).
      final cases = sampleCases();
      final ready = DashboardReadyCase.pick(cases, [
        _publicItem('h3', publishedAt: DateTime(2026, 12, 2)),
        _publicItem('h2'),
        _publicItem('missing'),
      ]);
      expect(ready.map((r) => r.householdCase.id), ['h3']);
    });

    test('drops under-funded and closed cases', () {
      final cases = sampleCases();
      expect(
        DashboardReadyCase.pick(cases, [_publicItem('h3', collected: 999)]),
        isEmpty,
      );
      expect(
        DashboardReadyCase.pick(cases, [
          _publicItem('h3', status: PublicCaseStatus.closed),
        ]),
        isEmpty,
      );
    });

    test('paused but funded still waits for delivery', () {
      expect(
        DashboardReadyCase.pick(sampleCases(), [
          _publicItem('h3', status: PublicCaseStatus.paused),
        ]),
        hasLength(1),
      );
    });
  });

  group('DashboardView', () {
    testWidgets(
      'renders charity KPIs, attention and recent, no quick actions',
      (tester) async {
        BottomNavItem? navigatedTo;
        await _pump(
          tester,
          DashboardView(
            user: _charity,
            store: _store(sampleCases()),
            clock: () => _now,
            onNavigate: (item) => navigatedTo = item,
          ),
        );

        expect(find.text('مرحباً، جمعية رسالة الخير'), findsOneWidget);
        expect(find.text('معتمدة'), findsWidgets);
        expect(find.text('إجمالي الحالات'), findsOneWidget);
        expect(find.text('تحتاج متابعة عاجلة'), findsOneWidget);
        expect(find.text('أحدث الحالات المسجلة'), findsOneWidget);
        expect(find.text('أبرز الاحتياجات المطلوبة'), findsOneWidget);
        expect(find.text('CASE-00001'), findsWidgets);

        // Navigation lives in the bottom nav bar, not on the dashboard.
        expect(find.text('إجراءات سريعة'), findsNothing);

        await tester.tap(find.text('عرض الكل').first);
        await tester.pumpAndSettle();
        expect(navigatedTo, BottomNavItem.cases);
      },
    );

    testWidgets('shows pending notice and empty CTA when no cases exist', (
      tester,
    ) async {
      BottomNavItem? navigatedTo;
      final pendingCharity = _charity.copyWith(organizationStatus: 'pending');
      await _pump(
        tester,
        DashboardView(
          user: pendingCharity,
          store: _store(const []),
          clock: () => _now,
          onNavigate: (item) => navigatedTo = item,
        ),
      );

      expect(find.text('الجمعية قيد الاعتماد'), findsOneWidget);
      expect(find.text('ابدأ بتسجيل أول حالة'), findsOneWidget);

      await tester.tap(find.text('إضافة حالة').last);
      await tester.pumpAndSettle();
      // Adding a case opens its own page now (it is no longer a tab).
      expect(find.byType(AddNewCaseView), findsOneWidget);
      expect(navigatedTo, isNull);
    });

    testWidgets('shows failure message and retries successfully', (
      tester,
    ) async {
      final repository = FakeOrgCasesRepository(
        cases: const [],
        error: const CaseFailure('permission_denied'),
      );
      await _pump(
        tester,
        DashboardView(
          user: _charity,
          store: OrgCasesStore(repository),
          clock: () => _now,
        ),
      );

      expect(find.textContaining('لا تملك صلاحية'), findsOneWidget);

      repository.error = null;
      repository.cases = sampleCases();
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();

      expect(find.text('CASE-00001'), findsWidgets);
    });

    testWidgets('patches only the changed case when CaseChangeNotifier emits', (
      tester,
    ) async {
      final repository = FakeOrgCasesRepository(cases: const []);
      final changes = StreamController<String>.broadcast();
      addTearDown(changes.close);

      await _pump(
        tester,
        DashboardView(
          user: _charity,
          store: OrgCasesStore(repository, changes: changes.stream),
          clock: () => _now,
        ),
      );
      expect(find.text('ابدأ بتسجيل أول حالة'), findsOneWidget);

      repository.cases = sampleCases();
      changes.add('h1');
      await tester.pumpAndSettle();

      expect(find.text('CASE-00001'), findsWidgets);
      // One read for the changed case, no full reload.
      expect(repository.pageCalls, 1);
      expect(repository.byIdCalls, 1);
    });

    testWidgets('ready-to-deliver card lists funded cases and opens them', (
      tester,
    ) async {
      final cases = sampleCases();
      final funding = _FakeFunding([
        _publicItem('h3', title: 'علاج طفل', collected: 2500, required: 2500),
      ]);
      sl.registerSingleton<CaseDetailsRepository>(
        FakeCaseDetailsRepository(byId: {'h3': cases[2]}),
      );

      await _pump(
        tester,
        DashboardView(
          user: _charity,
          store: _store(cases),
          funding: funding,
          clock: () => _now,
        ),
      );

      expect(funding.asked, ['charity-1']);
      expect(find.text('جاهزة للتسليم (1)'), findsOneWidget);
      expect(find.text('اتجمع 2,500 من 2,500 جنيه'), findsOneWidget);

      await tester.tap(find.text('علاج طفل'));
      await tester.pumpAndSettle();
      expect(find.text('تفاصيل الحالة'), findsOneWidget);
    });

    testWidgets('pending edit requests show a banner; backfill runs once', (
      tester,
    ) async {
      final backfill = _FakeBackfill();
      final cases = sampleCases();
      await _pump(
        tester,
        DashboardView(
          user: _charity,
          store: _store(cases),
          editRequests: _FakeEditRequests([
            _editRequest('r1', EditRequestStatus.newRequest),
            _editRequest('r2', EditRequestStatus.newRequest),
            _editRequest('r3', EditRequestStatus.approved),
          ]),
          backfill: backfill,
          clock: () => _now,
        ),
      );

      expect(find.text('2 طلبات تعديل بانتظار قرارك'), findsOneWidget);
      expect(backfill.calls.single, hasLength(cases.length));
    });

    testWidgets('no ready-to-deliver card when nothing is funded', (
      tester,
    ) async {
      await _pump(
        tester,
        DashboardView(
          user: _charity,
          store: _store(sampleCases()),
          funding: _FakeFunding([_publicItem('h3', collected: 10)]),
          clock: () => _now,
        ),
      );

      expect(
        find.byKey(const ValueKey('dashboard-ready-to-deliver')),
        findsNothing,
      );
    });

    testWidgets('tapping a case opens CaseDetailsView', (tester) async {
      final cases = sampleCases();
      sl.registerSingleton<CaseDetailsRepository>(
        FakeCaseDetailsRepository(byId: {'h1': cases.first}),
      );

      await _pump(
        tester,
        DashboardView(user: _charity, store: _store(cases), clock: () => _now),
      );

      await tester.tap(find.text('محمود سعيد علي حسن').first);
      await tester.pumpAndSettle();

      expect(find.text('تفاصيل الحالة'), findsOneWidget);
      expect(find.text('CASE-00001'), findsOneWidget);
    });
  });
}
