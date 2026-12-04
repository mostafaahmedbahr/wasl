import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/bottom_nav/data/models/bottom_nav_item.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../bottom_nav_strings.dart';

/// Premium floating bottom navigation bar for the WASL shell.
///
/// The bar floats above the content as a rounded, elevated surface with a
/// brand gradient active pill and muted inactive labels. It renders one
/// destination per [items] entry and reports the tapped index back through
/// [onDestinationSelected]. Selection state lives in the shell so the body and
/// the bar always agree on the visible screen.
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    required this.items,
    required this.selectedIndex,
    required this.onDestinationSelected,
    super.key,
  });

  final List<BottomNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Container(
        margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
        padding: EdgeInsets.symmetric(horizontal: 4.r, vertical: 10.r),
        decoration: BoxDecoration(
          color: colorScheme.surface.withValues(alpha: isDark ? 0.94 : 0.9),
          borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
          border: Border(
            top: BorderSide(
              color: colorScheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.16),
              blurRadius: 28.r,
              offset: Offset(0, 14.r),
            ),
          ],
        ),
        child: Row(
          children: [
            for (var index = 0; index < items.length; index++)
              Expanded(
                child: _NavTab(
                  label: _labelOf(strings, items[index]),
                  icon: items[index].icon,
                  selected: index == selectedIndex,
                  onTap: () => onDestinationSelected(index),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _labelOf(AppStrings strings, BottomNavItem item) => switch (item) {
    BottomNavItem.home => strings.bottomNavHome,
    BottomNavItem.cases => strings.bottomNavCases,
    BottomNavItem.donations => strings.bottomNavDonations,
    BottomNavItem.more => strings.bottomNavMore,
    BottomNavItem.dashboard => strings.bottomNavDashboard,
    BottomNavItem.addNewCase => strings.bottomNavAddNewCase,
    BottomNavItem.reports => strings.bottomNavReports,
    BottomNavItem.adminCharities => strings.bottomNavAdminCharities,
    BottomNavItem.adminCases => strings.bottomNavAdminCases,
    BottomNavItem.adminUsers => strings.bottomNavAdminUsers,
  };
}

/// Single destination inside the floating [BottomNavBar].
class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Semantics(
        selected: selected,
        container: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: selected
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.primary, AppColors.secondary],
                      )
                    : null,
              ),
              child: Icon(
                icon,
                size: 22,
                color: selected
                    ? colorScheme.onPrimary
                    : colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 6.r),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                fontSize: 12.sp,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
