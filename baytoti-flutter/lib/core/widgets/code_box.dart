import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Single digit box used inside [CodeInput]. Isolated into its own file so
/// the parent stays comfortably under the file-length cap and this piece
/// can be used standalone in widget tests.
class CodeBox extends StatelessWidget {
  const CodeBox({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.isActive,
    required this.onChanged,
    required this.onKey,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isActive;
  final ValueChanged<String> onChanged;
  final KeyEventResult Function(KeyEvent) onKey;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final hasValue = controller.text.isNotEmpty;
    return Flexible(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 48,
        constraints: const BoxConstraints(maxWidth: 52, minWidth: 36),
        height: 58,
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive
                ? c.primary
                : (hasValue ? c.borderStrong : c.border),
            width: isActive ? 2 : 1.4,
          ),
          boxShadow: isActive
              ? AppShadows.glow(c.primary, opacity: 0.18)
              : AppShadows.xs,
        ),
        child: Focus(
          onKeyEvent: (_, event) => onKey(event),
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 1,
            cursorColor: c.primary,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              counterText: '',
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              filled: false,
            ),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}
