import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/auth/data/models/role_permissions.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/notifications/data/models/app_notification.dart';
import 'package:wasl/core/notifications/data/repos/activity_repository.dart';
import 'package:wasl/core/notifications/data/services/notification_store.dart';
import 'package:wasl/core/notifications/presentation/states/notifications_state.dart';

/// The signed-in user's notification center.
///
/// Watches the live feeds of [ActivityRepository] and turns events it has
/// not seen before into [AppNotification]s. The first snapshot of a feed on
/// a new device is taken as old news (no flood of alerts), and every seen
/// event key is stored, so a restart never repeats an alert.
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(
    this._repository,
    this._store, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const NotificationsState());

  static const String _pendingFeed = 'pending';
  static const String _donorFeed = 'donor';
  static const String _statusFeed = 'status';
  static const String _caseFeed = 'case';
  static const String _editInFeed = 'edit-in';
  static const String _editOutFeed = 'edit-out';
  static const String _inKindNewFeed = 'in-kind-new';
  static const String _inKindMineFeed = 'in-kind-mine';

  final ActivityRepository _repository;
  final NotificationStore _store;
  final DateTime Function() _clock;
  final List<StreamSubscription<Object?>> _subscriptions = [];

  /// Donor: the watch on the cases they have a confirmed donation for,
  /// replaced whenever that set of cases changes.
  StreamSubscription<Set<String>>? _casesSubscription;
  List<String> _watchedCases = const [];

  /// Donor: the newest confirmed donation per case, for the alert's title.
  Map<String, Donation> _confirmedByCase = const {};

  String? _uid;
  Set<String> _known = {};
  Set<String> _seeded = {};

  /// Starts the feeds that matter for [user]'s account type.
  Future<void> start(AppUser user) async {
    if (_uid == user.uid || user.isAppAdmin) return;
    await _stop();
    _uid = user.uid;

    final stored = await _store.load(user.uid);
    if (isClosed || _uid != user.uid) return;
    _known = {...stored.knownKeys};
    _seeded = {...stored.seededFeeds};
    emit(NotificationsState(items: stored.items));

    if (user.isCharity) {
      _listen(_repository.pendingDonations(), _onPendingDonations);
      _listen(_repository.charityStatus(), _onCharityStatus);
    } else if (user.isStaff) {
      // Staff hear about receipts only when their role reviews them.
      if (user.can(CasePermission.reviewDonations)) {
        _listen(_repository.pendingDonations(), _onPendingDonations);
      }
    }
    if (user.worksForCharity) {
      // Edit requests (docs v1.9): new ones for those who decide, answers
      // for those who send them.
      if (user.can(CasePermission.approve)) {
        _listen(_repository.incomingEditRequests(), _onIncomingEditRequests);
      }
      if (user.can(CasePermission.create)) {
        _listen(_repository.sentEditRequests(), _onSentEditRequests);
      }
      // In-kind offers (docs v1.10): for those who may claim them.
      if (user.can(CasePermission.disburse)) {
        _listen(_repository.openInKindOffers(), _onOpenInKindOffers);
      }
    } else if (user.isDonor) {
      _listen(_repository.myDonations(), _onMyDonations);
      _listen(_repository.myInKindOffers(), _onMyInKindOffers);
    }
  }

  void _listen<T>(Stream<T> stream, void Function(T) onData) {
    _subscriptions.add(
      // A failing feed (offline, rules) only stops that feed.
      stream.listen(onData, onError: (_) {}),
    );
  }

  void _onPendingDonations(List<Donation> donations) {
    final fresh = <AppNotification>[
      for (final donation in donations)
        if (_isNew('donation:${donation.id}:pending'))
          AppNotification(
            key: 'donation:${donation.id}:pending',
            kind: AppNotificationKind.newDonation,
            createdAt: donation.createdAt ?? _clock(),
            amount: donation.amount,
            caseCode: donation.caseCode,
            caseTitle: donation.caseLabel,
          ),
    ];
    _publish(_pendingFeed, fresh, pendingDonations: donations.length);
  }

  void _onMyDonations(List<Donation> donations) {
    final fresh = <AppNotification>[];
    for (final donation in donations) {
      final kind = switch (donation.status) {
        DonationStatus.confirmed => AppNotificationKind.donationConfirmed,
        DonationStatus.rejected => AppNotificationKind.donationRejected,
        _ => null,
      };
      final key = 'donation:${donation.id}:${donation.status.backendValue}';
      if (kind == null || !_isNew(key)) continue;
      fresh.add(
        AppNotification(
          key: key,
          kind: kind,
          createdAt: donation.reviewedAt ?? _clock(),
          amount: donation.amount,
          caseCode: donation.caseCode,
          caseTitle: donation.caseLabel,
          reason: donation.rejectReason,
        ),
      );
    }
    _publish(_donorFeed, fresh);
    _watchConfirmedCases(donations);
  }

  /// Follows only the cases this donor has a confirmed donation for, so the
  /// "aid delivered" alert reaches that case's donors and no one else.
  void _watchConfirmedCases(List<Donation> donations) {
    final byCase = <String, Donation>{
      // Oldest first, so the newest donation per case wins.
      for (final donation in donations.reversed)
        if (donation.status == DonationStatus.confirmed &&
            donation.caseId.isNotEmpty)
          donation.caseId: donation,
    };
    _confirmedByCase = byCase;
    final ids = byCase.keys.toList()..sort();
    if (listEquals(ids, _watchedCases)) return;
    _watchedCases = ids;
    unawaited(_casesSubscription?.cancel());
    _casesSubscription = ids.isEmpty
        ? null
        : _repository
              .completedCases(ids)
              .listen(_onCompletedCases, onError: (_) {});
  }

  void _onCompletedCases(Set<String> caseIds) {
    final fresh = <AppNotification>[
      for (final caseId in caseIds)
        if (_isNew('case:$caseId:completed'))
          AppNotification(
            key: 'case:$caseId:completed',
            kind: AppNotificationKind.caseCompleted,
            createdAt: _clock(),
            caseCode: _confirmedByCase[caseId]?.caseCode,
            caseTitle: _confirmedByCase[caseId]?.caseLabel,
          ),
    ];
    _publish(_caseFeed, fresh, completedCaseIds: caseIds);
  }

  void _onIncomingEditRequests(List<EditRequest> requests) {
    final fresh = <AppNotification>[
      for (final request in requests)
        if (request.isPending && _isNew('edit:${request.id}:new'))
          AppNotification(
            key: 'edit:${request.id}:new',
            kind: AppNotificationKind.editRequestReceived,
            createdAt: request.createdAt ?? _clock(),
            caseCode: request.caseCode,
            caseTitle: request.requesterOrgName,
          ),
    ];
    _publish(_editInFeed, fresh);
  }

  void _onSentEditRequests(List<EditRequest> requests) {
    final fresh = <AppNotification>[];
    for (final request in requests) {
      final kind = switch (request.status) {
        EditRequestStatus.approved => AppNotificationKind.editRequestApproved,
        EditRequestStatus.rejected => AppNotificationKind.editRequestRejected,
        EditRequestStatus.clarification =>
          AppNotificationKind.editRequestClarification,
        EditRequestStatus.newRequest => null,
      };
      final key = 'edit:${request.id}:${request.status.backendValue}';
      if (kind == null || !_isNew(key)) continue;
      fresh.add(
        AppNotification(
          key: key,
          kind: kind,
          createdAt: request.decidedAt ?? _clock(),
          caseCode: request.caseCode,
          reason: request.decisionNote.isEmpty ? null : request.decisionNote,
        ),
      );
    }
    _publish(_editOutFeed, fresh);
  }

  void _onOpenInKindOffers(List<InKindOffer> offers) {
    final now = _clock();
    final fresh = <AppNotification>[
      for (final offer in offers)
        if (offer.status == InKindStatus.open &&
            _isNew('inkind:${offer.id}:new'))
          AppNotification(
            key: 'inkind:${offer.id}:new',
            kind: AppNotificationKind.inKindNew,
            createdAt: offer.createdAt ?? now,
            caseTitle: offer.title,
          ),
    ];
    _publish(_inKindNewFeed, fresh);
  }

  void _onMyInKindOffers(List<InKindOffer> offers) {
    final fresh = <AppNotification>[];
    for (final offer in offers) {
      // A claim that was released and claimed again by another charity is
      // a new event, so the key names the charity.
      final (key, kind, at) = switch (offer.status) {
        InKindStatus.claimed => (
          'inkind:${offer.id}:claimed:${offer.claimedOrgId}',
          AppNotificationKind.inKindClaimed,
          offer.claimedAt,
        ),
        InKindStatus.received => (
          'inkind:${offer.id}:received',
          AppNotificationKind.inKindReceived,
          offer.receivedAt,
        ),
        _ => (null, null, null),
      };
      if (key == null || kind == null || !_isNew(key)) continue;
      fresh.add(
        AppNotification(
          key: key,
          kind: kind,
          createdAt: at ?? _clock(),
          caseTitle: offer.title,
          orgName: offer.claimedOrgName,
        ),
      );
    }
    _publish(_inKindMineFeed, fresh);
  }

  void _onCharityStatus(String? status) {
    final kind = switch (status) {
      'approved' => AppNotificationKind.charityApproved,
      'rejected' => AppNotificationKind.charityRejected,
      _ => null,
    };
    final key = 'org:status:$status';
    final fresh = [
      if (kind != null && _isNew(key))
        AppNotification(key: key, kind: kind, createdAt: _clock()),
    ];
    _publish(_statusFeed, fresh);
  }

  /// Records [key] as seen and says whether it was new.
  bool _isNew(String key) => _known.add(key);

  void _publish(
    String feed,
    List<AppNotification> fresh, {
    int? pendingDonations,
    Set<String>? completedCaseIds,
  }) {
    if (isClosed) return;
    // The first snapshot of a feed on this device is history, not news.
    final firstLook = _seeded.add(feed);
    final announced = firstLook ? const <AppNotification>[] : fresh;
    final changed = firstLook || announced.isNotEmpty;
    final sameCounts =
        (pendingDonations == null ||
            pendingDonations == state.pendingDonations) &&
        (completedCaseIds == null ||
            setEquals(completedCaseIds, state.completedCaseIds));

    if (announced.isEmpty && sameCounts) {
      if (changed) unawaited(_persist(state.items));
      return;
    }
    final items = [...announced.reversed, ...state.items]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    emit(
      state.copyWith(
        items: items,
        pendingDonations: pendingDonations,
        completedCaseIds: completedCaseIds,
        fresh: announced,
        freshSerial: announced.isEmpty
            ? state.freshSerial
            : state.freshSerial + 1,
      ),
    );
    if (changed) unawaited(_persist(items));
  }

  void markAllRead() {
    if (state.unreadCount == 0) return;
    final items = [for (final item in state.items) item.markRead()];
    emit(state.copyWith(items: items, fresh: const []));
    unawaited(_persist(items));
  }

  void clear() {
    emit(state.copyWith(items: const [], fresh: const []));
    unawaited(_persist(const []));
  }

  Future<void> _persist(List<AppNotification> items) async {
    final uid = _uid;
    if (uid == null) return;
    await _store.save(
      uid,
      StoredNotifications(
        items: items,
        knownKeys: _known,
        seededFeeds: _seeded,
      ),
    );
  }

  Future<void> _stop() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _casesSubscription?.cancel();
    _casesSubscription = null;
    _watchedCases = const [];
    _confirmedByCase = const {};
  }

  @override
  Future<void> close() async {
    await _stop();
    return super.close();
  }
}
