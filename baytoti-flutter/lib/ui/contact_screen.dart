import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'theme.dart';

const _email = 'maizer99@gmail.com';
const _phoneDisplay = '+962798286811';
const _whatsappNumber = '962798286811';
const _emailSubject = 'بيتي - رسالة دعم';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _nameCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  String? _msgError;

  static const _emailColor = Color(0xFF3B82F6);
  static const _phoneColor = Color(0xFF22C55E);
  static const _whatsappColor = Color(0xFF25D366);

  @override
  void dispose() {
    _nameCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _open(Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) _toast('تعذر فتح التطبيق');
  }

  void _copy(String value, String what) {
    Clipboard.setData(ClipboardData(text: value));
    _toast('تم نسخ $what');
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _send() {
    final msg = _msgCtrl.text.trim();
    if (msg.isEmpty) {
      setState(() => _msgError = 'الرجاء كتابة الرسالة');
      return;
    }
    final name = _nameCtrl.text.trim();
    final body = name.isEmpty ? msg : '$msg\n\n— $name';
    final query = {
      'subject': _emailSubject,
      'body': body,
    }.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
    _open(Uri(scheme: 'mailto', path: _email, query: query));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _ContactToolbar(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  _intro(context),
                  const SizedBox(height: 16),
                  _ContactTile(
                    icon: Icons.mail_outline,
                    color: _emailColor,
                    title: 'البريد الإلكتروني',
                    value: _email,
                    ltrValue: true,
                    onTap: () => _open(Uri(scheme: 'mailto', path: _email)),
                    onCopy: () => _copy(_email, 'البريد'),
                  ),
                  const SizedBox(height: 10),
                  _ContactTile(
                    icon: Icons.phone_outlined,
                    color: _phoneColor,
                    title: 'الهاتف',
                    value: _phoneDisplay,
                    ltrValue: true,
                    onTap: () => _open(Uri(scheme: 'tel', path: _phoneDisplay)),
                    onCopy: () => _copy(_phoneDisplay, 'الرقم'),
                  ),
                  const SizedBox(height: 10),
                  _ContactTile(
                    icon: Icons.chat_outlined,
                    color: _whatsappColor,
                    title: 'واتساب',
                    value: 'افتح محادثة مباشرة',
                    onTap: () => _open(
                        Uri.parse('https://wa.me/$_whatsappNumber')),
                  ),
                  const SizedBox(height: 20),
                  _form(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _intro(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: BaytiColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: BaytiColors.line),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [context.bPrimary, context.bPrimaryDark],
                ),
              ),
              child: const Icon(Icons.support_agent, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'يسعدنا تواصلك',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: context.bPrimaryDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'اقتراحاتك وملاحظاتك تساعدنا في تحسين بيتي.',
                    style:
                        TextStyle(fontSize: 13, color: BaytiColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _form(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: BaytiColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: BaytiColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'أرسل رسالة',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: context.bPrimaryDark,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText: 'الاسم (اختياري)',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _msgCtrl,
              minLines: 4,
              maxLines: 6,
              onChanged: (_) {
                if (_msgError != null) setState(() => _msgError = null);
              },
              decoration: InputDecoration(
                hintText: 'اكتب رسالتك هنا',
                errorText: _msgError,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: _send,
                icon: const Icon(Icons.send, textDirection: TextDirection.ltr),
                label: const Text(
                  'إرسال',
                  style:
                      TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      );
}

class _ContactToolbar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: BoxDecoration(
        color: BaytiColors.bg,
        border: Border(bottom: BorderSide(color: BaytiColors.line)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'رجوع',
            icon: const Icon(Icons.arrow_forward_rounded),
            color: BaytiColors.text,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'تواصل معنا',
                  style: TextStyle(
                    fontSize: 20,
                    color: context.bPrimaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'الدعم والاقتراحات',
                  style: TextStyle(fontSize: 11, color: BaytiColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.onTap,
    this.onCopy,
    this.ltrValue = false,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String value;
  final VoidCallback onTap;
  final VoidCallback? onCopy;
  final bool ltrValue;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BaytiColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: BaytiColors.line),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.15),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      textDirection:
                          ltrValue ? TextDirection.ltr : TextDirection.rtl,
                      style: TextStyle(
                          fontSize: 13, color: BaytiColors.muted),
                    ),
                  ],
                ),
              ),
              if (onCopy != null)
                IconButton(
                  tooltip: 'نسخ',
                  icon: Icon(Icons.copy,
                      size: 18, color: BaytiColors.muted),
                  onPressed: onCopy,
                )
              else
                Icon(Icons.chevron_left, color: BaytiColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
