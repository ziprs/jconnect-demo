import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../desktop/desktop_mode.dart';
import '../../motion/pressable.dart';
import '../../state/demo_reset.dart';
import '../../state/bill_flow.dart';
import '../../state/demo_store.dart';
import '../../theme/app_palette.dart';
import '../../theme/text.dart';
import '../../widgets/jc_app_bar.dart';
import '../../widgets/jc_popup.dart';
import '../../widgets/toast.dart';

/// Panel petugas (tersembunyi): PIN 4 digit → reset demo, suara, idle reset, tema.
class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});
  static const pin = '2468';
  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  String _entered = '';
  bool _unlocked = false;
  int _shake = 0;

  void _digit(String d) {
    if (_entered.length >= 4) return;
    HapticFeedback.selectionClick();
    setState(() => _entered += d);
    if (_entered.length == 4) {
      Future.delayed(const Duration(milliseconds: 150), () {
        if (!mounted) return;
        setState(() {
          if (_entered == StaffScreen.pin) {
            _unlocked = true;
          } else {
            _shake++;
            HapticFeedback.heavyImpact();
          }
          _entered = '';
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JcAppBar(title: 'Panel Petugas', onBack: () => context.canPop() ? context.pop() : context.go('/home')),
      body: AnimatedSwitcher(duration: const Duration(milliseconds: 350), child: _unlocked ? const _Panel() : _pinPad(context)),
    );
  }

  Widget _pinPad(BuildContext context) {
    final p = context.pal;
    return Column(
      key: const ValueKey('pin'),
      children: [
        const SizedBox(height: 40),
        Icon(Icons.admin_panel_settings_rounded, size: 56, color: p.primary),
        const SizedBox(height: 12),
        Text('Masukkan PIN Petugas', style: AppText.title.copyWith(color: p.text)),
        const SizedBox(height: 16),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 4; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _entered.length ? p.primary : p.surface,
                  border: Border.all(color: p.primary),
                ),
              ),
          ],
        ).animate(key: ValueKey(_shake), target: _shake > 0 ? 1 : 0).shakeX(hz: 6, amount: 8, duration: 400.ms),
        const Spacer(),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          ['', '0', '<'],
        ])
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final k in row)
                SizedBox(
                  width: 96,
                  height: 72,
                  child: k.isEmpty
                      ? null
                      : Center(
                          child: Pressable(
                            haptic: false,
                            debounce: false,
                            onTap: () => k == '<'
                                ? setState(() => _entered = _entered.isEmpty ? '' : _entered.substring(0, _entered.length - 1))
                                : _digit(k),
                            child: Container(
                              width: 60,
                              height: 60,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: p.primary),
                              ),
                              child: k == '<'
                                  ? Icon(Icons.backspace_outlined, color: p.primary)
                                  : Text(k, style: AppText.h2.copyWith(color: p.primary)),
                            ),
                          ),
                        ),
                ),
            ],
          ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel();

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.watch<DemoStore>();
    Widget section(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
      child: Text(t, style: AppText.labelBold.copyWith(color: p.textMuted, letterSpacing: .6)),
    );
    Widget card(Widget child) => Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: p.shadow.withValues(alpha: .08), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: child,
    );
    return ListView(
      key: const ValueKey('panel'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        section('PENGUNJUNG BERIKUTNYA'),
        Pressable(
          onTap: () async {
            final ok = await showJcPopup(
              context,
              message: 'Reset demo? Saldo, riwayat, dan favorit kembali ke awal.',
              primaryLabel: 'Ya, Reset',
              secondaryLabel: 'Batal',
            );
            if (ok == true && context.mounted) resetDemo(context.read<DemoStore>(), GoRouter.of(context), bill: context.read<BillFlow>());
          },
          child: Container(
            height: 64,
            decoration: BoxDecoration(color: p.primary, borderRadius: BorderRadius.circular(14)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.restart_alt_rounded, color: p.onPrimary, size: 28),
                const SizedBox(width: 10),
                Text('Reset Demo', style: AppText.title.copyWith(color: p.onPrimary)),
              ],
            ),
          ),
        ),
        section('SUARA'),
        card(
          Row(
            children: [
              Icon(s.soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: p.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text('Efek suara (bunyi sukses, gembok)', style: AppText.body.copyWith(color: p.text)),
              ),
              Switch(value: s.soundOn, activeThumbColor: p.primary, onChanged: (v) => s.soundOn = v),
            ],
          ),
        ),
        section('RESET OTOMATIS BILA TIDAK DISENTUH'),
        card(
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final v in const [0, 60, 90, 120])
                ChoiceChip(
                  label: Text(v == 0 ? 'Mati' : '$v dtk'),
                  selected: s.idleResetSeconds == v,
                  selectedColor: p.primarySoft,
                  labelStyle: AppText.label.copyWith(color: s.idleResetSeconds == v ? p.primary : p.text),
                  onSelected: (_) => s.idleResetSeconds = v,
                ),
            ],
          ),
        ),
        section('TEMA'),
        card(
          Row(
            children: [
              for (final (name, color, active) in [('Hijau', p.primary, true), ('Merah', p.danger, false), ('Emas', p.gold, false)])
                Expanded(
                  child: Pressable(
                    onTap: active ? null : () => showToast(context, 'Tema $name segera hadir', icon: Icons.palette_rounded),
                    child: Column(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color,
                            border: Border.all(color: active ? p.text : p.surface, width: 3),
                          ),
                          child: active ? Icon(Icons.check_rounded, color: p.onPrimary) : null,
                        ),
                        const SizedBox(height: 6),
                        Text(active ? name : '$name (segera)', style: AppText.caption.copyWith(color: p.text, fontSize: 11)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (DesktopMode.enabled) ...[
          section('APLIKASI'),
          Pressable(
            onTap: () async {
              final ok = await showJcPopup(context, message: 'Tutup aplikasi JConnect Demo?', primaryLabel: 'Ya, Tutup', secondaryLabel: 'Batal');
              if (ok == true) exit(0);
            },
            child: card(
              Row(
                children: [
                  Icon(Icons.power_settings_new_rounded, color: p.danger),
                  const SizedBox(width: 12),
                  Expanded(child: Text('Tutup Aplikasi', style: AppText.bodyBold.copyWith(color: p.danger))),
                  Text('Alt+F4', style: AppText.label.copyWith(color: p.textMuted)),
                ],
              ),
            ),
          ),
        ],
        section('INFO'),
        card(
          Text(
            'JConnect Demo v1 — aplikasi edukasi offline. Semua nama, nomor rekening, dan saldo adalah fiktif. '
            'Tidak terhubung ke sistem Bank Jatim.\n\nBuka panel ini: tekan lama logo JConnect di Beranda ±3 detik.',
            style: AppText.label.copyWith(color: p.textBody),
          ),
        ),
      ],
    );
  }
}
