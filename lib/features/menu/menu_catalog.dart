import 'package:flutter/material.dart';

import '../../theme/app_palette.dart';
import '../../widgets/app_image.dart';

/// Satu menu aplikasi. [route] null = belum ada alur demo ("segera hadir").
class MenuDef {
  const MenuDef(this.id, this.label, {this.homeLabel, this.asset, this.icon, this.route});
  final String id;
  final String label;

  /// Label di grid Beranda (boleh memakai baris baru).
  final String? homeLabel;
  final String? asset;
  final IconData? icon;
  final String? route;
}

class MenuCategory {
  const MenuCategory(this.title, this.accent, this.ids);
  final String title;
  final int accent; // indeks AppPalette.accents
  final List<String> ids;
}

const _defs = <MenuDef>[
  MenuDef('transfer', 'Transfer', asset: 'assets/images/menu_transfer.png', route: '/transfer'),
  MenuDef('cardless', 'Cardless', icon: Icons.mobile_screen_share_outlined, route: '/cardless'),
  MenuDef('pajak', 'Pajak', asset: 'assets/images/menu_pajak.png', route: '/pajak'),
  MenuDef('pendidikan', 'Pendidikan', asset: 'assets/images/menu_pendidikan.png'),
  MenuDef('bpjs', 'BPJS', icon: Icons.medical_services_outlined, route: '/bill/bpjs'),
  MenuDef('multifinance', 'Multifinance', icon: Icons.query_stats_rounded),
  MenuDef('pdam', 'PDAM', icon: Icons.water_drop_outlined, route: '/bill/pdam'),
  MenuDef('pln', 'PLN', icon: Icons.electric_bolt_outlined, route: '/bill/pln'),
  MenuDef('telco', 'Telco', icon: Icons.phone_in_talk_outlined),
  MenuDef('tv', 'TV Berlangganan', homeLabel: 'TV\nBerlangganan', icon: Icons.live_tv_outlined),
  MenuDef('kesehatan', 'Kesehatan', icon: Icons.monitor_heart_outlined),
  MenuDef('kereta', 'Tiket Kereta', icon: Icons.train_outlined),
  MenuDef('va', 'VA Lainnya', icon: Icons.more_horiz_rounded),
  MenuDef('ewallet', 'e-Wallet', icon: Icons.account_balance_wallet_outlined, route: '/bill/ewallet'),
  MenuDef('uang_elektronik', 'Uang Elektronik', homeLabel: 'Uang\nElektronik', asset: 'assets/images/menu_uang_elektronik.png'),
  MenuDef('pulsa', 'Pulsa', asset: 'assets/images/menu_pulsa.png', route: '/bill/pulsa'),
  MenuDef('paket_data', 'Paket Data', asset: 'assets/images/menu_paket_data.png', route: '/bill/paket'),
  MenuDef('pln_prabayar', 'PLN Prabayar', homeLabel: 'PLN\nPrabayar', icon: Icons.bolt_outlined, route: '/bill/pln/token'),
  MenuDef('ziswaf', 'Ziswaf', icon: Icons.mosque_outlined),
  MenuDef('emas', 'Emas', icon: Icons.view_in_ar_outlined),
  MenuDef('gaya_hidup', 'Gaya Hidup', asset: 'assets/images/menu_gaya_hidup.png', route: '/lifestyle'),
];

final menuById = {for (final d in _defs) d.id: d};

/// Kategori Menu Utama (urutan & isi dari app produksi; Gaya Hidup tambahan demo).
const menuCategories = <MenuCategory>[
  MenuCategory('Pemindahan Dana', 0, ['transfer', 'cardless']),
  MenuCategory('Pembayaran', 3, ['pajak', 'pendidikan', 'bpjs', 'multifinance', 'pdam', 'pln', 'telco', 'tv', 'kesehatan', 'kereta', 'va']),
  MenuCategory('Isi Ulang', 4, ['ewallet', 'uang_elektronik']),
  MenuCategory('Pembelian', 1, ['pulsa', 'paket_data', 'pln_prabayar']),
  MenuCategory('Syariah', 6, ['ziswaf', 'emas']),
  MenuCategory('Gaya Hidup', 2, ['gaya_hidup']),
];

int accentOf(String id) {
  for (final c in menuCategories) {
    if (c.ids.contains(id)) return c.accent;
  }
  return 4;
}

/// Ikon menu bergaya "3D" (kotak membulat bergradasi + kilau) seperti app produksi; aset asli bila ada.
class MenuIcon extends StatelessWidget {
  const MenuIcon(this.def, {super.key, this.size = 56});
  final MenuDef def;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (def.asset != null) return AppImage(def.asset!, width: size, height: size);
    final p = context.pal;
    final color = p.accents[accentOf(def.id)];
    // aset 3D punya ruang tepi ±8% — samakan agar ikon & label sejajar
    final box = size * .84;
    return Padding(
      padding: EdgeInsets.all(size * .08),
      child: Container(
        width: box,
        height: box,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(box * .32),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(color, Colors.white, .22)!, color, Color.lerp(color, Colors.black, .12)!],
            stops: const [0, .55, 1],
          ),
          boxShadow: [BoxShadow(color: color.withValues(alpha: .35), blurRadius: box * .16, offset: Offset(0, box * .07))],
        ),
        child: Stack(
          children: [
            // kilau atas
            Positioned(
              left: box * .1,
              right: box * .1,
              top: box * .05,
              height: box * .38,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(box * .3),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white.withValues(alpha: .32), Colors.white.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
            Center(
              child: Icon(def.icon, color: Colors.white, size: box * .52),
            ),
          ],
        ),
      ),
    );
  }
}
