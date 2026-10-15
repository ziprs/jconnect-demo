import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/money.dart';
import '../../domain/models.dart';
import '../../domain/tax.dart';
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
import '../bill/bill_widgets.dart';
import '../bill/pulsa_screen.dart';
import '../transfer/transfer_widgets.dart';

const _footerSah = 'Struk ini adalah bukti pembayaran yang sah. Untuk keluhan dan info lebih lanjut hubungi Call Center Bank Jatim 14044';
const _footerTerimaKasih = 'Terima kasih sudah menggunakan mobile banking Bank Jatim';
const _bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

String _tanggal(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Argumen alur PBB (wilayah + NOP opsional untuk isi otomatis).
class PbbArgs {
  const PbbArgs(this.region, [this.nop]);
  final String region;
  final String? nop;
}

// ───────────────────────── Menu Pajak ─────────────────────────

const _pajakItems = <(String, IconData, String?)>[
  ('PBB', Icons.home_work_outlined, '/pajak/pbb'),
  ('PKB', Icons.directions_car_outlined, '/pajak/pkb'),
  ('PDL', Icons.percent_rounded, null),
  ('Uji Kir', Icons.fact_check_outlined, null),
  ('Retribusi Parkir', Icons.local_parking_rounded, null),
  ('Retribusi Pasar', Icons.storefront_outlined, null),
  ('Retribusi Sampah', Icons.delete_outline_rounded, null),
  ('Retribusi Pariwisata', Icons.photo_outlined, null),
  ('Retribusi e-Setoran', Icons.volunteer_activism_outlined, null),
  ('Retribusi IMB', Icons.apartment_outlined, null),
  ('MPN', Icons.send_outlined, null),
];

/// Ubin abu bergaya 3D untuk sub-menu Pajak.
class GreyTile extends StatelessWidget {
  const GreyTile(this.icon, {super.key, this.size = 56});
  final IconData icon;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF7F7F9), Color(0xFFDCDDE2)]),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: .12), blurRadius: 8, offset: const Offset(0, 4)),
        const BoxShadow(color: Colors.white, blurRadius: 4, offset: Offset(-2, -2)),
      ],
    ),
    child: Icon(icon, color: const Color(0xFF5F6066), size: size * .5),
  );
}

class PajakMenuScreen extends StatelessWidget {
  const PajakMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final store = context.watch<DemoStore>();
    // riwayat pajak sesi ini dulu, lalu contoh
    final seen = <String>{};
    final recent = <(String, String, String)>[
      for (final t in store.txns)
        if ((t.billerKey == 'pbb' || t.billerKey == 'pkb') && seen.add('${t.billerKey}|${t.toNumber}'))
          (t.billerKey!, t.historyLine ?? '', t.toNumber),
      for (final (region, nop) in pajakContohTerakhir)
        if (seen.add('pbb|$nop')) ('pbb', 'PBB $region', nop),
    ].take(5).toList();
    return Scaffold(
      appBar: const JcAppBar(title: 'Pajak'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(8, 18, 8, 6),
            decoration: cardDeco(p, radius: 18),
            child: Wrap(
              runSpacing: 14,
              children: [
                for (final (i, (label, icon, route)) in _pajakItems.indexed)
                  FractionallySizedBox(
                    widthFactor: .25,
                    child: StaggerIn(
                      index: i,
                      delayStep: const Duration(milliseconds: 22),
                      child: Pressable(
                        key: ValueKey('pajak-$label'),
                        scale: .92,
                        onTap: () => route == null ? showComingSoon(context, label) : context.push(route),
                        child: Column(
                          children: [
                            GreyTile(icon),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 30,
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                style: AppText.label.copyWith(color: p.text, fontSize: 10.5, fontWeight: FontWeight.w600, height: 1.25),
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
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Text('Pembayaran Terakhir', style: AppText.title.copyWith(color: p.text)),
              ),
              Pressable(
                onTap: () => showComingSoon(context, 'Atur Pembayaran Terakhir'),
                child: Text('Atur', style: AppText.labelBold.copyWith(color: p.primary)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final (i, (key, line, no)) in recent.indexed)
            for (final title in [line.replaceFirst(RegExp(r'^(PBB|PKB) '), '')])
              StaggerIn(
                index: i + 4,
                child: Pressable(
                  key: ValueKey('pajak-recent-$no'),
                  scale: .98,
                  onTap: () {
                    if (key == 'pbb') {
                      context.push('/pajak/pbb/form', extra: PbbArgs(title, no));
                    } else {
                      context.push('/pajak/pkb/esamsat/form', extra: no);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: p.divider),
                          child: Text(title.isEmpty ? '?' : title[0], style: AppText.title.copyWith(color: p.primary)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: AppText.bodyBold.copyWith(color: p.text)),
                              Text(no, style: AppText.label.copyWith(color: p.text, letterSpacing: .5)),
                            ],
                          ),
                        ),
                        Pressable(
                          key: ValueKey('pajak-fav-$no'),
                          onTap: () => store.toggleBillFavorite(key, no),
                          child: Icon(
                            store.isBillFavorite(key, no) ? Icons.star_rounded : Icons.star_border_rounded,
                            color: p.gold,
                            size: 30,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

// ───────────────────────── PBB ─────────────────────────

/// Daftar Wilayah PBB (dengan pencarian) → form PBB.
class PbbRegionScreen extends StatefulWidget {
  const PbbRegionScreen({super.key});
  @override
  State<PbbRegionScreen> createState() => _PbbRegionScreenState();
}

class _PbbRegionScreenState extends State<PbbRegionScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final list = pbbRegions.where((r) => r.toLowerCase().contains(_q.toLowerCase())).toList();
    return Scaffold(
      appBar: const JcAppBar(title: 'PBB'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: cardDeco(p, radius: 14),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('pbb-search'),
                    onChanged: (v) => setState(() => _q = v),
                    style: AppText.label.copyWith(color: p.text, fontSize: 13),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: 'Temukan Wilayah',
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
            decoration: cardDeco(p, radius: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Daftar Wilayah PBB', style: AppText.title.copyWith(color: p.text)),
                const SizedBox(height: 6),
                for (final (i, r) in list.indexed)
                  StaggerIn(
                    index: i,
                    delayStep: const Duration(milliseconds: 14),
                    child: Pressable(
                      key: ValueKey('pbb-region-$r'),
                      scale: .98,
                      onTap: () => context.push('/pajak/pbb/form', extra: PbbArgs(r)),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          border: i == list.length - 1 ? null : Border(bottom: BorderSide(color: p.divider)),
                        ),
                        child: Row(
                          children: [
                            const GreyTile(Icons.home_work_outlined, size: 38),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(r, style: AppText.label.copyWith(color: p.text, fontSize: 13)),
                            ),
                            Icon(Icons.chevron_right_rounded, color: p.textMuted),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'Wilayah tidak ditemukan',
                      textAlign: TextAlign.center,
                      style: AppText.label.copyWith(color: p.textMuted),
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

/// Form PBB: Rekening Sumber, Wilayah, No Objek Pajak (NOP).
class PbbFormScreen extends StatefulWidget {
  const PbbFormScreen({super.key, required this.args});
  final PbbArgs args;
  @override
  State<PbbFormScreen> createState() => _PbbFormScreenState();
}

class _PbbFormScreenState extends State<PbbFormScreen> {
  late final _nop = TextEditingController(text: widget.args.nop ?? '');
  late String _region = widget.args.region;
  bool _checking = false;

  @override
  void dispose() {
    _nop.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    FocusScope.of(context).unfocus();
    final nop = _nop.text.trim();
    final err = validateNop(nop);
    if (err != null) {
      await showJcPopup(context, message: err);
      return;
    }
    setState(() => _checking = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _checking = false);
    context.push('/pajak/pbb/periode', extra: PbbArgs(_region, nop));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      appBar: const JcAppBar(title: 'PBB'),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const BillSourceField(),
            const FieldLabel('Wilayah'),
            SelectField(
              key: const ValueKey('field-pbb-region'),
              text: _region,
              onTap: () async {
                final r = await showModalBottomSheet<String>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: p.surface,
                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                  builder: (ctx) => SizedBox(
                    height: MediaQuery.sizeOf(ctx).height * .6,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text('Pilih Wilayah', style: AppText.title.copyWith(color: p.text)),
                        for (final r in pbbRegions)
                          ListTile(
                            dense: true,
                            title: Text(r, style: AppText.label.copyWith(color: p.text, fontSize: 13)),
                            trailing: r == _region ? Icon(Icons.check_rounded, color: p.primary) : null,
                            onTap: () => Navigator.of(ctx).pop(r),
                          ),
                      ],
                    ),
                  ),
                );
                if (r != null) setState(() => _region = r);
              },
            ),
            const FieldLabel('No Objek Pajak (NOP)'),
            TextField(
              key: const ValueKey('field-nop'),
              controller: _nop,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(18)],
              onChanged: (_) => setState(() {}),
              style: AppText.body.copyWith(color: p.text, letterSpacing: 1),
              decoration: billInputDecoration(p, 'Masukkan NOP'),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${_nop.text.length}/18 Numerik',
                textAlign: TextAlign.right,
                style: AppText.caption.copyWith(color: p.textMuted),
              ),
            ),
            const SizedBox(height: 26),
            Center(
              child: JcButton(
                label: 'Lanjut',
                style: JcButtonStyle.outline,
                width: 180,
                loading: _checking,
                enabled: _nop.text.isNotEmpty,
                onTap: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Silahkan pilih periode pajak yang akan anda bayar" — periode bercentang, bisa dibuka rinciannya.
class PbbPeriodScreen extends StatefulWidget {
  const PbbPeriodScreen({super.key, required this.args});
  final PbbArgs args;
  @override
  State<PbbPeriodScreen> createState() => _PbbPeriodScreenState();
}

class _PbbPeriodScreenState extends State<PbbPeriodScreen> {
  late final PbbBill _bill = pbbBill(widget.args.region, widget.args.nop!, now: DateTime.now());
  final Set<int> _picked = {};
  late final Set<int> _open = {_bill.periods.first.year};

  void _next() {
    final now = DateTime.now();
    final nop = widget.args.nop!;
    final region = widget.args.region;
    final periods = [
      for (final p in _bill.periods)
        if (_picked.contains(p.year)) p,
    ];
    final nominal = periods.fold<int>(0, (s, p) => s + p.total);
    final tahun = periods.map((p) => '${p.year}').join(', ');
    final periodeBayar = '${_bulan[now.month - 1]}/${now.year}';
    final flow = context.read<BillFlow>();
    flow.setDraft(
      BillDraft(
        draftId: context.read<DemoStore>().newDraftId(),
        category: TxnCategory.pembayaran,
        billerKey: 'pbb',
        jenis: 'PBB',
        receiptTitle: 'Pembayaran PBB',
        receiptSubtitle: '${_bill.name} - $region',
        historyLine: 'PBB $region',
        customerNo: nop,
        customerName: _bill.name,
        fromAccountId: flow.fromAccountId,
        nominal: nominal,
        admin: pbbAdmin,
        confirmRows: [
          ('No Objek Pajak', nop),
          ('Nama', _bill.name),
          ('Kelurahan', _bill.kelurahan),
          ('Wilayah', region),
          ('Jumlah Tunggakan', '${periods.length} Tahun'),
          ('Tahun Pajak', tahun),
          ('Periode Bayar', periodeBayar),
        ],
        rincian: [
          for (final p in periods)
            [
              ('Periode', '${p.year}'),
              ('Pokok Pajak', formatRupiah(p.pokok)),
              ('Denda', formatRupiah(p.denda)),
              ('Total Pajak', formatRupiah(p.total)),
            ],
        ],
        receiptRows: [
          ('Kode Pengesahan', pbbKodePengesahan(nop, periods.first.year)),
          ('§', 'Detail Objek Pajak'),
          ('No Objek Pajak', nop),
          ('Nama', _bill.name),
          ('Kelurahan', _bill.kelurahan),
          ('Wilayah', region),
          ('Jumlah Tunggakan', '${periods.length} Tahun'),
          ('Tahun Pajak', tahun),
          ('Periode Bayar', periodeBayar),
          ('§', 'Rincian Tagihan'),
          for (final p in periods) ('Periode ${p.year}', formatRupiah(p.total)),
          ('Nominal', formatRupiah(nominal)),
          ('Biaya Admin', formatRupiah(pbbAdmin)),
        ],
        footer: const [_footerSah, _footerTerimaKasih],
      ),
    );
    context.push('/bill/confirm');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final total = _bill.periods.where((x) => _picked.contains(x.year)).fold<int>(0, (s, x) => s + x.total);
    return Scaffold(
      appBar: const JcAppBar(title: 'PBB'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text('Silahkan pilih periode pajak yang akan anda bayar', style: AppText.bodyBold.copyWith(color: p.text)),
          const SizedBox(height: 4),
          Text('${_bill.name} · ${widget.args.region}', style: AppText.label.copyWith(color: p.textMuted)),
          const SizedBox(height: 12),
          for (final (i, x) in _bill.periods.indexed)
            StaggerIn(
              index: i,
              child: Container(
                key: ValueKey('pbb-periode-${x.year}'),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(color: p.divider, borderRadius: BorderRadius.circular(10)),
                child: Column(
                  children: [
                    Pressable(
                      scale: .99,
                      onTap: () => setState(() => _open.contains(x.year) ? _open.remove(x.year) : _open.add(x.year)),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
                        child: Row(
                          children: [
                            Checkbox(
                              key: ValueKey('pbb-cek-${x.year}'),
                              value: _picked.contains(x.year),
                              activeColor: p.primary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                              onChanged: (v) => setState(() => v == true ? _picked.add(x.year) : _picked.remove(x.year)),
                            ),
                            Expanded(
                              child: Text('Periode ${x.year}', style: AppText.body.copyWith(color: p.text)),
                            ),
                            AnimatedRotation(
                              turns: _open.contains(x.year) ? .5 : 0,
                              duration: const Duration(milliseconds: 200),
                              child: Icon(Icons.keyboard_arrow_down_rounded, color: p.text),
                            ),
                          ],
                        ),
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: !_open.contains(x.year)
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: Column(
                                children: [
                                  for (final (k, v) in [('Pokok Pajak', x.pokok), ('Denda', x.denda), ('Total Pajak', x.total)])
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 3),
                                      child: Row(
                                        children: [
                                          Text(k, style: AppText.label.copyWith(color: p.text, fontSize: 13)),
                                          const Spacer(),
                                          Text(formatRupiah(v), style: AppText.label.copyWith(color: p.text, fontSize: 13)),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          if (_picked.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Text('Total ${_picked.length} periode', style: AppText.label.copyWith(color: p.textBody)),
                  const Spacer(),
                  Text(formatRupiah(total), style: AppText.title.copyWith(color: p.text)),
                ],
              ),
            ).animate().fadeIn(),
          const SizedBox(height: 22),
          Center(
            child: JcButton(label: 'Lanjut', style: JcButtonStyle.outline, width: 180, enabled: _picked.isNotEmpty, onTap: _next),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── PKB ─────────────────────────

class _ListMenuScreen extends StatelessWidget {
  const _ListMenuScreen({required this.title, required this.heading, required this.items});
  final String title;
  final String? heading;
  final List<(String, IconData, String?)> items;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      appBar: JcAppBar(title: title),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
            decoration: cardDeco(p, radius: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (heading != null) ...[Text(heading!, style: AppText.title.copyWith(color: p.text)), const SizedBox(height: 6)],
                for (final (i, (label, icon, route)) in items.indexed)
                  StaggerIn(
                    index: i,
                    child: Pressable(
                      key: ValueKey('list-$label'),
                      scale: .98,
                      onTap: () => route == null ? showComingSoon(context, label) : context.push(route),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: p.divider)),
                        ),
                        child: Row(
                          children: [
                            GreyTile(icon, size: 40),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(label, style: AppText.label.copyWith(color: p.text, fontSize: 13)),
                            ),
                            route == null
                                ? Text('Segera', style: AppText.caption.copyWith(color: p.textMuted))
                                : Icon(Icons.chevron_right_rounded, color: p.textMuted),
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

/// Daftar PKB: e-Samsat Jatim (aktif), SIGNAL (segera).
class PkbMenuScreen extends StatelessWidget {
  const PkbMenuScreen({super.key});
  @override
  Widget build(BuildContext context) => const _ListMenuScreen(
    title: 'PKB',
    heading: 'Daftar PKB',
    items: [('e-Samsat Jatim', Icons.directions_car_outlined, '/pajak/pkb/esamsat'), ('SIGNAL', Icons.verified_outlined, null)],
  );
}

/// E-Samsat Jatim: Input Nomor Polisi (aktif), Pembaharuan Status (segera).
class EsamsatMenuScreen extends StatelessWidget {
  const EsamsatMenuScreen({super.key});
  @override
  Widget build(BuildContext context) => const _ListMenuScreen(
    title: 'E-Samsat Jatim',
    heading: null,
    items: [('Input Nomor Polisi', Icons.pin_outlined, '/pajak/pkb/esamsat/form'), ('Pembaharuan Status', Icons.sync_rounded, null)],
  );
}

/// Form E-SAMSAT JATIM: NOPOL A/B/C, Nomor Mesin, NIK, Nomor HP, Email + petunjuk pembayaran.
class EsamsatFormScreen extends StatefulWidget {
  const EsamsatFormScreen({super.key, this.nopol});

  /// Isi otomatis dari "Pembayaran Terakhir" (mis. "L 381 H").
  final String? nopol;
  @override
  State<EsamsatFormScreen> createState() => _EsamsatFormScreenState();
}

class _EsamsatFormScreenState extends State<EsamsatFormScreen> {
  final _a = TextEditingController(), _b = TextEditingController(), _c = TextEditingController();
  final _mesin = TextEditingController(), _nik = TextEditingController(), _hp = TextEditingController(), _email = TextEditingController();
  bool _help = true;
  bool _checking = false;

  List<TextEditingController> get _all => [_a, _b, _c, _mesin, _nik, _hp, _email];

  @override
  void initState() {
    super.initState();
    final parts = widget.nopol?.split(' ');
    if (parts != null && parts.length >= 2) {
      _a.text = parts[0];
      _b.text = parts[1];
      _c.text = parts.length > 2 ? parts[2] : '';
    }
  }

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  void _fillExample() => setState(() {
    _a.text = 'L';
    _b.text = '381';
    _c.text = 'H';
    _mesin.text = 'JM31E1234567';
    _nik.text = '3578019999990001'; // tanggal lahir 99/99/99 — mustahil, jelas fiktif
    _hp.text = '081200000000';
    _email.text = 'prita.maharani@example.com';
  });

  Future<void> _next() async {
    FocusScope.of(context).unfocus();
    final err =
        validateNopol(_a.text, _b.text, _c.text) ??
        validateEngine(_mesin.text.trim()) ??
        validateNik(_nik.text.trim()) ??
        (_hp.text.trim().length < 9 || _hp.text.trim().length > 13 ? 'Nomor Handphone Minimal 9, Maksimal 13 Numerik' : null) ??
        validateEmail(_email.text.trim());
    if (err != null) {
      await showJcPopup(context, message: err);
      return;
    }
    setState(() => _checking = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _checking = false);
    final b = pkbBill(_a.text, _b.text, _c.text, now: DateTime.now());
    final mesin = _mesin.text.trim().toUpperCase();
    final nik = _nik.text.trim(), hp = _hp.text.trim(), email = _email.text.trim();
    final kendaraan = <(String, String)>[
      ('No Polisi', b.nopol),
      ('Nama Pemilik Kendaraan', b.owner),
      ('Nomor Mesin', mesin),
      ('Jenis Kendaraan', b.jenis),
      ('Merk', b.merk),
      ('Warna Kendaraan', b.warna),
      ('Type', b.type),
      ('Tahun Pembuatan', '${b.tahun}'),
      ('Tanggal Masa PKB', _tanggal(b.masaPkb)),
    ];
    final rincian = <(String, String)>[
      ('PKB Pokok', formatRupiah(b.pkbPokok)),
      ('PKB Denda', formatRupiah(b.pkbDenda)),
      ('PKB Bunga', formatRupiah(b.pkbBunga)),
      ('Progresif', formatRupiah(b.progresif)),
      ('JR Pokok', formatRupiah(b.jrPokok)),
      ('JR Denda', formatRupiah(b.jrDenda)),
      ('Parkir Pokok', formatRupiah(b.parkir)),
      ('PNBP', formatRupiah(b.pnbp)),
    ];
    final flow = context.read<BillFlow>();
    flow.setDraft(
      BillDraft(
        draftId: context.read<DemoStore>().newDraftId(),
        category: TxnCategory.pembayaran,
        billerKey: 'pkb',
        jenis: 'PKB',
        receiptTitle: 'Pembayaran PKB',
        receiptSubtitle: '${b.owner} - E Samsat Jatim',
        historyLine: 'PKB ${b.nopol}',
        customerNo: b.nopol,
        customerName: b.owner,
        fromAccountId: flow.fromAccountId,
        nominal: b.nominal,
        admin: pkbAdmin,
        totalLabel: 'Total',
        confirmRows: [
          ('NIK', nik),
          ('Nomor Handphone', hp),
          ('Email', email),
          ('§', 'Identitas Kendaraan'),
          ...kendaraan,
          ('§', 'Rincian Pembayaran'),
          ...rincian,
        ],
        receiptRows: [
          ('Bukti Bayar', '-'),
          ('NIK', maskMiddle(nik, 4, 4)),
          ('No Handphone', maskMiddle(hp, 4, 4)),
          ('Email', email),
          ('§', 'Identitas Kendaraan'),
          ...kendaraan,
          ('§', 'Rincian Pembayaran'),
          ...rincian,
          ('Biaya Admin', formatRupiah(pkbAdmin)),
        ],
        footer: const [_footerSah, _footerTerimaKasih],
      ),
    );
    context.push('/bill/confirm');
  }

  Widget _field(String key, TextEditingController c, String hint, {TextInputType? type, List<TextInputFormatter>? fmt, bool caps = false}) {
    final p = context.pal;
    return TextField(
      key: ValueKey(key),
      controller: c,
      keyboardType: type,
      textCapitalization: caps ? TextCapitalization.characters : TextCapitalization.none,
      inputFormatters: fmt,
      onChanged: (_) => setState(() {}),
      style: AppText.body.copyWith(color: p.text),
      decoration: billInputDecoration(p, hint),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final letters = [FilteringTextInputFormatter.allow(RegExp('[A-Za-z]'))];
    final filled = _all.where((c) => c != _c).every((c) => c.text.trim().isNotEmpty);
    return Scaffold(
      appBar: const JcAppBar(title: 'E-SAMSAT JATIM'),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Pressable(
                key: const ValueKey('esamsat-contoh'),
                onTap: _fillExample,
                child: Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: p.primarySoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: p.primary.withValues(alpha: .4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_fix_high_rounded, size: 16, color: p.primary),
                      const SizedBox(width: 6),
                      Text('Isi data contoh', style: AppText.labelBold.copyWith(color: p.primary)),
                    ],
                  ),
                ),
              ),
            ),
            const BillSourceField(),
            const FieldLabel('NOPOL'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (label, key, c, fmt, type) in [
                  ('Nopol A', 'field-nopol-a', _a, [...letters, LengthLimitingTextInputFormatter(2)], TextInputType.text),
                  (
                    'Nopol B',
                    'field-nopol-b',
                    _b,
                    [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                    TextInputType.number,
                  ),
                  ('Nopol C', 'field-nopol-c', _c, [...letters, LengthLimitingTextInputFormatter(3)], TextInputType.text),
                ]) ...[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: AppText.caption.copyWith(color: p.textBody, fontSize: 11)),
                        const SizedBox(height: 4),
                        _field(key, c, label == 'Nopol B' ? 'Angka' : 'Huruf', type: type, fmt: fmt, caps: true),
                      ],
                    ),
                  ),
                  if (label != 'Nopol C') const SizedBox(width: 10),
                ],
              ],
            ),
            const FieldLabel('Nomor Mesin'),
            _field('field-mesin', _mesin, 'Masukkan Nomor Mesin', caps: true, fmt: [LengthLimitingTextInputFormatter(20)]),
            const FieldLabel('NIK'),
            _field(
              'field-nik',
              _nik,
              'Masukkan NIK',
              type: TextInputType.number,
              fmt: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16)],
            ),
            const FieldLabel('Nomor Hp'),
            _field(
              'field-hp',
              _hp,
              'Masukkan Nomor Handphone',
              type: TextInputType.phone,
              fmt: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(13)],
            ),
            const FieldLabel('Email'),
            _field('field-email', _email, 'Masukkan Email', type: TextInputType.emailAddress),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              child: !_help
                  ? const SizedBox(width: double.infinity)
                  : Container(
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.fromLTRB(14, 10, 10, 14),
                      decoration: BoxDecoration(color: p.divider, borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text('Petunjuk pembayaran', style: AppText.bodyBold.copyWith(color: p.text)),
                              ),
                              Pressable(
                                onTap: () => setState(() => _help = false),
                                child: Icon(Icons.cancel_presentation_rounded, color: p.danger, size: 22),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          for (final (i, t) in const [
                            'Nopol A adalah keterangan kode wilayah berupa 1/2 digit huruf pertama pada plat nomor',
                            'Nopol B adalah keterangan nomor kendaraan berupa maksimal 4 digit angka pada plat nomor kendaraan',
                            'Nopol C adalah keterangan kode Sub Wilayah yang terdiri dari 2-3 digit huruf terakhir pada plat nomor',
                            'Nomor mesin adalah nomor yang tertera pada kartu STNK dan terdiri dari huruf dan angka',
                            'NIK adalah nomor ID pada KTP/Kartu Keluarga yang terdiri dari 16 digit angka',
                            'Nomor Hp yang dimasukkan harus nomor HP yang masih aktif',
                          ].indexed)
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text('${i + 1}. $t', style: AppText.label.copyWith(color: p.textBody, height: 1.35)),
                            ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 24),
            Center(
              child: JcButton(
                key: const ValueKey('esamsat-lanjut'),
                label: 'Lanjut',
                style: JcButtonStyle.outline,
                width: 180,
                loading: _checking,
                enabled: filled,
                onTap: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
