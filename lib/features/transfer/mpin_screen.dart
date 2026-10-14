import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/models.dart';
import '../../motion/lock_unlock.dart';
import '../../motion/pressable.dart';
import '../../motion/sfx.dart';
import '../../state/demo_store.dart';
import '../../state/transfer_flow.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/coming_soon_sheet.dart';
import '../../widgets/jc_app_bar.dart';
import '../../widgets/jc_popup.dart';

/// MPIN 6 digit — demo: angka apa pun diterima.
class MpinScreen extends StatefulWidget {
  const MpinScreen({super.key, this.commit});

  /// Aksi saat MPIN benar → mengembalikan transaksi untuk resi. Default: transfer.
  final Txn Function(BuildContext context)? commit;
  @override
  State<MpinScreen> createState() => _MpinScreenState();
}

class _MpinScreenState extends State<MpinScreen> with SingleTickerProviderStateMixin {
  static const _len = 6;
  String _pin = '';
  bool _done = false;
  late final AnimationController _unlock = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));

  @override
  void dispose() {
    _unlock.dispose();
    super.dispose();
  }

  void _press(String d) {
    if (_done || _pin.length >= _len) return;
    HapticFeedback.selectionClick();
    setState(() => _pin += d);
    if (_pin.length == _len) _submit();
  }

  void _back() {
    if (_done || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _submit() async {
    setState(() => _done = true);
    await Future.delayed(const Duration(milliseconds: 200));
    Sfx.unlock();
    await _unlock.forward();
    await Future.delayed(const Duration(milliseconds: 750));
    if (!mounted) return;
    final Txn txn;
    try {
      txn = widget.commit?.call(context) ?? context.read<DemoStore>().commitTransfer(context.read<TransferFlow>().toDraft());
    } catch (e) {
      // mis. saldo tidak cukup atau draf hilang (setelah reset) — jangan crash di depan pengunjung
      if (!mounted) return;
      await showJcPopup(context, message: e is StateError ? e.message : 'Transaksi tidak dapat diproses');
      if (mounted) context.go('/home');
      return;
    }
    if (!mounted) return;
    context.go('/transfer/receipt/${txn.id}');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      appBar: const JcAppBar(title: 'MPIN'),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 18),
            Text('Masukkan 6 Digit MPIN Anda', style: AppText.body.copyWith(color: p.text)),
            const SizedBox(height: 10),
            SizedBox(width: 170, height: 170, child: LockUnlock(progress: _unlock)),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _done
                  ? Row(
                      key: const ValueKey('loading'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.4, color: p.primary)),
                        const SizedBox(width: 10),
                        Text('Memproses transaksi…', style: AppText.label.copyWith(color: p.primary)),
                      ],
                    )
                  : Row(
                      key: const ValueKey('dots'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < _len; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              curve: Curves.easeOutBack,
                              width: i < _pin.length ? 16 : 13,
                              height: i < _pin.length ? 16 : 13,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i < _pin.length ? p.primary : p.surface,
                                border: Border.all(color: i < _pin.length ? p.primary : p.textMuted.withValues(alpha: .5)),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
            const Spacer(),
            _Keypad(onDigit: _press, onBack: _back, onForgot: () => showComingSoon(context, 'Lupa MPIN')),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onDigit, required this.onBack, required this.onForgot});
  final ValueChanged<String> onDigit;
  final VoidCallback onBack;
  final VoidCallback onForgot;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    Widget key(Widget child, VoidCallback onTap, {bool circle = true, int i = 0}) => SizedBox(
      width: 96,
      height: 74,
      child: Center(
        child: Pressable(
          scale: .88,
          haptic: false,
          debounce: false,
          onTap: onTap,
          child: Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: circle
                ? BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: p.primary, width: 1.4),
                  )
                : null,
            child: child,
          ),
        ).animate(delay: (30 * i).ms).fadeIn(duration: 250.ms).scaleXY(begin: .7, end: 1, curve: Curves.easeOutBack),
      ),
    );
    Widget digit(String d, int i) => key(
      Text(
        d,
        style: AppText.h1.copyWith(color: p.primary, fontWeight: FontWeight.w500),
      ),
      () => onDigit(d),
      i: i,
    );
    return Column(
      children: [
        for (var r = 0; r < 3; r++)
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [for (var c = 1; c <= 3; c++) digit('${r * 3 + c}', r * 3 + c)]),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            key(
              Text(
                'Lupa MPIN?',
                style: AppText.caption.copyWith(color: p.primary, fontWeight: FontWeight.w700),
              ),
              onForgot,
              circle: false,
            ),
            digit('0', 10),
            key(Icon(Icons.backspace_outlined, color: p.primary, size: 22), onBack, i: 11),
          ],
        ),
      ],
    );
  }
}
