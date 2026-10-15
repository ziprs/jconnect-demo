import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/datetime_fmt.dart';
import '../../domain/money.dart';
import '../../domain/models.dart';
import '../../domain/transfer_rules.dart';
import '../../widgets/jc_popup.dart';
import '../../motion/odometer.dart';
import '../../motion/pressable.dart';
import '../../state/bill_flow.dart';
import '../../state/demo_store.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';
import '../../widgets/jc_app_bar.dart';
import '../../widgets/jc_button.dart';

/// Konfirmasi pembelian/pembayaran (gaya Figma: kartu sumber, Nominal, baris detail, Rincian, Admin, Total).
class BillConfirmScreen extends StatefulWidget {
  const BillConfirmScreen({super.key});
  @override
  State<BillConfirmScreen> createState() => _BillConfirmScreenState();
}

class _BillConfirmScreenState extends State<BillConfirmScreen> {
  bool _show = false;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final d = context.watch<BillFlow>().draft;
    if (d == null) return const Scaffold(body: SizedBox());
    final source = context.select<DemoStore, Account>((s) => s.accountById(d.fromAccountId));
    var i = 0;
    Widget row(String k, String v, {bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k, style: AppText.label.copyWith(color: p.text, fontSize: 13.5)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: AppText.label.copyWith(color: p.text, fontSize: 13.5, fontWeight: bold ? FontWeight.w700 : FontWeight.w500),
            ),
          ),
        ],
      ),
    ).animate(delay: (180 + 40 * i++).ms).fadeIn().slideX(begin: .06, end: 0);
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
                                Text(
                                  _show ? formatRupiah(source.balance) : '••••••••••',
                                  style: AppText.labelBold.copyWith(color: p.primary, letterSpacing: _show ? 0 : 1),
                                ),
                                const SizedBox(width: 8),
                                Pressable(
                                  onTap: () => setState(() => _show = !_show),
                                  child: Icon(
                                    _show ? Icons.visibility_outlined : Icons.visibility_off_outlined,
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
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Odometer(
                    value: d.nominal,
                    from: 0,
                    style: AppText.h2.copyWith(color: p.text),
                    duration: const Duration(milliseconds: 700),
                  ),
                ),
                const SizedBox(height: 8),
                Divider(color: p.divider),
                row('Jenis Transaksi', d.jenis),
                row('Waktu', formatWaktu(DateTime.now())),
                Divider(color: p.divider),
                for (final (k, v) in d.confirmRows)
                  if (k == sectionRowKey) ...[
                    Divider(color: p.divider),
                    Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 4),
                      child: Text(v, style: AppText.bodyBold.copyWith(color: p.text)),
                    ),
                  ] else
                    row(k, v),
                for (final (mi, month) in d.rincian.indexed) ...[
                  if (mi == 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 6),
                      child: Text(
                        'Rincian Tagihan',
                        style: AppText.label.copyWith(color: p.text, fontWeight: FontWeight.w700),
                      ),
                    ),
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: p.divider, borderRadius: BorderRadius.circular(8)),
                    child: Column(
                      children: [
                        for (final (k, v) in month)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                Text(k, style: AppText.caption.copyWith(color: p.text, fontSize: 11.5)),
                                const Spacer(),
                                Text(v, style: AppText.caption.copyWith(color: p.text, fontSize: 11.5)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 300.ms),
                ],
                if (d.admin > 0) row('Biaya Admin', formatRupiah(d.admin)),
                Divider(color: p.divider),
                Row(
                  children: [
                    Expanded(
                      child: Text(d.totalLabel, style: AppText.label.copyWith(color: p.text)),
                    ),
                    Text(formatRupiah(d.total), style: AppText.h2.copyWith(color: p.text)),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 32),
            child: Center(
              child: JcButton(
                label: 'Konfirmasi',
                width: 220,
                onTap: () {
                  if (d.total > source.balance) {
                    showJcPopup(context, message: TransferRules.msgBalance);
                    return;
                  }
                  context.push('/bill/mpin');
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
