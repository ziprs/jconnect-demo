import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/domain/models.dart';
import 'package:jconnect_demo/domain/transfer_rules.dart';
import 'package:jconnect_demo/state/bill_flow.dart';
import 'package:jconnect_demo/state/demo_store.dart';
import 'package:jconnect_demo/widgets/jc_button.dart';

import '../helpers.dart';

BillDraft _big(String src) => BillDraft(
      draftId: 'big',
      category: TxnCategory.pembelian,
      billerKey: 'pln_token',
      jenis: 'PLN Prabayar',
      receiptTitle: 'Pembelian PLN',
      receiptSubtitle: 'x',
      historyLine: 'Token PLN',
      customerNo: '12345588612',
      customerName: 'X',
      fromAccountId: src,
      nominal: 50000000,
      admin: 2500,
      confirmRows: const [],
      receiptRows: const [],
      footer: const [],
    );

void main() {
  // Review2 #1: saldo tidak boleh minus lewat biller.
  test('commitBill menolak bila saldo tidak cukup (saldo tidak berubah)', () {
    final s = DemoStore();
    s.commitTransfer(const TransferDraft(
      draftId: 'drain',
      kind: TransferKind.offUs,
      bank: Bank('BCA', 'Bank BCA'),
      toNumber: '2121223434',
      toName: 'X',
      fromAccountId: 'simpeda',
      method: TransferMethod.rtgs,
      amount: 999900000,
      purpose: 'Lainnya',
      note: '',
    ));
    final before = s.accountById('simpeda').balance;
    expect(() => s.commitBill(_big('simpeda')), throwsA(isA<StateError>()));
    expect(s.accountById('simpeda').balance, before);
    expect(s.txns.length, 1);
  });

  testWidgets('Konfirmasi biller dengan saldo kurang → pop-up Saldo tidak cukup, tidak lanjut ke MPIN', (t) async {
    final s = DemoStore();
    s.commitTransfer(const TransferDraft(
      draftId: 'drain',
      kind: TransferKind.offUs,
      bank: Bank('BCA', 'Bank BCA'),
      toNumber: '2121223434',
      toName: 'X',
      fromAccountId: 'simpeda',
      method: TransferMethod.rtgs,
      amount: 999900000,
      purpose: 'Lainnya',
      note: '',
    ));
    final f = BillFlow()..setDraft(_big('simpeda'));
    await pumpApp(t, initial: '/bill/confirm', store: s, bill: f);
    await settle(t);
    await t.tap(find.widgetWithText(JcButton, 'Konfirmasi'));
    await settle(t);
    expect(find.text(TransferRules.msgBalance), findsOneWidget);
    expect(find.text('Masukkan 6 Digit MPIN Anda'), findsNothing);
  });

  // Review2 #2: rekening sumber & draf biller tidak terbawa ke pengunjung berikutnya.
  testWidgets('Login mengembalikan BillFlow ke rekening pertama tanpa draf', (t) async {
    final f = BillFlow()
      ..setSource('siklus')
      ..setDraft(_big('siklus'));
    await pumpApp(t, initial: '/login', bill: f);
    await settle(t, const Duration(seconds: 2));
    await t.tap(find.text('Login'));
    await settle(t, const Duration(seconds: 3));
    expect(f.fromAccountId, 'simpeda');
    expect(f.draft, isNull);
  });
}
