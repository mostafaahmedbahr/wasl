import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/lang/in_kind_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/core/widgets/app_filter_chips.dart';
import 'package:wasl/features/in_kind/data/repos/in_kind_repository.dart';
import 'package:wasl/features/in_kind/presentation/view_model/cubit/in_kind_lists_cubits.dart';
import 'package:wasl/features/in_kind/presentation/view_model/states/in_kind_lists_state.dart';
import 'package:wasl/features/in_kind/presentation/views/in_kind_offer_view.dart';
import 'package:wasl/features/in_kind/presentation/widgets/in_kind_offer_card.dart';

/// The charity's in-kind donations (docs v1.10, 05 §9): open offers of its
/// governorate, and the ones it claimed.
class InKindBoardView extends StatelessWidget {
  const InKindBoardView({this.repository, this.clock, super.key});

  final InKindRepository? repository;
  final DateTime Function()? clock;

  static Route<void> route({InKindRepository? repository}) =>
      MaterialPageRoute<void>(
        builder: (_) => InKindBoardView(repository: repository),
      );

  @override
  Widget build(BuildContext context) {
    final repository = this.repository ?? sl<InKindRepository>();
    return BlocProvider(
      create: (_) => InKindBoardCubit(repository)..load(),
      child: _BoardScreen(repository: repository, clock: clock ?? DateTime.now),
    );
  }
}

class _BoardScreen extends StatelessWidget {
  const _BoardScreen({required this.repository, required this.clock});

  final InKindRepository repository;
  final DateTime Function() clock;

  Future<void> _open(BuildContext context, InKindOffer offer) async {
    final cubit = context.read<InKindBoardCubit>();
    await Navigator.of(context).push(
      InKindOfferView.route(
        offer,
        orgId: cubit.state.orgId,
        repository: repository,
      ),
    );
    // A claim race or a step taken there changes both tabs.
    if (!cubit.isClosed) await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final cubit = context.read<InKindBoardCubit>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          title: Text(strings.inKindBoardTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: strings.inKindTabAvailable),
              Tab(text: strings.inKindTabMine),
            ],
          ),
        ),
        body: BlocBuilder<InKindBoardCubit, InKindBoardState>(
          builder: (context, state) {
            final now = clock();
            return TabBarView(
              children: [
                _OfferList(
                  key: const ValueKey('in-kind-available'),
                  list: state.available,
                  offers: state.visibleAvailable,
                  emptyMessage: strings.inKindAvailableEmpty,
                  now: now,
                  onRefresh: cubit.load,
                  onOpen: (offer) => _open(context, offer),
                  header: AppFilterChips<InKindCategory?>(
                    options: const [null, ...InKindCategory.values],
                    selected: state.category,
                    labelOf: (category) => category == null
                        ? strings.inKindAllTypes
                        : strings.inKindCategory(category),
                    onSelected: cubit.filter,
                  ),
                ),
                _OfferList(
                  key: const ValueKey('in-kind-mine'),
                  list: state.mine,
                  offers: state.mine.offers,
                  emptyMessage: strings.inKindMineEmpty,
                  now: now,
                  onRefresh: cubit.load,
                  onOpen: (offer) => _open(context, offer),
                  showClaimer: false,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OfferList extends StatelessWidget {
  const _OfferList({
    required this.list,
    required this.offers,
    required this.emptyMessage,
    required this.now,
    required this.onRefresh,
    required this.onOpen,
    this.header,
    this.showClaimer = true,
    super.key,
  });

  final InKindList list;
  final List<InKindOffer> offers;
  final String emptyMessage;
  final DateTime now;
  final Future<void> Function() onRefresh;
  final ValueChanged<InKindOffer> onOpen;
  final Widget? header;
  final bool showClaimer;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final Widget? message = switch (list.status) {
      ListLoadStatus.loading when offers.isEmpty => const Center(
        child: CircularProgressIndicator(),
      ),
      ListLoadStatus.failure => _Message(
        icon: Icons.cloud_off_rounded,
        text: strings.inKindError(list.errorCode),
      ),
      _ when offers.isEmpty => _Message(
        icon: Icons.inventory_2_outlined,
        text: emptyMessage,
      ),
      _ => null,
    };

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(14.r, 12.r, 14.r, 24.r),
        children: [
          if (header != null) ...[header!, SizedBox(height: 12.r)],
          if (message != null)
            Padding(
              padding: EdgeInsets.only(top: 40.r),
              child: message,
            )
          else
            for (final offer in offers) ...[
              InKindOfferCard(
                key: ValueKey('in-kind-offer-${offer.id}'),
                offer: offer,
                now: now,
                showClaimer: showClaimer,
                onTap: () => onOpen(offer),
              ),
              SizedBox(height: 10.r),
            ],
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 42.r, color: AppColors.muted),
        SizedBox(height: 10.r),
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 13.sp,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
