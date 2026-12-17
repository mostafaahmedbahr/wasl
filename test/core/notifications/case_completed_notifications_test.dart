import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/auth/data/models/auth_enums.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/core/notifications/data/models/app_notification.dart';
import 'package:wasl/core/notifications/data/repos/activity_repository.dart';
import 'package:wasl/core/notifications/data/services/notification_store.dart';
import 'package:wasl/core/notifications/presentation/cubit/notifications_cubit.dart';

const _donor = AppUser(
  uid: 'donor-1',
  email: 'donor@example.com',
  displayName: 'Donor',
  accountType: AccountType.donor,
);

Donation _donation(String id, String caseId, DonationStatus status) => Donation(
  id: id,
  donorUid: _donor.uid,
  donorName: 'Donor',
  caseId: caseId,
  caseTitle: 'Case $caseId',
  orgId: 'org-1',
  amount: 100,
  status: status,
  createdAt: DateTime(2026, 12, 1),
);

class _FakeActivity implements ActivityRepository {
  final donations = StreamController<List<Donation>>.broadcast();
  final completed = StreamController<Set<String>>.broadcast();
  final List<List<String>> watched = [];

  @override
  Stream<List<Donation>> myDonations() => donations.stream;

  @override
  Stream<Set<String>> completedCases(List<String> caseIds) {
    watched.add(caseIds);
    return completed.stream;
  }

  @override
  Stream<List<Donation>> pendingDonations() => const Stream.empty();

  @override
  Stream<String?> charityStatus() => const Stream.empty();

  @override
  Stream<List<EditRequest>> incomingEditRequests() => const Stream.empty();

  @override
  Stream<List<EditRequest>> sentEditRequests() => const Stream.empty();

  @override
  Stream<List<InKindOffer>> myInKindOffers() => const Stream.empty();

  @override
  Stream<List<InKindOffer>> openInKindOffers() => const Stream.empty();
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('only cases with a confirmed donation from this donor are watched, '
      'and their completion is announced once', () async {
    final activity = _FakeActivity();
    final cubit = NotificationsCubit(activity, MemoryNotificationStore());
    addTearDown(cubit.close);

    await cubit.start(_donor);
    activity.donations.add([
      _donation('d1', 'case-a', DonationStatus.confirmed),
      _donation('d2', 'case-b', DonationStatus.pendingReview),
      _donation('d3', 'case-c', DonationStatus.rejected),
    ]);
    await _settle();

    // Pending or rejected donations do not make the donor a donor of that
    // case, so they never hear about it.
    expect(activity.watched, [
      ['case-a'],
    ]);

    // First snapshot on this device is history: nothing announced.
    activity.completed.add(const <String>{});
    await _settle();
    expect(cubit.state.items, isEmpty);

    activity.completed.add({'case-a'});
    await _settle();

    expect(cubit.state.items, hasLength(1));
    final alert = cubit.state.items.single;
    expect(alert.kind, AppNotificationKind.caseCompleted);
    expect(alert.caseTitle, 'Case case-a');
    expect(cubit.state.completedCaseIds, {'case-a'});

    // The same completion again (another snapshot) is not repeated.
    activity.completed.add({'case-a'});
    await _settle();
    expect(cubit.state.items, hasLength(1));
  });

  test('a public case closed as completed reads as aid delivered', () {
    PublicCase closed(String? reason) =>
        PublicCase.fromMap('c1', {'status': 'closed', 'closedReason': ?reason});

    expect(closed('completed').isCompleted, isTrue);
    expect(closed('completed').closedReason, CaseStatus.completed);
    expect(closed('archived').isCompleted, isFalse);
    expect(closed(null).isCompleted, isFalse);
    expect(
      PublicCase.fromMap('c1', {
        'status': 'published',
        'closedReason': 'completed',
      }).isCompleted,
      isFalse,
    );
  });
}
