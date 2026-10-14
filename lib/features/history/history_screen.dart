import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/money.dart';
import '../../domain/models.dart';
import '../../motion/pressable.dart';
import '../../motion/stagger_in.dart';
import '../../state/demo_store.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';
import '../../widgets/coming_soon_sheet.dart';
import '../../widgets/jc_app_bar.dart';
import '../home/jc_navbar.dart';

/// Transaksi Terakhir: daftar mutasi demo (hanya transfer yang dilakukan pengunjung).
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const _tabs = ['Semua', 'Pembelian', 'Pembayaran', 'Transfer'];
  int _tab = 0;
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final store = context.watch<DemoStore>();
    final q = _q.toLowerCase();
    const cats = [null, TxnCategory.pembelian, TxnCategory.pembayaran, TxnCategory.transfer];
    final list = store.txns
        .where((t) => cats[_tab] == null || t.category == cats[_tab])
        .where((t) => q.isEmpty || t.toName.toLowerCase().contains(q) || t.toNumber.contains(q) || t.bankName.toLowerCase().contains(q))
        .toList();
    return Scaffold(
      key: const ValueKey('history-screen'),
      extendBody: true,
      appBar: JcAppBar(title: 'Transaksi Terakhir', onBack: () => context.canPop() ? context.pop() : context.go('/home')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .08), blurRadius: 10, offset: const Offset(0, 3))],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            onChanged: (v) => setState(() => _q = v),
                            style: AppText.label.copyWith(color: p.text, fontSize: 13),
                            decoration: InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              hintText: 'Temukan Transaksi Terakhir',
                              hintStyle: AppText.label.copyWith(color: p.textMuted, fontSize: 13),
                            ),
                          ),
                        ),
                        Icon(Icons.search_rounded, color: p.text),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Pressable(
                  onTap: () => showComingSoon(context, 'Filter Transaksi'),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .08), blurRadius: 10, offset: const Offset(0, 3))],
                    ),
                    child: Icon(Icons.tune_rounded, color: p.text, size: 20),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              itemCount: _tabs.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => Pressable(
                key: ValueKey('htab-${_tabs[i]}'),
                onTap: () => setState(() => _tab = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: i == _tab ? p.primary : p.surface, width: 1.4),
                    boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .08), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: Text(
                    _tabs[i],
                    style: AppText.label.copyWith(
                      color: i == _tab ? p.primary : p.textBody,
                      fontWeight: i == _tab ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: list.isEmpty
                  ? _empty(p)
                  : ListView(
                      key: ValueKey('list$_tab$_q'),
                      padding: EdgeInsets.fromLTRB(16, 8, 16, JcNavbar.barH + MediaQuery.paddingOf(context).bottom + 40),
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10, top: 4),
                          child: Text('${list.length} Transaksi Terakhir', style: AppText.title.copyWith(color: p.textBody)),
                        ),
                        for (final (i, t) in list.indexed)
                          StaggerIn(
                            index: i,
                            offsetY: .2,
                            child: _TxnCard(txn: t, highlight: t.id == store.lastTxnId && i == 0),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: JcNavbar(onHome: () => context.go('/home'), onTryTransfer: () => context.go('/home')),
    );
  }

  Widget _empty(AppPalette p) => ListView(
    key: ValueKey('empty$_tab'),
    padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
    children: [
      const AppImage(
        'assets/images/empty_state.png',
        width: 180,
        height: 180,
      ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(begin: 0, end: -6, duration: 1600.ms, curve: Curves.easeInOut),
      const SizedBox(height: 14),
      Text(
        'Belum ada transaksi yang dilakukan',
        textAlign: TextAlign.center,
        style: AppText.body.copyWith(color: p.text),
      ),
    ],
  );
}

class _TxnCard extends StatefulWidget {
  const _TxnCard({required this.txn, required this.highlight});
  final Txn txn;
  final bool highlight;
  @override
  State<_TxnCard> createState() => _TxnCardState();
}

class _TxnCardState extends State<_TxnCard> {
  late bool _glow = widget.highlight;

  @override
  void initState() {
    super.initState();
    if (_glow) {
      Future.delayed(const Duration(milliseconds: 1400), () {
        if (mounted) setState(() => _glow = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final t = widget.txn;
    final d = t.time;
    final date = '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    return Pressable(
      scale: .98,
      onTap: () => context.push('/transfer/receipt/${t.id}'),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
        decoration: BoxDecoration(
          color: _glow ? p.primarySoft : p.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _glow ? p.primary : p.surface),
          boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .08), blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: p.success, width: 1.4),
              ),
              child: Icon(
                switch (t.category) {
                  TxnCategory.transfer => Icons.swap_horiz_rounded,
                  TxnCategory.pembelian => Icons.shopping_bag_outlined,
                  TxnCategory.pembayaran => Icons.receipt_long_outlined,
                  TxnCategory.tunai => Icons.local_atm_rounded,
                },
                color: p.success,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(switch (t.category) {
                    TxnCategory.transfer => 'Transfer',
                    TxnCategory.pembelian => 'Pembelian',
                    TxnCategory.pembayaran => 'Pembayaran',
                    TxnCategory.tunai => 'Tarik Tunai',
                  }, style: AppText.labelBold.copyWith(color: p.text, fontSize: 13)),
                  Text(
                    t.category == TxnCategory.transfer ? t.toName : (t.historyLine ?? t.toName),
                    style: AppText.caption.copyWith(color: p.textBody, fontSize: 11),
                  ),
                  Text(
                    t.category == TxnCategory.transfer ? '${t.bankName} · ${t.toNumber}' : t.toNumber,
                    style: AppText.caption.copyWith(color: p.textBody, fontSize: 11),
                  ),
                  Text(date, style: AppText.caption.copyWith(color: p.textBody, fontSize: 11)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(formatRupiah(t.total), style: AppText.labelBold.copyWith(color: p.text, fontSize: 13)),
                const SizedBox(height: 6),
                Text(t.status, style: AppText.labelBold.copyWith(color: p.success)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
