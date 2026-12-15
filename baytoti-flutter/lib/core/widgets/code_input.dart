import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_spacing.dart';
import 'code_box.dart';

/// Six-box numeric code input with auto-advance, paste handling, backspace
/// nav and a horizontal shake on validation error. Always renders LTR
/// regardless of ancestor direction — digits read the same way in both.
class CodeInput extends StatefulWidget {
  const CodeInput({
    super.key,
    this.length = 6,
    this.onChanged,
    this.onCompleted,
    this.autoFocus = true,
    this.controller,
    this.errorSignal,
  });

  final int length;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final bool autoFocus;
  final CodeInputController? controller;

  /// Bump this listener's value to trigger a shake animation (e.g. on
  /// server-rejected code). The value itself is ignored.
  final Listenable? errorSignal;

  @override
  State<CodeInput> createState() => _CodeInputState();
}

class CodeInputController extends ChangeNotifier {
  String _value = '';
  String get value => _value;
  int _length = 6;

  void clear() {
    _value = '';
    notifyListeners();
  }

  void setValue(String v) {
    _value = v.substring(0, v.length > _length ? _length : v.length);
    notifyListeners();
  }
}

class _CodeInputState extends State<CodeInput>
    with SingleTickerProviderStateMixin {
  late final List<FocusNode> _focus;
  late final List<TextEditingController> _ctrls;
  late final AnimationController _shake;
  int _active = 0;

  @override
  void initState() {
    super.initState();
    _focus = List.generate(widget.length, (_) => FocusNode());
    _ctrls = List.generate(widget.length, (_) => TextEditingController());
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    widget.errorSignal?.addListener(_triggerShake);
    widget.controller?._length = widget.length;
    widget.controller?.addListener(_syncFromController);
    if (widget.autoFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus[0].requestFocus();
      });
    }
  }

  void _triggerShake() {
    _shake.forward(from: 0);
  }

  void _syncFromController() {
    final v = widget.controller?.value ?? '';
    for (var i = 0; i < widget.length; i++) {
      _ctrls[i].text = i < v.length ? v[i] : '';
    }
    setState(() => _active = v.length.clamp(0, widget.length - 1));
  }

  @override
  void dispose() {
    widget.errorSignal?.removeListener(_triggerShake);
    widget.controller?.removeListener(_syncFromController);
    for (final f in _focus) {
      f.dispose();
    }
    for (final c in _ctrls) {
      c.dispose();
    }
    _shake.dispose();
    super.dispose();
  }

  String _assembleValue() => _ctrls.map((c) => c.text).join();

  void _emit() {
    final v = _assembleValue();
    widget.controller?._value = v;
    widget.onChanged?.call(v);
    if (v.length == widget.length) widget.onCompleted?.call(v);
  }

  void _handleChange(int i, String v) {
    if (v.length > 1) {
      // Paste path: distribute digits across remaining boxes.
      final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
      for (var k = 0; k < widget.length; k++) {
        _ctrls[k].text = k < digits.length ? digits[k] : '';
      }
      final next = digits.length.clamp(0, widget.length - 1);
      _focus[next].requestFocus();
      setState(() => _active = next);
      _emit();
      return;
    }
    if (v.isNotEmpty && i < widget.length - 1) {
      _focus[i + 1].requestFocus();
      setState(() => _active = i + 1);
    } else if (v.isEmpty && i > 0) {
      _focus[i - 1].requestFocus();
      setState(() => _active = i - 1);
    } else {
      setState(() => _active = i);
    }
    _emit();
  }

  KeyEventResult _handleKey(int i, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _ctrls[i].text.isEmpty &&
        i > 0) {
      _ctrls[i - 1].text = '';
      _focus[i - 1].requestFocus();
      setState(() => _active = i - 1);
      _emit();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shake,
      builder: (context, child) {
        final dx = _shake.value == 0
            ? 0.0
            : (8 * (1 - _shake.value)) *
                (((_shake.value * 6).floor()).isEven ? 1 : -1);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.length; i++) ...[
              CodeBox(
                controller: _ctrls[i],
                focusNode: _focus[i],
                isActive: _active == i,
                onChanged: (v) => _handleChange(i, v),
                onKey: (e) => _handleKey(i, e),
              ),
              if (i != widget.length - 1) const SizedBox(width: AppSpacing.xs),
            ],
          ],
        ),
      ),
    );
  }
}

