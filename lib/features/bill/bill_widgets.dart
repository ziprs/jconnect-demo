import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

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
import '../transfer/source_account_sheet.dart';
import '../transfer/transfer_widgets.dart';

/// Field "Rekening Sumber" yang membaca/menulis BillFlow.
class BillSourceField extends StatelessWidget {
  const BillSourceField({super.key});
  @override
  Widget build(BuildContext context) {
    final flow = context.watch<BillFlow>();
    final a = context.select<DemoStore, Account>((s) => s.accountById(flow.fromAccountId));
    final name = a.shortName[0] + a.shortName.substring(1).toLowerCase();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const FieldLabel('Rekening Sumber'),
        SelectField(
          key: const ValueKey('field-source'),
          text: '$name ${a.number}',
          onTap: () async {
            FocusScope.of(context).unfocus();
            final id = await showSourceAccountSheet(context, selectedId: flow.fromAccountId);
            if (id != null) flow.setSource(id);
          },
        ),
      ],
    );
  }
}

/// Grid pilihan nominal 3 kolom bergaris (terpilih = garis & teks hijau).
class AmountGrid extends StatelessWidget {
  const AmountGrid({super.key, required this.values, required this.selected, required this.onSelect, this.prefix = false});
  final List<int> values;
  final int? selected;
  final ValueChanged<int> onSelect;
  final bool prefix;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 8.0;
        final w = (c.maxWidth - gap * 2) / 3;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (i, v) in values.indexed)
              StaggerIn(
                index: i,
                delayStep: const Duration(milliseconds: 25),
                offsetY: .15,
                child: Pressable(
                  key: ValueKey('amt-$v'),
                  scale: .95,
                  onTap: () => onSelect(v),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: w,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: v == selected ? p.primarySoft : p.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: v == selected ? p.primary : p.border, width: v == selected ? 1.4 : 1),
                    ),
                    child: Text(
                      formatRupiah(v, withPrefix: prefix),
                      style: AppText.label.copyWith(color: v == selected ? p.primary : p.text, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Bar bawah: "Nominal Bayar Rp X / Biaya admin Rp Y" + tombol Lanjut.
class PayBar extends StatelessWidget {
  const PayBar({super.key, required this.total, required this.admin, required this.enabled, required this.onNext});
  final int total;
  final int admin;
  final bool enabled;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.paddingOf(context).bottom),
      decoration: BoxDecoration(
        color: p.surface,
        boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .1), blurRadius: 12, offset: const Offset(0, -3))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Nominal Bayar', style: AppText.label.copyWith(color: p.text)),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (c, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position: Tween(begin: const Offset(0, .4), end: Offset.zero).animate(a),
                      child: c,
                    ),
                  ),
                  child: Text(
                    total == 0 ? 'Rp 0' : formatRupiah(total),
                    key: ValueKey(total),
                    style: AppText.title.copyWith(color: p.text),
                  ),
                ),
                Text('Biaya admin ${formatRupiah(admin)}', style: AppText.caption.copyWith(color: p.textMuted)),
              ],
            ),
          ),
          Pressable(
            key: const ValueKey('btn-next'),
            onTap: enabled ? onNext : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 128,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: enabled ? p.primary : p.border, borderRadius: BorderRadius.circular(23)),
              child: Text('Lanjut', style: AppText.bodyBold.copyWith(color: p.onPrimary)),
            ),
          ),
        ],
      ),
    ).animate().slideY(begin: 1, end: 0, duration: 400.ms, curve: Curves.easeOutCubic);
  }
}

/// Daftar "Pembelian Terakhir"/"Bayar Lagi" dari riwayat demo untuk satu biller.
class RecentBills extends StatelessWidget {
  const RecentBills({super.key, required this.billerKey, required this.title, required this.onPick});
  final String billerKey;
  final String title;
  final ValueChanged<Txn> onPick;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final store = context.watch<DemoStore>();
    final seen = <String>{};
    final recent = [
      for (final t in store.txns)
        if (t.billerKey == billerKey && seen.add(t.toNumber)) t,
    ].take(5).toList();
    if (recent.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(title, style: AppText.title.copyWith(color: p.textBody)),
            ),
            Pressable(
              onTap: () => showComingSoon(context, 'Atur Daftar'),
              child: Text('Atur', style: AppText.labelBold.copyWith(color: p.primary)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        for (final (i, t) in recent.indexed)
          StaggerIn(
            index: i,
            child: Pressable(
              scale: .98,
              onTap: () => onPick(t),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: p.divider)),
                ),
                child: Row(
                  children: [
                    InitialsAvatar(t.historyLine ?? t.toName),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.historyLine ?? '', style: AppText.labelBold.copyWith(color: p.text, fontSize: 13)),
                          Text(t.toNumber, style: AppText.caption.copyWith(color: p.textBody, fontSize: 11)),
                        ],
                      ),
                    ),
                    Icon(store.isBillFavorite(billerKey, t.toNumber) ? Icons.star_rounded : Icons.star_border_rounded, color: p.gold),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Ubin ikon biller: gambar Figma bila ada, selain itu kotak berwarna + ikon.
class BillerTile extends StatelessWidget {
  const BillerTile({super.key, this.asset, this.icon, required this.color, this.size = 48, this.dimmed = false});
  final String? asset;
  final IconData? icon;
  final Color color;
  final double size;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final child = asset != null
        ? AppImage(asset!, width: size, height: size)
        : Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(size * .34),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color.lerp(color, p.surface, .18)!, color],
              ),
              boxShadow: [BoxShadow(color: color.withValues(alpha: .3), blurRadius: 8, offset: const Offset(0, 3))],
            ),
            child: Icon(icon, color: p.onPrimary, size: size * .5),
          );
    return Opacity(opacity: dimmed ? .5 : 1, child: child);
  }
}

/// Lencana operator/penyedia kecil di dalam field nomor.
class BrandBadge extends StatelessWidget {
  const BrandBadge({super.key, required this.label, required this.color});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
      child: Text(
        label,
        style: AppText.caption.copyWith(color: p.onPrimary, fontWeight: FontWeight.w800, fontSize: 10.5),
      ),
    ).animate().fadeIn(duration: 250.ms).scaleXY(begin: .6, end: 1, curve: Curves.easeOutBack);
  }
}
