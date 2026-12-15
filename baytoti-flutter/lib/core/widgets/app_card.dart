import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Warm claymorphism card — soft shadow, rounded corners, no harsh border.
///
/// Set [tone] to switch between the default raised surface and a sunken
/// variant used for inline inputs/subsections inside another card.
enum AppCardTone { raised, sunken, soft }

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.margin,
    this.radius = AppRadius.card,
    this.tone = AppCardTone.raised,
    this.onTap,
    this.border,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final AppCardTone tone;
  final VoidCallback? onTap;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (bg, shadow) = switch (tone) {
      AppCardTone.raised => (c.surface, AppShadows.sm),
      AppCardTone.soft => (c.surfaceSoft, AppShadows.xs),
      AppCardTone.sunken => (c.surfaceSunken, const <BoxShadow>[]),
    };
    final content = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow,
        border: border,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Padding(padding: padding, child: child),
      ),
    );
    if (onTap == null) return content;
    return Semantics(
      button: true,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: content,
        ),
      ),
    );
  }
}
