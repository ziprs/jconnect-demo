import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
import '../../widgets/coming_soon_sheet.dart';
import '../../widgets/jc_app_bar.dart';
import '../../widgets/jc_popup.dart';
import '../transfer/transfer_widgets.dart';
import 'bill_widgets.dart';

const _footerPulsa = [
  'Transaksi sudah termasuk PPN',
  'Pulsa akan bertambah otomatis',
  'Untuk Keluhan Hubungi Call Center Bank Jatim 14044',
];
const _footerPaket = [
  'Transaksi sudah termasuk PPN',
  'Kuota akan bertambah otomatis',
  'Untuk Keluhan Hubungi Call Center Bank Jatim 14044',
];

/// Pembelian Pulsa ([paket] = false) atau Paket Data ([paket] = true).
class PulsaScreen extends StatefulWidget {
  const PulsaScreen({super.key, this.paket = false});
  final bool paket;
  @override
  State<PulsaScreen> createState() => _PulsaScreenState();
}

class _PulsaScreenState extends State<PulsaScreen> {
  final _phone = TextEditingController();
  int? _nominal; // pulsa
  DataPackage? _pkg; // paket data

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Operator? get _op => _phone.text.length >= 4 ? detectOperator(_phone.text) : null;
  bool get _showProducts => _op != null && _phone.text.length >= 9;
  String get _key => widget.paket ? 'paket' : 'pulsa';
  int get _admin => widget.paket ? paketAdmin : pulsaAdmin;
  int get _price => widget.paket ? (_pkg?.price ?? 0) : (_nominal ?? 0);

  void _next() {
    FocusScope.of(context).unfocus();
    final phone = _phone.text.trim();
    final err = validatePhone(phone);
    if (err != null) {
      showJcPopup(context, message: err);
      return;
    }
    final op = detectOperator(phone)!;
    final store = context.read<DemoStore>();
    final flow = context.read<BillFlow>();
    final id = store.newDraftId();
    final voucher = voucherCode(id);
    final BillDraft d;
    if (widget.paket) {
      d = BillDraft(
        draftId: id,
        category: TxnCategory.pembelian,
        billerKey: _key,
        jenis: 'Paket Data',
        receiptTitle: 'Pembelian Paket Data',
        receiptSubtitle: '$phone – ${op.label}',
        historyLine: 'Paket Data ${op.label}',
        customerNo: phone,
        customerName: null,
        fromAccountId: flow.fromAccountId,
        nominal: _pkg!.price,
        admin: paketAdmin,
        confirmRows: [('Provider', op.label), ('Nomor Handphone', phone), ('Nama Paket', _pkg!.name), ('Kode Voucher', voucher)],
        receiptRows: [
          ('Provider', op.label),
          ('Nomor Handphone', phone),
          ('Nama Paket', _pkg!.name),
          ('Kode Voucher', voucher),
          ('Nominal', formatRupiah(_pkg!.price)),
          ('Biaya Admin', formatRupiah(paketAdmin)),
        ],
        footer: _footerPaket,
      );
    } else {
      d = BillDraft(
        draftId: id,
        category: TxnCategory.pembelian,
        billerKey: _key,
        jenis: 'Pulsa',
        receiptTitle: 'Pembelian Pulsa',
        receiptSubtitle: '$phone – ${op.label}',
        historyLine: 'Pulsa ${op.label}',
        customerNo: phone,
        customerName: null,
        fromAccountId: flow.fromAccountId,
        nominal: _nominal!,
        admin: pulsaAdmin,
        confirmRows: [('Provider', op.label), ('Nomor Handphone', phone)],
        receiptRows: [
          ('Provider', op.label),
          ('Nomor Handphone', phone),
          ('Nomor Seri', voucher),
          ('Nominal', formatRupiah(_nominal!)),
          ('Biaya Admin', formatRupiah(pulsaAdmin)),
        ],
        footer: _footerPulsa,
      );
    }
    flow.setDraft(d);
    context.push('/bill/confirm');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final op = _op;
    return Scaffold(
      appBar: JcAppBar(title: widget.paket ? 'Paket Data' : 'Pulsa'),
      bottomNavigationBar: _price > 0 && _showProducts ? PayBar(total: _price + _admin, admin: _admin, enabled: true, onNext: _next) : null,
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
                    onChanged: (_) => setState(() {
                      _nominal = null;
                      _pkg = null;
                    }),
                    style: AppText.body.copyWith(color: p.text, letterSpacing: 1),
                    decoration: _deco(
                      p,
                      'Masukkan Nomor Handphone',
                      suffix: op == null
                          ? null
                          : Padding(
                              padding: const EdgeInsets.all(8),
                              child: BrandBadge(label: op.label, color: BrandColors.operator(op)),
                            ),
                    ),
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
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: !_showProducts
                  ? Column(
                      key: const ValueKey('recent'),
                      children: [
                        if (_phone.text.length >= 4 && op == null)
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(
                              'Operator tidak dikenali — gunakan nomor 08xx yang valid',
                              style: AppText.caption.copyWith(color: p.danger, fontSize: 11),
                            ),
                          ),
                        RecentBills(
                          billerKey: _key,
                          title: 'Pembelian Terakhir',
                          onPick: (t) => setState(() {
                            _phone.text = t.toNumber;
                            _nominal = null;
                            _pkg = null;
                          }),
                        ),
                      ],
                    )
                  : Padding(
                      key: ValueKey('products-${op!.name}'),
                      padding: const EdgeInsets.only(top: 16),
                      child: widget.paket
                          ? _packages(p, op)
                          : AmountGrid(values: pulsaNominals, selected: _nominal, onSelect: (v) => setState(() => _nominal = v)),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _packages(AppPalette p, Operator op) {
    final list = packagesFor(op);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Pilih Paket Data', style: AppText.label.copyWith(color: p.text)),
        const SizedBox(height: 8),
        for (final (i, pk) in list.indexed)
          StaggerIn(
            index: i,
            offsetY: .15,
            child: Pressable(
              key: ValueKey('pkg-$i'),
              scale: .98,
              onTap: () => setState(() => _pkg = pk),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                  color: _pkg == pk ? p.primarySoft : p.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _pkg == pk ? p.primary : p.border, width: _pkg == pk ? 1.4 : 1),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        pk.name,
                        style: AppText.label.copyWith(color: p.text, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(formatRupiah(pk.price), style: AppText.labelBold.copyWith(color: p.primary)),
                  ],
                ),
              ),
            ),
          ),
      ],
    ).animate().fadeIn(duration: 250.ms);
  }
}

InputDecoration _deco(AppPalette p, String hint, {Widget? suffix}) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: BorderSide(color: p.border),
  );
  return InputDecoration(
    isDense: true,
    hintText: hint,
    hintStyle: AppText.label.copyWith(color: p.textMuted, fontSize: 13),
    filled: true,
    fillColor: p.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    suffixIcon: suffix,
    enabledBorder: border,
    border: border,
    focusedBorder: border.copyWith(borderSide: BorderSide(color: p.primary, width: 1.4)),
  );
}

/// Dekorasi input standar layar biller (dipakai ulang layar lain).
InputDecoration billInputDecoration(AppPalette p, String hint, {Widget? suffix}) => _deco(p, hint, suffix: suffix);
