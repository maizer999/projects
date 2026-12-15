import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Thin wrapper over TextField that keeps the warm filled style, directional
/// padding and consistent radii. Prefer this over bare TextField so the
/// visual language stays uniform.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.obscureText = false,
    this.maxLines = 1,
    this.enabled = true,
    this.errorText,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final bool obscureText;
  final int? maxLines;
  final bool enabled;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      autofocus: autofocus,
      obscureText: obscureText,
      maxLines: maxLines,
      enabled: enabled,
      cursorColor: c.primary,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: c.textPrimary,
            fontWeight: FontWeight.w600,
          ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        prefixIcon: prefixIcon == null
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.md,
                  end: AppSpacing.xs,
                ),
                child: Icon(prefixIcon, color: c.textSecondary, size: 20),
              ),
        prefixIconConstraints:
            const BoxConstraints(minWidth: 44, minHeight: 24),
        suffixIcon: suffixIcon,
      ),
    );
  }
}
