import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/domain/models.dart';
import 'package:jconnect_demo/state/transfer_flow.dart';

import '../helpers.dart';

Future<TransferFlow> _openType(WidgetTester t, String key) async {
  final f = TransferFlow();
  await pumpApp(t, initial: '/transfer', flow: f);
  await settle(t);
  await t.tap(find.byKey(ValueKey('type-$key')));
  await settle(t);
  return f;
}

void main() {
  testWidgets('layar Transfer menampilkan bagian Pilih Jenis Transfer', (t) async {
    await pumpApp(t, initial: '/transfer');
    await settle(t);
    expect(find.text('Pilih Jenis Transfer'), findsOneWidget);
    for (final k in ['onus', 'bifast', 'online', 'skn', 'rtgs', 'terjadwal', 'proxy', 'va']) {
      expect(find.byKey(ValueKey('type-$k')), findsOneWidget, reason: k);
    }
  });

  testWidgets('Antar Bank Jatim membuka form on us', (t) async {
    final f = await _openType(t, 'onus');
    expect(f.kind, TransferKind.onUs);
    expect(find.text('Transfer Antar Bank Jatim'), findsOneWidget);
    expect(find.byKey(const ValueKey('field-norek')), findsOneWidget);
  });

  for (final (key, method, title) in [
    ('bifast', TransferMethod.biFast, 'Transfer BI-FAST'),
    ('online', TransferMethod.online, 'Transfer Online'),
    ('skn', TransferMethod.skn, 'Transfer SKN'),
    ('rtgs', TransferMethod.rtgs, 'Transfer RTGS'),
  ]) {
    testWidgets('$title membuka form antar bank lain dengan metode terpilih', (t) async {
      final f = await _openType(t, key);
      expect(f.kind, TransferKind.offUs);
      expect(f.method, method);
      expect(find.text(title), findsOneWidget);
      expect(find.byKey(const ValueKey('field-bank')), findsOneWidget);
    });
  }

  for (final key in ['terjadwal', 'proxy', 'va']) {
    testWidgets('$key memunculkan sheet sedang dikembangkan', (t) async {
      await _openType(t, key);
      expect(find.text('Fitur sedang dikembangkan'), findsOneWidget);
    });
  }

  testWidgets('ganti jenis di form menyesuaikan judul dan metode', (t) async {
    final f = await _openType(t, 'rtgs');
    await t.tap(find.text('Antar Bank Jatim'));
    await settle(t, const Duration(milliseconds: 600));
    expect(f.kind, TransferKind.onUs);
    expect(find.text('Transfer Antar Bank Jatim'), findsOneWidget);
    await t.tap(find.text('Antar Bank Lain'));
    await settle(t, const Duration(milliseconds: 600));
    expect(find.text('Transfer Antar Bank Lain'), findsOneWidget);
    expect(f.method, TransferMethod.biFast);
  });

  testWidgets('Transfer ke Tujuan Baru tetap membuka form tanpa jenis terpilih', (t) async {
    final f = TransferFlow();
    await pumpApp(t, initial: '/transfer', flow: f);
    await settle(t);
    await t.tap(find.text('Transfer ke Tujuan Baru'));
    await settle(t);
    expect(f.kind, isNull);
    expect(find.text('Transfer'), findsWidgets);
  });
}
