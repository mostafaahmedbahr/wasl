import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/activity_log_strings.dart';
import 'package:wasl/core/lang/staff_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_filter_chips.dart';
import 'package:wasl/core/widgets/app_list_page.dart';
import 'package:wasl/features/activity_log/data/models/activity_entry.dart';
import 'package:wasl/features/activity_log/data/repos/activity_log_repository.dart';
import 'package:wasl/features/activity_log/presentation/view_model/cubit/activity_log_cubit.dart';
import 'package:wasl/features/activity_log/presentation/view_model/states/activity_log_state.dart';
import 'package:wasl/features/activity_log/presentation/widgets/activity_tile.dart';

/// Who did what in the charity (docs v1.9), for the charity account and
/// its ORG_ADMIN.
class ActivityLogView extends StatelessWidget {
  const ActivityLogView({this.repository, super.key});

  final ActivityLogRepository? repository;

  static Route<void> route({ActivityLogRepository? repository}) =>
      MaterialPageRoute<void>(
        builder: (_) => ActivityLogView(repository: repository),
      );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ActivityLogCubit(
        repository ?? sl<ActivityLogRepository>(),
        unknownActor: context.stringsNow.activityUnknownActor,
      )..load(),
      child: const _ActivityLogScreen(),
    );
  }
}

class _ActivityLogScreen extends StatelessWidget {
  const _ActivityLogScreen();

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return BlocBuilder<ActivityLogCubit, ActivityLogState>(
      builder: (context, state) {
        final cubit = context.read<ActivityLogCubit>();
        final visible = state.visible;
        return Scaffold(
          backgroundColor: AppColors.background,
          body: AppListPage(
            leading: const BackButton(color: Colors.white),
            title: strings.activityTitle,
            subtitle: strings.activitySubtitle,
            icon: Icons.history_rounded,
            status: state.status,
            errorMessage: strings.staffError(state.errorCode),
            onRefresh: cubit.load,
            emptyMessage: strings.activityEmpty,
            controls: [
              AppFilterChips<ActivityGroup>(
                options: ActivityGroup.values,
                selected: state.group,
                labelOf: strings.activityGroup,
                onSelected: cubit.filter,
              ),
              Text(
                strings.activityEditsNote,
                style: TextStyle(color: AppColors.muted, fontSize: 11.5.sp),
              ),
            ],
            itemCount: visible.length,
            itemBuilder: (context, index) =>
                ActivityTile(entry: visible[index]),
          ),
        );
      },
    );
  }
}
