import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/domain/menu_ids.dart';
import 'package:jconnect_demo/state/demo_store.dart';

void main() {
  test('menu Beranda default 7 menu', () {
    final s = DemoStore();
    expect(s.homeMenuIds, defaultHomeMenuIds);
  });

  test('setHomeMenus: buang duplikat, maks 8, lalu reset kembali ke default', () {
    final s = DemoStore();
    var n = 0;
    s.addListener(() => n++);
    s.setHomeMenus(['pajak', 'transfer', 'pajak', 'bpjs']);
    expect(s.homeMenuIds, ['pajak', 'transfer', 'bpjs']);
    expect(n, 1);
    expect(() => s.setHomeMenus(List.generate(9, (i) => 'm$i')), throwsArgumentError);
    s.reset();
    expect(s.homeMenuIds, defaultHomeMenuIds);
  });

  test('pengaturan: bahasa, notifikasi, pintasan ikut reset', () {
    final s = DemoStore();
    expect(s.languageEn, isFalse);
    expect(s.notifOn, isTrue);
    expect(s.shortcutOn, isFalse);
    s.languageEn = true;
    s.notifOn = false;
    s.shortcutOn = true;
    s.reset();
    expect(s.languageEn, isFalse);
    expect(s.notifOn, isTrue);
    expect(s.shortcutOn, isFalse);
  });
}
