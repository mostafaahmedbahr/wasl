import 'package:flutter/material.dart';

import '../theme/wasl_colors.dart';

/// Input styled for the dark authentication surfaces.
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.validator,
    this.onChanged,
    this.obscureText = false,
    this.suffix,
    this.keyboardType,
    this.autofillHints,
    this.textInputAction,
    this.readOnly = false,
    this.onTap,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final bool obscureText;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final List<String>? autofillHints;
  final TextInputAction? textInputAction;
  final bool readOnly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      autofillHints: autofillHints,
      textInputAction: textInputAction,
      readOnly: readOnly,
      onTap: onTap,
      validator: validator,
      onChanged: onChanged,
      style: const TextStyle(color: Color(0xFFFFF7E4), fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xB3D7E3D6), fontSize: 14),
        floatingLabelStyle: const TextStyle(
          color: WaslColors.accent,
          fontWeight: FontWeight.w700,
        ),
        prefixIcon: Icon(
          icon,
          size: 20,
          color: WaslColors.accent.withValues(alpha: 0.85),
        ),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.06),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: _border(Colors.white.withValues(alpha: 0.14)),
        enabledBorder: _border(Colors.white.withValues(alpha: 0.14)),
        focusedBorder: _border(WaslColors.accent, width: 1.6),
        errorBorder: _border(const Color(0xFFFFB4AB)),
        focusedErrorBorder: _border(const Color(0xFFFFB4AB), width: 1.6),
        errorStyle: const TextStyle(color: Color(0xFFFFB4AB), fontSize: 12),
      ),
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
}
