import 'package:flutter/material.dart';

import '../../../../core/theme/wasl_colors.dart';

/// Reusable onboarding page: image card, step label, title and body.
class OnboardingSlide extends StatelessWidget {
  const OnboardingSlide({
    required this.imagePath,
    required this.icon,
    required this.title,
    required this.body,
    required this.step,
    required this.total,
    super.key,
  });

  final String imagePath;
  final IconData icon;
  final String title;
  final String body;
  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scale = (MediaQuery.sizeOf(context).shortestSide / 390).clamp(
      0.82,
      1.12,
    );

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 26 * scale, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ImageCard(imagePath: imagePath, icon: icon, scale: scale),
          SizedBox(height: 28 * scale),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 22, height: 1, color: WaslColors.accent),
              SizedBox(width: 10),
              Text(
                '${_twoDigits(step)} / ${_twoDigits(total)}',
                style: TextStyle(
                  color: WaslColors.accent.withValues(alpha: 0.9),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          SizedBox(height: 10 * scale),
          Text(
            title,
            textAlign: TextAlign.start,
            style: TextStyle(
              color: const Color(0xFFFFF7E4),
              fontSize: 26 * scale,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          SizedBox(height: 12 * scale),
          Text(
            body,
            textAlign: TextAlign.start,
            style: TextStyle(
              color: const Color(0xFFD7E3D6).withValues(alpha: 0.78),
              fontSize: 14.5 * scale,
              height: 1.65,
            ),
          ),
          SizedBox(height: 12 * scale),
        ],
      ),
    );
  }

  String _twoDigits(int value) => value.toString().padLeft(2, '0');
}

class _ImageCard extends StatelessWidget {
  const _ImageCard({
    required this.imagePath,
    required this.icon,
    required this.scale,
  });

  final String imagePath;
  final IconData icon;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(30);

    return AspectRatio(
      aspectRatio: 1.18,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: WaslColors.accent.withValues(alpha: 0.45),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: WaslColors.accent.withValues(alpha: 0.16),
              blurRadius: 36 * scale,
              offset: Offset(0, 14 * scale),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(imagePath, fit: BoxFit.cover),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x00000000),
                      Color(0x00000000),
                      Color(0x99050D08),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.bottomStart,
                child: Padding(
                  padding: EdgeInsets.all(16 * scale),
                  child: _IconBadge(icon: icon, scale: scale),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, required this.scale});

  final IconData icon;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52 * scale,
      height: 52 * scale,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xCC0B2418),
        border: Border.all(color: WaslColors.accent.withValues(alpha: 0.75)),
        boxShadow: [
          BoxShadow(
            color: WaslColors.accent.withValues(alpha: 0.3),
            blurRadius: 18,
          ),
        ],
      ),
      child: Icon(icon, size: 25 * scale, color: WaslColors.accent),
    );
  }
}
