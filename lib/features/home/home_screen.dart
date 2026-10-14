import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../motion/pressable.dart';
import '../../widgets/app_image.dart';
import '../../widgets/coming_soon_sheet.dart';
import '../../widgets/page_transitions.dart';
import 'home_header.dart';
import 'home_sections.dart';
import 'jc_navbar.dart';
import 'menu_grid.dart';
import 'poin_cards.dart';
import 'savings_carousel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _staffTimer;

  void _openTransfer([Rect? from]) {
    RevealOrigin.rect = from;
    context.push('/transfer');
  }

  void _onMenu(MenuItemData m, Rect rect) {
    if (m.label == 'Transfer') return _openTransfer(rect);
    const routes = {'Pulsa': '/bill/pulsa', 'Paket Data': '/bill/paket', 'Gaya Hidup': '/lifestyle', 'Lainnya': '/menu'};
    final r = routes[m.label];
    if (r != null) {
      context.push(r);
      return;
    }
    showComingSoon(context, m.label.replaceAll('\n', ' '), onTryTransfer: _openTransfer);
  }

  // Panel petugas: tekan lama logo ±3 dtk.
  void _staffStart() {
    _staffTimer?.cancel();
    _staffTimer = Timer(const Duration(milliseconds: 2500), () {
      if (mounted) context.push('/staff');
    });
  }

  void _staffEnd() => _staffTimer?.cancel();

  @override
  void dispose() {
    _staffTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    // header hijau → ikon status bar putih
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: PopScope(
        // halaman akar: back sistem tidak boleh menutup aplikasi demo
        canPop: false,
        child: Scaffold(
          key: const ValueKey('home-screen'),
          extendBody: true,
          body: Stack(
            children: [
              CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Column(
                          children: [
                            HomeHeader(
                              logoKey: const ValueKey('home-logo'),
                              onLogoLongPressStart: _staffStart,
                              onLogoLongPressEnd: _staffEnd,
                            ),
                            const SizedBox(height: 80),
                          ],
                        ),
                        const Positioned(left: 0, right: 0, bottom: 0, child: PoinCards()),
                      ],
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: HomeSection(index: 0, child: MenuGrid(onTap: _onMenu)),
                  ),
                  const SliverToBoxAdapter(
                    child: HomeSection(
                      index: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionTitle('Jenis Tabungan', action: 'Ajukan Tabungan'),
                          SavingsCarousel(),
                        ],
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: EwalletSection()),
                  const SliverToBoxAdapter(
                    child: HomeSection(
                      index: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionTitle('Pinjaman', action: 'Ajukan Pinjaman'),
                          AssetStrip(
                            height: 100,
                            items: [
                              ('assets/images/pinjaman_1.png', 224, 'Kredit Multiguna'),
                              ('assets/images/pinjaman_2.png', 224, 'Kredit Usaha Rakyat'),
                            ],
                          ),
                          SizedBox(height: 18),
                        ],
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: HomeSection(
                      index: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionTitle('Deposito', action: 'Buka Deposito'),
                          AssetStrip(
                            height: 90,
                            items: [
                              ('assets/images/deposito_1.png', 249, 'Deposito Berjangka'),
                              ('assets/images/deposito_2.png', 329, 'Deposito'),
                            ],
                          ),
                          SizedBox(height: 18),
                        ],
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: HomeSection(
                      index: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionTitle('Promo'),
                          AssetStrip(
                            height: 198,
                            featureName: 'Promo',
                            items: [
                              ('assets/images/promo_1.png', 145, 'Promo'),
                              ('assets/images/promo_2.png', 145, 'Promo'),
                              ('assets/images/promo_3.png', 145, 'Promo'),
                            ],
                          ),
                          SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: JcNavbar.barH + bottomInset + 70)),
                ],
              ),
              Positioned(
                right: 8,
                bottom: JcNavbar.barH + bottomInset + 6,
                child: Pressable(
                  key: const ValueKey('fab-last-txn'),
                  onTap: () => context.push('/history'),
                  child: const AppImage('assets/images/fab_transaksi_terakhir.png', width: 124, height: 100),
                ).animate(delay: 900.ms).fadeIn().slideX(begin: .6, end: 0, duration: 600.ms, curve: Curves.easeOutBack),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: JcNavbar(onTryTransfer: _openTransfer),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
