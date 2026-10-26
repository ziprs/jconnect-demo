import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_palette.dart';
import '../theme/text.dart';

/// Keyboard di layar HP (mode desktop). Muncul saat kolom isian aktif dan
/// mengetik lewat [EditableTextState.userUpdateTextEditingValue], sehingga
/// inputFormatters, maxLength, dan onChanged tetap berlaku. Keyboard fisik
/// tetap bisa dipakai.
class KeyboardHost extends StatefulWidget {
  const KeyboardHost({super.key, required this.child});
  final Widget child;

  static const numericHeight = 236.0;
  static const textHeight = 262.0;

  @override
  State<KeyboardHost> createState() => _KeyboardHostState();
}

class _KeyboardHostState extends State<KeyboardHost> {
  EditableTextState? _target;
  bool _shift = false;
  bool _numericShown =
      true; // jenis keyboard terakhir, dipakai saat animasi turun

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_onFocus);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onFocus);
    super.dispose();
  }

  void _onFocus() {
    final s = FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>();
    final next = (s == null || s.widget.readOnly) ? null : s;
    if (next == _target || !mounted) return;
    setState(() {
      _target = next;
      if (next != null) _numericShown = _isNumeric(next);
      _shift = next != null && _autoShift(next);
    });
  }

  /// Huruf besar otomatis sesuai textCapitalization kolom (seperti keyboard HP).
  static bool _autoShift(EditableTextState s) {
    final v = s.textEditingValue;
    final caret = v.selection.isValid ? v.selection.start : v.text.length;
    final before = v.text.substring(0, caret);
    return switch (s.widget.textCapitalization) {
      TextCapitalization.characters => true,
      TextCapitalization.words => before.isEmpty || before.endsWith(' '),
      TextCapitalization.sentences =>
        before.trim().isEmpty || RegExp(r'[.!?]\s+$').hasMatch(before),
      TextCapitalization.none => false,
    };
  }

  void _syncShift() {
    final s = _live;
    final next = s != null && _autoShift(s);
    if (next != _shift) setState(() => _shift = next);
  }

  EditableTextState? get _live => (_target?.mounted ?? false) ? _target : null;

  static bool _isNumeric(EditableTextState s) {
    final t = s.widget.keyboardType.index;
    return t == TextInputType.number.index || t == TextInputType.phone.index;
  }

  void _edit(
    TextEditingValue Function(TextEditingValue v, TextSelection sel) f,
  ) {
    final s = _live;
    if (s == null) return;
    final v = s.textEditingValue;
    final sel = v.selection.isValid
        ? v.selection
        : TextSelection.collapsed(offset: v.text.length);
    s.userUpdateTextEditingValue(f(v, sel), SelectionChangedCause.keyboard);
  }

  void _insert(String ch) {
    final text = _shift ? ch.toUpperCase() : ch;
    _edit(
      (v, sel) => TextEditingValue(
        text: v.text.replaceRange(sel.start, sel.end, text),
        selection: TextSelection.collapsed(offset: sel.start + text.length),
      ),
    );
    _syncShift();
  }

  void _backspace() {
    _edit((v, sel) {
      if (!sel.isCollapsed) {
        return TextEditingValue(
          text: v.text.replaceRange(sel.start, sel.end, ''),
          selection: TextSelection.collapsed(offset: sel.start),
        );
      }
      if (sel.start == 0) return v;
      final before = v.text
          .substring(0, sel.start)
          .characters
          .skipLast(1)
          .toString();
      return TextEditingValue(
        text: before + v.text.substring(sel.start),
        selection: TextSelection.collapsed(offset: before.length),
      );
    });
    _syncShift();
  }

  void _clear() {
    _edit((v, sel) => TextEditingValue.empty);
    _syncShift();
  }

  void _done() {
    final s = _live;
    if (s == null) return;
    s.performAction(s.widget.textInputAction ?? TextInputAction.done);
    if (identical(_live, s)) FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _live != null;
    final padHeight = _numericShown
        ? KeyboardHost.numericHeight
        : KeyboardHost.textHeight;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: visible ? padHeight : 0),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      // Setelah keyboard naik penuh, gulir agar kolom aktif tidak tertutup
      // (viewInsets tiruan tidak memicu didChangeMetrics milik EditableText).
      onEnd: () {
        final s = _live;
        if (s != null) s.bringIntoView(s.textEditingValue.selection.extent);
      },
      builder: (context, h, _) {
        final mq = MediaQuery.of(context);
        return Stack(
          children: [
            MediaQuery(
              data: mq.copyWith(viewInsets: mq.viewInsets.copyWith(bottom: h)),
              // Di Windows bawaan Flutter melepas fokus pada SETIAP sentuhan di
              // luar kolom (termasuk mulai menggeser). Samakan dengan HP: sentuhan
              // jari tidak menutup keyboard; klik mouse tetap menutup.
              child: Actions(
                actions: {
                  EditableTextTapOutsideIntent:
                      CallbackAction<EditableTextTapOutsideIntent>(
                        onInvoke: (i) {
                          final touch =
                              i.pointerDownEvent.kind ==
                              PointerDeviceKind.touch;
                          if (!touch) i.focusNode.unfocus();
                          return null;
                        },
                      ),
                },
                child: widget.child,
              ),
            ),
            if (h > 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: h - padHeight,
                height: padHeight,
                // Ketukan di keyboard dianggap "di dalam" kolom isian → fokus tidak lepas.
                child: TextFieldTapRegion(
                  child: _numericShown
                      ? _NumericPad(
                          onKey: _insert,
                          onBackspace: _backspace,
                          onClear: _clear,
                          onDone: _done,
                        )
                      : _TextPad(
                          shift: _shift,
                          onKey: _insert,
                          onShift: () => setState(() => _shift = !_shift),
                          onBackspace: _backspace,
                          onClear: _clear,
                          onDone: _done,
                        ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _NumericPad extends StatelessWidget {
  const _NumericPad({
    required this.onKey,
    required this.onBackspace,
    required this.onClear,
    required this.onDone,
  });
  final ValueChanged<String> onKey;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    Widget row(List<Widget> keys) => Expanded(child: Row(children: keys));
    Widget digit(String d) => _Key(label: d, onTap: () => onKey(d), big: true);
    return _PadSurface(
      child: Column(
        children: [
          row([digit('1'), digit('2'), digit('3')]),
          row([digit('4'), digit('5'), digit('6')]),
          row([digit('7'), digit('8'), digit('9')]),
          row([
            _Key(
              icon: Icons.backspace_outlined,
              onTap: onBackspace,
              onLongPress: onClear,
              fill: p.border,
            ),
            digit('0'),
            _Key(
              label: 'Selesai',
              onTap: onDone,
              fill: p.primary,
              ink: p.onPrimary,
            ),
          ]),
        ],
      ),
    );
  }
}

class _TextPad extends StatelessWidget {
  const _TextPad({
    required this.shift,
    required this.onKey,
    required this.onShift,
    required this.onBackspace,
    required this.onClear,
    required this.onDone,
  });
  final bool shift;
  final ValueChanged<String> onKey;
  final VoidCallback onShift;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    Widget row(List<Widget> keys, {double inset = 0}) => Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: inset),
        child: Row(children: keys),
      ),
    );
    List<Widget> letters(String s) => [
      for (final c in s.split(''))
        _Key(label: shift ? c.toUpperCase() : c, onTap: () => onKey(c)),
    ];
    return _PadSurface(
      child: Column(
        children: [
          row([
            for (final c in '1234567890'.split(''))
              _Key(label: c, onTap: () => onKey(c)),
          ]),
          row(letters('qwertyuiop')),
          row(letters('asdfghjkl'), inset: 16),
          row([
            _Key(
              icon: shift
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_upward_outlined,
              onTap: onShift,
              fill: shift ? p.primarySoft : p.border,
              flex: 3,
            ),
            ...letters('zxcvbnm'),
            _Key(
              icon: Icons.backspace_outlined,
              onTap: onBackspace,
              onLongPress: onClear,
              fill: p.border,
              flex: 3,
            ),
          ]),
          row([
            _Key(label: '@', onTap: () => onKey('@'), fill: p.border, flex: 2),
            _Key(label: ',', onTap: () => onKey(','), fill: p.border),
            _Key(label: 'spasi', onTap: () => onKey(' '), flex: 7),
            _Key(label: '.', onTap: () => onKey('.'), fill: p.border),
            _Key(
              label: 'Selesai',
              onTap: onDone,
              fill: p.primary,
              ink: p.onPrimary,
              flex: 4,
            ),
          ]),
        ],
      ),
    );
  }
}

class _PadSurface extends StatelessWidget {
  const _PadSurface({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Material(
      color: p.divider,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
        child: child,
      ),
    );
  }
}

class _Key extends StatefulWidget {
  const _Key({
    this.label,
    this.icon,
    required this.onTap,
    this.onLongPress,
    this.fill,
    this.ink,
    this.flex = 2,
    this.big = false,
  });
  final String? label;
  final IconData? icon;
  final VoidCallback onTap;
  final Color? fill;
  final Color? ink;
  final int flex;
  final bool big;
  final VoidCallback? onLongPress; // tahan ⌫ = hapus semua

  @override
  State<_Key> createState() => _KeyState();
}

class _KeyState extends State<_Key> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final ink = widget.ink ?? p.text;
    final base = widget.fill ?? p.surface;
    return Expanded(
      flex: widget.flex,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // Mengetik saat jari turun (seperti keyboard HP), bukan saat diangkat.
          onTapDown: (_) {
            setState(() => _down = true);
            HapticFeedback.selectionClick();
            widget.onTap();
          },
          onTapUp: (_) => setState(() => _down = false),
          onTapCancel: () => setState(() => _down = false),
          onLongPress: widget.onLongPress,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 70),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _down ? Color.lerp(base, p.text, .12) : base,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(color: p.shadow, offset: const Offset(0, 1.5)),
              ],
            ),
            child: widget.icon != null
                ? Icon(widget.icon, size: 20, color: ink)
                : Text(
                    widget.label!,
                    style: (widget.big ? AppText.h2 : AppText.bodyBold)
                        .copyWith(
                          color: ink,
                          fontSize: widget.big
                              ? 22
                              : (widget.label!.length > 1 ? 13 : 17),
                        ),
                  ),
          ),
        ),
      ),
    );
  }
}
