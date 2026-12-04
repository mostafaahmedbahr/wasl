import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/theme/app_colors.dart';

/// One bar of a [ReportBarList].
class ReportBar {
  const ReportBar({
    required this.label,
    required this.value,
    this.note,
    this.color = AppColors.primary,
  });

  final String label;
  final int value;

  /// Extra text after the value (e.g. "2 urgent").
  final String? note;
  final Color color;
}

/// Horizontal bars, longest first, each with its label, count and share of
/// [total]. Values are written out, so the bars never carry meaning alone.
class ReportBarList extends StatelessWidget {
  const ReportBarList({required this.bars, required this.total, super.key});

  final List<ReportBar> bars;
  final int total;

  @override
  Widget build(BuildContext context) {
    final max = bars.fold<int>(0, (m, bar) => bar.value > m ? bar.value : m);

    return Column(
      children: [
        for (var i = 0; i < bars.length; i++) ...[
          if (i > 0) SizedBox(height: 12.r),
          _BarRow(bar: bars[i], max: max, total: total),
        ],
      ],
    );
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow({required this.bar, required this.max, required this.total});

  final ReportBar bar;
  final int max;
  final int total;

  @override
  Widget build(BuildContext context) {
    final share = total == 0 ? 0 : (bar.value * 100 / total).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                bar.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (bar.note != null) ...[
              Text(
                bar.note!,
                style: TextStyle(
                  color: AppColors.error,
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 8.r),
            ],
            Text(
              '${bar.value}',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(width: 6.r),
            SizedBox(
              width: 38.r,
              child: Text(
                '$share%',
                textAlign: TextAlign.end,
                style: TextStyle(color: AppColors.muted, fontSize: 11.sp),
              ),
            ),
          ],
        ),
        SizedBox(height: 5.r),
        LayoutBuilder(
          builder: (context, constraints) {
            final fraction = max == 0 ? 0.0 : bar.value / max;
            return Stack(
              children: [
                Container(
                  height: 8.r,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  height: 8.r,
                  width: constraints.maxWidth * fraction,
                  decoration: BoxDecoration(
                    color: bar.color,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Six monthly columns with the count written on top; the current month is
/// solid, earlier months lighter.
class ReportTrendChart extends StatelessWidget {
  const ReportTrendChart({
    required this.points,
    required this.monthLabel,
    super.key,
  });

  final List<(DateTime, int)> points;
  final String Function(DateTime) monthLabel;

  @override
  Widget build(BuildContext context) {
    final max = points.fold<int>(0, (m, p) => p.$2 > m ? p.$2 : m);
    final plotHeight = 110.r;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < points.length; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.r),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${points[i].$2}',
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4.r),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    height: max == 0
                        ? 3.r
                        : (plotHeight * points[i].$2 / max).clamp(
                            3.r,
                            plotHeight,
                          ),
                    decoration: BoxDecoration(
                      color: i == points.length - 1
                          ? AppColors.primary
                          : AppColors.primary.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(4.r),
                      ),
                    ),
                  ),
                  Container(height: 1, color: AppColors.border),
                  SizedBox(height: 5.r),
                  Text(
                    monthLabel(points[i].$1),
                    maxLines: 1,
                    style: TextStyle(
                      color: i == points.length - 1
                          ? AppColors.text
                          : AppColors.muted,
                      fontSize: 10.sp,
                      fontWeight: i == points.length - 1
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A share (0–1) of families with a thin meter, e.g. "families in debt".
class ReportShareRow extends StatelessWidget {
  const ReportShareRow({
    required this.label,
    required this.share,
    required this.icon,
    super.key,
  });

  final String label;
  final double share;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final percent = (share * 100).round();
    return Row(
      children: [
        Icon(icon, size: 18.r, color: AppColors.primary),
        SizedBox(width: 10.r),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(color: AppColors.text, fontSize: 12.sp),
                    ),
                  ),
                  Text(
                    '$percent%',
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 5.r),
              ClipRRect(
                borderRadius: BorderRadius.circular(4.r),
                child: LinearProgressIndicator(
                  value: share,
                  minHeight: 6.r,
                  color: AppColors.warning,
                  backgroundColor: AppColors.surfaceMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
