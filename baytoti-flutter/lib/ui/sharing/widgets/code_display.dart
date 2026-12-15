import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';

/// Hero chip that shows the current sharing code. Centers an LTR digit
/// row inside an RTL ancestor so the code reads the same way everywhere.
class CodeDisplay extends StatelessWidget {
  const CodeDisplay({super.key, required this.code, required this.loading});

  final String? code;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      radius: AppRadius.hero,
      child: Column(
        children: [
          Text(
            'رمزك',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: c.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 60,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: loading || code == null
                  ? const Center(
                      key: ValueKey('loader'),
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      ),
                    )
                  : Directionality(
                      key: ValueKey(code),
                      textDirection: TextDirection.ltr,
                      child: Text(
                        code!,
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge
                            ?.copyWith(
                              color: c.primaryDark,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 8,
                              fontSize: 40,
                            ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
