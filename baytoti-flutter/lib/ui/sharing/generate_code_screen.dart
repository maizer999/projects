import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../data/firebase_share_repo.dart';
import '../../data/repository.dart';
import '../../main.dart';
import 'sharing_scaffold.dart';
import 'widgets/code_display.dart';

/// Owner-side screen: generates (or re-uses) a 6-digit share code that
/// maps to the current list and renders it as a copyable chip with
/// WhatsApp + generic share CTAs.
class GenerateCodeScreen extends StatefulWidget {
  const GenerateCodeScreen({
    super.key,
    required this.repo,
    required this.listId,
  });

  final ListRepository repo;
  final String listId;

  @override
  State<GenerateCodeScreen> createState() => _GenerateCodeScreenState();
}

class _GenerateCodeScreenState extends State<GenerateCodeScreen> {
  String? _code;
  bool _busy = false;
  String? _error;

  FirebaseShareRepo get _share => BaytiApp.shareRepoOf(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureCode());
  }

  Future<void> _ensureCode() async {
    setState(() => _busy = true);
    try {
      final code = await _share.createCode6(widget.listId);
      if (mounted) setState(() => _code = code);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'تعذّر إنشاء رمز. حاول مرّة ثانية.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _regenerate() async {
    final old = _code;
    setState(() {
      _busy = true;
      _code = null;
      _error = null;
    });
    try {
      if (old != null && RegExp(r'^[0-9]+$').hasMatch(old)) {
        await _share.revokeCode(old);
      }
      final fresh = await _share.createCode6(widget.listId);
      if (mounted) setState(() => _code = fresh);
    } catch (_) {
      if (mounted) {
        setState(() {
          _code = old;
          _error = 'تعذّر تجديد الرمز.';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copy() async {
    final code = _code;
    if (code == null) return;
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم نسخ الرمز')),
    );
  }

  Future<void> _shareWhatsApp() async {
    final code = _code;
    if (code == null) return;
    final text = 'انضم إلى قائمتي في بيتي بالرمز: $code';
    final uri = Uri.parse(
      'whatsapp://send?text=${Uri.encodeComponent(text)}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      await SharePlus.instance.share(
        ShareParams(text: text, subject: 'قائمة بيتي'),
      );
    }
  }

  Future<void> _shareGeneric() async {
    final code = _code;
    if (code == null) return;
    await SharePlus.instance.share(
      ShareParams(
        text: 'انضم إلى قائمتي في بيتي بالرمز: $code',
        subject: 'قائمة بيتي',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SharingScaffold(
      title: 'رمز المشاركة',
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl,
        ),
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.md),
            CodeDisplay(code: _code, loading: _busy && _code == null),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.danger),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Text(
              'ابعث الرمز لحد من عيلتك، وهو يدخله من صفحة "عندي رمز".',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: c.textSecondary,
                    height: 1.75,
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'مشاركة عبر واتساب',
              icon: Icons.chat_bubble_rounded,
              onPressed: _code == null ? null : _shareWhatsApp,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'نسخ الرمز',
              icon: Icons.copy_rounded,
              variant: AppButtonVariant.secondary,
              onPressed: _code == null ? null : _copy,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'مشاركة',
                    icon: Icons.ios_share_rounded,
                    variant: AppButtonVariant.ghost,
                    size: AppButtonSize.medium,
                    onPressed: _code == null ? null : _shareGeneric,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: 'تجديد الرمز',
                    icon: Icons.refresh_rounded,
                    variant: AppButtonVariant.ghost,
                    size: AppButtonSize.medium,
                    onPressed: _busy ? null : _regenerate,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

