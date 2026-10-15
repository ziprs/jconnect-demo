import 'package:go_router/go_router.dart';

import '../features/home/savings_carousel.dart';
import '../widgets/page_transitions.dart';
import 'bill_flow.dart';
import 'demo_store.dart';

/// Kembalikan demo ke kondisi awal untuk pengunjung berikutnya.
/// [to]: '/' (splash, default untuk reset petugas/idle) atau '/login' (tombol Keluar).
void resetDemo(DemoStore store, GoRouter router, {BillFlow? bill, String to = '/'}) {
  SavingsCarousel.lastShown.clear();
  RevealOrigin.rect = null;
  store.reset();
  bill?.reset();
  router.go(to);
}
