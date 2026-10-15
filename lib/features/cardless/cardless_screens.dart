import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/billing.dart';
import '../../domain/datetime_fmt.dart';
import '../../domain/money.dart';
import '../../domain/models.dart';
import '../../motion/pressable.dart';
import '../../motion/stagger_in.dart';
import '../../state/bill_flow.dart';
import '../../state/demo_store.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';
import '../../widgets/coming_soon_sheet.dart';
import '../../widgets/jc_app_bar.dart';
import '../../widgets/jc_button.dart';
import '../../widgets/jc_popup.dart';
import '../../widgets/thousands_formatter.dart';
import '../bill/bill_widgets.dart';
import '../bill/pulsa_screen.dart';
import '../transfer/transfer_widgets.dart';

/// Menu Cardless: Tarik Tunai / Setor Tunai + tab Riwayat / Inbox.
class CardlessScreen extends StatefulWidget {
  const CardlessScreen({super.key});
  @override
  State<CardlessScreen> createState() => _CardlessScreenState();
}

class _CardlessScreenState extends State<CardlessScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final txns = context.watch<DemoStore>().txns.where((t) => t.category == TxnCategory.tunai).toList();
    return Scaffold(
      appBar: const JcAppBar(title: 'Cardless'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: cardDeco(p, radius: 14),
            child: Row(
              children: [
                for (final (i, it) in [
                  ('Tarik Tunai', Icons.local_atm_rounded, true),
                  ('Setor Tunai', Icons.savings_rounded, false),
                ].indexed)
                  SizedBox(
                    width: 90,
                    child: StaggerIn(
                      index: i,
                      child: Pressable(
                        key: ValueKey('cl-${it.$1}'),
                        scale: .92,
                        onTap: () => it.$3 ? context.push('/cardless/tarik') : showComingSoon(context, it.$1),
                        child: Column(
                          children: [
                            BillerTile(icon: it.$2, color: p.accents[0], size: 50, dimmed: !it.$3),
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
          const SizedBox(height: 14),
          Row(
            children: [
              for (final (i, l) in ['Riwayat', 'Inbox'].indexed) ...[
                if (i == 1) const SizedBox(width: 10),
                Expanded(
                  child: Pressable(
                    onTap: () => setState(() => _tab = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _tab == i ? p.primary : p.border, width: 1.3),
                      ),
                      child: Text(
                        l,
                        style: AppText.label.copyWith(color: _tab == i ? p.primary : p.text, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          if (txns.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Column(
                children: [
                  const AppImage('assets/images/empty_state.png', width: 150, height: 150),
                  Text('Belum ada transaksi yang dilakukan', style: AppText.body.copyWith(color: p.text)),
                ],
              ),
            )
          else
            for (final (i, t) in txns.indexed)
              StaggerIn(
                index: i,
                child: Pressable(
                  onTap: () => context.push('/transfer/receipt/${t.id}'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: p.divider)),
                    ),
                    child: Row(
                      children: [
                        Icon(_tab == 0 ? Icons.local_atm_rounded : Icons.mark_email_unread_outlined, color: p.danger),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _tab == 0 ? 'Tarik Tunai' : 'Tarik Tunai – ${t.toNumber}',
                                style: AppText.labelBold.copyWith(color: p.text, fontSize: 13),
                              ),
                              Text(formatWaktu(t.time), style: AppText.caption.copyWith(color: p.textBody, fontSize: 11)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('- ${formatRupiah(t.amount)}', style: AppText.labelBold.copyWith(color: p.danger)),
                            if (_tab == 1) Text('Menunggu', style: AppText.caption.copyWith(color: p.warning)),
                          ],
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

/// Form Tarik Tunai tanpa kartu.
class TarikTunaiScreen extends StatefulWidget {
  const TarikTunaiScreen({super.key});
  @override
  State<TarikTunaiScreen> createState() => _TarikTunaiScreenState();
}

class _TarikTunaiScreenState extends State<TarikTunaiScreen> {
  final _other = TextEditingController();
  int? _nominal;

  @override
  void dispose() {
    _other.dispose();
    super.dispose();
  }

  void _next() {
    FocusScope.of(context).unfocus();
    final v = _nominal ?? 0;
    final err = validateTarik(v);
    if (err != null) {
      showJcPopup(context, message: err);
      return;
    }
    final flow = context.read<BillFlow>();
    final store = context.read<DemoStore>();
    final id = store.newDraftId();
    final code = cardlessCode(id);
    final limit = formatWaktu(DateTime.now().add(const Duration(minutes: 30)));
    const phone = '0812****7890';
    flow.setDraft(
      BillDraft(
        draftId: id,
        category: TxnCategory.tunai,
        billerKey: 'tarik',
        jenis: 'Tarik Tunai',
        receiptTitle: 'Tarik Tunai Tanpa Kartu',
        receiptSubtitle: 'Kode Transaksi $code',
        historyLine: 'Tarik Tunai Tanpa Kartu',
        customerNo: code,
        customerName: null,
        fromAccountId: flow.fromAccountId,
        nominal: v,
        admin: 0,
        totalLabel: 'Total',
        confirmRows: const [('Tarik Tunai di', 'ATM/CRM Bank Jatim'), ('Fee', 'Rp 0')],
        receiptRows: [
          ('Nomor Handphone', phone),
          ('Kode Transaksi', code),
          ('Batas Waktu', limit),
          ('Tarik Tunai di', 'ATM/CRM Bank Jatim'),
          ('Nominal', formatRupiah(v)),
        ],
        footer: const [
          'Masukkan Nomor Handphone dan Kode Transaksi di atas',
          'pada ATM/CRM Bank Jatim sebelum batas waktu.',
          'Untuk Keluhan Hubungi Call Center Bank Jatim 14044',
        ],
        qrData: 'JCONNECT-DEMO|CARDLESS|$code|TIDAK-BERLAKU',
      ),
    );
    context.push('/bill/confirm');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final err = _nominal == null ? null : validateTarik(_nominal!);
    return Scaffold(
      appBar: const JcAppBar(title: 'Tarik Tunai'),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const BillSourceField(),
            const FieldLabel('Jumlah Tarik Tunai'),
            AmountGrid(
              values: tarikNominals,
              selected: _nominal,
              prefix: true,
              onSelect: (v) => setState(() {
                _nominal = v;
                _other.clear();
              }),
            ),
            const FieldLabel('Masukkan Nominal'),
            TextField(
              key: const ValueKey('field-tarik'),
              controller: _other,
              keyboardType: TextInputType.number,
              inputFormatters: [LengthLimitingTextInputFormatter(10), ThousandsFormatter()],
              onChanged: (s) => setState(() => _nominal = s.isEmpty ? null : parseRupiahDigits(s)),
              style: AppText.body.copyWith(color: p.text),
              decoration: billInputDecoration(p, 'Masukkan Nominal').copyWith(prefixText: 'Rp  '),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                err ?? 'Kelipatan Rp 50.000, minimal Rp 50.000, maksimal Rp 3.000.000',
                textAlign: TextAlign.right,
                style: AppText.caption.copyWith(color: err == null ? p.textMuted : p.danger),
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: JcButton(label: 'Lanjut', style: JcButtonStyle.outline, width: 180, enabled: (_nominal ?? 0) > 0, onTap: _next),
            ),
          ],
        ),
      ),
    );
  }
}
