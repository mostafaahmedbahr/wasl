import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/catalog/egypt_locations.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/public_cases_strings.dart';
import 'package:wasl/core/widgets/app_filter_chips.dart';
import 'package:wasl/core/widgets/app_list_page.dart';
import 'package:wasl/features/donate/data/repos/donate_repository.dart';
import 'package:wasl/features/public_cases/data/repos/public_cases_repository.dart';
import 'package:wasl/core/cases/data/services/live_public_cases.dart';
import 'package:wasl/features/public_cases/presentation/view_model/cubit/public_cases_cubit.dart';
import 'package:wasl/features/public_cases/presentation/view_model/states/public_cases_state.dart';
import 'package:wasl/features/public_cases/presentation/views/public_case_details_view.dart';
import 'package:wasl/features/public_cases/presentation/widgets/public_case_card.dart';

/// The donor's «Cases» tab: published cases with progress, filtered by need
/// type and governorate (DONOR-1, DONOR-6).
class PublicCasesView extends StatelessWidget {
  const PublicCasesView({
    required this.user,
    this.repository,
    this.donateRepository,
    super.key,
  });

  final AppUser user;

  /// Optional injections for tests; the app resolves from `sl`.
  final PublicCasesRepository? repository;
  final DonateRepository? donateRepository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PublicCasesCubit(
        repository ?? sl<PublicCasesRepository>(),
        live: repository == null ? sl<LivePublicCases>() : null,
      )..load(),
      child: _PublicCasesScreen(
        user: user,
        repository: repository,
        donateRepository: donateRepository,
      ),
    );
  }
}

class _PublicCasesScreen extends StatelessWidget {
  const _PublicCasesScreen({
    required this.user,
    required this.repository,
    required this.donateRepository,
  });

  final AppUser user;
  final PublicCasesRepository? repository;
  final DonateRepository? donateRepository;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return BlocBuilder<PublicCasesCubit, PublicCasesState>(
      builder: (context, state) {
        final cubit = context.read<PublicCasesCubit>();
        final visible = state.visible;
        final governorates = state.governorates;
        final categories = state.categories;

        return AppListPage(
          title: strings.publicCasesTitle,
          subtitle: strings.publicCasesSubtitle(state.items.length),
          icon: Icons.volunteer_activism_rounded,
          status: state.status,
          errorMessage: strings.donateError(state.errorCode),
          onRefresh: cubit.refresh,
          onLoadMore: state.hasMore ? cubit.loadMore : null,
          isLoadingMore: state.isLoadingMore,
          emptyMessage: state.items.isEmpty
              ? strings.publicCasesEmpty
              : strings.publicCasesNoResults,
          controls: [
            if (categories.length > 1)
              AppFilterChips<NeedType?>(
                options: [null, ...categories],
                selected: state.category,
                labelOf: (type) => type == null
                    ? strings.publicCasesAllTypes
                    : type.label(strings.isArabic),
                onSelected: cubit.filterCategory,
              ),
            if (governorates.length > 1)
              AppFilterChips<String?>(
                options: [null, ...governorates],
                selected: state.governorate,
                labelOf: (id) => id == null
                    ? strings.publicCasesAllGovernorates
                    : EgyptLocations.governorate(id)?.label(strings.isArabic) ??
                          id,
                onSelected: cubit.filterGovernorate,
              ),
          ],
          itemCount: visible.length,
          itemBuilder: (context, index) {
            final item = visible[index];
            return PublicCaseCard(
              key: ValueKey('public-case-${item.id}'),
              item: item,
              onTap: () async {
                await Navigator.of(context).push(
                  PublicCaseDetailsView.route(
                    caseId: item.id,
                    initial: item,
                    user: user,
                    repository: repository,
                    donateRepository: donateRepository,
                  ),
                );
                // A donation does not move the bar until it is confirmed,
                // but the case may have been paused or funded meanwhile.
                if (context.mounted) cubit.refresh();
              },
            );
          },
        );
      },
    );
  }
}
