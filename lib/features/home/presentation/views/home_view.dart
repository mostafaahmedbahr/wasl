import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/donor_home_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/features/bottom_nav/data/models/bottom_nav_item.dart';
import 'package:wasl/features/home/presentation/widgets/donor_home_in_kind_card.dart';
import 'package:wasl/features/in_kind/presentation/views/my_in_kind_offers_view.dart';
import 'package:wasl/features/home/data/repos/home_repository.dart';
import 'package:wasl/features/home/presentation/view_model/cubit/donor_home_cubit.dart';
import 'package:wasl/features/home/presentation/view_model/states/donor_home_state.dart';
import 'package:wasl/features/home/presentation/widgets/donor_home_header.dart';
import 'package:wasl/features/home/presentation/widgets/donor_home_sections.dart';

/// The donor's home: their giving at a glance, live (HOME-1). Totals, the
/// donations waiting for review and the cases they supported move as soon
/// as a charity decides.
class HomeView extends StatelessWidget {
  const HomeView({
    required this.user,
    this.onNavigate,
    this.repository,
    super.key,
  });

  final AppUser user;

  /// Switches the bottom-nav tab (browse cases, all my donations).
  final ValueChanged<BottomNavItem>? onNavigate;

  /// Optional injection for tests; the app resolves from `sl`.
  final HomeRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DonorHomeCubit(repository ?? sl<HomeRepository>())..load(),
      child: _HomeScreen(user: user, onNavigate: onNavigate),
    );
  }
}

class _HomeScreen extends StatelessWidget {
  const _HomeScreen({required this.user, required this.onNavigate});

  final AppUser user;
  final ValueChanged<BottomNavItem>? onNavigate;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<DonorHomeCubit, DonorHomeState>(
        builder: (context, state) {
          final cubit = context.read<DonorHomeCubit>();
          final data = state.data;
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: cubit.load,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: DonorHomeHeader(
                    user: user,
                    data: state.status == ListLoadStatus.loaded ? data : null,
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(14.r, 16.r, 14.r, 0),
                  sliver: SliverToBoxAdapter(
                    child: DonorHomeInKindCard(
                      onOpen: () => Navigator.of(
                        context,
                      ).push(MyInKindOffersView.route(user: user)),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(14.r, 16.r, 14.r, 28.r),
                  sliver: SliverToBoxAdapter(
                    child: switch (state.status) {
                      ListLoadStatus.loading => Padding(
                        padding: EdgeInsets.all(32.r),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      ListLoadStatus.failure => DonorHomeMessage(
                        icon: Icons.cloud_off_rounded,
                        text: strings.donorHomeError,
                      ),
                      _ when data.isEmpty => DonorHomeEmpty(
                        onBrowse: () => onNavigate?.call(BottomNavItem.cases),
                      ),
                      _ => DonorHomeSections(
                        user: user,
                        data: data,
                        onBrowse: () => onNavigate?.call(BottomNavItem.cases),
                        onSeeAll: () =>
                            onNavigate?.call(BottomNavItem.donations),
                      ),
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
