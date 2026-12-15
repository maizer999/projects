import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum AppButtonVariant { primary, secondary, ghost, danger }
enum AppButtonSize { small, medium, large }

/// Clay button with an inset icon tile, soft tinted glow for primary, and
/// a stadium shape. Designed so a single widget covers every CTA style
/// shown in the reference deck.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.isLoading = false,
    this.expand = true,
    this.iconTile = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool isLoading;
  final bool expand;

  /// When true, the leading icon is rendered inside a softly-tinted tile
  /// like the sharing-landing CTAs in the reference.
  final bool iconTile;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (bg, fg, ink, glow) = switch (variant) {
      AppButtonVariant.primary => (
          c.primary,
          Colors.white,
          Colors.white.withValues(alpha: 0.12),
          AppShadows.glow(c.primary, opacity: 0.32),
        ),
      AppButtonVariant.secondary => (
          c.surface,
          c.textPrimary,
          c.primarySoft,
          AppShadows.sm,
        ),
      AppButtonVariant.ghost => (
          Colors.transparent,
          c.primaryDark,
          c.primarySoft,
          const <BoxShadow>[],
        ),
      AppButtonVariant.danger => (
          c.danger,
          Colors.white,
          Colors.white.withValues(alpha: 0.12),
          AppShadows.glow(c.danger, opacity: 0.28),
        ),
    };

    final enabled = onPressed != null && !isLoading;
    final padding = switch (size) {
      AppButtonSize.small => const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      AppButtonSize.medium => const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      AppButtonSize.large => const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
    };
    final minHeight = switch (size) {
      AppButtonSize.small => 44.0,
      AppButtonSize.medium => 52.0,
      AppButtonSize.large => 60.0,
    };

    final textStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
          fontSize: size == AppButtonSize.small ? 13.5 : 16,
        );

    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            children: [
              if (icon != null) ...[
                if (iconTile)
                  _IconTile(icon: icon!, color: fg, background: ink)
                else
                  Icon(icon, size: 20, color: fg),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Icon(trailingIcon, size: 20, color: fg),
              ],
            ],
          );

    final container = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: BoxDecoration(
        color: enabled ? bg : bg.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(999),
        boxShadow: enabled ? glow : const [],
        border: variant == AppButtonVariant.secondary
            ? Border.all(color: c.border, width: 1.2)
            : null,
      ),
      padding: padding,
      child: Center(child: child),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(999),
          child: expand
              ? SizedBox(width: double.infinity, child: container)
              : container,
        ),
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({
    required this.icon,
    required this.color,
    required this.background,
  });
  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}
