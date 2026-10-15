import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../data/demo_seed.dart';
import '../../domain/greeting.dart';
import '../../motion/pressable.dart';
import '../../motion/sfx.dart';
import '../../motion/stagger_in.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';
import '../../widgets/brand_background.dart';
import '../../widgets/coming_soon_sheet.dart';
import '../../state/bill_flow.dart';
import '../../state/demo_store.dart';
import '../home/savings_carousel.dart';

import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _pwLen = 8;
  int _typed = 0;
  bool _show = false;
  bool _busy = false;
  Timer? _typer;

  @override
  void initState() {
    super.initState();
    // Password demo "diketik" otomatis: pengunjung cukup menekan Login.
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      _typer = Timer.periodic(const Duration(milliseconds: 90), (t) {
        if (!mounted || _typed >= _pwLen) return t.cancel();
        setState(() => _typed++);
      });
    });
  }

  @override
  void dispose() {
    _typer?.cancel();
    super.dispose();
  }

  Future<void> _login() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _typed = _pwLen;
    });
    Sfx.tap();
    await Future.delayed(const Duration(milliseconds: 750));
    if (!mounted) return;
    // Setiap login = sesi baru: saldo kembali Rp 1 miliar, riwayat & favorit dikosongkan.
    SavingsCarousel.lastShown.clear();
    context.read<DemoStore>().reset();
    context.read<BillFlow>().reset();
    context.go('/home');
  }

  void _soon(String name) => showComingSoon(context, name);

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return PopScope(
      // halaman akar: back sistem tidak boleh menutup aplikasi demo
      canPop: false,
      child: Scaffold(
        key: const ValueKey('login-screen'),
        body: BrandBackground(
          child: Stack(
            children: [
              SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: 56),
                    const Hero(tag: 'jc-logo', child: AppImage('assets/images/logo_jconnect_color.png', width: 170)),
                    const Spacer(),
                    _card(p),
                    const SizedBox(height: 18),
                    _pullStrip(p),
                  ],
                ),
              ),
              Positioned(top: MediaQuery.paddingOf(context).top + 70, right: 0, child: _lihatSaldoTab(p)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _lihatSaldoTab(AppPalette p) => Pressable(
    onTap: () => _soon('Lihat Saldo'),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadius.horizontal(left: Radius.circular(18)),
        boxShadow: [BoxShadow(color: p.shadow, blurRadius: 10)],
      ),
      child: RotatedBox(
        quarterTurns: 1,
        child: Text(
          'Lihat Saldo',
          style: AppText.label.copyWith(color: p.primary, fontWeight: FontWeight.w600),
        ),
      ),
    ),
  ).animate(delay: 500.ms).slideX(begin: 1, end: 0, duration: 500.ms, curve: Curves.easeOutCubic);

  Widget _card(AppPalette p) {
    final greeting = '${greetingFor(DateTime.now())}, ${DemoSeed.customerName}';
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: p.shadow, blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            greeting,
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: p.textBody, fontSize: 15),
          ),
          const SizedBox(height: 16),
          _passwordField(p),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Pressable(
                  onTap: _login,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 58,
                    decoration: BoxDecoration(
                      color: p.primary,
                      borderRadius: BorderRadius.circular(29),
                      boxShadow: [BoxShadow(color: p.primary.withValues(alpha: .3), blurRadius: 14, offset: const Offset(0, 5))],
                    ),
                    alignment: Alignment.center,
                    child: _busy
                        ? SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.6, color: p.onPrimary))
                        : Text('Login', style: AppText.title.copyWith(color: p.onPrimary)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Pressable(
                onTap: _login,
                child: Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(color: p.primary, borderRadius: BorderRadius.circular(16)),
                  child: Icon(Icons.fingerprint_rounded, color: p.onPrimary, size: 38),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: Pressable(
              onTap: () => _soon('Lupa Password'),
              child: Text('Lupa Password ?', style: AppText.label.copyWith(color: p.primary, fontSize: 13)),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final (i, q) in const [
                ('Tarik Tunai', 'assets/images/quick_tarik_tunai.png', Icons.atm_rounded),
                ('E-Wallet', 'assets/images/quick_ewallet.png', Icons.account_balance_wallet_rounded),
                ('QRIS', 'assets/images/quick_qris.png', Icons.qr_code_2_rounded),
              ].indexed)
                StaggerIn(
                  index: i,
                  baseDelay: const Duration(milliseconds: 450),
                  child: Pressable(
                    onTap: () => _soon(q.$1),
                    child: SizedBox(
                      width: 84,
                      child: Column(
                        children: [
                          SizedBox(width: 42, height: 42, child: _quickIcon(p, q.$2, q.$3, i)),
                          const SizedBox(height: 6),
                          Text(q.$1, style: AppText.caption.copyWith(color: p.text, fontSize: 11)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    ).animate(delay: 250.ms).fadeIn(duration: 400.ms).slideY(begin: .25, end: 0, duration: 650.ms, curve: Curves.easeOutCubic);
  }

  Widget _quickIcon(AppPalette p, String asset, IconData fallback, int i) => Stack(
    alignment: Alignment.center,
    children: [
      Container(
        decoration: BoxDecoration(
          color: [p.primary, p.warning, p.primaryDark][i].withValues(alpha: .9),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(child: Icon(fallback, color: p.onPrimary, size: 22)),
      ),
      Positioned.fill(child: AppImage(asset, fit: BoxFit.contain)),
    ],
  );

  Widget _passwordField(AppPalette p) {
    final text = _show ? 'demo1234'.substring(0, _typed) : '•' * _typed;
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _typed > 0 ? p.primary : p.border, width: 1.2),
      ),
      child: Row(
        children: [
          Icon(Icons.lock_outline_rounded, color: p.textMuted, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: _typed == 0
                ? Text('Masukkan Password', style: AppText.body.copyWith(color: p.textMuted))
                : Text(
                    text,
                    style: AppText.body.copyWith(color: p.text, letterSpacing: _show ? .5 : 3),
                  ),
          ),
          Pressable(
            onTap: () => setState(() => _show = !_show),
            child: Icon(_show ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: p.textMuted, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _pullStrip(AppPalette p) => Pressable(
    onTap: () => _soon('Produk Kami'),
    child: Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: p.surface.withValues(alpha: .85),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.keyboard_arrow_up_rounded,
            color: p.textMuted,
          ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(begin: 2, end: -3, duration: 800.ms, curve: Curves.easeInOut),
          Text('Tarik ke atas untuk lihat produk kami', style: AppText.label.copyWith(color: p.text)),
        ],
      ),
    ),
  );
}
