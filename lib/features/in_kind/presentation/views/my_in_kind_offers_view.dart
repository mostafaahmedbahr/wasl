import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/lang/in_kind_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_list_page.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/features/in_kind/data/repos/in_kind_repository.dart';
import 'package:wasl/features/in_kind/presentation/view_model/cubit/in_kind_lists_cubits.dart';
import 'package:wasl/features/in_kind/presentation/view_model/states/in_kind_lists_state.dart';
import 'package:wasl/features/in_kind/presentation/views/in_kind_form_view.dart';
import 'package:wasl/features/in_kind/presentation/views/in_kind_offer_view.dart';
import 'package:wasl/features/in_kind/presentation/widgets/in_kind_dialogs.dart';
import 'package:wasl/features/in_kind/presentation/widgets/in_kind_offer_card.dart';

/// "My in-kind donations" (docs v1.10, 05 §9): the donor's offers with
/// their status, a button for a new one, and withdrawing.
///
/// [user] is needed to start a new offer; without it (opened from a
/// notification) the list is read-only.
class MyInKindOffersView extends StatelessWidget {
  const MyInKindOffersView({this.user, this.repository, this.clock, super.key});

  final AppUser? user;
  final InKindRepository? repository;

  /// For tests: what "now" is when telling open from expired.
  final DateTime Function()? clock;

  static Route<void> route({AppUser? user, InKindRepository? repository}) =>
      MaterialPageRoute<void>(
        builder: (_) => MyInKindOffersView(user: user, repository: repository),
      );

  @override
  Widget build(BuildContext context) {
    final repository = this.repository ?? sl<InKindRepository>();
    return BlocProvider(
      create: (_) => MyInKindOffersCubit(repository)..load(),
      child: _MyOffersScreen(
        user: user,
        repository: repository,
        clock: clock ?? DateTime.now,
      ),
    );
  }
}

class _MyOffersScreen extends StatelessWidget {
  const _MyOffersScreen({
    required this.user,
    required this.repository,
    required this.clock,
  });

  final AppUser? user;
  final InKindRepository repository;
  final DateTime Function() clock;

  Future<void> _create(BuildContext context, AppUser user) async {
    final cubit = context.read<MyInKindOffersCubit>();
    final published = await Navigator.of(
      context,
    ).push(InKindFormView.route(user, repository: repository));
    if (published ?? false) await cubit.load();
  }

  Future<void> _open(BuildContext context, InKindOffer offer) async {
    final cubit = context.read<MyInKindOffersCubit>();
    final changed = await Navigator.of(
      context,
    ).push(InKindOfferView.route(offer, repository: repository));
    if (changed ?? false) await cubit.load();
  }

  Future<void> _cancel(BuildContext context, InKindOffer offer) async {
    final cubit = context.read<MyInKindOffersCubit>();
    if (await confirmInKindStep(
      context,
      context.stringsNow.inKindCancelConfirm,
      destructive: true,
    )) {
      await cubit.cancel(offer);
    }
  }

  void _onResult(BuildContext context, MyInKindOffersState state) {
    final strings = context.stringsNow;
    if (state.actionError != null) {
      AppToast.error(context, message: strings.inKindError(state.actionError));
    } else {
      AppToast.show(context, message: strings.inKindCancelled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final user = this.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: user == null
          ? null
          : FloatingActionButton.extended(
              key: const ValueKey('in-kind-new'),
              onPressed: () => _create(context, user),
              icon: const Icon(Icons.add_rounded),
              label: Text(strings.inKindNew),
            ),
      body: BlocConsumer<MyInKindOffersCubit, MyInKindOffersState>(
        listenWhen: (previous, current) => previous.serial != current.serial,
        listener: _onResult,
        builder: (context, state) {
          final now = clock();
          final offers = state.list.offers;
          return AppListPage(
            title: strings.inKindMyTitle,
            subtitle: strings.inKindMySubtitle,
            icon: Icons.volunteer_activism_rounded,
            leading: const BackButton(color: Colors.white),
            status: state.list.status,
            errorMessage: strings.inKindError(state.list.errorCode),
            onRefresh: context.read<MyInKindOffersCubit>().load,
            emptyMessage: strings.inKindMyEmpty,
            itemCount: offers.length,
            itemBuilder: (context, index) {
              final offer = offers[index];
              final busy = state.busyId == offer.id;
              return InKindOfferCard(
                key: ValueKey('in-kind-offer-${offer.id}'),
                offer: offer,
                now: now,
                onTap: () => _open(context, offer),
                footer: offer.canCancelAt(now)
                    ? Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton.icon(
                          key: ValueKey('in-kind-cancel-${offer.id}'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.error,
                          ),
                          onPressed: busy || state.busyId != null
                              ? null
                              : () => _cancel(context, offer),
                          icon: busy
                              ? const SizedBox.square(
                                  dimension: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.close_rounded, size: 18),
                          label: Text(strings.inKindCancel),
                        ),
                      )
                    : null,
              );
            },
          );
        },
      ),
    );
  }
}
