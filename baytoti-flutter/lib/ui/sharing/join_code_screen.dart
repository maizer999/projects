import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/code_input.dart';
import '../../core/widgets/illustration.dart';
import '../../data/repository.dart';
import 'join_success_screen.dart';
import 'sharing_scaffold.dart';

/// Six-digit numeric share-code entry. The repo resolves the code to a list
/// (via [FirebaseShareRepo]) and adds the current user as a member.
class JoinCodeScreen extends StatefulWidget {
  const JoinCodeScreen({super.key, required this.repo});

  final ListRepository repo;

  @override
  State<JoinCodeScreen> createState() => _JoinCodeScreenState();
}

class _JoinCodeScreenState extends State<JoinCodeScreen> {
  final _errorSignal = ValueNotifier<int>(0);
  final _codeController = CodeInputController();
  String _value = '';
  bool _busy = false;
  String? _errorText;

  @override
  void dispose() {
    _errorSignal.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_value.length != 6 || _busy) return;
    setState(() {
      _busy = true;
      _errorText = null;
    });
    try {
      final joined = await widget.repo.joinViaCode(_value);
      if (!mounted) return;
      if (joined == null) {
        _errorSignal.value = _errorSignal.value + 1;
        setState(() => _errorText = 'رمز غير صحيح. تحقق وحاول مرّة ثانية.');
        return;
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => JoinSuccessScreen(
            repo: widget.repo,
            listId: joined.id,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _errorSignal.value = _errorSignal.value + 1;
      setState(
        () => _errorText = 'تعذّر الاتصال. تحقق من الإنترنت وجرّب مرّة ثانية.',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) return;
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length >= 6) {
      _codeController.setValue(digits.substring(0, 6));
      _value = digits.substring(0, 6);
      await _submit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SharingScaffold(
      title: 'عندي رمز',
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg,
        ),
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.sm),
            const Illustration(
              asset: AppIllustrations.key3d,
              semanticLabel: 'مفتاح الرمز',
              height: 148,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'أدخل رمز المشاركة',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'الرمز مكوّن من ٦ أرقام',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: c.textSecondary,
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),
            CodeInput(
              controller: _codeController,
              errorSignal: _errorSignal,
              onChanged: (v) => setState(() {
                _value = v;
                if (_errorText != null) _errorText = null;
              }),
              onCompleted: (_) => _submit(),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _errorText == null
                  ? const SizedBox(height: AppSpacing.md)
                  : Padding(
                      key: const ValueKey('err'),
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: Text(
                        _errorText!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: c.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'انضمام',
              icon: Icons.login_rounded,
              onPressed: _value.length == 6 && !_busy ? _submit : null,
              isLoading: _busy,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'لصق الرمز',
              icon: Icons.content_paste_rounded,
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.medium,
              expand: false,
              onPressed: _paste,
            ),
          ],
        ),
      ),
    );
  }
}
