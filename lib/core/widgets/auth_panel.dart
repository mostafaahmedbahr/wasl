import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Elevated dark surface that holds auth forms.
class AuthPanel extends StatelessWidget {
  const AuthPanel({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.sp),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1F15).withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(26.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 30.r,
            offset: Offset(0, 14.r),
          ),
        ],
      ),
      // ListTiles (checkbox and switch rows) need a Material ancestor below
      // the panel's decorated surface so their ink stays visible.
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}
