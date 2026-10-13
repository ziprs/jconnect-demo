import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/money.dart';
import '../../domain/models.dart';
import '../../domain/transfer_rules.dart';
import '../../motion/pressable.dart';
import '../../state/demo_store.dart';
import '../../state/transfer_flow.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/jc_app_bar.dart';
import '../../widgets/jc_button.dart';
import 'method_sheet.dart';
import 'purpose_sheet.dart';
import 'transfer_widgets.dart';

/// Format ribuan saat mengetik: 1500000 → 1.500.000.
class _ThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final v = parseRupiahDigits(newValue.text);
    final text = v == 0 ? '' : formatRupiah(v, withPrefix: false);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class AmountScreen extends StatefulWidget {
  const AmountScreen({super.key});
  @override
  State<AmountScreen> createState() => _AmountScreenState();
}

class _AmountScreenState extends State<AmountScreen> with TickerProviderStateMixin {
  late final TextEditingController _amount;
  late final TextEditingController _note;
  late final AnimationController _bump = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));
  late final AnimationController _roll = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  VoidCallback? _rollListener;

  @override
  void initState() {
    super.initState();
    final f = context.read<TransferFlow>();
    _amount = TextEditingController(text: f.amount == 0 ? '' : formatRupiah(f.amount, withPrefix: false));
    _note = TextEditingController(text: f.note);
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _bump.dispose();
    _roll.dispose();
    super.dispose();
  }

  void _setAmount(TransferFlow f, int v, {bool animate = false}) {
    f.update(() => f.amount = v);
    if (animate) {
      // nominal bergulir naik ke nilai chip
      final from = parseRupiahDigits(_amount.text);
      if (_rollListener != null) _roll.removeListener(_rollListener!);
      _rollListener = () {
        final x = (from + (v - from) * Curves.easeOutCubic.transform(_roll.value)).round();
        _amount.text = x == 0 ? '' : formatRupiah(x, withPrefix: false);
      };
      _roll
        ..addListener(_rollListener!)
        ..forward(from: 0);
    }
    _bump.forward(from: 0);
  }

  String? _error(TransferFlow f, Account source) {
    if (f.amount == 0) return null;
    return TransferRules.validateAmount(amount: f.amount, balance: source.balance, kind: f.kind!, method: f.method);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final f = context.watch<TransferFlow>();
    final source = context.select<DemoStore, Account>((s) => s.accountById(f.fromAccountId));
    final offUs = f.kind == TransferKind.offUs;
    final err = _error(f, source);
    final ready = f.amount > 0 && err == null && (!offUs || (f.method != null && f.purpose != null));
    return Scaffold(
      appBar: const JcAppBar(title: 'Transfer'),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (offUs) ...[
              const FieldLabel('Metode Transfer'),
              SelectField(
                key: const ValueKey('field-method'),
                text: f.method == null ? 'Pilih Metode Transfer' : '${f.method!.label} (Biaya ${formatRupiah(f.method!.fee)})',
                placeholder: f.method == null,
                onTap: () async {
                  FocusScope.of(context).unfocus();
                  final m = await showMethodSheet(context, selected: f.method);
                  if (m != null) f.update(() => f.method = m);
                },
              ),
            ],
            const FieldLabel('Masukkan Nominal'),
            AnimatedBuilder(
              animation: _bump,
              builder: (_, child) =>
                  Transform.scale(scale: 1 + .025 * Curves.easeOut.transform(1 - (_bump.value - .5).abs() * 2), child: child),
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: err != null ? p.danger : p.border, width: 1.2),
                ),
                child: Row(
                  children: [
                    Text('Rp', style: AppText.h2.copyWith(color: p.text)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        key: const ValueKey('field-nominal'),
                        controller: _amount,
                        keyboardType: TextInputType.number,
                        inputFormatters: [_ThousandsFormatter()],
                        onChanged: (s) => _setAmount(f, parseRupiahDigits(s)),
                        style: AppText.h2.copyWith(color: p.text, fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: 'Masukkan Nominal',
                          hintStyle: AppText.label.copyWith(color: p.textMuted, fontSize: 13),
                        ),
                      ),
                    ),
                    if (f.amount > 0)
                      Pressable(
                        onTap: () {
                          _amount.clear();
                          _setAmount(f, 0);
                        },
                        child: Icon(Icons.close_rounded, color: p.text),
                      ).animate().scaleXY(begin: 0, end: 1, curve: Curves.easeOutBack),
                  ],
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: err == null
                  ? const SizedBox(height: 6, width: double.infinity)
                  : Align(
                      key: ValueKey(err),
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(err, style: AppText.caption.copyWith(color: p.danger, fontSize: 11)),
                      ),
                    ).animate().shakeX(hz: 5, amount: 3, duration: 350.ms),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final v in const [50000, 100000, 250000, 500000])
                  Pressable(
                    onTap: () => _setAmount(f, v, animate: true),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(color: f.amount == v ? p.primary : p.primarySoft, borderRadius: BorderRadius.circular(16)),
                      child: Text(
                        formatRupiah(v).replaceAll('.000', 'rb'),
                        style: AppText.labelBold.copyWith(color: f.amount == v ? p.onPrimary : p.primary),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Saldo ${source.shortName}: ${formatRupiah(source.balance)}',
              style: AppText.caption.copyWith(color: p.textMuted, fontSize: 11),
            ),
            if (offUs) ...[
              const FieldLabel('Tujuan Transaksi'),
              SelectField(
                key: const ValueKey('field-purpose'),
                text: f.purpose ?? 'Masukkan Tujuan Transaksi',
                placeholder: f.purpose == null,
                onTap: () async {
                  FocusScope.of(context).unfocus();
                  final x = await showPurposeSheet(context, selected: f.purpose);
                  if (x != null) f.update(() => f.purpose = x);
                },
              ),
            ],
            const FieldLabel('Berita'),
            TextField(
              controller: _note,
              maxLines: 3,
              maxLength: 50,
              onChanged: (s) => f.note = s,
              style: AppText.label.copyWith(color: p.text, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Masukkan Berita',
                hintStyle: AppText.label.copyWith(color: p.textMuted, fontSize: 13),
                filled: true,
                fillColor: p.surface,
                counterStyle: AppText.caption.copyWith(color: p.textMuted),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: p.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: p.primary, width: 1.4),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: JcButton(
                label: 'Lanjut',
                style: JcButtonStyle.outline,
                width: 180,
                enabled: ready,
                onTap: () {
                  FocusScope.of(context).unfocus();
                  f.note = _note.text;
                  context.push('/transfer/confirm');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
