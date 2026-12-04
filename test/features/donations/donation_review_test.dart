import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/error/failure.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/core/utils/money_format.dart';
import 'package:wasl/features/donations/data/models/donation.dart';
import 'package:wasl/features/donations/data/models/donations_page.dart';
import 'package:wasl/features/donations/data/repos/donations_repository.dart';
import 'package:wasl/features/donations/presentation/view_model/cubit/donation_review_cubit.dart';
import 'package:wasl/features/donations/presentation/views/donation_review_view.dart';

import '../../support/auth_test_harness.dart';

/// In-memory inbox: decisions change the stored status like the real
/// transaction does, and [failNext] makes the next decision fail.
class FakeDonationsRepository implements DonationsRepository {
  FakeDonationsRepository(List<Donation> donations)
    : _byId = {for (final d in donations) d.id: d};

  final Map<String, Donation> _byId;
  String? failNext;
  String? loadError;
  final List<String> confirmed = [];
  final Map<String, String> rejected = {};

  @override
  Future<DonationsPage> organizationDonations({
    required DonationStatus status,
    Object? after,
    int limit = 20,
  }) async {
    if (loadError != null) throw DonationFailure(loadError!);
    return DonationsPage(
      items: _byId.values.where((d) => d.status == status).toList(),
    );
  }

  @override
  Future<DonationsPage> myDonations({Object? after, int limit = 20}) async =>
      DonationsPage(items: _byId.values.toList());

  @override
  Future<int> pendingCount() async =>
      _byId.values.where((d) => d.isPending).length;

  @override
  Future<String> confirm(Donation donation) async {
    _maybeFail();
    confirmed.add(donation.id);
    _byId[donation.id] = donation.reviewed(
      status: DonationStatus.confirmed,
      reviewedByUid: 'charity-1',
    );
    return 'charity-1';
  }

  @override
  Future<String> reject(Donation donation, String reason) async {
    _maybeFail();
    rejected[donation.id] = reason;
    _byId[donation.id] = donation.reviewed(
      status: DonationStatus.rejected,
      reviewedByUid: 'charity-1',
      rejectReason: reason,
    );
    return 'charity-1';
  }

  /// Marks [id] decided behind the app's back (another device).
  void decideElsewhere(String id) => _byId[id] = _byId[id]!.reviewed(
    status: DonationStatus.confirmed,
    reviewedByUid: 'charity-1',
  );

  void _maybeFail() {
    final code = failNext;
    failNext = null;
    if (code != null) throw DonationFailure(code);
  }
}

Donation _donation(
  String id, {
  num amount = 500,
  String donorName = 'أحمد علي',
  DonationStatus status = DonationStatus.pendingReview,
  String? note,
}) => Donation(
  id: id,
  donorUid: 'donor-$id',
  donorName: donorName,
  caseId: 'case-$id',
  caseCode: 'CASE-0000$id',
  orgId: 'charity-1',
  amount: amount,
  status: status,
  proofUrl: 'https://res.cloudinary.com/demo/$id.jpg',
  note: note,
  createdAt: DateTime(2026, 12, 1),
);

List<Donation> _sample() => [
  _donation('1', amount: 1500, note: 'تحويل إنستاباي'),
  _donation('2', amount: 250.5, donorName: ''),
  _donation('3', status: DonationStatus.confirmed),
];

Future<void> _pump(WidgetTester tester, DonationsRepository repository) async {
  tester.view.physicalSize = const Size(390 * 3, 1400 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await pumpAuthApp(tester, DonationReviewView(repository: repository));
}

/// Lets the toast finish its timer so no timer outlives the test.
Future<void> _settleToast(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 6));

void main() {
  group('formatMoney', () {
    test('groups thousands and drops trailing zeros', () {
      expect(formatMoney(1500), '1,500');
      expect(formatMoney(250.5), '250.5');
      expect(formatMoney(1234567.25), '1,234,567.25');
      expect(formatMoney(0), '0');
      expect(formatMoney(-1200), '-1,200');
    });
  });

  testWidgets('lists pending donations, oldest first, with the count', (
    tester,
  ) async {
    await _pump(tester, FakeDonationsRepository(_sample()));

    expect(find.text('مراجعة التبرعات'), findsOneWidget);
    expect(find.text('بانتظار المراجعة (2)'), findsOneWidget);
    expect(find.text('1,500 ج.م'), findsOneWidget);
    expect(find.text('250.5 ج.م'), findsOneWidget);
    expect(find.text('أحمد علي'), findsOneWidget);
    // An anonymous donor shows as «متبرع».
    expect(find.text('متبرع'), findsOneWidget);
    expect(find.text('تحويل إنستاباي'), findsOneWidget);
    // The confirmed donation is in its own tab.
    expect(find.text('CASE-00003'), findsNothing);
    expect(find.text('اعتماد'), findsNWidgets(2));
  });

  testWidgets('confirming asks first, then removes it from pending', (
    tester,
  ) async {
    final repository = FakeDonationsRepository(_sample());
    await _pump(tester, repository);

    await tester.tap(find.text('اعتماد').first);
    await tester.pumpAndSettle();
    expect(find.text('اعتماد التبرع؟'), findsOneWidget);
    expect(find.textContaining('سيُضاف 1,500 ج.م'), findsOneWidget);

    // Cancel writes nothing.
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(repository.confirmed, isEmpty);

    await tester.tap(find.text('اعتماد').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'اعتماد').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(repository.confirmed, ['1']);
    expect(find.text('1,500 ج.م'), findsNothing);
    expect(find.text('بانتظار المراجعة (1)'), findsOneWidget);
    expect(find.textContaining('تم اعتماد التبرع'), findsOneWidget);
    await _settleToast(tester);

    await tester.tap(find.text('معتمدة'));
    await tester.pumpAndSettle();
    expect(find.text('1,500 ج.م'), findsOneWidget);
    expect(find.text('CASE-00003'), findsOneWidget);
    expect(find.text('اعتماد'), findsNothing);
  });

  testWidgets('rejecting needs a reason', (tester) async {
    final repository = FakeDonationsRepository(_sample());
    await _pump(tester, repository);

    await tester.tap(find.text('رفض').first);
    await tester.pumpAndSettle();
    expect(find.text('رفض التبرع'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'رفض'));
    await tester.pumpAndSettle();
    expect(find.text('اكتب سبباً من 3 إلى 300 حرف.'), findsOneWidget);
    expect(repository.rejected, isEmpty);

    await tester.enterText(
      find.byKey(const ValueKey('donation-reject-reason')),
      '  المبلغ لم يصل  ',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'رفض'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(repository.rejected, {'1': 'المبلغ لم يصل'});
    expect(find.text('تم رفض التبرع.'), findsOneWidget);
    await _settleToast(tester);

    await tester.ensureVisible(find.text('مرفوضة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مرفوضة'));
    await tester.pumpAndSettle();
    expect(find.text('المبلغ لم يصل'), findsOneWidget);
  });

  testWidgets('a donation decided on another device refreshes the list', (
    tester,
  ) async {
    final repository = FakeDonationsRepository(_sample())
      ..failNext = 'already_reviewed';
    await _pump(tester, repository);
    repository.decideElsewhere('1');

    await tester.tap(find.text('اعتماد').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'اعتماد').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(repository.confirmed, isEmpty);
    expect(find.textContaining('تمت مراجعة هذا التبرع بالفعل'), findsOneWidget);
    expect(find.text('1,500 ج.م'), findsNothing);
    expect(find.text('بانتظار المراجعة (1)'), findsOneWidget);
    await _settleToast(tester);
  });

  testWidgets('a refused decision keeps the donation pending', (tester) async {
    final repository = FakeDonationsRepository(_sample())
      ..failNext = 'permission_denied';
    await _pump(tester, repository);

    await tester.tap(find.text('اعتماد').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'اعتماد').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('لا تملك صلاحية مراجعة'), findsOneWidget);
    expect(find.text('1,500 ج.م'), findsOneWidget);
    expect(find.text('اعتماد'), findsNWidgets(2));
    await _settleToast(tester);
  });

  testWidgets('an empty inbox explains where donations come from', (
    tester,
  ) async {
    await _pump(tester, FakeDonationsRepository([]));
    expect(
      find.textContaining('لا توجد تبرعات بانتظار المراجعة'),
      findsWidgets,
    );
  });

  testWidgets('a failed load shows why and retries', (tester) async {
    final repository = FakeDonationsRepository(_sample())
      ..loadError = 'not_org_member';
    await _pump(tester, repository);
    expect(find.textContaining('حسابك غير مرتبط بجمعية'), findsOneWidget);

    repository.loadError = null;
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();
    expect(find.text('1,500 ج.م'), findsOneWidget);
  });

  test('the cubit never decides a donation that is not pending', () async {
    final repository = FakeDonationsRepository(_sample());
    final cubit = DonationReviewCubit(repository);
    addTearDown(cubit.close);
    await cubit.load();
    expect(cubit.state.status, ListLoadStatus.loaded);

    await cubit.confirm(_donation('3', status: DonationStatus.confirmed));
    await cubit.reject(_donation('3', status: DonationStatus.confirmed), 'x');
    expect(repository.confirmed, isEmpty);
    expect(repository.rejected, isEmpty);
  });
}
