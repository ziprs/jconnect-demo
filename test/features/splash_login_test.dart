import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  testWidgets('splash berpindah ke login', (t) async {
    await pumpApp(t);
    expect(find.byKey(const ValueKey('splash-screen')), findsOneWidget);
    await settle(t, const Duration(seconds: 4));
    expect(find.byKey(const ValueKey('login-screen')), findsOneWidget);
    expect(find.textContaining('Prita Maharani'), findsOneWidget);
  });

  testWidgets('tombol Login membuka Beranda', (t) async {
    await pumpApp(t, initial: '/login');
    await settle(t, const Duration(seconds: 2));
    await t.tap(find.text('Login'));
    await settle(t, const Duration(seconds: 3));
    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
  });

  testWidgets('Lupa Password memunculkan sheet sedang dikembangkan', (t) async {
    await pumpApp(t, initial: '/login');
    await settle(t);
    await t.tap(find.text('Lupa Password ?'));
    await settle(t);
    expect(find.text('Fitur sedang dikembangkan'), findsOneWidget);
  });
}
