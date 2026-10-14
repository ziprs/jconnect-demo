import 'package:flutter_test/flutter_test.dart';
import 'package:jconnect_demo/domain/models.dart';
import 'package:jconnect_demo/state/demo_store.dart';

BillDraft _draft({String id = 'b1', int nominal = 25000, int admin = 1500}) => BillDraft(
      draftId: id,
      category: TxnCategory.pembelian,
      billerKey: 'pulsa',
      jenis: 'Pulsa',
      receiptTitle: 'Pembelian Pulsa',
      receiptSubtitle: '087889172727 – XL Axiata',
      historyLine: 'Pulsa XL Axiata',
      customerNo: '087889172727',
      customerName: null,
      fromAccountId: 'simpeda',
      nominal: nominal,
      admin: admin,
      confirmRows: const [('Provider', 'XL Axiata'), ('Nomor Handphone', '087889172727')],
      receiptRows: const [('Provider', 'XL Axiata')],
      footer: const ['Pulsa akan bertambah otomatis'],
    );

void main() {
  test('commitBill memotong nominal + admin dan mencatat kategori', () {
    final s = DemoStore();
    final t = s.commitBill(_draft());
    expect(s.accountById('simpeda').balance, 17081961 - 26500);
    expect(t.category, TxnCategory.pembelian);
    expect(t.total, 26500);
    expect(t.billTitle, 'Pembelian Pulsa');
    expect(s.txns.first.id, t.id);
  });

  test('commitBill idempoten per draftId', () {
    final s = DemoStore();
    final a = s.commitBill(_draft());
    final b = s.commitBill(_draft());
    expect(a.id, b.id);
    expect(s.txns.length, 1);
  });

  test('transfer lama tetap berkategori transfer', () {
    final s = DemoStore();
    final t = s.commitTransfer(const TransferDraftStub().draft);
    expect(t.category, TxnCategory.transfer);
  });
}

class TransferDraftStub {
  const TransferDraftStub();
  TransferDraft get draft => const TransferDraft(
        draftId: 't1',
        kind: TransferKind.onUs,
        bank: Bank('JATIM', 'Bank Jatim'),
        toNumber: '1234567888',
        toName: 'Muhammad Nukman',
        fromAccountId: 'simpeda',
        method: null,
        amount: 50000,
        purpose: null,
        note: '',
      );
}
