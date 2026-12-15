import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/avatar_chip.dart';

/// Member row used in the member management screen. Supports an optional
/// trailing "remove" action only visible when permitted by the caller.
class MemberTile extends StatelessWidget {
  const MemberTile({
    super.key,
    required this.name,
    required this.role,
    required this.isOwner,
    required this.isMe,
    this.canRemove = false,
    this.onRemove,
  });

  final String name;
  final String role;
  final bool isOwner;
  final bool isMe;
  final bool canRemove;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      tone: AppCardTone.soft,
      child: Row(
        children: [
          AvatarChip(name: name, isOwner: isOwner),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: c.textPrimary),
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: AppSpacing.xs),
                      _MePill(),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  role,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: c.textSecondary,
                      ),
                ),
              ],
            ),
          ),
          if (canRemove)
            IconButton(
              tooltip: 'إزالة',
              icon: Icon(Icons.person_remove_rounded, color: c.danger),
              onPressed: onRemove,
            ),
        ],
      ),
    );
  }
}

class _MePill extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: c.primarySoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'أنت',
        style: TextStyle(
          color: c.primaryDark,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}
