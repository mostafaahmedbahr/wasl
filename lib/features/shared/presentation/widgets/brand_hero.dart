import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';

/// Signature green/gold hero used by donor home and org dashboard.
class BrandHero extends StatelessWidget {
  const BrandHero({
    required this.greeting,
    required this.subtitle,
    required this.badge,
    this.child,
    super.key,
  });

  final String greeting;
  final String subtitle;
  final String badge;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [Color(0xFF1E5F27), WaslColors.primary, Color(0xFF5F8F3C)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: WaslColors.accent.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Color(0xFFFFF4D6),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  greeting,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xD9FFF7E4),
                    fontSize: 13,
                    height: 1.55,
                  ),
                ),
                if (child != null) ...[const SizedBox(height: 18), child!],
              ],
            ),
          ),
          Positioned.directional(
            textDirection: Directionality.of(context),
            top: -70,
            end: -40,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.09), width: 22),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
