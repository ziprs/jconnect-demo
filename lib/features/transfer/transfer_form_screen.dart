import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/demo_seed.dart';
import '../../domain/models.dart';
import '../../domain/transfer_rules.dart';
import '../../motion/pressable.dart';
import '../../state/demo_store.dart';
import '../../state/transfer_flow.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';
import '../../widgets/coming_soon_sheet.dart';
import '../../widgets/jc_app_bar.dart';
import '../../widgets/jc_button.dart';
import '../../widgets/jc_popup.dart';
import 'recipient_sheet.dart';
import 'source_account_sheet.dart';
import 'transfer_widgets.dart';

/// Form tujuan transfer: Rekening/Proxy, Antar Bank Jatim/Lain, bank, no rekening, rekening sumber.
class TransferFormScreen extends StatefulWidget {
  const TransferFormScreen({super.key});
  @override
  State<TransferFormScreen> createState() => _TransferFormScreenState();
}

class _TransferFormScreenState extends State<TransferFormScreen> {
  late final TextEditingController _no;
  String? _inlineError;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _no = TextEditingController(text: context.read<TransferFlow>().toNumber);
  }

  @override
  void dispose() {
    _no.dispose();
    super.dispose();
  }

  bool _ready(TransferFlow f) => f.kind != null && f.bank != null && _no.text.isNotEmpty;

  Future<void> _pickBank(TransferFlow f) async {
    FocusScope.of(context).unfocus();
    final code = await context.push<String>('/transfer/banks');
    if (code != null) f.update(() => f.bank = DemoSeed.bankByCode(code));
  }

  Future<void> _pickSource(TransferFlow f) async {
    FocusScope.of(context).unfocus();
    final id = await showSourceAccountSheet(context, selectedId: f.fromAccountId);
    if (id != null) {
      f.update(() => f.fromAccountId = id);
      setState(() => _inlineError = null);
    }
  }

  Future<void> _next(TransferFlow f) async {
    FocusScope.of(context).unfocus();
    final store = context.read<DemoStore>();
    final number = _no.text.trim();
    final bank = f.bank!; // ambil sebelum await: pilihan bisa berubah saat "memeriksa"
    final same = TransferRules.validateSameAccount(number, bank, store.accounts);
    if (same != null) {
      setState(() => _inlineError = same);
      return;
    }
    setState(() {
      _inlineError = null;
      _checking = true;
    });
    // jeda singkat seolah memeriksa ke server — memberi kesan nyata
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _checking = false);
    final err = TransferRules.validateAccountNumber(number);
    if (err != null) {
      await showJcPopup(context, message: err);
      return;
    }
    final name = TransferRules.resolveName(number, store.contacts);
    f.update(() {
      f.bank = bank;
      f.kind = bank.isJatim ? TransferKind.onUs : TransferKind.offUs;
      f.toNumber = number;
      f.toName = name;
    });
    final ok = await showRecipientSheet(context, name: name, bankName: bank.name, number: number);
    if (ok == true && mounted) context.push('/transfer/amount');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final f = context.watch<TransferFlow>();
    final source = context.select<DemoStore, Account>((s) => s.accountById(f.fromAccountId));
    final isLain = f.kind == TransferKind.offUs;
    // Form dikunci selama "memeriksa" agar pilihan tidak berubah di tengah validasi.
    return AbsorbPointer(
      absorbing: _checking,
      child: Scaffold(
        appBar: const JcAppBar(title: 'Transfer'),
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: RadioCard(label: 'Rekening', selected: true, onTap: () {}),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: RadioCard(label: 'Proxy', selected: false, onTap: () => showComingSoon(context, 'Transfer via Proxy')),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text('Transfer Ke', style: AppText.bodyBold.copyWith(color: p.text)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: RadioCard(
                      label: 'Antar Bank Jatim',
                      selected: f.kind == TransferKind.onUs,
                      onTap: () => f.setKind(TransferKind.onUs),
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    child: f.kind == TransferKind.onUs
                        ? Padding(
                            padding: const EdgeInsets.only(left: 10),
                            child: Pressable(
                              onTap: () => showComingSoon(context, 'Pindai QR'),
                              child: const AppImage('assets/images/ic_scan_qr.png', width: 44, height: 44),
                            ).animate().scaleXY(begin: .4, end: 1, curve: Curves.easeOutBack, duration: 380.ms),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              RadioCard(label: 'Antar Bank Lain', selected: isLain, onTap: () => f.setKind(TransferKind.offUs)),
              AnimatedSize(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: f.kind == null
                    ? const SizedBox(width: double.infinity)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (isLain) ...[
                            const FieldLabel('Nama Bank'),
                            SelectField(
                              key: const ValueKey('field-bank'),
                              text: f.bank?.name ?? 'Pilih Bank',
                              placeholder: f.bank == null,
                              onTap: () => _pickBank(f),
                            ),
                          ],
                          const FieldLabel('No Rekening'),
                          DigitField(
                            key: const ValueKey('field-norek'),
                            controller: _no,
                            hint: 'Masukkan no rekening',
                            onChanged: (_) => setState(() => _inlineError = null),
                          ),
                          const FieldLabel('Rekening Sumber'),
                          SelectField(text: '${_title(source.shortName)} ${source.number}', onTap: () => _pickSource(f)),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: _inlineError == null
                                ? const SizedBox(height: 4)
                                : Align(
                                    key: ValueKey(_inlineError),
                                    alignment: Alignment.centerRight,
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(_inlineError!, style: AppText.caption.copyWith(color: p.danger, fontSize: 11)),
                                    ),
                                  ).animate().shakeX(hz: 5, amount: 4, duration: 400.ms),
                          ),
                        ],
                      ).animate().fadeIn(duration: 300.ms),
              ),
              const SizedBox(height: 28),
              Center(
                child: JcButton(
                  label: 'Lanjut',
                  style: JcButtonStyle.outline,
                  width: 180,
                  enabled: _ready(f),
                  loading: _checking,
                  onTap: () => _next(f),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _title(String s) => s.isEmpty ? s : s[0] + s.substring(1).toLowerCase();
}
