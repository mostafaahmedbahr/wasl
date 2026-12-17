import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/info_section.dart';

/// One figure on the admin overview.
class AdminStat {
  const AdminStat({
    required this.label,
    required this.value,
    this.color = AppColors.primary,
    this.onTap,
  });

  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;
}

/// A titled card of figures, two per row.
class AdminStatSection extends StatelessWidget {
  const AdminStatSection({
    required this.title,
    required this.icon,
    required this.stats,
    super.key,
  });

  final String title;
  final IconData icon;
  final List<AdminStat> stats;

  @override
  Widget build(BuildContext context) {
    return InfoSection(
      title: title,
      icon: icon,
      children: [
        SizedBox(height: 10.r),
        LayoutBuilder(
          builder: (context, constraints) {
            final gap = 8.r;
            final width = (constraints.maxWidth - gap) / 2;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final stat in stats)
                  SizedBox(
                    width: width,
                    child: _StatTile(stat: stat),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.stat});

  final AdminStat stat;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14.r);
    return Material(
      color: stat.color.withValues(alpha: 0.08),
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: stat.onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.r, vertical: 10.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stat.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: stat.color,
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 2.r),
              Text(
                stat.label,
                maxLines: 3,
                style: TextStyle(color: AppColors.muted, fontSize: 11.5.sp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Wide call-to-action card (open reports) at the top of the overview.
class AdminHighlightCard extends StatelessWidget {
  const AdminHighlightCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.hint,
    required this.color,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String value;
  final String label;
  final String hint;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18.r);
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(14.r),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22.r,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(icon, color: color, size: 22.r),
              ),
              SizedBox(width: 12.r),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      hint,
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 11.5.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (onTap != null)
                Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
