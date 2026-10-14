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
import '../../widgets/bottom_sheet_frame.dart';
import '../../widgets/coming_soon_sheet.dart';
import '../../widgets/jc_app_bar.dart';
import '../../widgets/jc_button.dart';
import '../../widgets/jc_popup.dart';
import '../transfer/transfer_widgets.dart';
import 'bill_widgets.dart';
import 'pulsa_screen.dart';

const _callCenter = 'Untuk Keluhan Hubungi Call Center Bank Jatim 14044';

// ───────────────────────── PDAM ─────────────────────────

class PdamScreen extends StatefulWidget {
  const PdamScreen({super.key});
  @override
  State<PdamScreen> createState() => _PdamScreenState();
}

class _PdamScreenState extends State<PdamScreen> {
  final _id = TextEditingController();
  String? _region;
  bool _checking = false;

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  Future<void> _pickRegion() async {
    FocusScope.of(context).unfocus();
    final r = await context.push<String>('/bill/pdam/wilayah');
    if (r != null) setState(() => _region = r);
  }

  Future<void> _next() async {
    FocusScope.of(context).unfocus();
    final id = _id.text.trim();
    final err = validatePdamId(id);
    if (err != null) {
      await showJcPopup(context, message: err);
      return;
    }
    setState(() => _checking = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _checking = false);
    final region = _region!;
    final b = pdamBill(region, id);
    final flow = context.read<BillFlow>();
    flow.setDraft(
      BillDraft(
        draftId: context.read<DemoStore>().newDraftId(),
        category: TxnCategory.pembayaran,
        billerKey: 'pdam',
        jenis: 'PDAM',
        receiptTitle: 'Pembayaran PDAM',
        receiptSubtitle: '${b.name} – $region',
        historyLine: 'PDAM $region',
        customerNo: id,
        customerName: b.name,
        fromAccountId: flow.fromAccountId,
        nominal: b.amount,
        admin: pdamAdmin,
        totalLabel: 'Total',
        confirmRows: [('ID Pelanggan', id), ('Nama', b.name), ('Wilayah', region), ('Jumlah tagihan', '${b.months.length} Bulan')],
        rincian: [
          for (final m in b.months)
            [
              ('Periode', m.period),
              ('Pemakaian', '${m.usageM3} m3'),
              ('Stand Awal', m.standStart),
              ('Stand Akhir', m.standEnd),
              ('Tagihan TUSBUNG (K1)', formatRupiah(m.k1)),
              ('Tagihan Pasang Baru (K2)', formatRupiah(m.k2)),
              ('Tagihan PMI/PEMDA (K3)', formatRupiah(m.k3)),
              ('Denda', formatRupiah(m.denda)),
              ('Tagihan', formatRupiah(m.usage)),
            ],
        ],
        receiptRows: [
          ('ID Pelanggan', id),
          ('Nama', b.name),
          ('Wilayah', region),
          ('Periode', b.months.map((m) => m.period).join(', ')),
          ('Pemakaian', '${b.months.fold<int>(0, (s, m) => s + m.usageM3)} m3'),
          ('Nominal', formatRupiah(b.amount)),
          ('Biaya Admin', formatRupiah(pdamAdmin)),
        ],
        footer: const ['Simpan resi ini sebagai bukti pembayaran yang sah', _callCenter],
      ),
    );
    context.push('/bill/confirm');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      appBar: const JcAppBar(title: 'PDAM'),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const BillSourceField(),
            const FieldLabel('Pilih Wilayah'),
            SelectField(
              key: const ValueKey('field-region'),
              text: _region ?? 'Pilih Wilayah Anda',
              placeholder: _region == null,
              onTap: _pickRegion,
            ),
            const FieldLabel('ID Pelanggan'),
            TextField(
              key: const ValueKey('field-pdam'),
              controller: _id,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(20)],
              onChanged: (_) => setState(() {}),
              style: AppText.body.copyWith(color: p.text, letterSpacing: 1),
              decoration: billInputDecoration(p, 'Masukkan ID Pelanggan'),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${_id.text.length}/20 Numerik',
                textAlign: TextAlign.right,
                style: AppText.caption.copyWith(color: p.textMuted),
              ),
            ),
            RecentBills(
              billerKey: 'pdam',
              title: 'Pembayaran Terakhir',
              onPick: (t) => setState(() {
                _id.text = t.toNumber;
                _region = t.historyLine?.replaceFirst('PDAM ', '');
              }),
            ),
            const SizedBox(height: 24),
            Center(
              child: JcButton(
                label: 'Lanjut',
                style: JcButtonStyle.outline,
                width: 180,
                loading: _checking,
                enabled: _region != null && _id.text.isNotEmpty,
                onTap: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Daftar Wilayah PDAM (dengan pencarian) → pop(nama wilayah).
class PdamRegionScreen extends StatefulWidget {
  const PdamRegionScreen({super.key});
  @override
  State<PdamRegionScreen> createState() => _PdamRegionScreenState();
}

class _PdamRegionScreenState extends State<PdamRegionScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final list = pdamRegions.where((r) => r.toLowerCase().contains(_q.toLowerCase())).toList();
    return Scaffold(
      appBar: const JcAppBar(title: 'PDAM'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: cardDeco(p),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _q = v),
                    style: AppText.label.copyWith(color: p.text, fontSize: 13),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: 'Temukan PDAM',
                      hintStyle: AppText.label.copyWith(color: p.textMuted, fontSize: 13),
                    ),
                  ),
                ),
                Icon(Icons.search_rounded, color: p.primary),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
            decoration: cardDeco(p, radius: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Daftar Wilayah PDAM', style: AppText.bodyBold.copyWith(color: p.text)),
                const SizedBox(height: 6),
                for (final (i, r) in list.indexed)
                  StaggerIn(
                    index: i,
                    delayStep: const Duration(milliseconds: 30),
                    offsetY: .2,
                    child: Pressable(
                      scale: .98,
                      onTap: () => context.pop(r),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: p.divider)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: p.divider),
                              child: Icon(Icons.water_drop_outlined, size: 18, color: p.textBody),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                r,
                                style: AppText.label.copyWith(color: p.text, fontWeight: FontWeight.w600),
                              ),
                            ),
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

// ───────────────────────── BPJS ─────────────────────────

class BpjsMenuScreen extends StatelessWidget {
  const BpjsMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      appBar: const JcAppBar(title: 'BPJS'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            decoration: cardDeco(p, radius: 14),
            child: Row(
              children: [
                for (final (i, it) in [
                  ('Kesehatan', Icons.health_and_safety_rounded, '/bill/bpjs/kesehatan'),
                  ('Ketenagakerjaan', Icons.engineering_rounded, null),
                ].indexed)
                  SizedBox(
                    width: 96,
                    child: StaggerIn(
                      index: i,
                      child: Pressable(
                        key: ValueKey('bpjs-${it.$1}'),
                        scale: .92,
                        onTap: () => it.$3 == null ? showComingSoon(context, 'BPJS ${it.$1}') : context.push(it.$3!),
                        child: Column(
                          children: [
                            BillerTile(icon: it.$2, color: p.accents[3], size: 50, dimmed: it.$3 == null),
                            const SizedBox(height: 6),
                            Text(it.$1, style: AppText.caption.copyWith(color: p.text, fontSize: 11)),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          RecentBills(billerKey: 'bpjs', title: 'Bayar Lagi', onPick: (_) => context.push('/bill/bpjs/kesehatan')),
        ],
      ),
    );
  }
}

class BpjsFormScreen extends StatefulWidget {
  const BpjsFormScreen({super.key});
  @override
  State<BpjsFormScreen> createState() => _BpjsFormScreenState();
}

class _BpjsFormScreenState extends State<BpjsFormScreen> {
  final _va = TextEditingController();
  int? _months;
  bool _checking = false;

  @override
  void dispose() {
    _va.dispose();
    super.dispose();
  }

  Future<void> _pickMonths() async {
    FocusScope.of(context).unfocus();
    final p = context.pal;
    final m = await showJcSheet<int>(
      context,
      title: 'Jumlah Bulan (Periode)',
      builder: (ctx) => GridView.count(
        shrinkWrap: true,
        crossAxisCount: 4,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.6,
        children: [
          for (var i = 1; i <= 12; i++)
            Pressable(
              key: ValueKey('month-$i'),
              onTap: () => Navigator.of(ctx).pop(i),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == _months ? p.primary : p.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: i == _months ? p.primary : p.border),
                ),
                child: Text(i.toString().padLeft(2, '0'), style: AppText.bodyBold.copyWith(color: i == _months ? p.onPrimary : p.text)),
              ),
            ),
        ],
      ),
    );
    if (m != null) setState(() => _months = m);
  }

  Future<void> _next() async {
    FocusScope.of(context).unfocus();
    final va = _va.text.trim();
    final err = validateBpjsVa(va);
    if (err != null) {
      await showJcPopup(context, message: err);
      return;
    }
    setState(() => _checking = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _checking = false);
    final b = bpjsBill(va, _months!);
    final flow = context.read<BillFlow>();
    final mm = b.months.toString().padLeft(2, '0');
    final pp = b.participants.toString().padLeft(2, '0');
    flow.setDraft(
      BillDraft(
        draftId: context.read<DemoStore>().newDraftId(),
        category: TxnCategory.pembayaran,
        billerKey: 'bpjs',
        jenis: 'BPJS Kesehatan',
        receiptTitle: 'Pembayaran BPJS',
        receiptSubtitle: 'BPJS Kesehatan – ${b.name}',
        historyLine: 'BPJS Kesehatan ${b.name}',
        customerNo: va,
        customerName: b.name,
        fromAccountId: flow.fromAccountId,
        nominal: b.total,
        admin: bpjsAdmin,
        confirmRows: [
          ('No Virtual Account', va),
          ('Nama', b.name),
          ('Jumlah Bulan (Periode)', mm),
          ('Total Peserta', pp),
          ('Jumlah Iuran Bulan Ini', formatRupiah(b.perMonth)),
          ('Total Jumlah Iuran', formatRupiah(b.total)),
        ],
        receiptRows: [
          ('No Virtual Account', va),
          ('Nama', b.name),
          ('Jumlah Bulan (Periode)', mm),
          ('Total Peserta', pp),
          ('Nominal', formatRupiah(b.total)),
          ('Biaya Admin', formatRupiah(bpjsAdmin)),
        ],
        footer: const ['BPJS Kesehatan menyatakan resi ini sebagai bukti pembayaran yang sah', _callCenter],
      ),
    );
    context.push('/bill/confirm');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      appBar: const JcAppBar(title: 'BPJS'),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const BillSourceField(),
            const FieldLabel('No Virtual Account'),
            TextField(
              key: const ValueKey('field-va'),
              controller: _va,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16)],
              onChanged: (_) => setState(() {}),
              style: AppText.body.copyWith(color: p.text, letterSpacing: 1),
              decoration: billInputDecoration(p, 'Masukkan No Virtual Account'),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '16 digit, diawali 88888',
                textAlign: TextAlign.right,
                style: AppText.caption.copyWith(color: p.textMuted),
              ),
            ),
            const FieldLabel('Jumlah Bulan (Periode)'),
            SelectField(
              key: const ValueKey('field-months'),
              text: _months == null ? 'Pilih Jumlah Bulan' : '${_months!.toString().padLeft(2, '0')} Bulan',
              placeholder: _months == null,
              onTap: _pickMonths,
            ),
            const SizedBox(height: 24),
            Center(
              child: JcButton(
                label: 'Lanjut',
                style: JcButtonStyle.outline,
                width: 180,
                loading: _checking,
                enabled: _va.text.isNotEmpty && _months != null,
                onTap: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
