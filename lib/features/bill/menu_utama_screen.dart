import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../motion/pressable.dart';
import '../../motion/stagger_in.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';
import '../../widgets/coming_soon_sheet.dart';
import '../../widgets/jc_app_bar.dart';
import 'bill_widgets.dart';

class _Item {
  const _Item(this.label, {this.asset, this.icon, this.route});
  final String label;
  final String? asset;
  final IconData? icon;
  final String? route; // null = sedang dikembangkan
}

class _Cat {
  const _Cat(this.title, this.accent, this.items);
  final String title;
  final int accent; // indeks AppPalette.accents
  final List<_Item> items;
}

const _cats = <_Cat>[
  _Cat('Pemindahan Dana', 0, [
    _Item('Transfer', asset: 'assets/images/menu_transfer.png', route: '/transfer'),
    _Item('Cardless', icon: Icons.smartphone_rounded, route: '/cardless'),
  ]),
  _Cat('Pembelian', 1, [
    _Item('Pulsa', asset: 'assets/images/menu_pulsa.png', route: '/bill/pulsa'),
    _Item('Paket Data', asset: 'assets/images/menu_paket_data.png', route: '/bill/paket'),
    _Item('PLN Prabayar', icon: Icons.bolt_rounded, route: '/bill/pln/token'),
  ]),
  _Cat('Isi Ulang', 4, [
    _Item('e-Wallet', icon: Icons.account_balance_wallet_rounded, route: '/bill/ewallet'),
    _Item('Uang Elektronik', asset: 'assets/images/menu_uang_elektronik.png'),
    _Item('Voucher Game', icon: Icons.sports_esports_rounded),
  ]),
  _Cat('Pembayaran', 3, [
    _Item('Pajak', asset: 'assets/images/menu_pajak.png'),
    _Item('Pendidikan', asset: 'assets/images/menu_pendidikan.png'),
    _Item('BPJS', icon: Icons.health_and_safety_rounded, route: '/bill/bpjs'),
    _Item('Asuransi', icon: Icons.volunteer_activism_rounded),
    _Item('Multifinance', icon: Icons.trending_up_rounded),
    _Item('Kartu Kredit', icon: Icons.credit_card_rounded),
    _Item('PDAM', icon: Icons.water_drop_rounded, route: '/bill/pdam'),
    _Item('PLN Pascabayar', icon: Icons.lightbulb_rounded, route: '/bill/pln/tagihan'),
    _Item('Telco', icon: Icons.phone_in_talk_rounded),
    _Item('TV Berlangganan', icon: Icons.live_tv_rounded),
    _Item('Kesehatan', icon: Icons.monitor_heart_rounded),
    _Item('PGN', icon: Icons.local_fire_department_rounded),
  ]),
  _Cat('Syariah', 6, [_Item('Ziswaf', icon: Icons.mosque_rounded)]),
  _Cat('Gaya Hidup', 2, [_Item('Gaya Hidup', asset: 'assets/images/menu_gaya_hidup.png', route: '/lifestyle')]),
];

/// "Menu Utama" (tombol Lainnya): semua menu per kategori + pencarian.
class MenuUtamaScreen extends StatefulWidget {
  const MenuUtamaScreen({super.key});
  @override
  State<MenuUtamaScreen> createState() => _MenuUtamaScreenState();
}

class _MenuUtamaScreenState extends State<MenuUtamaScreen> {
  String _q = '';

  void _open(_Item it) => it.route == null ? showComingSoon(context, it.label) : context.push(it.route!);

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final q = _q.toLowerCase();
    final cats = [
      for (final c in _cats)
        if (c.items.any((i) => i.label.toLowerCase().contains(q)))
          _Cat(c.title, c.accent, [
            for (final i in c.items)
              if (i.label.toLowerCase().contains(q)) i,
          ]),
    ];
    var n = 0;
    return Scaffold(
      appBar: JcAppBar(
        title: 'Menu Utama',
        trailing: Center(
          child: Pressable(
            onTap: () => showComingSoon(context, 'Ubah Menu Beranda'),
            child: Text('Ubah', style: AppText.labelBold.copyWith(color: p.primary)),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            'Sesuaikan Pilihan anda sampai dengan 8 menu yang akan tampil diberanda anda',
            style: AppText.label.copyWith(color: p.textBody),
          ),
          const SizedBox(height: 14),
          Container(
            height: 46,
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
                    key: const ValueKey('menu-search'),
                    onChanged: (v) => setState(() => _q = v),
                    style: AppText.label.copyWith(color: p.text, fontSize: 13),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: 'Temukan Menu',
                      hintStyle: AppText.label.copyWith(color: p.textMuted, fontSize: 13),
                    ),
                  ),
                ),
                Icon(Icons.search_rounded, color: p.primary),
              ],
            ),
          ),
          for (final c in cats)
            Container(
              margin: const EdgeInsets.only(top: 14),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .06), blurRadius: 10, offset: const Offset(0, 3))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(c.title, style: AppText.title.copyWith(color: p.textBody)),
                  const SizedBox(height: 6),
                  for (final (i, it) in c.items.indexed)
                    StaggerIn(
                      index: n++,
                      delayStep: const Duration(milliseconds: 18),
                      offsetY: .12,
                      child: Pressable(
                        key: ValueKey('menu-${it.label}'),
                        scale: .98,
                        onTap: () => _open(it),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            border: i == c.items.length - 1 ? null : Border(bottom: BorderSide(color: p.divider)),
                          ),
                          child: Row(
                            children: [
                              it.asset != null
                                  ? AppImage(it.asset!, width: 46, height: 46)
                                  : BillerTile(icon: it.icon, color: p.accents[c.accent], size: 44),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(it.label, style: AppText.label.copyWith(color: p.text, fontSize: 13.5)),
                              ),
                              if (it.route == null)
                                Text('Segera', style: AppText.caption.copyWith(color: p.textMuted))
                              else
                                Icon(Icons.chevron_right_rounded, color: p.textMuted),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ).animate().fadeIn(duration: 300.ms),
        ],
      ),
    );
  }
}
