import 'package:flutter/foundation.dart';

import '../data/demo_seed.dart';
import '../domain/models.dart';

/// State alur pembelian/pembayaran yang sedang berjalan.
class BillFlow extends ChangeNotifier {
  String fromAccountId = DemoSeed.accounts.first.id;
  BillDraft? draft;

  void setSource(String id) {
    fromAccountId = id;
    notifyListeners();
  }

  /// Pengunjung baru: rekening sumber kembali ke yang pertama, draf dibuang.
  void reset() {
    fromAccountId = DemoSeed.accounts.first.id;
    draft = null;
    notifyListeners();
  }

  void setDraft(BillDraft d) {
    draft = d;
    notifyListeners();
  }
}
