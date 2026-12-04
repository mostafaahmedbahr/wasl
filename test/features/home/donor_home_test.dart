import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/cases/data/models/public_case_item.dart';
import 'package:wasl/core/cases/data/services/live_public_cases.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/features/home/data/repos/home_repository.dart';
import 'package:wasl/features/home/presentation/views/home_view.dart';
import 'package:wasl/features/public_cases/data/repos/public_cases_repository.dart';
import 'package:wasl/features/public_cases/presentation/view_model/cubit/public_case_details_cubit.dart';

import '../../support/auth_test_harness.dart';

const _donor = AppUser(
  uid: 'donor-1',
  email: 'ahmed@example.com',
  displayName: 'أحمد علي',
  accountType: AccountType.donor,
);

const _case = PublicCase(
  id: 'case-1',
  ownerOrgId: 'charity-1',
  orgName: 'جمعية الخير',
  title: 'أسرة تحتاج إيجار',
  story: 'أسرة من خمسة أفراد.',
  category: NeedType.housing,
  governorate: 'cairo',
  area: '',
  requiredAmount: 1000,
  status: PublicCaseStatus.published,
  payment: PublicCasePayment(bankName: 'بنك مصر', bankAccountNumber: '1'),
);

Donation _donation(DonationStatus status, {num amount = 400}) => Donation(
  id: 'don-1',
  donorUid: _donor.uid,
  donorName: _donor.displayName,
  caseId: _case.id,
  caseTitle: _case.title,
  orgId: 'charity-1',
  amount: amount,
  status: status,
);

PublicCaseItem _item(num collected) => PublicCaseItem(
  publicCase: _case,
  funding: CaseFunding(collectedAmount: collected, confirmedCount: 1),
);

class _LiveHomeRepository implements HomeRepository {
  // Single-subscription: events added before the view listens are kept.
  final donations = StreamController<List<Donation>>();
  final cases = StreamController<Map<String, PublicCaseItem>>();
  List<String>? watchedIds;

  @override
  Stream<List<Donation>> watchMyDonations({int limit = 100}) =>
      donations.stream;

  @override
  Stream<Map<String, PublicCaseItem>> watchCases(List<String> ids) {
    watchedIds = ids;
    return cases.stream;
  }
}

class _LiveCases implements LivePublicCases {
  final controller = StreamController<PublicCaseItem?>.broadcast();

  @override
  Stream<PublicCaseItem?> watchCase(String id) => controller.stream;

  @override
  Stream<Map<String, PublicCaseItem>> watchCases(List<String> ids) =>
      throw UnimplementedError();

  @override
  Stream<Map<String, CaseFunding>> watchFunding(List<String> ids) =>
      throw UnimplementedError();
}

class _NoRepository implements PublicCasesRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

String _kpi(WidgetTester tester, String key) => tester
    .widgetList<Text>(
      find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(Text),
      ),
    )
    .first
    .data!;

void main() {
  testWidgets('home updates live when the charity confirms a donation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 1600 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final repository = _LiveHomeRepository();

    repository.donations.add([_donation(DonationStatus.pendingReview)]);
    repository.cases.add({_case.id: _item(0)});
    await pumpAuthApp(tester, HomeView(user: _donor, repository: repository));
    expect(repository.watchedIds, [_case.id]);

    expect(_kpi(tester, 'home-kpi-pending'), '1');
    expect(_kpi(tester, 'home-kpi-total'), startsWith('0'));
    expect(find.byKey(const ValueKey('home-pending')), findsOneWidget);

    // The charity confirms: the donation and the case's funding both move.
    repository.donations.add([_donation(DonationStatus.confirmed)]);
    repository.cases.add({_case.id: _item(400)});
    await tester.pumpAndSettle();

    expect(_kpi(tester, 'home-kpi-pending'), '0');
    expect(_kpi(tester, 'home-kpi-total'), startsWith('400'));
    expect(_kpi(tester, 'home-kpi-helped'), '1');
    expect(find.byKey(const ValueKey('home-pending')), findsNothing);
    expect(find.textContaining('400'), findsWidgets);

    // The rest arrives and the case is funded.
    repository.cases.add({_case.id: _item(1000)});
    await tester.pumpAndSettle();
    expect(_kpi(tester, 'home-kpi-funded'), '1');
  });

  testWidgets('home with no donations points to the cases', (tester) async {
    final repository = _LiveHomeRepository();
    repository.donations.add(const []);
    await pumpAuthApp(tester, HomeView(user: _donor, repository: repository));
    expect(find.byKey(const ValueKey('home-browse')), findsOneWidget);
  });

  test('case details follow the funding live', () async {
    final live = _LiveCases();
    final cubit = PublicCaseDetailsCubit(_NoRepository(), _case.id, live: live);
    await cubit.load();

    live.controller.add(_item(100));
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.item!.funding.collectedAmount, 100);

    live.controller.add(_item(600));
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.item!.remaining, 400);

    live.controller.add(null);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.errorCode, 'case_not_found');
    await cubit.close();
  });
}
