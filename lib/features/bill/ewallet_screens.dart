import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/billing.dart';
import '../../domain/money.dart';
import '../../domain/models.dart';
import '../../motion/pressable.dart';
import '../../motion/stagger_in.dart';
import '../../state/bill_flow.dart';
import '../../state/demo_store.dart';
import '../../theme/app_palette.dart';
import '../../theme/brand_colors.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';
import '../../widgets/coming_soon_sheet.dart';
import '../../widgets/jc_app_bar.dart';
import '../../widgets/jc_button.dart';
import '../../widgets/jc_popup.dart';
import '../../widgets/thousands_formatter.dart';
import '../transfer/transfer_widgets.dart';
import 'bill_widgets.dart';
import 'pulsa_screen.dart';

/// Menu "e-Wallet": pilih penyedia.
class EwalletMenuScreen extends StatelessWidget {
  const EwalletMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      appBar: const JcAppBar(title: 'e-Wallet'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .08), blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceEvenly,
              runSpacing: 12,
              children: [
                for (final (i, w) in EWallet.values.indexed)
                  StaggerIn(
                    index: i,
                    child: Pressable(
                      key: ValueKey('ew-${w.name}'),
                      scale: .92,
                      onTap: () => context.push('/bill/ewallet/${w.name}'),
                      child: SizedBox(
                        width: 64,
                        child: w.asset != null
                            ? AppImage(w.asset!, width: 60, height: 78)
                            : Column(
                                children: [
                                  BillerTile(icon: Icons.account_balance_wallet_rounded, color: BrandColors.ewallet(w), size: 52),
                                  const SizedBox(height: 6),
                                  Text(w.label, style: AppText.caption.copyWith(color: p.text, fontSize: 11)),
                                ],
                              ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Form isi ulang satu e-wallet.
class EwalletFormScreen extends StatefulWidget {
  const EwalletFormScreen({super.key, required this.wallet});
  final EWallet wallet;
  @override
  State<EwalletFormScreen> createState() => _EwalletFormScreenState();
}

class _EwalletFormScreenState extends State<EwalletFormScreen> {
  final _phone = TextEditingController();
  final _other = TextEditingController();
  int? _nominal;
  bool _checking = false;

  String get _key => 'ewallet_${widget.wallet.name}';

  @override
  void dispose() {
    _phone.dispose();
    _other.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    FocusScope.of(context).unfocus();
    final phone = _phone.text.trim();
    final pErr = validatePhone(phone);
    if (pErr != null) {
      await showJcPopup(context, message: pErr == msgPhoneLength ? pErr : msgPhoneNotFound);
      return;
    }
    final aErr = validateEwalletAmount(_nominal ?? 0);
    if (aErr != null) {
      await showJcPopup(context, message: aErr);
      return;
    }
    setState(() => _checking = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _checking = false);
    final w = widget.wallet;
    final name = ewalletAccountName(w, phone);
    final flow = context.read<BillFlow>();
    final store = context.read<DemoStore>();
    flow.setDraft(
      BillDraft(
        draftId: store.newDraftId(),
        category: TxnCategory.pembelian,
        billerKey: _key,
        jenis: 'Isi Ulang ${w.label}',
        receiptTitle: 'Isi Ulang ${w.label}',
        receiptSubtitle: '$phone – $name',
        historyLine: '${w.label} $name',
        customerNo: phone,
        customerName: name,
        fromAccountId: flow.fromAccountId,
        nominal: _nominal!,
        admin: ewalletAdmin,
        confirmRows: [('No Handphone', phone), ('Nama', name)],
        receiptRows: [
          ('Penyedia', w.label),
          ('No Handphone', phone),
          ('Nama', name),
          ('Nominal', formatRupiah(_nominal!)),
          ('Biaya Admin', formatRupiah(ewalletAdmin)),
        ],
        footer: const ['Saldo akan bertambah otomatis', 'Untuk Keluhan Hubungi Call Center Bank Jatim 14044'],
      ),
    );
    context.push('/bill/confirm');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final w = widget.wallet;
    return Scaffold(
      appBar: JcAppBar(title: w.label),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const BillSourceField(),
            const FieldLabel('Nomor Handphone'),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('field-phone'),
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(13)],
                    onChanged: (_) => setState(() {}),
                    style: AppText.body.copyWith(color: p.text, letterSpacing: 1),
                    decoration: billInputDecoration(p, 'Masukkan Nomor Handphone'),
                  ),
                ),
                const SizedBox(width: 8),
                Pressable(
                  onTap: () => showComingSoon(context, 'Pilih dari Kontak'),
                  child: Icon(Icons.contact_page_outlined, color: p.text, size: 26),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4, right: 34),
              child: Text(
                'Minimal 9 , Maksimal 13 Numerik',
                textAlign: TextAlign.right,
                style: AppText.caption.copyWith(color: p.textMuted),
              ),
            ),
            const FieldLabel('Jumlah Isi Ulang'),
            AmountGrid(
              values: ewalletNominals,
              selected: _nominal,
              prefix: true,
              onSelect: (v) => setState(() {
                _nominal = v;
                _other.clear();
              }),
            ),
            const FieldLabel('Masukkan Nominal Lainnya'),
            TextField(
              key: const ValueKey('field-other'),
              controller: _other,
              keyboardType: TextInputType.number,
              inputFormatters: [LengthLimitingTextInputFormatter(11), ThousandsFormatter()],
              onChanged: (s) => setState(() => _nominal = s.isEmpty ? null : parseRupiahDigits(s)),
              style: AppText.body.copyWith(color: p.text),
              decoration: billInputDecoration(p, 'Rp').copyWith(prefixText: 'Rp  '),
            ),
            RecentBills(billerKey: _key, title: 'Bayar Lagi', onPick: (t) => setState(() => _phone.text = t.toNumber)),
            const SizedBox(height: 24),
            Center(
              child: JcButton(
                label: 'Lanjut',
                style: JcButtonStyle.outline,
                width: 180,
                loading: _checking,
                enabled: _phone.text.length >= 9 && (_nominal ?? 0) > 0,
                onTap: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
