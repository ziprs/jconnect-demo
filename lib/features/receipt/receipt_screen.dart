import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../data/demo_seed.dart';
import '../../domain/datetime_fmt.dart';
import '../../domain/money.dart';
import '../../domain/models.dart';
import '../../motion/check_draw.dart';
import '../../motion/confetti.dart';
import '../../motion/odometer.dart';
import '../../motion/pressable.dart';
import '../../motion/receipt_print.dart';
import '../../motion/sfx.dart';
import '../../state/demo_store.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';
import '../../widgets/jc_button.dart';
import '../../widgets/toast.dart';

/// Resi transfer: kertas tercetak + centang + konfeti + bunyi sukses.
class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({super.key, required this.txnId});
  final String txnId;
  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> with TickerProviderStateMixin {
  late final AnimationController _check = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  late final AnimationController _confetti = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));

  @override
  void initState() {
    super.initState();
    // Perayaan hanya untuk transaksi yang baru saja terjadi (bukan dibuka ulang dari riwayat).
    final txn = context.read<DemoStore>().txnById(widget.txnId);
    final fresh = txn != null && DateTime.now().difference(txn.time) < const Duration(seconds: 20);
    if (!fresh) {
      _check.value = 1;
      return;
    }
    Future.delayed(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      _check.forward();
      _confetti.forward();
      Sfx.success();
    });
  }

  @override
  void dispose() {
    _check.dispose();
    _confetti.dispose();
    super.dispose();
  }

  void _home() => context.go('/home');

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final store = context.watch<DemoStore>();
    final txn = store.txnById(widget.txnId);
    if (txn == null) {
      // mis. setelah reset demo — kembali ke beranda dengan aman
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _home();
      });
      return const Scaffold(key: ValueKey('receipt-screen'));
    }
    final bank = DemoSeed.bankByName(txn.bankName);
    final isBill = txn.category != TxnCategory.transfer;
    final fav = isBill ? store.isBillFavorite(txn.billerKey ?? '', txn.toNumber) : store.isFavorite(bank.code, txn.toNumber);
    final source = store.accountById(txn.fromAccountId);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _home();
      },
      child: Scaffold(
        key: const ValueKey('receipt-screen'),
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Pressable(
                      key: const ValueKey('receipt-close'),
                      onTap: _home,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Icon(Icons.close_rounded, color: p.text),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: ReceiptPrint(
                        delay: const Duration(milliseconds: 100),
                        child: _Paper(txn: txn, source: source, check: _check),
                      ),
                    ),
                  ),
                  _actions(p, txn, bank, fav),
                ],
              ),
              Positioned.fill(child: ConfettiBurst(animation: _confetti)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actions(AppPalette p, Txn txn, Bank bank, bool fav) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        children: [
          // transaksi sekali pakai (kode tarik tunai, QRIS, kode booking) tidak perlu difavoritkan
          if (!const {'tarik', 'qris', 'wisata'}.contains(txn.billerKey)) ...[
            Pressable(
              onTap: fav
                  ? null
                  : () {
                      final store = context.read<DemoStore>();
                      if (txn.category != TxnCategory.transfer) {
                        store.addBillFavorite(txn.billerKey ?? '', txn.toNumber);
                        showToast(context, '${txn.historyLine ?? txn.toNumber} ditambahkan ke Favorit', icon: Icons.star_rounded);
                      } else {
                        store.addFavorite(name: txn.toName, bankCode: bank.code, number: txn.toNumber);
                        showToast(context, '${txn.toName} ditambahkan ke Favorit', icon: Icons.star_rounded);
                      }
                    },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                height: 46,
                decoration: BoxDecoration(
                  color: fav ? p.primarySoft : p.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.primary, width: 1.2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder: (c, a) => ScaleTransition(
                        scale: CurvedAnimation(parent: a, curve: Curves.elasticOut),
                        child: c,
                      ),
                      child: Icon(
                        fav ? Icons.star_rounded : Icons.star_border_rounded,
                        key: ValueKey(fav),
                        color: fav ? p.gold : p.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(fav ? 'Tersimpan di Favorit' : 'Tambahkan ke Favorit', style: AppText.bodyBold.copyWith(color: p.primary)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: JcButton(label: 'Simpan', icon: Icons.download_rounded, onTap: () => showToast(context, 'Resi disimpan (demo)')),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: JcButton(
                  label: 'Bagikan',
                  icon: Icons.share_outlined,
                  onTap: () => showToast(context, 'Fitur berbagi dinonaktifkan di mode demo', icon: Icons.info_rounded),
                ),
              ),
            ],
          ),
        ],
      ).animate(delay: 900.ms).fadeIn(duration: 400.ms).slideY(begin: .4, end: 0, curve: Curves.easeOutCubic),
    );
  }
}

class _Paper extends StatelessWidget {
  const _Paper({required this.txn, required this.source, required this.check});
  final Txn txn;
  final Account source;
  final Animation<double> check;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final offUs = txn.kind == TransferKind.offUs;
    final isBill = txn.category != TxnCategory.transfer;
    Widget row(String k, String v, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k, style: AppText.label.copyWith(color: p.text, fontSize: 13)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: AppText.label.copyWith(color: p.text, fontSize: 13),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 6), trailing],
        ],
      ),
    );
    Widget copy(String v) => Pressable(
      onTap: () {
        Clipboard.setData(ClipboardData(text: v));
        showToast(context, 'Disalin: $v', icon: Icons.copy_rounded);
      },
      child: Icon(Icons.copy_rounded, size: 16, color: p.primary),
    );
    final divider = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Divider(height: 1, color: p.border),
    );
    return PhysicalShape(
      clipper: const _TicketClipper(),
      color: p.surface,
      elevation: 3,
      shadowColor: p.shadow,
      child: Stack(
        children: [
          Positioned.fill(child: Opacity(opacity: .55, child: _Watermark())),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 28),
            child: Column(
              children: [
                const AppImage('assets/images/logo_bankjatim.png', width: 150, height: 30),
                SizedBox(width: 96, height: 84, child: CheckDraw(animation: check)),
                Text(
                  'Berhasil',
                  style: AppText.h2.copyWith(color: p.success),
                ).animate(delay: 1000.ms).fadeIn().scaleXY(begin: .7, end: 1, curve: Curves.easeOutBack),
                const SizedBox(height: 4),
                Text(
                  isBill ? txn.billTitle! : (offUs ? 'Transfer Antar Bank' : 'Transfer Antar Bank Jatim'),
                  style: AppText.bodyBold.copyWith(color: p.text),
                ),
                const SizedBox(height: 2),
                Text(
                  isBill ? (txn.billSubtitle ?? '') : '${source.holder} - ${txn.bankName}',
                  textAlign: TextAlign.center,
                  style: AppText.label.copyWith(color: p.text, fontWeight: FontWeight.w600),
                ),
                if (txn.qrData != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.border),
                    ),
                    child: QrImageView(data: txn.qrData!, size: 150, padding: EdgeInsets.zero),
                  ).animate(delay: 1200.ms).fadeIn().scaleXY(begin: .8, end: 1, curve: Curves.easeOutBack),
                ],
                divider,
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Detail Transaksi', style: AppText.label.copyWith(color: p.text, fontSize: 13)),
                ),
                row('Waktu', formatWaktu(txn.time)),
                row('No Ref', txn.refNo, trailing: copy(txn.refNo)),
                if (offUs) row('End to End ID', '20${txn.refNo}', trailing: copy('20${txn.refNo}')),
                divider,
                if (isBill) ...[
                  for (final (k, v) in txn.billRows)
                    if (k == sectionRowKey) ...[
                      divider,
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(v, style: AppText.label.copyWith(color: p.text, fontSize: 13)),
                      ),
                    ] else
                      row(k, v),
                ] else ...[
                  row('Nama Penerima', txn.toName),
                  row('Bank Tujuan', txn.bankName),
                  row('Nomor Rekening Tujuan', txn.toNumber),
                  row('Metode Transfer', offUs ? txn.method!.shortLabel : 'Antar Bank Jatim'),
                  if (offUs) row('Tujuan Transaksi', txn.purpose ?? '-'),
                  row('Nominal', formatRupiah(txn.amount)),
                  if (offUs) row('Biaya Admin', formatRupiah(txn.fee)),
                ],
                divider,
                row('Rekening Sumber', '********${source.number.substring(source.number.length - 2)}'),
                row('Nama', source.holder),
                if (!isBill) row('Berita', txn.note.isEmpty ? '-' : txn.note),
                divider,
                Row(
                  children: [
                    Text('Total', style: AppText.body.copyWith(color: p.text)),
                    const SizedBox(width: 12),
                    // nominal besar (mis. token 50 juta) tidak boleh meluap di HP sempit
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Odometer(
                          value: txn.total,
                          from: 0,
                          duration: const Duration(milliseconds: 1300),
                          style: AppText.h1.copyWith(color: p.text),
                        ),
                      ),
                    ),
                  ],
                ),
                if (txn.footer.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  for (final l in txn.footer)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        l,
                        textAlign: TextAlign.center,
                        style: AppText.caption.copyWith(color: p.textBody, fontSize: 10.5),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Watermark JConnect berulang (aset sudah transparan ±7%).
class _Watermark extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      image: DecorationImage(image: AssetImage('assets/images/resi_pattern.png'), repeat: ImageRepeat.repeat, scale: 3),
    ),
  );
}

/// Kertas resi dengan tepi atas & bawah bergerigi setengah lingkaran.
class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper();
  @override
  Path getClip(Size size) {
    const r = 5.0, step = 14.0;
    final path = Path()..moveTo(0, r);
    final n = (size.width / step).floor();
    final gap = size.width / n;
    for (var i = 0; i < n; i++) {
      final x = i * gap;
      path.lineTo(x + gap / 2 - r, r);
      path.arcToPoint(Offset(x + gap / 2 + r, r), radius: const Radius.circular(r), clockwise: false);
    }
    path.lineTo(size.width, r);
    path.lineTo(size.width, size.height - r);
    for (var i = n - 1; i >= 0; i--) {
      final x = i * gap;
      path.lineTo(x + gap / 2 + r, size.height - r);
      path.arcToPoint(Offset(x + gap / 2 - r, size.height - r), radius: const Radius.circular(r), clockwise: false);
    }
    path.lineTo(0, size.height - r);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> old) => false;
}
