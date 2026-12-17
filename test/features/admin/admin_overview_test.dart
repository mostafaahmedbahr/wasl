import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/admin/data/models/platform_stats.dart';
import 'package:wasl/features/admin/presentation/views/admin_overview_view.dart';

import '../../support/auth_test_harness.dart';
import 'admin_test_support.dart';

Future<void> _pump(WidgetTester tester, Widget view) async {
  tester.view.physicalSize = const Size(390 * 3, 1400 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await pumpAuthApp(tester, Scaffold(body: view));
}

void main() {
  group('PlatformStats', () {
    test('pending is derived and never negative (ADM-1)', () {
      expect(sampleStats().charitiesPending, 3);
      const odd = PlatformStats(
        charities: 1,
        charitiesApproved: 1,
        charitiesRejected: 1,
        charitiesSuspended: 0,
        donors: 0,
        staff: 0,
        cases: 0,
        casesCompleted: 0,
        casesPublished: 0,
        donationsConfirmed: 0,
        donationsConfirmedAmount: 0,
        donationsPending: 0,
        donationsRejected: 0,
        inKindOpen: 0,
        inKindReceived: 0,
        openReports: 0,
      );
      expect(odd.charitiesPending, 0);
    });

    test('review time averages the sample and ignores clock skew', () {
      final t = DateTime(2026, 12, 1, 10);
      final review = ReviewTime.fromPairs([
        (t, t.add(const Duration(hours: 2))),
        (t, t.add(const Duration(hours: 4))),
        // Reviewed "before" it was sent: counts as zero.
        (t, t.subtract(const Duration(hours: 1))),
      ])!;
      expect(review.sampleSize, 3);
      expect(review.average, const Duration(hours: 2));
      expect(ReviewTime.fromPairs(const []), isNull);
    });
  });

  testWidgets('shows the platform figures', (tester) async {
    final repository = FakeAdminRepository(
      stats: sampleStats(
        reviewTime: const ReviewTime(
          average: Duration(hours: 5, minutes: 30),
          sampleSize: 48,
        ),
      ),
    );
    await _pump(tester, AdminOverviewView(repository: repository));

    expect(find.text('نظرة عامة'), findsOneWidget);
    expect(find.text('بلاغات مفتوحة'), findsOneWidget);
    expect(find.text('120'), findsOneWidget); // donors
    expect(find.text('125,000 ج.م'), findsOneWidget);
    expect(find.text('5 ساعة و30 دقيقة'), findsOneWidget);
    expect(find.textContaining('على آخر 48 تبرع'), findsOneWidget);
  });

  testWidgets('no reviewed donations yet says so', (tester) async {
    await _pump(
      tester,
      AdminOverviewView(repository: FakeAdminRepository(stats: sampleStats())),
    );
    expect(find.text('لا توجد بيانات بعد'), findsOneWidget);
  });

  testWidgets('pending charities open the Charities tab', (tester) async {
    var opened = 0;
    await _pump(
      tester,
      AdminOverviewView(
        repository: FakeAdminRepository(),
        onOpenCharities: () => opened++,
      ),
    );
    await tester.tap(find.text('قيد المراجعة').first);
    await tester.pumpAndSettle();
    expect(opened, 1);
  });

  testWidgets('a failed load shows the error', (tester) async {
    await _pump(
      tester,
      AdminOverviewView(
        repository: FakeAdminRepository(
          loadError: const AdminFailure('permission_denied'),
        ),
      ),
    );
    expect(
      find.text('لا تملك صلاحية مدير التطبيق لهذا الإجراء.'),
      findsWidgets,
    );
  });
}
