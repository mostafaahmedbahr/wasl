import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/features/admin/data/models/admin_enums.dart';
import 'package:wasl/features/admin/presentation/views/admin_cases_view.dart';
import 'package:wasl/features/admin/presentation/views/admin_charities_view.dart';
import 'package:wasl/features/admin/presentation/views/admin_users_view.dart';
import 'package:wasl/features/bottom_nav/data/models/bottom_nav_item.dart';

import '../../support/auth_test_harness.dart';
import 'admin_test_support.dart';

Future<void> _pump(WidgetTester tester, Widget view) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await pumpAuthApp(tester, Scaffold(body: view));
}

/// Lets the toast finish its timer so no timer outlives the test.
Future<void> _settleToast(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 6));
  await tester.pumpAndSettle();
}

void main() {
  test('ADMIN_FOR_APP maps to the app admin with its own tabs', () {
    expect(AccountTypeX.fromBackend('ADMIN_FOR_APP'), AccountType.appAdmin);
    expect(AccountType.appAdmin.backendValue, 'ADMIN_FOR_APP');
    expect(AccountType.appAdmin.navItems, [
      BottomNavItem.adminOverview,
      BottomNavItem.adminCharities,
      BottomNavItem.adminCases,
      BottomNavItem.adminUsers,
      BottomNavItem.more,
    ]);
  });

  group('charities', () {
    testWidgets('opens on pending and approves a charity', (tester) async {
      final repository = FakeAdminRepository();
      await _pump(tester, AdminCharitiesView(repository: repository));

      expect(find.text('قيد المراجعة (1)'), findsOneWidget);
      expect(find.text('جمعية الخير'), findsOneWidget);
      expect(find.text('جمعية الأمل'), findsNothing);

      await tester.tap(find.text('اعتماد'));
      await tester.pumpAndSettle();

      expect(repository.charityChanges, [
        ('charity-pending', CharityReviewStatus.approved),
      ]);
      expect(find.text('تم اعتماد «جمعية الخير»'), findsOneWidget);
      // It moved to the approved tab.
      expect(find.text('معتمدة (2)'), findsOneWidget);
      await _settleToast(tester);
    });

    testWidgets('rejecting asks for confirmation first', (tester) async {
      final repository = FakeAdminRepository();
      await _pump(tester, AdminCharitiesView(repository: repository));

      await tester.tap(find.widgetWithText(OutlinedButton, 'رفض'));
      await tester.pumpAndSettle();
      expect(find.text('رفض الجمعية؟'), findsOneWidget);

      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
      expect(repository.charityChanges, isEmpty);

      await tester.tap(find.widgetWithText(OutlinedButton, 'رفض'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'رفض'));
      await tester.pumpAndSettle();
      expect(repository.charityChanges, [
        ('charity-pending', CharityReviewStatus.rejected),
      ]);
      await _settleToast(tester);
    });

    testWidgets('a denied change shows an error toast', (tester) async {
      final repository = FakeAdminRepository(
        updateError: const AdminFailure('permission_denied'),
      );
      await _pump(tester, AdminCharitiesView(repository: repository));

      await tester.tap(find.text('اعتماد'));
      await tester.pumpAndSettle();
      expect(
        find.text('لا تملك صلاحية مدير التطبيق لهذا الإجراء.'),
        findsOneWidget,
      );
      // Still pending.
      expect(find.text('قيد المراجعة (1)'), findsOneWidget);
      await _settleToast(tester);
    });

    testWidgets('a failed load offers a retry', (tester) async {
      final repository = FakeAdminRepository(
        loadError: const AdminFailure('admin_load_failed'),
      );
      await _pump(tester, AdminCharitiesView(repository: repository));
      expect(find.text('إعادة المحاولة'), findsOneWidget);

      repository.loadError = null;
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      expect(find.text('جمعية الخير'), findsOneWidget);
    });
  });

  group('users', () {
    testWidgets('suspends after confirmation; no actions on admins or self', (
      tester,
    ) async {
      final repository = FakeAdminRepository();
      await _pump(
        tester,
        AdminUsersView(currentUid: 'charity-approved', repository: repository),
      );

      expect(find.text('الكل (5)'), findsOneWidget);
      // Active non-admin others: charity-pending and donor-1.
      expect(find.widgetWithText(OutlinedButton, 'إيقاف'), findsNWidgets(2));
      expect(find.widgetWithText(FilledButton, 'إعادة تفعيل'), findsOneWidget);
      expect(find.text('جمعية الأمل (أنت)'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'ahmed');
      await tester.pumpAndSettle();
      expect(find.text('أحمد علي'), findsOneWidget);
      expect(find.text('جمعية الخير'), findsNothing);

      await tester.tap(find.widgetWithText(OutlinedButton, 'إيقاف'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'إيقاف'));
      await tester.pumpAndSettle();

      expect(repository.statusChanges, [('donor-1', AccountStatus.suspended)]);
      expect(find.text('تم إيقاف «أحمد علي»'), findsOneWidget);
      expect(find.text('موقوف'), findsOneWidget);
      await _settleToast(tester);
    });

    testWidgets('reactivates a suspended account without a dialog', (
      tester,
    ) async {
      final repository = FakeAdminRepository();
      await _pump(
        tester,
        AdminUsersView(currentUid: 'admin-1', repository: repository),
      );

      await tester.ensureVisible(find.text('موقوفون (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('موقوفون (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إعادة تفعيل'));
      await tester.pumpAndSettle();

      expect(repository.statusChanges, [
        ('donor-suspended', AccountStatus.active),
      ]);
      await _settleToast(tester);
    });
  });

  testWidgets('cases list shows each charity name and filters', (tester) async {
    final repository = FakeAdminRepository(
      cases: [
        sampleCase(
          id: 'h1',
          code: 'CASE-00001',
          name: 'محمود سعيد',
          ownerOrgId: 'charity-approved',
        ),
        sampleCase(
          id: 'h2',
          code: 'CASE-00002',
          name: 'فاطمة يوسف',
          ownerOrgId: 'org-staff-9',
        ),
      ],
    );
    await _pump(tester, AdminCasesView(repository: repository));

    expect(find.text('CASE-00001'), findsOneWidget);
    expect(find.text('جمعية الأمل'), findsOneWidget);
    expect(find.text('جمعية غير معروفة'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'فاطمة');
    await tester.pumpAndSettle();
    expect(find.text('CASE-00001'), findsNothing);
    expect(find.text('CASE-00002'), findsOneWidget);
  });
}
