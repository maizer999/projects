import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/illustration.dart';
import '../../data/repository.dart';
import 'generate_code_screen.dart';
import 'join_code_screen.dart';
import 'sharing_scaffold.dart';

/// Primary sharing surface. Opens from the main list and offers the two
/// branches: generate a code (owner) and enter a code (joiner).
class SharingLandingScreen extends StatelessWidget {
  const SharingLandingScreen({
    super.key,
    required this.repo,
    this.listId,
  });

  final ListRepository repo;

  /// When present, "generate code" produces a share code for this list.
  /// When null (reached from the standalone landing), the generate path is
  /// hidden because there is no list to share yet.
  final String? listId;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final canGenerate = listId != null;
    return SharingScaffold(
      title: 'المشاركة',
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl,
        ),
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.sm),
            const Illustration(
              asset: AppIllustrations.sharingHero,
              semanticLabel: 'مشاركة القائمة مع العائلة',
              height: 220,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'شارك قائمتك مع عيلتك',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'خلّي حد يشوف القائمة ويضيف عليها من جواله',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: c.textSecondary,
                    height: 1.75,
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (canGenerate) ...[
              AppButton(
                label: 'إنشاء رمز مشاركة',
                icon: Icons.qr_code_2_rounded,
                trailingIcon: Icons.arrow_back_rounded,
                onPressed: () => _openGenerate(context),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'ابعث الرمز على واتساب للشخص اللي بدك إياه',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: c.textMuted,
                    ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            AppButton(
              label: 'عندي رمز',
              icon: Icons.vpn_key_rounded,
              trailingIcon: Icons.arrow_back_rounded,
              variant: AppButtonVariant.secondary,
              onPressed: () => _openJoin(context),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'انضمّ لقائمة حد من عيلتك',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: c.textMuted,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  void _openGenerate(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GenerateCodeScreen(repo: repo, listId: listId!),
      ),
    );
  }

  void _openJoin(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => JoinCodeScreen(repo: repo)),
    );
  }
}
