import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/role_permissions.dart';
import 'package:wasl/core/auth/data/services/org_access.dart';
import 'package:wasl/core/catalog/egypt_locations.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/lang/in_kind_strings.dart';
import 'package:wasl/core/services/phone_dialer.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/features/in_kind/data/repos/in_kind_repository.dart';
import 'package:wasl/features/in_kind/presentation/view_model/cubit/in_kind_offer_cubit.dart';
import 'package:wasl/features/in_kind/presentation/views/in_kind_charity_view.dart';
import 'package:wasl/features/in_kind/presentation/view_model/states/in_kind_offer_state.dart';
import 'package:wasl/features/in_kind/presentation/widgets/in_kind_dialogs.dart';
import 'package:wasl/features/in_kind/presentation/widgets/in_kind_visuals.dart';

/// One in-kind offer. A charity ([orgId] set) claims it, then sees the
/// donor's contact, marks it received or releases it; the donor ([orgId]
/// null) follows it, sees the charity holding the claim (INK-10) and may
/// withdraw it. Pops `true` when it changed.
class InKindOfferView extends StatelessWidget {
  const InKindOfferView({
    required this.offer,
    this.orgId,
    this.repository,
    this.dialer,
    this.canAct,
    this.clock,
    super.key,
  });

  final InKindOffer offer;

  /// The charity this viewer acts for; null for the donor.
  final String? orgId;
  final InKindRepository? repository;
  final PhoneDialer? dialer;

  /// May claim / receive / release (CasePermission.disburse). Defaults to
  /// the signed-in role (OrgAccess).
  final bool? canAct;
  final DateTime Function()? clock;

  static Route<bool> route(
    InKindOffer offer, {
    String? orgId,
    InKindRepository? repository,
  }) => MaterialPageRoute<bool>(
    builder: (_) =>
        InKindOfferView(offer: offer, orgId: orgId, repository: repository),
  );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InKindOfferCubit(
        repository ?? sl<InKindRepository>(),
        offer,
        orgId: orgId,
      )..load(),
      child: _OfferScreen(
        dialer: dialer ?? sl<PhoneDialer>(),
        canAct: canAct ?? OrgAccess.can(CasePermission.disburse),
        clock: clock ?? DateTime.now,
      ),
    );
  }
}

class _OfferScreen extends StatelessWidget {
  const _OfferScreen({
    required this.dialer,
    required this.canAct,
    required this.clock,
  });

  final PhoneDialer dialer;
  final bool canAct;
  final DateTime Function() clock;

  Future<void> _step(
    BuildContext context,
    String question,
    Future<void> Function() action, {
    bool destructive = false,
  }) async {
    if (await confirmInKindStep(context, question, destructive: destructive)) {
      await action();
    }
  }

  Future<void> _claim(BuildContext context, InKindOfferCubit cubit) async {
    final initial = await cubit.claimDefaults();
    if (!context.mounted) return;
    final details = await askInKindClaimDetails(context, initial: initial);
    if (details != null) await cubit.claim(details);
  }

  void _onResult(BuildContext context, InKindOfferState state) {
    final strings = context.stringsNow;
    final done = state.done;
    if (done == null) {
      AppToast.error(context, message: strings.inKindError(state.errorCode));
      return;
    }
    AppToast.show(
      context,
      message: switch (done) {
        InKindAction.claimed => strings.inKindClaimed,
        InKindAction.released => strings.inKindReleased,
        InKindAction.received => strings.inKindReceivedToast,
        InKindAction.cancelled => strings.inKindCancelled,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final cubit = context.read<InKindOfferCubit>();

    return BlocConsumer<InKindOfferCubit, InKindOfferState>(
      listenWhen: (previous, current) => previous.serial != current.serial,
      listener: _onResult,
      builder: (context, state) {
        final offer = state.offer;
        final now = clock();
        final stage = offer.stageAt(now);
        return PopScope<bool>(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) Navigator.of(context).pop(state.changed);
          },
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              title: Text(strings.inKindDetailsTitle),
            ),
            body: ListView(
              padding: EdgeInsets.fromLTRB(16.r, 4.r, 16.r, 32.r),
              children: [
                _Photos(offer: offer),
                SizedBox(height: 14.r),
                _Summary(offer: offer, stage: stage),
                if (state.contactStatus != InKindContactStatus.hidden) ...[
                  SizedBox(height: 14.r),
                  _ContactCard(state: state, dialer: dialer),
                ],
                if (state.claimerStatus != InKindContactStatus.hidden) ...[
                  SizedBox(height: 14.r),
                  _ClaimerCard(state: state, dialer: dialer, now: now),
                ],
                SizedBox(height: 18.r),
                ..._actions(context, cubit, state, stage),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _actions(
    BuildContext context,
    InKindOfferCubit cubit,
    InKindOfferState state,
    InKindStage stage,
  ) {
    final strings = context.strings;
    final offer = state.offer;
    final busy = state.isBusy;
    final spinner = const SizedBox.square(
      dimension: 18,
      child: CircularProgressIndicator(strokeWidth: 2),
    );

    final now = clock();
    final lapsed = offer.isClaimLapsed(now);

    if (cubit.isDonorView) {
      return [
        if (lapsed && stage == InKindStage.open) ...[
          _Hint(text: strings.inKindDonorClaimLapsed),
          SizedBox(height: 12.r),
        ],
        if (offer.canCancelAt(now))
          OutlinedButton.icon(
            key: const ValueKey('in-kind-withdraw'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              padding: EdgeInsets.symmetric(vertical: 13.r),
            ),
            onPressed: busy
                ? null
                : () => _step(
                    context,
                    strings.inKindCancelConfirm,
                    cubit.cancel,
                    destructive: true,
                  ),
            icon: busy ? spinner : const Icon(Icons.close_rounded),
            label: Text(strings.inKindCancel),
          ),
      ];
    }

    final mine = offer.isClaimedBy(cubit.orgId);
    final receive = FilledButton.icon(
      key: const ValueKey('in-kind-receive'),
      style: FilledButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: 14.r),
      ),
      onPressed: busy
          ? null
          : () => _step(
              context,
              strings.inKindReceiveConfirm,
              cubit.markReceived,
            ),
      icon: busy ? spinner : const Icon(Icons.task_alt_rounded),
      label: Text(strings.inKindReceive),
    );

    Widget claimButton(String label) => FilledButton.icon(
      key: const ValueKey('in-kind-claim'),
      style: FilledButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: 14.r),
      ),
      onPressed: busy ? null : () => _claim(context, cubit),
      icon: busy ? spinner : const Icon(Icons.bookmark_add_rounded),
      label: Text(label),
    );
    final canClaim = offer.canBeClaimedBy(cubit.orgId, now);

    // INK-11/12: the week passed. It is open to the others; this charity
    // may claim it once more if it has a claim left, and may still record
    // that it did collect it.
    if (mine && lapsed) {
      return [
        _Hint(
          text: canClaim
              ? strings.inKindOwnClaimLapsedCanReclaim
              : strings.inKindOwnClaimLapsedNoMore,
        ),
        if (canAct) ...[
          SizedBox(height: 12.r),
          receive,
          if (canClaim) ...[
            SizedBox(height: 10.r),
            claimButton(strings.inKindClaimAgain),
          ],
        ],
      ];
    }
    if (stage == InKindStage.claimed && !mine) {
      return [_Hint(text: strings.inKindClaimedByOther)];
    }
    final actionable =
        stage == InKindStage.open || (mine && stage == InKindStage.claimed);
    if (!actionable) return const [];
    if (!canAct) return [_Hint(text: strings.inKindNoPermission)];

    if (stage == InKindStage.open) {
      if (!canClaim) return [_Hint(text: strings.inKindClaimsUsedUp)];
      return [claimButton(strings.inKindClaim)];
    }
    final lapsesAt = offer.claimLapsesAt;
    return [
      if (lapsesAt != null) ...[
        _Hint(text: strings.inKindCollectBy(lapsesAt)),
        SizedBox(height: 12.r),
      ],
      receive,
      SizedBox(height: 10.r),
      OutlinedButton.icon(
        key: const ValueKey('in-kind-release'),
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 13.r),
        ),
        onPressed: busy
            ? null
            : () => _step(
                context,
                strings.inKindReleaseConfirm,
                cubit.release,
                destructive: true,
              ),
        icon: const Icon(Icons.undo_rounded),
        label: Text(strings.inKindRelease),
      ),
    ];
  }
}

class _Photos extends StatelessWidget {
  const _Photos({required this.offer});

  final InKindOffer offer;

  @override
  Widget build(BuildContext context) {
    final height = 230.r;
    if (offer.photos.isEmpty) {
      return InKindThumbnail(offer: offer, size: height);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(18.r),
      child: SizedBox(
        height: height,
        child: PageView(
          children: [
            for (final photo in offer.photos)
              ColoredBox(
                color: AppColors.surfaceMuted,
                child: Image.network(
                  photo.url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Icon(
                    inKindCategoryIcon(offer.category),
                    color: AppColors.primary,
                    size: 60.r,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.offer, required this.stage});

  final InKindOffer offer;
  final InKindStage stage;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;
    final place = [
      EgyptLocations.city(offer.governorate, offer.area)?.label(isArabic),
      EgyptLocations.governorate(offer.governorate)?.label(isArabic),
    ].whereType<String>().join(isArabic ? '، ' : ', ');
    final claimer = offer.claimedOrgName;

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  offer.title,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SizedBox(width: 8.r),
              InKindStageBadge(stage: stage),
            ],
          ),
          if (offer.description.isNotEmpty) ...[
            SizedBox(height: 8.r),
            Text(
              offer.description,
              style: TextStyle(
                color: AppColors.text,
                fontSize: 13.sp,
                height: 1.55,
              ),
            ),
          ],
          SizedBox(height: 10.r),
          _Line(
            icon: inKindCategoryIcon(offer.category),
            text:
                '${strings.inKindCategory(offer.category)} · '
                '${strings.inKindCondition(offer.condition)}',
          ),
          if (offer.quantity.isNotEmpty)
            _Line(icon: Icons.straighten_rounded, text: offer.quantity),
          if (place.isNotEmpty) _Line(icon: Icons.place_outlined, text: place),
          _Line(
            icon: Icons.local_shipping_outlined,
            text: strings.inKindHandover(offer.handover),
          ),
          if (claimer != null &&
              (stage == InKindStage.claimed || stage == InKindStage.received))
            _Line(
              icon: Icons.apartment_rounded,
              text: stage == InKindStage.received
                  ? strings.inKindReceivedBy(claimer)
                  : strings.inKindClaimedBy(claimer),
            ),
          _Line(
            icon: Icons.schedule_rounded,
            text: strings.inKindPostedOn(offer.createdAt),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: 6.r),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17.r, color: AppColors.muted),
          SizedBox(width: 8.r),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: AppColors.text, fontSize: 12.5.sp),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.state, required this.dialer});

  final InKindOfferState state;
  final PhoneDialer dialer;

  Future<void> _call(BuildContext context, String phone) async {
    final strings = context.stringsNow;
    final ok = await dialer.dial(phone);
    if (!ok && context.mounted) {
      AppToast.error(context, message: strings.inKindCallFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final contact = state.contact;

    return Container(
      key: const ValueKey('in-kind-contact'),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: switch (state.contactStatus) {
        InKindContactStatus.loading => const Center(
          child: SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        InKindContactStatus.failed || InKindContactStatus.hidden => Text(
          strings.inKindError('contact_unavailable'),
          style: TextStyle(color: AppColors.muted, fontSize: 12.5.sp),
        ),
        InKindContactStatus.loaded => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.inKindContactTitle,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 13.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 6.r),
            _Line(
              icon: Icons.person_outline_rounded,
              text: contact?.donorName ?? '',
            ),
            Row(
              children: [
                Expanded(
                  child: _Line(
                    icon: Icons.phone_rounded,
                    text: contact?.phone ?? '',
                  ),
                ),
                if ((contact?.phone ?? '').isNotEmpty)
                  TextButton.icon(
                    key: const ValueKey('in-kind-call'),
                    onPressed: () => _call(context, contact!.phone),
                    icon: const Icon(Icons.call_rounded, size: 18),
                    label: Text(strings.inKindCall),
                  ),
              ],
            ),
            _Line(
              icon: Icons.home_outlined,
              text: contact?.addressDetails ?? '',
            ),
          ],
        ),
      },
    );
  }
}

/// For the donor: the charity holding the claim, or that received it
/// (INK-10).
class _ClaimerCard extends StatelessWidget {
  const _ClaimerCard({
    required this.state,
    required this.dialer,
    required this.now,
  });

  final InKindOfferState state;
  final PhoneDialer dialer;
  final DateTime now;

  Future<void> _call(BuildContext context, String phone) async {
    final strings = context.stringsNow;
    final ok = await dialer.dial(phone);
    if (!ok && context.mounted) {
      AppToast.error(context, message: strings.inKindCallFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final offer = state.offer;
    final claimer = state.claimer;
    final received = offer.status == InKindStatus.received;
    final lapsesAt = offer.claimLapsesAt;
    final logo = claimer?.logoUrl;

    return Container(
      key: const ValueKey('in-kind-claimer'),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: switch (state.claimerStatus) {
        InKindContactStatus.loading => const Center(
          child: SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        InKindContactStatus.failed || InKindContactStatus.hidden => Text(
          strings.inKindError('claimer_unavailable'),
          style: TextStyle(color: AppColors.muted, fontSize: 12.5.sp),
        ),
        InKindContactStatus.loaded => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              received
                  ? strings.inKindClaimerReceivedTitle
                  : strings.inKindClaimerTitle,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 13.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 10.r),
            Row(
              children: [
                CircleAvatar(
                  radius: 20.r,
                  backgroundColor: AppColors.surfaceMuted,
                  foregroundImage: logo == null ? null : NetworkImage(logo),
                  child: Icon(
                    Icons.apartment_rounded,
                    color: AppColors.primary,
                    size: 20.r,
                  ),
                ),
                SizedBox(width: 10.r),
                Expanded(
                  child: Text(
                    claimer?.orgName ?? offer.claimedOrgName ?? '',
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4.r),
            _Line(
              icon: Icons.person_outline_rounded,
              text: claimer?.contactName ?? '',
            ),
            Row(
              children: [
                Expanded(
                  child: _Line(
                    icon: Icons.phone_rounded,
                    text: claimer?.phone ?? '',
                  ),
                ),
                if ((claimer?.phone ?? '').isNotEmpty)
                  TextButton.icon(
                    key: const ValueKey('in-kind-call-charity'),
                    onPressed: () => _call(context, claimer!.phone),
                    icon: const Icon(Icons.call_rounded, size: 18),
                    label: Text(strings.inKindCall),
                  ),
              ],
            ),
            _Line(
              icon: Icons.place_outlined,
              text: claimer?.addressDetails ?? '',
            ),
            _Line(
              icon: Icons.alternate_email_rounded,
              text: claimer?.contactEmail ?? '',
            ),
            if (!received && lapsesAt != null && now.isBefore(lapsesAt))
              _Line(
                icon: Icons.timer_outlined,
                text: strings.inKindClaimerDeadline(lapsesAt),
              ),
            if (claimer != null) ...[
              SizedBox(height: 10.r),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const ValueKey('in-kind-charity-profile'),
                  onPressed: () => Navigator.of(
                    context,
                  ).push(InKindCharityView.route(claimer)),
                  icon: const Icon(Icons.apartment_rounded),
                  label: Text(strings.inKindCharityProfile),
                ),
              ),
            ],
          ],
        ),
      },
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Text(
        text,
        style: TextStyle(color: AppColors.text, fontSize: 12.5.sp, height: 1.5),
      ),
    );
  }
}
