import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/utils/list_load_status.dart';

/// Layout shared by the list screens (admin lists, a charity's cases): a
/// branded header, optional controls (search, filters), then a refreshable
/// list with loading, error and empty states. When [onLoadMore] is set it is
/// called as the list nears its end, and [isLoadingMore] shows a spinner
/// after the last item. [headerFooter] sits inside the header under the
/// title (for example summary figures). [leading] goes before the header
/// icon (for example a back button on a pushed screen).
class AppListPage extends StatelessWidget {
  const AppListPage({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.status,
    required this.onRefresh,
    required this.itemCount,
    required this.itemBuilder,
    required this.emptyMessage,
    this.errorMessage = '',
    this.onLoadMore,
    this.isLoadingMore = false,
    this.controls = const <Widget>[],
    this.headerFooter,
    this.leading,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final ListLoadStatus status;
  final String errorMessage;
  final VoidCallback? onLoadMore;
  final bool isLoadingMore;
  final Future<void> Function() onRefresh;
  final List<Widget> controls;
  final Widget? headerFooter;
  final Widget? leading;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Column(
        children: [
          _ListHeader(
            title: title,
            subtitle: subtitle,
            icon: icon,
            onRefresh: status == ListLoadStatus.loading ? null : onRefresh,
            footer: headerFooter,
            leading: leading,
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
      case ListLoadStatus.loading:
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        );
      case ListLoadStatus.failure:
        return _Message(
          icon: Icons.cloud_off_rounded,
          message: errorMessage,
          action: FilledButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(strings.retry),
          ),
        );
      case ListLoadStatus.loaded:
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
              : NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    final metrics = notification.metrics;
                    if (onLoadMore != null &&
                        !isLoadingMore &&
                        metrics.axis == Axis.vertical &&
                        metrics.extentAfter < 300) {
                      onLoadMore!();
                    }
                    return false;
                  },
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(14.r, 12.r, 14.r, 24.r),
                    itemCount: itemCount + (isLoadingMore ? 1 : 0),
                    separatorBuilder: (_, _) => SizedBox(height: 10.r),
                    itemBuilder: (context, index) => index < itemCount
                        ? itemBuilder(context, index)
                        : Padding(
                            padding: EdgeInsets.all(8.r),
                            child: const Center(
                              child: SizedBox.square(
                                dimension: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
        );
    }
  }
}

class _ListHeader extends StatelessWidget {
  const _ListHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onRefresh,
    this.footer,
    this.leading,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onRefresh;
  final Widget? footer;
  final Widget? leading;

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ?leading,
                Container(
                  width: 42.r,
                  height: 42.r,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(13.r),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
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
                  tooltip: context.strings.refresh,
                  color: AppColors.onSplash,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            if (footer != null) ...[SizedBox(height: 14.r), footer!],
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
