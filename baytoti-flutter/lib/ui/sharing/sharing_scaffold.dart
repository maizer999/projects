import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Reusable scaffold for the sharing flow — cream canvas, soft rounded
/// back/forward nav, directional-aware so the back arrow sits on the
/// trailing edge in RTL as the reference shows.
class SharingScaffold extends StatelessWidget {
  const SharingScaffold({
    super.key,
    required this.title,
    required this.child,
    this.onBack,
    this.onForward,
    this.actions,
  });

  final String title;
  final Widget child;
  final VoidCallback? onBack;
  final VoidCallback? onForward;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      backgroundColor: c.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xs,
              ),
              child: Row(
                children: [
                  if (onBack != null || canPop)
                    _NavButton(
                      icon: Icons.arrow_forward_rounded,
                      onTap: onBack ?? () => Navigator.of(context).maybePop(),
                      tooltip: 'رجوع',
                    )
                  else
                    const SizedBox(width: 44),
                  Expanded(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: c.primaryDark,
                          ),
                    ),
                  ),
                  if (onForward != null)
                    _NavButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: onForward!,
                      tooltip: 'التالي',
                    )
                  else if (actions != null && actions!.isNotEmpty)
                    Row(mainAxisSize: MainAxisSize.min, children: actions!)
                  else
                    const SizedBox(width: 44),
                ],
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.icon, required this.onTap, this.tooltip});
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: c.surface,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.surface,
              border: Border.all(color: c.border),
              boxShadow: AppShadows.xs,
            ),
            child: Icon(icon, color: c.primaryDark, size: 20),
          ),
        ),
      ),
    );
  }
}
