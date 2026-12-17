import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/auth/data/services/org_access.dart';
import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/cubit/lang_cubit.dart';
import 'package:wasl/core/lang/notifications_strings.dart';
import 'package:wasl/core/notifications/data/models/app_notification.dart';
import 'package:wasl/core/notifications/data/repos/activity_repository.dart';
import 'package:wasl/core/notifications/data/services/notification_store.dart';
import 'package:wasl/core/notifications/data/services/push_tokens.dart';
import 'package:wasl/core/notifications/data/services/system_notifier.dart';
import 'package:wasl/core/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:wasl/core/notifications/presentation/states/notifications_state.dart';
import 'package:wasl/features/admin/presentation/views/admin_cases_view.dart';
import 'package:wasl/features/admin/presentation/views/admin_charities_view.dart';
import 'package:wasl/features/admin/presentation/views/admin_overview_view.dart';
import 'package:wasl/features/admin/presentation/views/admin_users_view.dart';
import 'package:wasl/features/bottom_nav/data/models/bottom_nav_item.dart';
import 'package:wasl/features/bottom_nav/presentation/cubit/bottom_nav_cubit.dart';
import 'package:wasl/features/bottom_nav/presentation/states/bottom_nav_state.dart';
import 'package:wasl/features/bottom_nav/presentation/widgets/bottom_nav_bar.dart';
import 'package:wasl/features/cases/presentation/views/cases_view.dart';
import 'package:wasl/features/dashboard/presentation/views/dashboard_view.dart';
import 'package:wasl/features/donations/presentation/views/donation_review_view.dart';
import 'package:wasl/features/donations/presentation/views/donations_view.dart';
import 'package:wasl/features/home/presentation/views/home_view.dart';
import 'package:wasl/features/more/presentation/views/more_view.dart';
import 'package:wasl/features/reports/presentation/views/reports_view.dart';

/// Authenticated shell hosting the account-type driven bottom navigation
/// and the signed-in user's notification center.
class BottomNavView extends StatelessWidget {
  const BottomNavView({
    required this.user,
    this.onSignOut,
    this.onUserUpdated,
    this.isSigningOut = false,
    this.signOutErrorCode,
    super.key,
  });

  final AppUser user;
  final VoidCallback? onSignOut;

  /// Receives the refreshed profile after the user edits it.
  final ValueChanged<AppUser>? onUserUpdated;
  final bool isSigningOut;
  final String? signOutErrorCode;

  @override
  Widget build(BuildContext context) {
    final items = user.navItems;
    // Screens pushed above the shell hide what the role may not do.
    OrgAccess.adopt(user);

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => BottomNavCubit(tabCount: items.length)),
        BlocProvider(
          lazy: false,
          create: (_) {
            final notifier = sl<SystemNotifier>();
            if (!user.isAppAdmin) notifier.requestPermission();
            // Donors: lets the charity push "aid delivered" while the app
            // is closed. The language picks the push's text.
            sl<PushTokenRegistry>().register(
              user,
              context.read<LangCubit>().state.locale.languageCode,
            );
            return NotificationsCubit(
              sl<ActivityRepository>(),
              sl<NotificationStore>(),
            )..start(user);
          },
        ),
      ],
      child: BlocListener<NotificationsCubit, NotificationsState>(
        listenWhen: (previous, current) =>
            current.freshSerial != previous.freshSerial,
        listener: _raiseSystemAlerts,
        child: BlocBuilder<BottomNavCubit, BottomNavState>(
          builder: (context, state) => Scaffold(
            body: IndexedStack(
              index: state.selectedIndex,
              children: [
                for (final item in items) _screenFor(context, items, item),
              ],
            ),
            bottomNavigationBar:
                BlocSelector<NotificationsCubit, NotificationsState, int>(
                  selector: (state) => state.pendingDonations,
                  builder: (context, pending) => BottomNavBar(
                    items: items,
                    selectedIndex: state.selectedIndex,
                    onDestinationSelected: context
                        .read<BottomNavCubit>()
                        .select,
                    badges: {BottomNavItem.donationReview: pending},
                  ),
                ),
          ),
        ),
      ),
    );
  }

  static void _raiseSystemAlerts(
    BuildContext context,
    NotificationsState state,
  ) {
    final strings = context.stringsNow;
    final notifier = sl<SystemNotifier>();
    for (final notification in state.fresh) {
      notifier.show(
        id: notification.systemId,
        tag: notification.kind == AppNotificationKind.caseCompleted
            ? notification.key
            : null,
        title: strings.notificationTitle(notification),
        body: strings.notificationBody(notification),
      );
    }
  }

  /// Drops this phone's push token first (while still signed in), so the
  /// next account here does not get this donor's alerts.
  Future<void> _signOut() async {
    await sl<PushTokenRegistry>().unregister();
    onSignOut?.call();
  }

  void _select(
    BuildContext context,
    List<BottomNavItem> items,
    BottomNavItem target,
  ) {
    final index = items.indexOf(target);
    if (index >= 0) context.read<BottomNavCubit>().select(index);
  }

  /// Fires each time more donations wait for review than before, so the
  /// donations tab reloads by itself.
  static Stream<int> _newDonations(BuildContext context) {
    var last = context.read<NotificationsCubit>().state.pendingDonations;
    return context
        .read<NotificationsCubit>()
        .stream
        .map((state) => state.pendingDonations)
        .where((count) {
          final grew = count > last;
          last = count;
          return grew;
        });
  }

  Widget _screenFor(
    BuildContext context,
    List<BottomNavItem> items,
    BottomNavItem item,
  ) {
    void navigate(BottomNavItem target) => _select(context, items, target);

    return switch (item) {
      BottomNavItem.home => HomeView(user: user, onNavigate: navigate),
      BottomNavItem.cases => CasesView(user: user),
      BottomNavItem.donations => const DonationsView(),
      BottomNavItem.more => MoreView(
        user: user,
        onNavigate: navigate,
        onSignOut: onSignOut == null ? null : _signOut,
        onUserUpdated: onUserUpdated,
        isSigningOut: isSigningOut,
        signOutErrorCode: signOutErrorCode,
      ),
      BottomNavItem.dashboard => DashboardView(
        user: user,
        onNavigate: navigate,
      ),
      BottomNavItem.donationReview => DonationReviewView(
        showBack: false,
        newDonations: _newDonations(context),
      ),
      BottomNavItem.reports => const ReportsView(),
      BottomNavItem.adminOverview => AdminOverviewView(
        onOpenCharities: () => navigate(BottomNavItem.adminCharities),
      ),
      BottomNavItem.adminCharities => const AdminCharitiesView(),
      BottomNavItem.adminCases => const AdminCasesView(),
      BottomNavItem.adminUsers => AdminUsersView(currentUid: user.uid),
    };
  }
}
