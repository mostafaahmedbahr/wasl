import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/auth/data/registration_catalog.dart';
import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/admin_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/date_formatters.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/features/admin/data/repos/admin_repository.dart';
import 'package:wasl/features/admin/presentation/view_model/cubit/admin_cases_cubit.dart';
import 'package:wasl/features/admin/presentation/view_model/states/admin_list_state.dart';
import 'package:wasl/features/admin/presentation/widgets/admin_page_scaffold.dart';
import 'package:wasl/features/admin/presentation/widgets/admin_parts.dart';

/// App admin: the latest cases of every charity.
class AdminCasesView extends StatelessWidget {
  const AdminCasesView({this.repository, super.key});

  /// Optional injection for tests; the app provides the Firestore adapter.
  final AdminRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AdminCasesCubit(repository ?? sl<AdminRepository>())..load(),
      child: const _AdminCasesScreen(),
    );
  }
}

class _AdminCasesScreen extends StatefulWidget {
  const _AdminCasesScreen();

  @override
  State<_AdminCasesScreen> createState() => _AdminCasesScreenState();
}

/// Stateful only to own the search controller.
class _AdminCasesScreenState extends State<_AdminCasesScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(AdminCaseRow row, String query) {
    if (query.isEmpty) return true;
    final item = row.householdCase;
    return [
      item.caseCode,
      item.headFullName,
      row.charityName ?? '',
    ].any((text) => text.toLowerCase().contains(query));
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocBuilder<AdminCasesCubit, AdminListState<AdminCaseRow>>(
      builder: (context, state) {
        final query = _search.text.trim().toLowerCase();
        final visible = state.items
            .where((row) => _matches(row, query))
            .toList(growable: false);

        return AdminPageScaffold(
          title: strings.adminCasesTitle,
          subtitle: strings.adminCasesSubtitle,
          icon: Icons.folder_shared_rounded,
          status: state.status,
          errorCode: state.errorCode,
          onRefresh: context.read<AdminCasesCubit>().load,
          emptyMessage: state.items.isEmpty
              ? strings.adminNoCases
              : strings.adminNoResults,
          controls: [
            AppTextField(
              tone: AppInputTone.light,
              controller: _search,
              label: strings.adminCasesSearchHint,
              prefixIcon: Icons.search_rounded,
              onChanged: (_) => setState(() {}),
            ),
          ],
          itemCount: visible.length,
          itemBuilder: (context, index) => _CaseTile(row: visible[index]),
        );
      },
    );
  }
}

class _CaseTile extends StatelessWidget {
  const _CaseTile({required this.row});

  final AdminCaseRow row;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final item = row.householdCase;
    final place = [
      RegistrationCatalog.governorateLabel(
        item.address.governorate,
        strings.isArabic,
      ),
      RegistrationCatalog.areaLabel(
        item.address.governorate,
        item.address.area,
        strings.isArabic,
      ),
    ].where((part) => part.isNotEmpty).join(' · ');
    final statusColor = switch (item.status) {
      CaseStatus.rejected || CaseStatus.archived => AdminColors.rejected,
      CaseStatus.newCase ||
      CaseStatus.underReview ||
      CaseStatus.needsCompletion => AdminColors.pending,
      _ => AdminColors.approved,
    };

    return AdminCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.caseCode,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
                SizedBox(height: 2.r),
                Text(
                  item.headFullName,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4.r),
                Row(
                  children: [
                    Icon(
                      Icons.apartment_rounded,
                      size: 14.r,
                      color: AppColors.muted,
                    ),
                    SizedBox(width: 4.r),
                    Expanded(
                      child: Text(
                        row.charityName ?? strings.adminUnknownCharity,
                        style: adminMetaStyle(),
                      ),
                    ),
                  ],
                ),
                if (place.isNotEmpty) Text(place, style: adminMetaStyle()),
              ],
            ),
          ),
          SizedBox(width: 8.r),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AdminBadge(
                label: item.status.label(strings.isArabic),
                color: statusColor,
              ),
              SizedBox(height: 6.r),
              Text(formatDisplayDate(item.createdAt), style: adminMetaStyle()),
            ],
          ),
        ],
      ),
    );
  }
}
