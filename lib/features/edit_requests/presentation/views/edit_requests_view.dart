import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/edit_requests/data/models/edit_request.dart';
import 'package:wasl/core/edit_requests/data/repos/edit_requests_repository.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/edit_requests_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/list_load_status.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/features/case_details/presentation/views/case_details_view.dart';
import 'package:wasl/features/edit_requests/presentation/view_model/cubit/edit_requests_cubit.dart';
import 'package:wasl/features/edit_requests/presentation/view_model/states/edit_requests_state.dart';
import 'package:wasl/features/edit_requests/presentation/views/edit_request_form_view.dart';
import 'package:wasl/features/edit_requests/presentation/widgets/edit_request_card.dart';
import 'package:wasl/features/edit_requests/presentation/widgets/edit_request_decision_sheet.dart';

/// A charity's incoming and sent edit requests, or the app admin's queue of
/// requests the owner left unanswered past 72 hours (OWN-4/5).
class EditRequestsView extends StatelessWidget {
  const EditRequestsView({
    this.mode = EditRequestsMode.charity,
    this.repository,
    this.clock,
    super.key,
  });

  final EditRequestsMode mode;
  final EditRequestsRepository? repository;
  final DateTime Function()? clock;

  static Route<void> route({
    EditRequestsMode mode = EditRequestsMode.charity,
  }) => MaterialPageRoute<void>(builder: (_) => EditRequestsView(mode: mode));

  @override
  Widget build(BuildContext context) {
    final repo = repository ?? sl<EditRequestsRepository>();
    return BlocProvider(
      create: (_) => EditRequestsCubit(repo, mode: mode)..load(),
      child: _Screen(repository: repo, clock: clock ?? DateTime.now),
    );
  }
}

class _Screen extends StatelessWidget {
  const _Screen({required this.repository, required this.clock});

  final EditRequestsRepository repository;
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final cubit = context.read<EditRequestsCubit>();

    if (cubit.mode == EditRequestsMode.admin) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: Text(strings.editRequestsAdminTitle)),
        body: _RequestList(
          role: EditRequestCardRole.admin,
          select: (state) => state.overdue,
          emptyMessage: strings.editRequestsOverdueEmpty,
          header: strings.editRequestsAdminSubtitle,
          repository: repository,
          clock: clock,
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(strings.editRequestsTitle),
          bottom: TabBar(
            tabs: [
              BlocSelector<EditRequestsCubit, EditRequestsState, int>(
                selector: (state) => state.pendingIncoming,
                builder: (context, pending) => Tab(
                  text: pending > 0
                      ? '${strings.editRequestsIncoming} ($pending)'
                      : strings.editRequestsIncoming,
                ),
              ),
              Tab(text: strings.editRequestsSent),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _RequestList(
              role: EditRequestCardRole.owner,
              select: (state) => state.incoming,
              emptyMessage: strings.editRequestsIncomingEmpty,
              repository: repository,
              clock: clock,
            ),
            _RequestList(
              role: EditRequestCardRole.requester,
              select: (state) => state.sent,
              emptyMessage: strings.editRequestsSentEmpty,
              repository: repository,
              clock: clock,
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestList extends StatelessWidget {
  const _RequestList({
    required this.role,
    required this.select,
    required this.emptyMessage,
    required this.repository,
    required this.clock,
    this.header,
  });

  final EditRequestCardRole role;
  final List<EditRequest> Function(EditRequestsState) select;
  final String emptyMessage;
  final String? header;
  final EditRequestsRepository repository;
  final DateTime Function() clock;

  Future<void> _decide(
    BuildContext context,
    EditRequest request,
    EditRequestStatus status,
  ) async {
    final strings = context.stringsNow;
    final cubit = context.read<EditRequestsCubit>();
    final note = await askEditDecisionNote(context, status);
    if (note == null || !context.mounted) return;
    final error = await cubit.decide(request, status, note: note);
    if (!context.mounted) return;
    if (error == null) {
      AppToast.show(context, message: strings.editRequestDecided);
    } else {
      AppToast.error(context, message: strings.editRequestError(error));
    }
  }

  Future<void> _resubmit(BuildContext context, EditRequest parent) async {
    final cubit = context.read<EditRequestsCubit>();
    final sent = await Navigator.of(context).push(
      EditRequestFormView.route(
        EditRequestDraft.resubmit(
          parent,
          note: parent.note,
          reason: parent.reason,
        ),
        parent: parent,
        repository: repository,
      ),
    );
    if (sent == true) await cubit.resubmitted();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return BlocBuilder<EditRequestsCubit, EditRequestsState>(
      builder: (context, state) {
        final cubit = context.read<EditRequestsCubit>();
        final items = select(state);

        if (state.status == ListLoadStatus.loading && items.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final now = clock();
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: cubit.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(14.r),
            children: [
              if (header != null) ...[
                Text(
                  header!,
                  style: TextStyle(color: AppColors.muted, fontSize: 12.5.sp),
                ),
                SizedBox(height: 12.r),
              ],
              if (state.status == ListLoadStatus.failure && items.isEmpty)
                _Message(
                  icon: Icons.cloud_off_rounded,
                  text: strings.editRequestError(state.errorCode),
                  action: FilledButton.icon(
                    onPressed: cubit.load,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(strings.retry),
                  ),
                )
              else if (items.isEmpty)
                _Message(icon: Icons.inbox_rounded, text: emptyMessage)
              else
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) SizedBox(height: 10.r),
                  EditRequestCard(
                    request: items[i],
                    role: role,
                    now: now,
                    busy: state.busyIds.contains(items[i].id),
                    onApprove: () =>
                        _decide(context, items[i], EditRequestStatus.approved),
                    onReject: () =>
                        _decide(context, items[i], EditRequestStatus.rejected),
                    onClarify: () => _decide(
                      context,
                      items[i],
                      EditRequestStatus.clarification,
                    ),
                    onOpenCase: role == EditRequestCardRole.owner
                        ? () => Navigator.of(context).push(
                            CaseDetailsView.route(
                              caseId: items[i].householdId,
                              canManage: true,
                            ),
                          )
                        : null,
                    onResubmit: role == EditRequestCardRole.requester
                        ? () => _resubmit(context, items[i])
                        : null,
                  ),
                ],
            ],
          ),
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 48.r, horizontal: 16.r),
      child: Column(
        children: [
          Icon(icon, size: 44.r, color: AppColors.muted),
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
          if (action != null) ...[SizedBox(height: 14.r), action!],
        ],
      ),
    );
  }
}
