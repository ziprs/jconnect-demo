import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/datetime_fmt.dart';
import '../../domain/money.dart';
import '../../domain/models.dart';
import '../../motion/odometer.dart';
import '../../motion/pressable.dart';
import '../../state/demo_store.dart';
import '../../state/transfer_flow.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';
import '../../widgets/jc_app_bar.dart';
import '../../widgets/jc_button.dart';

/// Ringkasan sebelum MPIN.
class ConfirmScreen extends StatefulWidget {
  const ConfirmScreen({super.key});
  @override
  State<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends State<ConfirmScreen> {
  bool _showNumber = false;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final f = context.watch<TransferFlow>();
    final d = f.toDraft();
    final source = context.select<DemoStore, Account>((s) => s.accountById(d.fromAccountId));
    final offUs = d.kind == TransferKind.offUs;
    final masked = '•••••••••${source.number.substring(source.number.length - 2)}';
    var i = 0;
    Widget row(String k, String v) => _Row(k, v).animate(delay: (200 + 45 * i++).ms).fadeIn().slideX(begin: .08, end: 0);
    return Scaffold(
      appBar: const JcAppBar(title: 'Konfirmasi'),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            color: p.surface,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Rekening Sumber', style: AppText.bodyBold.copyWith(color: p.text)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .1), blurRadius: 10, offset: const Offset(0, 3))],
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: AppImage(source.cardAsset, width: 104, height: 66, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(source.shortName, style: AppText.bodyBold.copyWith(color: p.text)),
                            Text(source.holder, style: AppText.caption.copyWith(color: p.textBody, fontSize: 11)),
                            Text(source.number, style: AppText.caption.copyWith(color: p.textBody, fontSize: 11)),
                            Row(
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 250),
                                  child: Text(
                                    _showNumber ? formatRupiah(source.balance) : masked,
                                    key: ValueKey(_showNumber),
                                    style: AppText.labelBold.copyWith(color: p.primary, letterSpacing: _showNumber ? 0 : 1),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Pressable(
                                  onTap: () => setState(() => _showNumber = !_showNumber),
                                  child: Icon(
                                    _showNumber ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                    size: 16,
                                    color: p.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: .2, end: 0),
                const SizedBox(height: 16),
                Text('Nominal', style: AppText.label.copyWith(color: p.text)),
                Odometer(
                  value: d.amount,
                  from: 0,
                  style: AppText.h2.copyWith(color: p.text),
                  duration: const Duration(milliseconds: 700),
                ),
                const SizedBox(height: 10),
                Divider(color: p.divider),
                row('Jenis Transaksi', offUs ? 'Transfer Antar Bank' : 'Transfer Antar Bank Jatim'),
                row('Waktu', formatWaktu(DateTime.now())),
                const SizedBox(height: 6),
                Divider(color: p.divider),
                row('Nama Penerima', d.toName),
                row('Bank Tujuan', d.bank.name),
                row('Nomor Rekening Tujuan', d.toNumber),
                if (offUs) ...[
                  row('Metode Transfer', d.method!.shortLabel),
                  row('Tujuan Transaksi', d.purpose ?? '-'),
                  row('Biaya Admin', formatRupiah(d.fee)),
                ],
                const SizedBox(height: 6),
                Divider(color: p.divider),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text('Total', style: AppText.label.copyWith(color: p.text)),
                    ),
                    Text(formatRupiah(d.total), style: AppText.h2.copyWith(color: p.text)),
                  ],
                ),
              ],
            ),
          ),
          Container(height: 10, color: p.divider),
          Container(
            color: p.surface,
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Berita', style: AppText.label.copyWith(color: p.textMuted)),
                const SizedBox(height: 6),
                Text(d.note.isEmpty ? '-' : d.note, style: AppText.label.copyWith(color: p.text, fontSize: 13)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            child: Center(
              child: JcButton(label: 'Konfirmasi', width: 220, onTap: () => context.push('/transfer/mpin')),
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.k, this.v);
  final String k, v;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k, style: AppText.label.copyWith(color: p.text, fontSize: 13.5)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: AppText.label.copyWith(color: p.text, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}
