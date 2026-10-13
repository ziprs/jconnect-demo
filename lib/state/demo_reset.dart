import 'package:go_router/go_router.dart';

import '../features/home/savings_carousel.dart';
import 'demo_store.dart';

/// Kembalikan demo ke kondisi awal untuk pengunjung berikutnya.
void resetDemo(DemoStore store, GoRouter router) {
  SavingsCarousel.lastShown.clear();
  store.reset();
  router.go('/');
}
