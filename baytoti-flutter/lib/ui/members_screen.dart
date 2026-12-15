import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/widgets/app_button.dart';
import '../core/widgets/empty_state.dart';
import '../core/widgets/illustration.dart';
import '../core/widgets/section_header.dart';
import '../data/models.dart';
import '../data/repository.dart';
import 'name_prompt.dart';
import 'sharing/sharing_landing_screen.dart';
import 'sharing/sharing_scaffold.dart';
import 'sharing/widgets/member_tile.dart';

/// Member management screen. Lists the owner + editors and routes the user
/// into the sharing flow for inviting a new member or joining as one.
class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key, required this.repo, required this.listId});

  final ListRepository repo;
  final String listId;

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  String _me = '';

  @override
  void initState() {
    super.initState();
    DisplayName.get().then((n) {
      if (mounted) setState(() => _me = n);
    });
  }

  Future<void> _confirmRemove(BuildContext context, String member) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إزالة العضو؟'),
        content: Text('لن يتمكن "$member" من رؤية القائمة بعد الآن.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style:
                FilledButton.styleFrom(backgroundColor: context.c.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('إزالة'),
          ),
        ],
      ),
    );
    if (ok == true) await widget.repo.removeMember(widget.listId, member);
  }

  void _openShare(ShoppingList list) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SharingLandingScreen(
          repo: widget.repo,
          listId: list.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SharingScaffold(
      title: 'الأعضاء',
      child: StreamBuilder<ShoppingList?>(
        stream: widget.repo.watchList(widget.listId),
        builder: (ctx, snap) {
          final list = snap.data;
          if (list == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final isOwner = list.isOwner(_me);
          final editors = list.editors;
          final memberCount = 1 + editors.length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              0, AppSpacing.xs, 0, AppSpacing.xl,
            ),
            children: [
              _ShareHero(onTap: () => _openShare(list)),
              SectionHeader(title: 'الأعضاء', count: memberCount),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                ),
                child: MemberTile(
                  name: list.ownerName ?? '——',
                  role: 'المالك',
                  isOwner: true,
                  isMe: list.ownerName == _me,
                ),
              ),
              if (editors.isEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: EmptyState(
                    title: 'ما في محررين إضافيين',
                    body: 'ابعث رمز المشاركة لحد من عيلتك ليصير عضواً.',
                    emoji: '👥',
                    compact: true,
                  ),
                ),
              ] else
                for (final member in editors)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.md, AppSpacing.xs, AppSpacing.md, 0,
                    ),
                    child: MemberTile(
                      name: member,
                      role: 'محرر',
                      isOwner: false,
                      isMe: member == _me,
                      canRemove: isOwner && member != _me,
                      onRemove: () => _confirmRemove(context, member),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _ShareHero extends StatelessWidget {
  const _ShareHero({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          boxShadow: AppShadows.sm,
        ),
        child: Column(
          children: [
            const Illustration(
              asset: AppIllustrations.sharingHero,
              semanticLabel: 'شارك قائمتك',
              height: 140,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'شارك قائمتك مع عيلتك',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'أنشئ رمز مشاركة أو انضمّ لقائمة ثانية',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: c.textSecondary,
                  ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'افتح صفحة المشاركة',
              icon: Icons.share_rounded,
              onPressed: onTap,
            ),
          ],
        ),
      ),
    );
  }
}
