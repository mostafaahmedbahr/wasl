import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Initials of the first two words of [name] ("محمود سعيد" → "م س").
String caseInitials(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  return words.take(2).map((word) => word.characters.first).join(' ');
}

/// Round initials badge for the head of a household, tinted with [color].
class CaseAvatar extends StatelessWidget {
  const CaseAvatar({
    required this.name,
    required this.color,
    this.size = 46,
    this.onDark = false,
    super.key,
  });

  final String name;
  final Color color;
  final double size;

  /// Light glass look for use on the green header.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final initials = caseInitials(name);
    return Container(
      width: size.r,
      height: size.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: onDark
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: 0.18),
                  color.withValues(alpha: 0.06),
                ],
              ),
        color: onDark ? Colors.white.withValues(alpha: 0.12) : null,
        border: Border.all(
          color: onDark
              ? Colors.white.withValues(alpha: 0.35)
              : color.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      child: initials.isEmpty
          ? Icon(Icons.person_rounded, color: color, size: size.r * 0.5)
          : Text(
              initials,
              style: TextStyle(
                color: onDark ? Colors.white : color,
                fontSize: size.r * 0.3,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
    );
  }
}
