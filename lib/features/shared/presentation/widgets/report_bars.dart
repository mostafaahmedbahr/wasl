import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';
import '../models/report_datum.dart';

class ReportBars extends StatelessWidget {
  const ReportBars({required this.data, super.key});

  final List<ReportDatum> data;

  @override
  Widget build(BuildContext context) {
    final max = data.fold<double>(1, (value, item) => item.value > value ? item.value : value);
    return SizedBox(
      height: 190,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data
            .map(
              (item) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        item.value.toStringAsFixed(0),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: WaslColors.text,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        height: 30 + 100 * (item.value / max),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [WaslColors.primary, WaslColors.secondary],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11, color: WaslColors.muted),
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
