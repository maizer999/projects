import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Illustrated empty state. Falls back to an emoji disk when no asset path
/// is provided so screens can light up before illustrations ship.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.body,
    this.illustrationAsset,
    this.emoji,
    this.action,
    this.compact = false,
  });

  final String title;
  final String? body;
  final String? illustrationAsset;
  final String? emoji;
  final Widget? action;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final imageSize = compact ? 96.0 : 160.0;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (illustrationAsset != null)
              Image.asset(
                illustrationAsset!,
                height: imageSize,
                fit: BoxFit.contain,
                semanticLabel: title,
              )
            else
              Container(
                width: imageSize * 0.55,
                height: imageSize * 0.55,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.surfaceSoft,
                  border: Border.all(color: c.border),
                ),
                child: Text(
                  emoji ?? '✨',
                  style: TextStyle(fontSize: imageSize * 0.28),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: c.textPrimary,
                  ),
            ),
            if (body != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                body!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: c.textSecondary,
                    ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppSpacing.md),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
