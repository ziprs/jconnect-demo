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
import '../../theme/text.dart';
import '../../widgets/coming_soon_sheet.dart';
import '../../widgets/jc_app_bar.dart';
import '../../widgets/jc_button.dart';
import '../../widgets/jc_popup.dart';
import '../transfer/transfer_widgets.dart';
import 'bill_widgets.dart';
import 'pulsa_screen.dart';

const _footerPln = [
  'Rincian tagihan ini dapat diakses di www.pln.co.id',
  'Informasi Hubungi Contact Center : 123',
  'Atau Hubungi PLN Terdekat',
];

/// Menu PLN: Prabayar (token), Pascabayar (tagihan), Non Taglis & Manual Advice (segera).
class PlnMenuScreen extends StatelessWidget {
  const PlnMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final items = [
      ('Prabayar', Icons.bolt_rounded, '/bill/pln/token'),
      ('Pascabayar', Icons.receipt_long_rounded, '/bill/pln/tagihan'),
      ('Non Taglis', Icons.electrical_services_rounded, null),
      ('Manual Advice', Icons.support_agent_rounded, null),
    ];
    return Scaffold(
      appBar: const JcAppBar(title: 'PLN'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .08), blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final (i, it) in items.indexed)
                  StaggerIn(
                    index: i,
                    child: Pressable(
                      key: ValueKey('pln-${it.$1}'),
                      scale: .92,
                      onTap: () => it.$3 == null ? showComingSoon(context, it.$1) : context.push(it.$3!),
                      child: SizedBox(
                        width: 74,
                        child: Column(
                          children: [
                            BillerTile(icon: it.$2, color: p.accents[1], size: 50, dimmed: it.$3 == null),
                            const SizedBox(height: 6),
                            Text(
                              it.$1,
                              textAlign: TextAlign.center,
                              style: AppText.caption.copyWith(color: p.text, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          RecentBills(billerKey: 'pln_token', title: 'Bayar Lagi', onPick: (_) => context.push('/bill/pln/token')),
          RecentBills(billerKey: 'pln_tagihan', title: 'Tagihan Terakhir', onPick: (_) => context.push('/bill/pln/tagihan')),
        ],
      ),
    );
  }
}

/// Field ID Pelanggan/No Meter (11/12 numerik) + penghitung digit.
class _PlnIdField extends StatelessWidget {
  const _PlnIdField({required this.controller, required this.onChanged, required this.label});
  final TextEditingController controller;
  final VoidCallback onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(label),
        TextField(
          key: const ValueKey('field-pln'),
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(12)],
          onChanged: (_) => onChanged(),
          style: AppText.body.copyWith(color: p.text, letterSpacing: 1),
          decoration: billInputDecoration(p, 'Masukkan ID Pelanggan'),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${controller.text.length}/12 Numerik',
            textAlign: TextAlign.right,
            style: AppText.caption.copyWith(color: p.textMuted),
          ),
        ),
      ],
    );
  }
}

/// PLN Prabayar: ID + grid nominal token.
class PlnTokenScreen extends StatefulWidget {
  const PlnTokenScreen({super.key});
  @override
  State<PlnTokenScreen> createState() => _PlnTokenScreenState();
}

class _PlnTokenScreenState extends State<PlnTokenScreen> {
  final _id = TextEditingController();
  int? _nominal;

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  void _next() {
    FocusScope.of(context).unfocus();
    final id = _id.text.trim();
    final err = validatePlnId(id);
    if (err != null) {
      showJcPopup(context, message: err);
      return;
    }
    final c = plnCustomer(id);
    final flow = context.read<BillFlow>();
    final draftId = context.read<DemoStore>().newDraftId();
    final n = _nominal!;
    flow.setDraft(
      BillDraft(
        draftId: draftId,
        category: TxnCategory.pembelian,
        billerKey: 'pln_token',
        jenis: 'PLN Prabayar',
        receiptTitle: 'Pembelian PLN',
        receiptSubtitle: '${c.name} – PLN Prabayar',
        historyLine: 'Token PLN ${c.name}',
        customerNo: id,
        customerName: c.name,
        fromAccountId: flow.fromAccountId,
        nominal: n,
        admin: plnTokenAdmin,
        confirmRows: [('No Meter', id), ('Nama', c.name), ('Tarif/Daya', c.tariff)],
        receiptRows: [
          ('ID Pelanggan', id),
          ('No Meter', id),
          ('Kode Pengesahan PLN', plnApprovalCode(draftId)),
          ('Nama', c.name),
          ('Tarif/Daya', c.tariff),
          ('Jumlah KWH', plnKwh(n).toStringAsFixed(1)),
          ('Stroom/Token', plnToken(id, n, draftId)),
          ('Nominal', formatRupiah(n)),
          ('Biaya Admin', formatRupiah(plnTokenAdmin)),
        ],
        footer: _footerPln,
      ),
    );
    context.push('/bill/confirm');
  }

  @override
  Widget build(BuildContext context) {
    final ready = _id.text.length >= 11;
    return Scaffold(
      appBar: const JcAppBar(title: 'Prabayar'),
      bottomNavigationBar: ready && _nominal != null
          ? PayBar(total: _nominal! + plnTokenAdmin, admin: plnTokenAdmin, enabled: true, onNext: _next)
          : null,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const BillSourceField(),
            _PlnIdField(controller: _id, label: 'ID Pelanggan/No Meter', onChanged: () => setState(() => _nominal = null)),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: ready
                  ? Padding(
                      key: const ValueKey('grid'),
                      padding: const EdgeInsets.only(top: 12),
                      child: AmountGrid(values: plnTokenNominals, selected: _nominal, onSelect: (v) => setState(() => _nominal = v)),
                    )
                  : const SizedBox(key: ValueKey('none'), height: 8),
            ),
          ],
        ),
      ),
    );
  }
}

/// PLN Pascabayar: ID → cek tagihan.
class PlnBillScreen extends StatefulWidget {
  const PlnBillScreen({super.key});
  @override
  State<PlnBillScreen> createState() => _PlnBillScreenState();
}

class _PlnBillScreenState extends State<PlnBillScreen> {
  final _id = TextEditingController();
  bool _checking = false;

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    FocusScope.of(context).unfocus();
    final id = _id.text.trim();
    final err = validatePlnId(id);
    if (err != null) {
      await showJcPopup(context, message: err);
      return;
    }
    setState(() => _checking = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _checking = false);
    final b = plnBill(id);
    final c = b.customer;
    final flow = context.read<BillFlow>();
    final rows = <(String, String)>[
      ('ID Pelanggan', id),
      ('Nama', c.name),
      ('Tarif/Daya', c.tariff),
      ('Rp Tag PLN', formatRupiah(b.amount)),
      ('Total Lembar Tagihan', '${b.sheets} Tagihan'),
      ('BL/TH', b.periods.join(', ')),
      ('Stand Meter', b.standMeter),
    ];
    flow.setDraft(
      BillDraft(
        draftId: context.read<DemoStore>().newDraftId(),
        category: TxnCategory.pembayaran,
        billerKey: 'pln_tagihan',
        jenis: 'PLN Pascabayar',
        receiptTitle: 'Pembayaran PLN',
        receiptSubtitle: '${c.name} – PLN Pascabayar',
        historyLine: 'Tagihan PLN ${c.name}',
        customerNo: id,
        customerName: c.name,
        fromAccountId: flow.fromAccountId,
        nominal: b.amount,
        admin: plnBillAdmin,
        confirmRows: rows,
        receiptRows: [...rows, ('Nominal', formatRupiah(b.amount)), ('Biaya Admin', formatRupiah(plnBillAdmin))],
        footer: _footerPln,
      ),
    );
    context.push('/bill/confirm');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const JcAppBar(title: 'Pascabayar'),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const BillSourceField(),
            _PlnIdField(controller: _id, label: 'ID Pelanggan', onChanged: () => setState(() {})),
            const SizedBox(height: 24),
            Center(
              child: JcButton(
                label: 'Lanjut',
                style: JcButtonStyle.outline,
                width: 180,
                loading: _checking,
                enabled: _id.text.length >= 9,
                onTap: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
