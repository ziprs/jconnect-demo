import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/data/demo_seed.dart';
import 'package:jconnect_demo/domain/models.dart';
import 'package:jconnect_demo/state/demo_store.dart';

TransferDraft _draft({String id = 'd1', TransferKind kind = TransferKind.offUs, int amount = 100000}) => TransferDraft(
      draftId: id,
      kind: kind,
      bank: kind == TransferKind.onUs ? DemoSeed.bankJatim : DemoSeed.bankByCode('BCA'),
      toNumber: '2121223434',
      toName: 'Bagus Santoso',
      fromAccountId: 'siklus',
      method: kind == TransferKind.offUs ? TransferMethod.biFast : null,
      amount: amount,
      purpose: kind == TransferKind.offUs ? 'Pemindahan Dana' : null,
      note: 'Bayar sekolah',
    );

void main() {
  test('commitTransfer mengurangi saldo sebesar nominal + biaya dan menambah mutasi di depan', () {
    final s = DemoStore();
    var notified = 0;
    s.addListener(() => notified++);
    final t = s.commitTransfer(_draft());
    expect(s.accountById('siklus').balance, 15000000 - 100000 - 2500);
    expect(s.txns.first.id, t.id);
    expect(t.total, 102500);
    expect(s.lastTxnId, t.id);
    expect(notified, greaterThan(0));
  });

  test('commit draft yang sama dua kali hanya memotong saldo sekali', () {
    final s = DemoStore();
    final a = s.commitTransfer(_draft());
    final b = s.commitTransfer(_draft());
    expect(a.id, b.id);
    expect(s.txns.length, 1);
    expect(s.accountById('siklus').balance, 15000000 - 102500);
  });

  test('on us tanpa biaya', () {
    final s = DemoStore();
    s.commitTransfer(_draft(kind: TransferKind.onUs, amount: 50000));
    expect(s.accountById('siklus').balance, 15000000 - 50000);
  });

  test('reset mengembalikan seed', () {
    final s = DemoStore();
    s.commitTransfer(_draft());
    s.addFavorite(name: 'X Y', bankCode: 'BCA', number: '9999999999');
    s.toggleBalanceHidden('simpeda');
    s.toggleBalanceHidden('siklus');
    s.reset();
    expect(s.accountById('siklus').balance, 15000000);
    expect(s.txns, isEmpty);
    expect(s.contacts.length, DemoSeed.contacts.length);
    expect(s.isBalanceHidden('simpeda'), isFalse);
    expect(s.isBalanceHidden('siklus'), isTrue);
  });

  test('addFavorite menambah kontak baru favorit, atau menandai kontak lama', () {
    final s = DemoStore();
    s.addFavorite(name: 'Fajar Nugroho', bankCode: 'BCA', number: '5566778899');
    expect(s.contacts.where((c) => c.number == '5566778899' && c.favorite).length, 1);
    s.addFavorite(name: 'Andi Pratama', bankCode: 'JATIM', number: '0092345678');
    expect(s.contacts.firstWhere((c) => c.number == '0092345678').favorite, isTrue);
    expect(s.isFavorite('JATIM', '0092345678'), isTrue);
  });

  test('pengaturan tidak ikut di-reset', () {
    final s = DemoStore();
    s.soundOn = false;
    s.idleResetSeconds = 0;
    s.reset();
    expect(s.soundOn, isFalse);
    expect(s.idleResetSeconds, 0);
  });
}
