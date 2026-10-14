import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/demo_seed.dart';
import '../../domain/lifestyle.dart';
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
import '../bill/bill_widgets.dart';
import '../transfer/transfer_widgets.dart';

IconData _icon(String n) => switch (n) {
  'park' => Icons.attractions_rounded,
  'pets' => Icons.pets_rounded,
  'dino' => Icons.cruelty_free_rounded,
  'car' => Icons.directions_car_filled_rounded,
  'night' => Icons.nightlife_rounded,
  'eco' => Icons.eco_rounded,
  _ => Icons.place_rounded,
};

const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
String _dateLabel(DateTime d) => '${_hari[d.weekday - 1]}, ${d.day} ${_bulan[d.month - 1]} ${d.year}';

/// Hub Gaya Hidup.
class LifestyleScreen extends StatelessWidget {
  const LifestyleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final items = [
      ('Event', Icons.confirmation_number_rounded, null),
      ('Tiket Pesawat', Icons.flight_rounded, null),
      ('Hotel', Icons.hotel_rounded, null),
      ('Kereta Api', Icons.train_rounded, null),
      ('Kapal PELNI', Icons.directions_boat_rounded, null),
      ('Kapal Maruti & Glory', Icons.sailing_rounded, null),
      ('Tiket Wisata', Icons.attractions_rounded, '/lifestyle/wisata'),
    ];
    return Scaffold(
      appBar: const JcAppBar(title: 'Gaya Hidup'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
            decoration: cardDeco(p, radius: 16),
            child: Wrap(
              runSpacing: 14,
              children: [
                for (final (i, it) in items.indexed)
                  FractionallySizedBox(
                    widthFactor: 1 / 3,
                    child: StaggerIn(
                      index: i,
                      child: Pressable(
                        key: ValueKey('ls-${it.$1}'),
                        scale: .92,
                        onTap: () => it.$3 == null ? showComingSoon(context, it.$1) : context.push(it.$3!),
                        child: Column(
                          children: [
                            BillerTile(icon: it.$2, color: p.accents[2], size: 52, dimmed: it.$3 == null),
                            const SizedBox(height: 6),
                            SizedBox(
                              height: 30,
                              child: Text(
                                it.$1,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                style: AppText.caption.copyWith(color: p.text, fontSize: 11),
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

/// Gambar destinasi (tanpa foto): gradien warna aksen + ikon besar.
class _DestArt extends StatelessWidget {
  const _DestArt({required this.d, required this.height, this.radius = 14, this.iconSize = 56});
  final Destination d;
  final double height;
  final double radius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final c = p.accents[d.accent];
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          colors: [Color.lerp(c, p.surface, .25)!, c, Color.lerp(c, p.text, .25)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -14,
            bottom: -18,
            child: Icon(_icon(d.iconName), size: iconSize * 2.2, color: p.surface.withValues(alpha: .14)),
          ),
          Center(
            child: Icon(_icon(d.iconName), size: iconSize, color: p.onPrimary),
          ),
        ],
      ),
    );
  }
}

/// Daftar destinasi Tiket Wisata.
class WisataScreen extends StatefulWidget {
  const WisataScreen({super.key});
  @override
  State<WisataScreen> createState() => _WisataScreenState();
}

class _WisataScreenState extends State<WisataScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final list = destinations.where((d) => d.name.toLowerCase().contains(_q.toLowerCase())).toList();
    return Scaffold(
      appBar: const JcAppBar(title: 'Tiket Wisata'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 130),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(colors: [p.primary, p.accents[2]], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('JELAJAHI WISATA', style: AppText.h2.copyWith(color: p.onPrimary, letterSpacing: 1)),
                      Text('JAWA TIMUR', style: AppText.h2.copyWith(color: p.gold, letterSpacing: 1)),
                      const SizedBox(height: 4),
                      Text('Pesan tiket tanpa antre, langsung dari JConnect', style: AppText.caption.copyWith(color: p.onPrimary)),
                    ],
                  ),
                ),
                Icon(
                  Icons.travel_explore_rounded,
                  size: 64,
                  color: p.onPrimary.withValues(alpha: .9),
                ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(begin: -3, end: 3, duration: 1600.ms, curve: Curves.easeInOut),
              ],
            ),
          ).animate().fadeIn().slideY(begin: .15, end: 0),
          const SizedBox(height: 14),
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: cardDeco(p),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('wisata-search'),
                    onChanged: (v) => setState(() => _q = v),
                    style: AppText.label.copyWith(color: p.text, fontSize: 13),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: 'Cari tempat wisata',
                      hintStyle: AppText.label.copyWith(color: p.textMuted, fontSize: 13),
                    ),
                  ),
                ),
                Icon(Icons.search_rounded, color: p.primary),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('Destinasi Pilihan Untukmu', style: AppText.title.copyWith(color: p.textBody)),
          Text('Pesan tiket, langsung berangkat!', style: AppText.caption.copyWith(color: p.textMuted)),
          const SizedBox(height: 10),
          for (final (i, d) in list.indexed)
            StaggerIn(
              index: i,
              offsetY: .15,
              child: Pressable(
                key: ValueKey('dest-${d.id}'),
                scale: .98,
                onTap: () => context.push('/lifestyle/wisata/${d.id}'),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: cardDeco(p, radius: 14),
                  child: Row(
                    children: [
                      SizedBox(width: 104, child: _DestArt(d: d, height: 90, iconSize: 36)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d.name, style: AppText.bodyBold.copyWith(color: p.text)),
                            Text(d.tagline, style: AppText.caption.copyWith(color: p.textBody, fontSize: 11)),
                            const SizedBox(height: 6),
                            Text(
                              'Mulai ${formatRupiah(d.tickets.map((t) => t.price).reduce((a, b) => a < b ? a : b))}',
                              style: AppText.labelBold.copyWith(color: p.primary),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: p.textMuted),
                      const SizedBox(width: 6),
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

/// Detail destinasi: info, S&K, pilih tanggal & jenis tiket, jumlah pengunjung.
class WisataDetailScreen extends StatefulWidget {
  const WisataDetailScreen({super.key, required this.destination});
  final Destination destination;
  @override
  State<WisataDetailScreen> createState() => _WisataDetailScreenState();
}

class _WisataDetailScreenState extends State<WisataDetailScreen> {
  int _day = 0;

  DateTime get _date {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day + _day);
  }

  Future<void> _pick(TicketType t) async {
    final p = context.pal;
    var n = 1;
    final ok = await showJcSheet<bool>(
      context,
      title: 'Pilih jumlah pengunjung',
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(t.name, style: AppText.body.copyWith(color: p.text)),
                  ),
                  _Stepper(icon: Icons.remove_rounded, onTap: n > 1 ? () => set(() => n--) : null),
                  SizedBox(
                    width: 64,
                    child: Text(
                      '$n Orang',
                      key: const ValueKey('visitor-count'),
                      textAlign: TextAlign.center,
                      style: AppText.bodyBold.copyWith(color: p.text),
                    ),
                  ),
                  _Stepper(key: const ValueKey('visitor-plus'), icon: Icons.add_rounded, onTap: n < 10 ? () => set(() => n++) : null),
                ],
              ),
              const SizedBox(height: 18),
              JcButton(label: 'Tambah pengunjung', width: double.infinity, onTap: () => Navigator.of(ctx).pop(true)),
            ],
          ),
        ),
      ),
    );
    if (ok == true && mounted) {
      context.push(
        '/lifestyle/wisata/form',
        extra: WisataOrder(destination: widget.destination, ticket: t, date: _date, visitors: n),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final d = widget.destination;
    final now = DateTime.now();
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Stack(
            children: [
              _DestArt(d: d, height: 240 + MediaQuery.paddingOf(context).top, radius: 0, iconSize: 90),
              Positioned(
                left: 12,
                top: MediaQuery.paddingOf(context).top + 8,
                child: Pressable(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: p.surface),
                    child: Icon(Icons.arrow_back_rounded, color: p.text),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.city.toUpperCase(), style: AppText.caption.copyWith(color: p.textMuted, letterSpacing: .6)),
                Text(d.name.toUpperCase(), style: AppText.h2.copyWith(color: p.text)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: cardDeco(p),
                  child: Row(
                    children: [
                      Icon(Icons.schedule_rounded, color: p.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('Setiap hari, ${d.hours}', style: AppText.label.copyWith(color: p.text)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                _Expand(title: 'Deskripsi', body: [d.description]),
                _Expand(title: 'Syarat & Ketentuan', body: wisataTerms),
                const SizedBox(height: 14),
                Text('Beli Tiket', style: AppText.title.copyWith(color: p.text)),
                Text('Pilih tanggal kunjungan dan jenis tiket', style: AppText.caption.copyWith(color: p.textMuted)),
                const SizedBox(height: 10),
                SizedBox(
                  height: 58,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 7,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final dt = DateTime(now.year, now.month, now.day + i);
                      final sel = i == _day;
                      return Pressable(
                        onTap: () => setState(() => _day = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 68,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: sel ? p.primary : p.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: sel ? p.primary : p.border),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                i == 0 ? 'Hari ini' : (i == 1 ? 'Besok' : _hari[dt.weekday - 1].substring(0, 3)),
                                style: AppText.caption.copyWith(color: sel ? p.onPrimary : p.text, fontWeight: FontWeight.w700),
                              ),
                              Text(
                                '${dt.day} ${_bulan[dt.month - 1]}',
                                style: AppText.caption.copyWith(color: sel ? p.onPrimary : p.textMuted),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                for (final (i, t) in d.tickets.indexed)
                  StaggerIn(
                    index: i,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: cardDeco(p, radius: 12),
                      child: Row(
                        children: [
                          SizedBox(width: 64, child: _DestArt(d: d, height: 56, radius: 8, iconSize: 24)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t.name.toUpperCase(), style: AppText.labelBold.copyWith(color: p.text)),
                                const SizedBox(height: 4),
                                Text(formatRupiah(t.price), style: AppText.labelBold.copyWith(color: p.warning)),
                              ],
                            ),
                          ),
                          Pressable(
                            key: ValueKey('ticket-$i'),
                            onTap: () => _pick(t),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(color: p.primary, borderRadius: BorderRadius.circular(8)),
                              child: Text('Pilih tiket', style: AppText.labelBold.copyWith(color: p.onPrimary)),
                            ),
                          ),
                        ],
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

class _Stepper extends StatelessWidget {
  const _Stepper({super.key, required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
      debounce: false,
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(shape: BoxShape.circle, color: onTap == null ? p.border : p.primary),
        child: Icon(icon, color: p.onPrimary, size: 20),
      ),
    );
  }
}

class _Expand extends StatefulWidget {
  const _Expand({required this.title, required this.body});
  final String title;
  final List<String> body;
  @override
  State<_Expand> createState() => _ExpandState();
}

class _ExpandState extends State<_Expand> {
  bool _open = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: cardDeco(p),
      child: Column(
        children: [
          Pressable(
            scale: .99,
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: AppText.label.copyWith(color: p.text, fontWeight: FontWeight.w700),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? .5 : 0,
                    duration: const Duration(milliseconds: 220),
                    child: Icon(Icons.expand_more_rounded, color: p.text),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            child: _open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final b in widget.body)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              widget.body.length > 1 ? '• $b' : b,
                              style: AppText.caption.copyWith(color: p.textBody, fontSize: 11.5),
                            ),
                          ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// Form Pemesanan: data pemesan (terisi otomatis), pengunjung, ringkasan pembayaran.
class WisataFormScreen extends StatefulWidget {
  const WisataFormScreen({super.key, required this.order});
  final WisataOrder order;
  @override
  State<WisataFormScreen> createState() => _WisataFormScreenState();
}

class _WisataFormScreenState extends State<WisataFormScreen> {
  bool _agree = false;

  void _next() {
    if (!_agree) {
      showJcPopup(context, message: 'Centang persetujuan Syarat & Ketentuan terlebih dahulu');
      return;
    }
    final o = widget.order;
    final flow = context.read<BillFlow>();
    final id = context.read<DemoStore>().newDraftId();
    final code = bookingCode(id);
    final date = _dateLabel(o.date);
    final rows = <(String, String)>[
      ('Destinasi', o.destination.name),
      ('Tanggal Kunjungan', date),
      ('Jenis Tiket', o.ticket.name),
      ('Jumlah Pengunjung', '${o.visitors} Orang'),
      ('Kode Booking', code),
    ];
    flow.setDraft(
      BillDraft(
        draftId: id,
        category: TxnCategory.pembelian,
        billerKey: 'wisata',
        jenis: 'Tiket Wisata',
        receiptTitle: 'Pembelian Tiket Wisata',
        receiptSubtitle: '${o.destination.name} – $date',
        historyLine: 'Tiket ${o.destination.name}',
        customerNo: code,
        customerName: DemoSeed.customerName,
        fromAccountId: flow.fromAccountId,
        nominal: o.subtotal,
        admin: wisataServiceFee,
        confirmRows: rows,
        receiptRows: [...rows, ('Nominal', formatRupiah(o.subtotal)), ('Biaya Layanan', formatRupiah(wisataServiceFee))],
        footer: const ['Tunjukkan QR e-tiket ini di loket masuk', 'Harga tiket pada aplikasi demo adalah ilustrasi'],
        qrData: 'JCONNECT-DEMO|ETIKET|$code|TIDAK-BERLAKU',
      ),
    );
    context.push('/bill/confirm');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final o = widget.order;
    Widget field(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: AppText.caption.copyWith(color: p.textMuted)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: p.border),
              color: p.surface,
            ),
            child: Text(value, style: AppText.label.copyWith(color: p.text, fontSize: 13)),
          ),
        ],
      ),
    );
    return Scaffold(
      appBar: const JcAppBar(title: 'Form Pemesanan'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: cardDeco(p, radius: 12),
            child: Row(
              children: [
                SizedBox(width: 72, child: _DestArt(d: o.destination, height: 60, radius: 8, iconSize: 26)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(o.destination.name.toUpperCase(), style: AppText.labelBold.copyWith(color: p.text)),
                      Text('${o.ticket.name} · ${o.visitors} Orang', style: AppText.caption.copyWith(color: p.textBody, fontSize: 11)),
                      Text(_dateLabel(o.date), style: AppText.caption.copyWith(color: p.textBody, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const FieldLabel('Detail Pemesan'),
          field('Nama Lengkap', DemoSeed.customerName),
          field('Email', 'prita.maharani@contoh.id'),
          field('Nomor Ponsel', '081234567890'),
          const FieldLabel('Detail Pengunjung'),
          for (var i = 0; i < o.visitors; i++) field('Pengunjung ${i + 1}', i == 0 ? DemoSeed.customerName : 'Pengunjung ${i + 1}'),
          const FieldLabel('Ringkasan Pembayaran'),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: cardDeco(p, radius: 12),
            child: Column(
              children: [
                for (final (k, v) in [
                  ('${o.ticket.name} × ${o.visitors}', formatRupiah(o.subtotal)),
                  ('Biaya Layanan', formatRupiah(wisataServiceFee)),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(k, style: AppText.label.copyWith(color: p.text)),
                        ),
                        Text(v, style: AppText.label.copyWith(color: p.text)),
                      ],
                    ),
                  ),
                Divider(color: p.divider),
                Row(
                  children: [
                    Expanded(
                      child: Text('Total Pembayaran', style: AppText.bodyBold.copyWith(color: p.text)),
                    ),
                    Text(formatRupiah(o.subtotal + wisataServiceFee), style: AppText.title.copyWith(color: p.warning)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Pressable(
            key: const ValueKey('agree'),
            onTap: () => setState(() => _agree = !_agree),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(_agree ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, color: p.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Saya telah membaca dan menyetujui Syarat & Ketentuan pembelian tiket.',
                    style: AppText.caption.copyWith(color: p.textBody, fontSize: 11.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          JcButton(label: 'Lanjutkan', width: double.infinity, onTap: _next),
        ],
      ),
    );
  }
}
