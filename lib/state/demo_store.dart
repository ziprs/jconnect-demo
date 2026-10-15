import 'package:flutter/foundation.dart';

import '../data/demo_seed.dart';
import '../domain/menu_ids.dart';
import '../domain/models.dart';
import '../domain/transfer_rules.dart';
import '../theme/app_palette.dart';

/// Draf satu alur transfer; dibuat di layar-layar transfer lalu di-commit di MPIN.
class TransferDraft {
  const TransferDraft({
    required this.draftId,
    required this.kind,
    required this.bank,
    required this.toNumber,
    required this.toName,
    required this.fromAccountId,
    required this.method,
    required this.amount,
    required this.purpose,
    required this.note,
  });

  final String draftId;
  final TransferKind kind;
  final Bank bank;
  final String toNumber;
  final String toName;
  final String fromAccountId;
  final TransferMethod? method;
  final int amount;
  final String? purpose;
  final String note;

  int get fee => TransferRules.feeFor(kind, method);
  int get total => amount + fee;
}

/// Seluruh state demo (di memori). [reset] mengembalikan data seed;
/// pengaturan petugas (suara, idle, tema) sengaja tidak ikut di-reset.
class DemoStore extends ChangeNotifier {
  DemoStore() {
    _seed();
  }

  late List<Account> _accounts;
  late List<Contact> _contacts;
  final List<Txn> _txns = [];
  final Map<String, Txn> _byDraft = {};
  final Set<String> _hidden = {};
  final Set<String> _billFav = {};
  String? _lastTxnId;
  int _seq = 0;

  late List<String> _homeMenuIds;
  bool _languageEn = false;
  bool _notifOn = true;
  bool _shortcutOn = false;

  bool _soundOn = true;
  int _idleResetSeconds = 90;
  ThemeVariant _themeVariant = ThemeVariant.hijau;

  void _seed() {
    _accounts = List.of(DemoSeed.accounts);
    _contacts = List.of(DemoSeed.contacts);
    _txns.clear();
    _byDraft.clear();
    _billFav.clear();
    _hidden
      ..clear()
      ..addAll(DemoSeed.initiallyHiddenBalances);
    _lastTxnId = null;
    _homeMenuIds = List.of(defaultHomeMenuIds);
    _languageEn = false;
    _notifOn = true;
    _shortcutOn = false;
  }

  List<Account> get accounts => List.unmodifiable(_accounts);
  List<Contact> get contacts => List.unmodifiable(_contacts);
  List<Contact> get favorites => _contacts.where((c) => c.favorite).toList();
  List<Txn> get txns => List.unmodifiable(_txns);
  bool isBalanceHidden(String accountId) => _hidden.contains(accountId);
  String? get lastTxnId => _lastTxnId;

  /// Menu Beranda pilihan pengunjung (maks [maxHomeMenus]); kembali default tiap reset/login.
  List<String> get homeMenuIds => List.unmodifiable(_homeMenuIds);

  void setHomeMenus(List<String> ids) {
    final unique = <String>[];
    for (final id in ids) {
      if (!unique.contains(id)) unique.add(id);
    }
    if (unique.length > maxHomeMenus) throw ArgumentError('Maksimal $maxHomeMenus menu');
    _homeMenuIds = unique;
    notifyListeners();
  }

  // Pengaturan (demo): bahasa hanya sakelar, teks tetap Indonesia.
  bool get languageEn => _languageEn;
  set languageEn(bool v) {
    _languageEn = v;
    notifyListeners();
  }

  bool get notifOn => _notifOn;
  set notifOn(bool v) {
    _notifOn = v;
    notifyListeners();
  }

  bool get shortcutOn => _shortcutOn;
  set shortcutOn(bool v) {
    _shortcutOn = v;
    notifyListeners();
  }

  bool get soundOn => _soundOn;
  set soundOn(bool v) {
    _soundOn = v;
    notifyListeners();
  }

  int get idleResetSeconds => _idleResetSeconds;
  set idleResetSeconds(int v) {
    _idleResetSeconds = v;
    notifyListeners();
  }

  ThemeVariant get themeVariant => _themeVariant;
  set themeVariant(ThemeVariant v) {
    _themeVariant = v;
    notifyListeners();
  }

  Account accountById(String id) => _accounts.firstWhere((a) => a.id == id);

  Txn? txnById(String id) {
    for (final t in _txns) {
      if (t.id == id) return t;
    }
    return null;
  }

  String newDraftId() => 'd${DateTime.now().microsecondsSinceEpoch}-${_seq++}';

  /// Idempoten per [TransferDraft.draftId]: tombol/gesture ganda tidak memotong saldo dua kali.
  Txn commitTransfer(TransferDraft d) {
    final existing = _byDraft[d.draftId];
    if (existing != null) return existing;
    final i = _accounts.indexWhere((a) => a.id == d.fromAccountId);
    final acc = _accounts[i];
    _accounts[i] = acc.copyWith(balance: acc.balance - d.total);
    final now = DateTime.now();
    final txn = Txn(
      id: 't${now.microsecondsSinceEpoch}',
      kind: d.kind,
      method: d.method,
      bankName: d.bank.name,
      toName: d.toName,
      toNumber: d.toNumber,
      fromAccountId: d.fromAccountId,
      amount: d.amount,
      fee: d.fee,
      purpose: d.purpose,
      note: d.note,
      time: now,
      refNo: _refNo(now),
    );
    _txns.insert(0, txn);
    _byDraft[d.draftId] = txn;
    _lastTxnId = txn.id;
    notifyListeners();
    return txn;
  }

  /// Pembelian/pembayaran — idempoten per [BillDraft.draftId], seperti transfer.
  Txn commitBill(BillDraft d) {
    final existing = _byDraft[d.draftId];
    if (existing != null) return existing;
    final i = _accounts.indexWhere((a) => a.id == d.fromAccountId);
    final acc = _accounts[i];
    // pengaman terakhir: saldo demo tidak boleh minus
    if (acc.balance < d.total) throw StateError(TransferRules.msgBalance);
    _accounts[i] = acc.copyWith(balance: acc.balance - d.total);
    final now = DateTime.now();
    final txn = Txn(
      id: 'b${now.microsecondsSinceEpoch}',
      kind: null,
      method: null,
      bankName: d.jenis,
      toName: d.customerName ?? d.jenis,
      toNumber: d.customerNo,
      fromAccountId: d.fromAccountId,
      amount: d.nominal,
      fee: d.admin + d.extra,
      purpose: null,
      note: '',
      time: now,
      refNo: _refNo(now),
      category: d.category,
      billerKey: d.billerKey,
      billTitle: d.receiptTitle,
      billSubtitle: d.receiptSubtitle,
      historyLine: d.historyLine,
      billRows: d.receiptRows,
      footer: d.footer,
      qrData: d.qrData,
    );
    _txns.insert(0, txn);
    _byDraft[d.draftId] = txn;
    _lastTxnId = txn.id;
    notifyListeners();
    return txn;
  }

  String _refNo(DateTime t) {
    final ms = t.millisecondsSinceEpoch.toString();
    return '${ms.substring(ms.length - 10)}${(_seq++ % 90 + 10)}';
  }

  bool isFavorite(String bankCode, String number) => _contacts.any((c) => c.bankCode == bankCode && c.number == number && c.favorite);

  void addFavorite({required String name, required String bankCode, required String number}) {
    final i = _contacts.indexWhere((c) => c.bankCode == bankCode && c.number == number);
    if (i >= 0) {
      _contacts[i] = _contacts[i].copyWith(favorite: true);
    } else {
      _contacts.add(Contact(id: 'n${_seq++}', name: name, bankCode: bankCode, number: number, favorite: true));
    }
    notifyListeners();
  }

  bool isBillFavorite(String billerKey, String customerNo) => _billFav.contains('$billerKey|$customerNo');

  void addBillFavorite(String billerKey, String customerNo) {
    _billFav.add('$billerKey|$customerNo');
    notifyListeners();
  }

  void toggleBillFavorite(String billerKey, String customerNo) {
    final k = '$billerKey|$customerNo';
    if (!_billFav.remove(k)) _billFav.add(k);
    notifyListeners();
  }

  void toggleFavorite(String contactId) {
    final i = _contacts.indexWhere((c) => c.id == contactId);
    if (i < 0) return;
    _contacts[i] = _contacts[i].copyWith(favorite: !_contacts[i].favorite);
    notifyListeners();
  }

  void toggleBalanceHidden(String accountId) {
    if (!_hidden.remove(accountId)) _hidden.add(accountId);
    notifyListeners();
  }

  void reset() {
    _seed();
    notifyListeners();
  }
}
