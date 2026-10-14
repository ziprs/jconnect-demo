import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../motion/pressable.dart';
import '../theme/app_palette.dart';
import '../theme/text.dart';
import 'bill_flow.dart';
import 'demo_reset.dart';
import 'demo_store.dart';

/// Mengawasi sentuhan. Bila tidak ada sentuhan selama `DemoStore.idleResetSeconds`,
/// tampil hitung mundur 10 dtk lalu demo di-reset ke Splash. 0 = mati.
class IdleWatcher extends StatefulWidget {
  const IdleWatcher({super.key, required this.router, required this.child});
  final GoRouter router;
  final Widget child;

  static const countdownSeconds = 10;

  @override
  State<IdleWatcher> createState() => _IdleWatcherState();
}

class _IdleWatcherState extends State<IdleWatcher> {
  Timer? _idle;
  Timer? _tick;
  int? _left; // detik tersisa saat hitung mundur tampil
  late DemoStore _store;
  int _secs = -1;

  @override
  void initState() {
    super.initState();
    _store = context.read<DemoStore>()..addListener(_onStore);
    _onStore();
  }

  void _onStore() {
    if (_store.idleResetSeconds == _secs) return;
    _secs = _store.idleResetSeconds;
    _schedule();
  }

  @override
  void dispose() {
    _store.removeListener(_onStore);
    _idle?.cancel();
    _tick?.cancel();
    super.dispose();
  }

  String get _path => widget.router.routerDelegate.currentConfiguration.uri.path;

  void _schedule() {
    _idle?.cancel();
    _tick?.cancel();
    if (_left != null && mounted) setState(() => _left = null);
    if (_secs <= 0) return;
    final wait = (_secs - IdleWatcher.countdownSeconds).clamp(1, 1 << 30);
    _idle = Timer(Duration(seconds: wait), _startCountdown);
  }

  void _startCountdown() {
    if (!mounted) return;
    // Di Splash/Login sudah kondisi awal — cukup jadwalkan ulang.
    if (_path == '/' || _path == '/login') return _schedule();
    setState(() => _left = IdleWatcher.countdownSeconds);
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      final next = (_left ?? 0) - 1;
      if (next <= 0) {
        t.cancel();
        setState(() => _left = null);
        resetDemo(_store, widget.router, bill: context.read<BillFlow>());
        _schedule();
      } else {
        setState(() => _left = next);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _schedule(),
      child: Stack(
        children: [
          widget.child,
          if (_left != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 24 + MediaQuery.paddingOf(context).bottom,
              child: _Countdown(left: _left!),
            ),
        ],
      ),
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.left});
  final int left;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        decoration: BoxDecoration(
          color: p.text,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: p.shadow, blurRadius: 20, offset: const Offset(0, 6))],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 36,
              height: 36,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: left / IdleWatcher.countdownSeconds,
                    strokeWidth: 3,
                    color: p.gold,
                    backgroundColor: p.textBody,
                  ),
                  Text('$left', style: AppText.bodyBold.copyWith(color: p.onPrimary)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Tidak ada aktivitas.\nKembali ke awal dalam $left detik',
                style: AppText.label.copyWith(color: p.onPrimary, fontSize: 13),
              ),
            ),
            Pressable(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: p.primary, borderRadius: BorderRadius.circular(12)),
                child: Text('Lanjutkan', style: AppText.labelBold.copyWith(color: p.onPrimary)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
