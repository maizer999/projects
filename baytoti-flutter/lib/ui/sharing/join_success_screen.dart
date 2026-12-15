import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/illustration.dart';
import '../../data/repository.dart';
import '../list_screen.dart';
import 'sharing_scaffold.dart';

/// Celebratory confirmation shown after a successful join.
class JoinSuccessScreen extends StatelessWidget {
  const JoinSuccessScreen({
    super.key,
    required this.repo,
    required this.listId,
  });

  final ListRepository repo;
  final String listId;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SharingScaffold(
      title: '',
      onBack: () => _openList(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Illustration(
              asset: AppIllustrations.success3d,
              semanticLabel: 'نجح الانضمام',
              height: 180,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '🎉 تم الانضمام بنجاح',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'أصبحت الآن مشتركاً في القائمة.\nيمكنك مشاهدة القائمة وإضافة أصناف جديدة.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: c.textSecondary,
                    height: 1.8,
                  ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppButton(
              label: 'الذهاب إلى القائمة',
              icon: Icons.list_alt_rounded,
              onPressed: () => _openList(context),
            ),
          ],
        ),
      ),
    );
  }

  void _openList(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => ListScreen(repo: repo, listId: listId),
      ),
      (route) => false,
    );
  }
}
