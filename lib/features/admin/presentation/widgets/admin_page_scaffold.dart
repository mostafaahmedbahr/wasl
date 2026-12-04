import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/admin_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/admin/presentation/view_model/states/admin_list_state.dart';

/// Layout shared by the admin screens: a branded header, optional controls
/// (search, filters), then a refreshable list with loading, error and empty
/// states.
class AdminPageScaffold extends StatelessWidget {
  const AdminPageScaffold({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.status,
    required this.onRefresh,
    required this.itemCount,
    required this.itemBuilder,
    required this.emptyMessage,
    this.errorCode,
    this.controls = const <Widget>[],
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final AdminLoadStatus status;
  final String? errorCode;
  final Future<void> Function() onRefresh;
  final List<Widget> controls;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Column(
        children: [
          _AdminHeader(
            title: title,
            subtitle: subtitle,
            icon: icon,
            onRefresh: status == AdminLoadStatus.loading ? null : onRefresh,
          ),
          if (controls.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(14.r, 12.r, 14.r, 2.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < controls.length; i++) ...[
                    if (i > 0) SizedBox(height: 10.r),
                    controls[i],
                  ],
                ],
              ),
            ),
          Expanded(child: _body(context)),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    final strings = context.strings;
    switch (status) {
      case AdminLoadStatus.loading:
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        );
      case AdminLoadStatus.failure:
        return _Message(
          icon: Icons.cloud_off_rounded,
          message: strings.adminError(errorCode),
          action: FilledButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(strings.adminRetry),
          ),
        );
      case AdminLoadStatus.loaded:
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: onRefresh,
          child: itemCount == 0
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: 60.r),
                    _Message(icon: Icons.inbox_rounded, message: emptyMessage),
                  ],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(14.r, 12.r, 14.r, 24.r),
                  itemCount: itemCount,
                  separatorBuilder: (_, _) => SizedBox(height: 10.r),
                  itemBuilder: itemBuilder,
                ),
        );
    }
  }
}

class _AdminHeader extends StatelessWidget {
  const _AdminHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onRefresh,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.r, 12.r, 12.r, 18.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF0C2A1D), AppColors.primary],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28.r)),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            Container(
              width: 42.r,
              height: 42.r,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(13.r),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              child: Icon(icon, color: AppColors.accent, size: 22.r),
            ),
            SizedBox(width: 10.r),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: AppColors.onSplash,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 2.r),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: AppColors.onSplashMuted,
                      fontSize: 11.5.sp,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onRefresh,
              tooltip: context.strings.adminRefresh,
              color: AppColors.onSplash,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.message, this.action});

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44.r, color: AppColors.muted),
            SizedBox(height: 10.r),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 13.sp),
            ),
            if (action != null) ...[SizedBox(height: 14.r), action!],
          ],
        ),
      ),
    );
  }
}
