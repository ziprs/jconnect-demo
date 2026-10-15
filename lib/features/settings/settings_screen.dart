import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/money.dart';
import '../../motion/pressable.dart';
import '../../state/bill_flow.dart';
import '../../state/demo_reset.dart';
import '../../state/demo_store.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/app_image.dart';
import '../../widgets/coming_soon_sheet.dart';
import '../../widgets/jc_app_bar.dart';
import '../../widgets/jc_button.dart';
import '../../widgets/jc_popup.dart';
import '../../widgets/toast.dart';

/// Profil nasabah demo — fiktif (email domain contoh, nomor tersamar).
class DemoProfile {
  static const name = 'Prita Maharani';
  static const email = 'prita.maharani@example.com';
  static const phone = '0812-xxxx-7890';
  static const nik = '3579xxxxxxxx0001';
  static const address = 'Kota Batu, Jawa Timur';
  static const version = 'Versi 1.8.0 · Demo';
}

/// Pengaturan (dari menu "Lainnya" navbar). Berfungsi: Profil, Info Rekening, sakelar Bahasa/Notifikasi/Pintasan, Keluar.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.watch<DemoStore>();
    void soon(String n) => showComingSoon(context, n);
    var i = 0;
    Widget item(String label, IconData icon, {VoidCallback? onTap, Widget? trailing, Key? key}) => _SettingsRow(
      key: key ?? ValueKey('set-$label'),
      label: label,
      icon: icon,
      onTap: onTap ?? (trailing == null ? () => soon(label) : null),
      trailing: trailing,
    ).animate().fadeIn(delay: (25 * i++).ms, duration: 220.ms).slideY(begin: .08, end: 0);

    return Scaffold(
      key: const ValueKey('settings-screen'),
      appBar: const JcAppBar(title: 'Pengaturan'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: p.surface, width: 3),
                  boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .12), blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: const ClipOval(child: AppImage('assets/images/avatar_nasabah.png', width: 92, height: 92, fit: BoxFit.cover)),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(DemoProfile.name, style: AppText.h2.copyWith(color: p.text)),
                    const SizedBox(height: 4),
                    Text(DemoProfile.email, style: AppText.label.copyWith(color: p.text)),
                    Text(DemoProfile.phone, style: AppText.label.copyWith(color: p.text)),
                  ],
                ),
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 14),
          Divider(color: p.divider, thickness: 6, height: 6),
          const _Section('Akun'),
          item(
            'Bahasa',
            Icons.translate_rounded,
            trailing: _LanguageToggle(
              en: s.languageEn,
              onChanged: (v) {
                s.languageEn = v;
                if (v) showToast(context, 'Mode demo: teks tetap Bahasa Indonesia', icon: Icons.translate_rounded);
              },
            ),
          ),
          item('Profil', Icons.person_outline_rounded, onTap: () => context.push('/settings/profil')),
          item('Sinkronisasi Akun', Icons.sync_rounded),
          const _Section('Keamanan'),
          item('Ubah Password', Icons.lock_outline_rounded),
          item('Ubah MPIN', Icons.vpn_key_outlined),
          const _Section('Info Lainnya'),
          item('Info Rekening', Icons.badge_outlined, onTap: () => context.push('/settings/rekening')),
          item(
            'Notifikasi',
            Icons.chat_bubble_outline_rounded,
            trailing: _Switch(key: const ValueKey('switch-notif'), value: s.notifOn, onChanged: (v) => s.notifOn = v),
          ),
          item(
            'Pintasan',
            Icons.shortcut_rounded,
            trailing: _Switch(key: const ValueKey('switch-pintasan'), value: s.shortcutOn, onChanged: (v) => s.shortcutOn = v),
          ),
          item('Proxy Manajemen', Icons.settings_outlined),
          item('Kategori Pengeluaran', Icons.price_change_outlined),
          item('Sanggahan Transaksi', Icons.receipt_long_outlined),
          item('Tema', Icons.image_outlined),
          item('Bantuan', Icons.more_horiz_rounded),
          item('Tanya Jawab', Icons.forum_outlined),
          item('Privasi & Kebijakan', Icons.verified_user_outlined),
          const SizedBox(height: 26),
          Center(
            child: JcButton(
              key: const ValueKey('settings-logout'),
              label: 'Keluar',
              width: 230,
              onTap: () async {
                final ok = await showJcPopup(
                  context,
                  message: 'Keluar dari JConnect Demo?',
                  subMessage: 'Data demo akan kembali ke awal untuk pengunjung berikutnya.',
                  primaryLabel: 'Keluar',
                  secondaryLabel: 'Batal',
                );
                if (ok == true && context.mounted) {
                  resetDemo(context.read<DemoStore>(), GoRouter.of(context), bill: context.read<BillFlow>(), to: '/login');
                }
              },
            ),
          ),
          const SizedBox(height: 26),
          Center(
            child: Text(DemoProfile.version, style: AppText.labelBold.copyWith(color: p.text)),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8),
    child: Text(title, style: AppText.title.copyWith(color: context.pal.textBody)),
  );
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({super.key, required this.label, required this.icon, this.onTap, this.trailing});
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final body = Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      height: 60,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .06), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          Icon(icon, color: p.text, size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Text(label, style: AppText.labelBold.copyWith(color: p.text)),
          ),
          trailing ?? Icon(Icons.chevron_right_rounded, color: p.text),
        ],
      ),
    );
    return onTap == null ? body : Pressable(scale: .98, onTap: onTap, child: body);
  }
}

class _Switch extends StatelessWidget {
  const _Switch({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Switch(
      value: value,
      onChanged: onChanged,
      activeThumbColor: p.surface,
      activeTrackColor: p.primary,
      inactiveThumbColor: p.surface,
      inactiveTrackColor: p.textMuted,
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    );
  }
}

/// "IND" + bendera Indonesia / Inggris dalam pil; ketuk untuk berganti.
class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle({required this.en, required this.onChanged});
  final bool en;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    Widget flag(bool isEn) => AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: isEn == en ? 1 : .35,
      child: SizedBox(width: 32, height: 32, child: CustomPaint(painter: _FlagPainter(isEn))),
    );
    return Pressable(
      key: const ValueKey('switch-bahasa'),
      onTap: () => onChanged(!en),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(en ? 'ENG' : 'IND', style: AppText.bodyBold.copyWith(color: p.text)),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(color: p.divider, borderRadius: BorderRadius.circular(24)),
            child: Row(children: [flag(false), const SizedBox(width: 8), flag(true)]),
          ),
        ],
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  _FlagPainter(this.uk);
  final bool uk;
  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.save();
    canvas.clipPath(Path()..addOval(r));
    if (!uk) {
      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height / 2), Paint()..color = const Color(0xFFCE1126));
      canvas.drawRect(Rect.fromLTWH(0, size.height / 2, size.width, size.height / 2), Paint()..color = Colors.white);
    } else {
      canvas.drawRect(r, Paint()..color = const Color(0xFF012169));
      final w = Paint()
        ..color = Colors.white
        ..strokeWidth = size.width * .2;
      canvas.drawLine(Offset.zero, Offset(size.width, size.height), w);
      canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), w);
      final red = Paint()
        ..color = const Color(0xFFC8102E)
        ..strokeWidth = size.width * .08;
      canvas.drawLine(Offset.zero, Offset(size.width, size.height), red);
      canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), red);
      canvas.drawRect(Rect.fromCenter(center: r.center, width: size.width, height: size.height * .3), Paint()..color = Colors.white);
      canvas.drawRect(Rect.fromCenter(center: r.center, width: size.width * .3, height: size.height), Paint()..color = Colors.white);
      canvas.drawRect(Rect.fromCenter(center: r.center, width: size.width, height: size.height * .18), red);
      canvas.drawRect(Rect.fromCenter(center: r.center, width: size.width * .18, height: size.height), red);
    }
    canvas.restore();
    canvas.drawOval(
      r.deflate(.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.black12,
    );
  }

  @override
  bool shouldRepaint(_FlagPainter old) => old.uk != uk;
}

/// Profil nasabah (data fiktif).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    const rows = <(String, String)>[
      ('Nama Lengkap', DemoProfile.name),
      ('NIK', DemoProfile.nik),
      ('Email', DemoProfile.email),
      ('Nomor Handphone', DemoProfile.phone),
      ('Alamat', DemoProfile.address),
    ];
    return Scaffold(
      appBar: const JcAppBar(title: 'Profil'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Center(
            child: ClipOval(child: AppImage('assets/images/avatar_nasabah.png', width: 104, height: 104, fit: BoxFit.cover)),
          ).animate().scale(duration: 300.ms, curve: Curves.easeOutBack),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .06), blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Column(
              children: [
                for (final (i, (k, v)) in rows.indexed)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: i == rows.length - 1 ? null : Border(bottom: BorderSide(color: p.divider)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(k, style: AppText.label.copyWith(color: p.textMuted)),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            v,
                            textAlign: TextAlign.right,
                            style: AppText.labelBold.copyWith(color: p.text),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Data profil ini fiktif untuk keperluan demo.',
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(color: p.textMuted),
          ),
        ],
      ),
    );
  }
}

/// Info Rekening: daftar rekening demo milik nasabah.
class AccountInfoScreen extends StatelessWidget {
  const AccountInfoScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.watch<DemoStore>();
    return Scaffold(
      appBar: const JcAppBar(title: 'Info Rekening'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (i, a) in s.accounts.indexed)
            Container(
              key: ValueKey('acc-info-${a.id}'),
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .08), blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: AppImage(a.cardAsset, width: 112, height: 70, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.product, style: AppText.labelBold.copyWith(color: p.text, fontSize: 12)),
                        const SizedBox(height: 2),
                        Text(a.number, style: AppText.label.copyWith(color: p.textBody, letterSpacing: 1)),
                        Text(a.holder, style: AppText.caption.copyWith(color: p.textBody)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              s.isBalanceHidden(a.id) ? '••••••••' : formatRupiah(a.balance),
                              style: AppText.labelBold.copyWith(color: p.primary),
                            ),
                            const SizedBox(width: 8),
                            Pressable(
                              onTap: () => s.toggleBalanceHidden(a.id),
                              child: Icon(
                                s.isBalanceHidden(a.id) ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                size: 18,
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
            ).animate().fadeIn(delay: (80 * i).ms).slideX(begin: .06, end: 0),
        ],
      ),
    );
  }
}
