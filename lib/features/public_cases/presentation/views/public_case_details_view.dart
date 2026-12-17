import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/public_cases_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/features/abuse_reports/data/repos/abuse_reports_repository.dart';
import 'package:wasl/features/abuse_reports/presentation/views/abuse_report_sheet.dart';
import 'package:wasl/core/lang/abuse_reports_strings.dart';
import 'package:wasl/features/donate/data/repos/donate_repository.dart';
import 'package:wasl/features/donate/presentation/views/donate_view.dart';
import 'package:wasl/core/cases/data/models/public_case_item.dart';
import 'package:wasl/core/cases/data/services/live_public_cases.dart';
import 'package:wasl/features/public_cases/data/repos/public_cases_repository.dart';
import 'package:wasl/features/public_cases/presentation/view_model/cubit/public_case_details_cubit.dart';
import 'package:wasl/features/public_cases/presentation/view_model/states/public_case_details_state.dart';
import 'package:wasl/core/cases/presentation/widgets/funding_progress.dart';

/// A published case for the donor: story, charity, how to pay and «Donate».
class PublicCaseDetailsView extends StatelessWidget {
  const PublicCaseDetailsView({
    required this.caseId,
    required this.user,
    this.initial,
    this.repository,
    this.donateRepository,
    this.live,
    this.reportsRepository,
    super.key,
  });

  final String caseId;
  final AppUser user;
  final PublicCaseItem? initial;
  final PublicCasesRepository? repository;
  final DonateRepository? donateRepository;

  /// Live updates; the app uses `sl`. Tests that inject [repository] get a
  /// one-off read unless they pass this too.
  final LivePublicCases? live;

  /// Optional injection for tests; the app resolves from `sl`.
  final AbuseReportsRepository? reportsRepository;

  static Route<void> route({
    required String caseId,
    required AppUser user,
    PublicCaseItem? initial,
    PublicCasesRepository? repository,
    DonateRepository? donateRepository,
    LivePublicCases? live,
  }) => MaterialPageRoute<void>(
    builder: (_) => PublicCaseDetailsView(
      caseId: caseId,
      user: user,
      initial: initial,
      repository: repository,
      donateRepository: donateRepository,
      live: live,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PublicCaseDetailsCubit(
        repository ?? sl<PublicCasesRepository>(),
        caseId,
        initial: initial,
        live: live ?? (repository == null ? sl<LivePublicCases>() : null),
      )..load(),
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            title: Text(context.strings.publicCaseDetailsTitle),
          ),
          body: BlocBuilder<PublicCaseDetailsCubit, PublicCaseDetailsState>(
            builder: (context, state) {
              final item = state.item;
              if (item == null) {
                return Center(
                  child: state.isLoading
                      ? const CircularProgressIndicator(
                          color: AppColors.primary,
                        )
                      : Text(context.strings.donateError(state.errorCode)),
                );
              }
              return _Body(
                item: item,
                user: user,
                donateRepository: donateRepository,
                reportsRepository: reportsRepository,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.item,
    required this.user,
    required this.donateRepository,
    required this.reportsRepository,
  });

  final PublicCaseItem item;
  final AppUser user;
  final DonateRepository? donateRepository;
  final AbuseReportsRepository? reportsRepository;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final publicCase = item.publicCase;
    final place = strings.location(publicCase.governorate, publicCase.area);
    final cubit = context.read<PublicCaseDetailsCubit>();

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: cubit.load,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16.r, 4.r, 16.r, 32.r),
        children: [
          Text(
            publicCase.title,
            style: TextStyle(
              color: AppColors.text,
              fontSize: 20.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 6.r),
          Text(
            [
              publicCase.category.label(strings.isArabic),
              if (place.isNotEmpty) place,
            ].join(' · '),
            style: TextStyle(color: AppColors.muted, fontSize: 12.5.sp),
          ),
          SizedBox(height: 14.r),
          _Section(child: FundingProgress(item: item)),
          _Section(
            title: strings.publicCaseStory,
            child: Text(
              publicCase.story,
              style: TextStyle(
                color: AppColors.text,
                fontSize: 13.5.sp,
                height: 1.6,
              ),
            ),
          ),
          if (publicCase.orgName.isNotEmpty)
            _Section(
              title: strings.publicCaseCharity,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18.r,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    foregroundImage: publicCase.orgLogoUrl == null
                        ? null
                        : NetworkImage(publicCase.orgLogoUrl!),
                    child: Icon(
                      Icons.apartment_rounded,
                      color: AppColors.primary,
                      size: 18.r,
                    ),
                  ),
                  SizedBox(width: 10.r),
                  Expanded(
                    child: Text(
                      publicCase.orgName,
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          _Section(
            title: strings.publicCaseHowToPay,
            child: _Payment(payment: publicCase.payment),
          ),
          SizedBox(height: 8.r),
          if (publicCase.isCompleted)
            _Notice(text: strings.publicCaseCompleted, color: AppColors.primary)
          else if (publicCase.isClosed)
            _Notice(text: strings.publicCaseClosed)
          else if (!publicCase.isPublished)
            _Notice(text: strings.publicCasePaused)
          else if (item.isFunded)
            _Notice(text: strings.publicCasesFunded)
          else
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14.r),
              ),
              onPressed: () async {
                await Navigator.of(context).push(
                  DonateView.route(
                    publicCase: publicCase,
                    user: user,
                    repository: donateRepository,
                  ),
                );
                if (context.mounted) cubit.load();
              },
              icon: const Icon(Icons.volunteer_activism_rounded),
              label: Text(strings.publicCaseDonate),
            ),
          // REP-1: donors only; the rules refuse anyone else.
          if (user.isDonor) ...[
            SizedBox(height: 12.r),
            Center(
              child: TextButton.icon(
                key: const ValueKey('public-case-report'),
                style: TextButton.styleFrom(foregroundColor: AppColors.muted),
                onPressed: () => showAbuseReportSheet(
                  context,
                  caseId: publicCase.id,
                  orgId: publicCase.ownerOrgId,
                  reporterName: user.displayName,
                  repository: reportsRepository,
                ),
                icon: const Icon(Icons.flag_outlined),
                label: Text(strings.reportOpenButton),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Payment extends StatelessWidget {
  const _Payment({required this.payment});

  final PublicCasePayment payment;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final label = TextStyle(color: AppColors.muted, fontSize: 12.sp);
    final value = TextStyle(
      color: AppColors.text,
      fontSize: 13.5.sp,
      fontWeight: FontWeight.w700,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (payment.bankName.isNotEmpty) ...[
          Text(strings.publicCaseBank, style: label),
          Text(payment.bankName, style: value),
          SizedBox(height: 8.r),
        ],
        if (payment.bankAccountNumber.isNotEmpty) ...[
          Text(strings.publicCaseAccount, style: label),
          Row(
            children: [
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: SelectableText(
                    payment.bankAccountNumber,
                    style: value,
                    textAlign: strings.isArabic
                        ? TextAlign.right
                        : TextAlign.left,
                  ),
                ),
              ),
              IconButton(
                tooltip: strings.publicCaseAccountCopied,
                icon: const Icon(Icons.copy_rounded),
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: payment.bankAccountNumber),
                  );
                  if (context.mounted) {
                    AppToast.show(
                      context,
                      message: context.stringsNow.publicCaseAccountCopied,
                    );
                  }
                },
              ),
            ],
          ),
        ],
        if (payment.note.isNotEmpty) ...[
          SizedBox(height: 4.r),
          Text(
            payment.note,
            style: value.copyWith(fontWeight: FontWeight.w500),
          ),
        ],
        SizedBox(height: 10.r),
        Text(strings.publicCaseSteps, style: label.copyWith(height: 1.6)),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.child, this.title});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.r),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 8.r),
          ],
          child,
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, this.color = AppColors.warning});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.text,
          fontSize: 13.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
