import 'package:flutter/foundation.dart';

import '../data/demo_seed.dart';
import '../domain/models.dart';
import '../domain/transfer_types.dart';
import 'demo_store.dart';

/// State satu alur transfer (dari layar Transfer sampai MPIN).
class TransferFlow extends ChangeNotifier {
  String draftId = '';

  /// Judul layar form (mengikuti jenis transfer yang dipilih).
  String title = 'Transfer';
  TransferKind? kind;
  Bank? bank;
  String toNumber = '';
  String toName = '';
  String fromAccountId = DemoSeed.accounts.first.id;
  TransferMethod? method;
  int amount = 0;
  String? purpose;
  String note = '';

  /// Mulai alur baru (opsional dari kontak tersimpan).
  void start(DemoStore store, {Contact? contact, TransferType? type}) {
    draftId = store.newDraftId();
    method = null;
    amount = 0;
    purpose = null;
    note = '';
    toName = '';
    fromAccountId = DemoSeed.accounts.first.id;
    if (contact != null) {
      bank = DemoSeed.bankByCode(contact.bankCode);
      kind = bank!.isJatim ? TransferKind.onUs : TransferKind.offUs;
      toNumber = contact.number;
    } else {
      bank = null;
      kind = null;
      toNumber = '';
    }
    title = 'Transfer';
    if (type != null && type.kind != null) {
      title = type.title;
      kind = type.kind;
      bank = kind == TransferKind.onUs ? DemoSeed.bankJatim : null;
      method = type.method;
    }
    notifyListeners();
  }

  void setKind(TransferKind k) {
    if (kind == k) return;
    kind = k;
    bank = k == TransferKind.onUs ? DemoSeed.bankJatim : null;
    // pilihan manual di form → judul umum per jenis; metode kembali ke default BI-FAST
    title = k == TransferKind.onUs ? 'Transfer Antar Bank Jatim' : 'Transfer Antar Bank Lain';
    method = k == TransferKind.offUs ? TransferMethod.biFast : null;
    notifyListeners();
  }

  void update(VoidCallback f) {
    f();
    notifyListeners();
  }

  TransferDraft toDraft() => TransferDraft(
    draftId: draftId,
    kind: kind!,
    bank: bank!,
    toNumber: toNumber,
    toName: toName,
    fromAccountId: fromAccountId,
    method: kind == TransferKind.offUs ? (method ?? TransferMethod.biFast) : null,
    amount: amount,
    purpose: kind == TransferKind.offUs ? purpose : null,
    note: note,
  );
}
