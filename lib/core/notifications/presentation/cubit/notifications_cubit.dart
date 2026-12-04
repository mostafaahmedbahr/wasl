import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/donations/data/models/donation.dart';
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

  final ActivityRepository _repository;
  final NotificationStore _store;
  final DateTime Function() _clock;
  final List<StreamSubscription<Object?>> _subscriptions = [];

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
    } else if (user.isDonor) {
      _listen(_repository.myDonations(), _onMyDonations);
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
  }) {
    if (isClosed) return;
    // The first snapshot of a feed on this device is history, not news.
    final firstLook = _seeded.add(feed);
    final announced = firstLook ? const <AppNotification>[] : fresh;
    final changed = firstLook || announced.isNotEmpty;

    if (announced.isEmpty && pendingDonations == state.pendingDonations) {
      if (changed) unawaited(_persist(state.items));
      return;
    }
    final items = [...announced.reversed, ...state.items]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    emit(
      state.copyWith(
        items: items,
        pendingDonations: pendingDonations,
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
  }

  @override
  Future<void> close() async {
    await _stop();
    return super.close();
  }
}
