import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../domain/billing.dart';
import '../../domain/money.dart';
import '../../domain/models.dart';
import '../../motion/pressable.dart';
import '../../state/bill_flow.dart';
import '../../state/demo_store.dart';
import '../../theme/app_palette.dart';
import '../../theme/brand_colors.dart';
import '../../theme/text.dart';
import '../../widgets/coming_soon_sheet.dart';
import '../../widgets/jc_app_bar.dart';
import '../../widgets/jc_button.dart';
import '../../widgets/jc_popup.dart';
import '../../widgets/thousands_formatter.dart';
import '../bill/bill_widgets.dart';
import '../bill/pulsa_screen.dart';
import '../transfer/transfer_widgets.dart';

/// Pindai QR — kamera disimulasikan (demo): QR merchant "terdeteksi" otomatis
/// setelah beberapa detik, atau langsung bila bingkai disentuh.
class QrisScanScreen extends StatefulWidget {
  const QrisScanScreen({super.key});
  @override
  State<QrisScanScreen> createState() => _QrisScanScreenState();
}

class _QrisScanScreenState extends State<QrisScanScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _line = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
    ..repeat(reverse: true);
  Timer? _auto;
  bool _found = false;

  @override
  void initState() {
    super.initState();
    _auto = Timer(const Duration(milliseconds: 3200), _detect);
  }

  @override
  void dispose() {
    _auto?.cancel();
    _line.dispose();
    super.dispose();
  }

  Future<void> _detect() async {
    if (_found || !mounted) return;
    _auto?.cancel();
    setState(() => _found = true);
    HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    final i = DateTime.now().millisecond % qrisMerchants.length;
    context.pushReplacement('/qris/pay/$i');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      appBar: const JcAppBar(title: 'Pindai QR'),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: BrandColors.cameraBg,
              child: Stack(
                children: [
                  // "kamera": bayangan lembut bergerak
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _line,
                      builder: (_, _) => CustomPaint(painter: _CamBlur(_line.value)),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: p.surface.withValues(alpha: .92), borderRadius: BorderRadius.circular(10)),
                      child: Row(
                        children: [
                          Icon(Icons.public_rounded, color: p.primary, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'QR Bayar kini tersedia di Arab Saudi, Malaysia, Thailand, Singapura, Jepang, India, dan Korea Selatan.',
                              style: AppText.caption.copyWith(color: p.text, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Center(
                    child: Pressable(
                      key: const ValueKey('qr-frame'),
                      onTap: _detect,
                      child: SizedBox(
                        width: 250,
                        height: 250,
                        child: Stack(
                          children: [
                            CustomPaint(size: const Size(250, 250), painter: _Corners(_found ? p.primary : p.surface)),
                            if (!_found)
                              AnimatedBuilder(
                                animation: _line,
                                builder: (_, _) => Positioned(
                                  left: 18,
                                  right: 18,
                                  top: 20 + 200 * Curves.easeInOut.transform(_line.value),
                                  child: Container(
                                    height: 2,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [p.surface.withValues(alpha: 0), p.surface, p.surface.withValues(alpha: 0)],
                                      ),
                                      boxShadow: [BoxShadow(color: p.surface.withValues(alpha: .6), blurRadius: 8)],
                                    ),
                                  ),
                                ),
                              )
                            else
                              Center(
                                child: Container(
                                  width: 74,
                                  height: 74,
                                  decoration: BoxDecoration(shape: BoxShape.circle, color: p.primary),
                                  child: Icon(Icons.check_rounded, color: p.onPrimary, size: 44),
                                ).animate().scaleXY(begin: .3, end: 1, duration: 450.ms, curve: Curves.easeOutBack),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 24,
                    right: 24,
                    bottom: 70,
                    child: Text(
                      _found ? 'QRIS terdeteksi…' : 'Arahkan kamera ke QRIS merchant.\nPastikan QR berada di tengah bingkai',
                      textAlign: TextAlign.center,
                      style: AppText.label.copyWith(color: p.surface, fontSize: 13),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    bottom: 16,
                    child: _RoundBtn(icon: Icons.flash_on_rounded, onTap: () => showComingSoon(context, 'Senter')),
                  ),
                  Positioned(
                    right: 20,
                    bottom: 16,
                    child: _RoundBtn(icon: Icons.photo_outlined, onTap: () => showComingSoon(context, 'Pindai dari Galeri')),
                  ),
                ],
              ),
            ),
          ),
          Container(
            color: p.surface,
            padding: EdgeInsets.fromLTRB(16, 14, 16, 14 + MediaQuery.paddingOf(context).bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tampilkan Kode QRIS', style: AppText.bodyBold.copyWith(color: p.text)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _ChipBtn(label: 'Bayar', icon: Icons.qr_code_2_rounded, onTap: () => context.push('/qris/cpm')),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ChipBtn(
                        label: 'Transfer',
                        icon: Icons.swap_horiz_rounded,
                        onTap: () => showComingSoon(context, 'QRIS Transfer'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ChipBtn(label: 'QRTAP', icon: Icons.contactless_rounded, onTap: () => showComingSoon(context, 'QRTAP')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  const _RoundBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(shape: BoxShape.circle, color: p.primary),
        child: Icon(icon, color: p.onPrimary, size: 22),
      ),
    );
  }
}

class _ChipBtn extends StatelessWidget {
  const _ChipBtn({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
      key: ValueKey('qris-$label'),
      onTap: onTap,
      child: Container(
        height: 38,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: p.primary),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: p.primary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.labelBold.copyWith(color: p.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Corners extends CustomPainter {
  _Corners(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size s) {
    final pt = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    const l = 40.0, r = 14.0;
    void corner(Offset o, double sx, double sy) {
      final path = Path()
        ..moveTo(o.dx, o.dy + sy * l)
        ..lineTo(o.dx, o.dy + sy * r)
        ..quadraticBezierTo(o.dx, o.dy, o.dx + sx * r, o.dy)
        ..lineTo(o.dx + sx * l, o.dy);
      canvas.drawPath(path, pt);
    }

    corner(Offset.zero, 1, 1);
    corner(Offset(s.width, 0), -1, 1);
    corner(Offset(0, s.height), 1, -1);
    corner(Offset(s.width, s.height), -1, -1);
  }

  @override
  bool shouldRepaint(covariant _Corners old) => old.color != color;
}

class _CamBlur extends CustomPainter {
  _CamBlur(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size s) {
    final blobs = [
      (Offset(s.width * (.25 + .05 * math.sin(t * math.pi)), s.height * .3), 140.0, BrandColors.cameraGlow[0]),
      (Offset(s.width * (.75 - .05 * t), s.height * .65), 170.0, BrandColors.cameraGlow[1]),
      (Offset(s.width * .5, s.height * (.9 - .05 * t)), 120.0, BrandColors.cameraGlow[2]),
    ];
    for (final (o, r, c) in blobs) {
      canvas.drawCircle(
        o,
        r,
        Paint()..shader = RadialGradient(colors: [c, c.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: o, radius: r)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CamBlur old) => old.t != t;
}

/// Pembayaran QR: kartu merchant hijau + rekening sumber + nominal + tips.
class QrisPayScreen extends StatefulWidget {
  const QrisPayScreen({super.key, required this.merchant});
  final QrisMerchant merchant;
  @override
  State<QrisPayScreen> createState() => _QrisPayScreenState();
}

class _QrisPayScreenState extends State<QrisPayScreen> {
  final _amount = TextEditingController();
  final _tips = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _tips.dispose();
    super.dispose();
  }

  int get _nominal => parseRupiahDigits(_amount.text);
  int get _tip => parseRupiahDigits(_tips.text);

  void _next() {
    FocusScope.of(context).unfocus();
    final m = widget.merchant;
    final flow = context.read<BillFlow>();
    final store = context.read<DemoStore>();
    final src = store.accountById(flow.fromAccountId);
    if (_nominal + _tip > src.balance) {
      showJcPopup(context, message: 'Saldo tidak cukup');
      return;
    }
    final rows = <(String, String)>[
      ('Nama Merchant', m.name),
      ('Merchant PAN', m.pan),
      ('Lokasi', m.city),
      ('Acquirer', m.acquirer),
      ('ID Terminal', m.terminal),
      ('Kode Negara', 'ID'),
      ('Kode Pos', m.postal),
      if (_tip > 0) ('Tips', formatRupiah(_tip)),
    ];
    flow.setDraft(
      BillDraft(
        draftId: store.newDraftId(),
        category: TxnCategory.pembayaran,
        billerKey: 'qris',
        jenis: 'Pembayaran QRIS',
        receiptTitle: 'Pembayaran QRIS',
        receiptSubtitle: '${m.name} – ${m.city}',
        historyLine: 'QRIS ${m.name}',
        customerNo: m.pan,
        customerName: m.name,
        fromAccountId: flow.fromAccountId,
        nominal: _nominal,
        admin: 0,
        extra: _tip,
        totalLabel: 'Total',
        confirmRows: rows,
        receiptRows: [...rows, ('Nominal', formatRupiah(_nominal))],
        footer: const ['Simpan resi ini sebagai bukti pembayaran yang sah', 'Untuk Keluhan Hubungi Call Center Bank Jatim 14044'],
      ),
    );
    context.push('/bill/confirm');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final m = widget.merchant;
    Widget kv(String k, String v) => Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          Text(k, style: AppText.caption.copyWith(color: p.onPrimary, fontSize: 11)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              v,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(color: p.onPrimary, fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    return Scaffold(
      appBar: const JcAppBar(title: 'Pembayaran QR'),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [p.primary, p.primaryDark], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: p.primary.withValues(alpha: .3), blurRadius: 14, offset: const Offset(0, 6))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: p.surface.withValues(alpha: .2), borderRadius: BorderRadius.circular(10)),
                        child: Icon(Icons.storefront_rounded, color: p.onPrimary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.name, style: AppText.bodyBold.copyWith(color: p.onPrimary)),
                            Text(m.city, style: AppText.caption.copyWith(color: p.onPrimary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  kv('Merchant PAN', m.pan),
                  kv('Kode Pos', m.postal),
                  kv('Kode Negara', 'ID'),
                  kv('Acquirer', m.acquirer),
                ],
              ),
            ).animate().fadeIn().slideY(begin: .2, end: 0, curve: Curves.easeOutCubic),
            const SizedBox(height: 6),
            const BillSourceField(),
            const FieldLabel('Nominal'),
            TextField(
              key: const ValueKey('field-qris-amount'),
              controller: _amount,
              keyboardType: TextInputType.number,
              inputFormatters: [LengthLimitingTextInputFormatter(11), ThousandsFormatter()],
              onChanged: (_) => setState(() {}),
              style: AppText.title.copyWith(color: p.text),
              decoration: billInputDecoration(p, 'Masukkan Nominal').copyWith(prefixText: 'Rp  '),
            ),
            const FieldLabel('Tips'),
            TextField(
              key: const ValueKey('field-qris-tips'),
              controller: _tips,
              keyboardType: TextInputType.number,
              inputFormatters: [LengthLimitingTextInputFormatter(9), ThousandsFormatter()],
              onChanged: (_) => setState(() {}),
              style: AppText.body.copyWith(color: p.text),
              decoration: billInputDecoration(p, 'Masukkan Tips (opsional)').copyWith(prefixText: 'Rp  '),
            ),
            const SizedBox(height: 24),
            Center(
              child: JcButton(label: 'Lanjut', style: JcButtonStyle.outline, width: 180, enabled: _nominal > 0, onTap: _next),
            ),
          ],
        ),
      ),
    );
  }
}

/// "QR Bayar" (CPM): tunjukkan kode ke kasir; berlaku 5 menit. Demo — kode tidak berlaku.
class QrisCpmScreen extends StatefulWidget {
  const QrisCpmScreen({super.key});
  @override
  State<QrisCpmScreen> createState() => _QrisCpmScreenState();
}

class _QrisCpmScreenState extends State<QrisCpmScreen> {
  static const _validity = 300;
  int _left = _validity;
  int _seq = 1;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _left--;
        if (_left <= 0) _refresh();
      });
    });
  }

  void _refresh() {
    _left = _validity;
    _seq++;
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final sourceId = context.watch<BillFlow>().fromAccountId;
    final acc = context.select<DemoStore, Account>((s) => s.accountById(sourceId));
    final mm = (_left ~/ 60).toString().padLeft(2, '0'), ss = (_left % 60).toString().padLeft(2, '0');
    return Scaffold(
      appBar: const JcAppBar(title: 'QR Bayar'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const BillSourceField(),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: cardDeco(p, radius: 16),
            child: Column(
              children: [
                Text('Tunjukkan kode ini ke kasir', style: AppText.bodyBold.copyWith(color: p.text)),
                const SizedBox(height: 14),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: QrImageView(key: ValueKey(_seq), data: cpmPayload(acc.number, _seq), size: 220, padding: EdgeInsets.zero),
                ),
                const SizedBox(height: 14),
                Text('Berlaku $mm:$ss', style: AppText.title.copyWith(color: _left < 30 ? p.danger : p.primary)),
                const SizedBox(height: 6),
                Text(
                  'Kode demo — tidak dapat digunakan untuk transaksi sungguhan.',
                  textAlign: TextAlign.center,
                  style: AppText.caption.copyWith(color: p.textMuted),
                ),
                const SizedBox(height: 14),
                JcButton(
                  label: 'Perbarui Kode',
                  style: JcButtonStyle.outline,
                  width: 200,
                  icon: Icons.refresh_rounded,
                  onTap: () => setState(_refresh),
                ),
              ],
            ),
          ).animate().fadeIn().scaleXY(begin: .95, end: 1, curve: Curves.easeOutCubic),
        ],
      ),
    );
  }
}
