import 'models.dart';

/// Jenis transfer yang dipilih di layar Transfer ("Pilih Jenis Transfer").
enum TransferType { onUs, biFast, online, skn, rtgs, terjadwal, proxy, va }

extension TransferTypeInfo on TransferType {
  String get key => switch (this) {
    TransferType.onUs => 'onus',
    TransferType.biFast => 'bifast',
    TransferType.online => 'online',
    TransferType.skn => 'skn',
    TransferType.rtgs => 'rtgs',
    TransferType.terjadwal => 'terjadwal',
    TransferType.proxy => 'proxy',
    TransferType.va => 'va',
  };

  /// Label di bawah ikon.
  String get label => switch (this) {
    TransferType.onUs => 'Antar Bank Jatim',
    TransferType.biFast => 'BI-FAST',
    TransferType.online => 'Online Transfer',
    TransferType.skn => 'SKN',
    TransferType.rtgs => 'RTGS',
    TransferType.terjadwal => 'Transfer Terjadwal',
    TransferType.proxy => 'Proxy (HP/Email)',
    TransferType.va => 'Virtual Account',
  };

  /// Judul layar form setelah jenis dipilih.
  String get title => switch (this) {
    TransferType.onUs => 'Transfer Antar Bank Jatim',
    TransferType.biFast => 'Transfer BI-FAST',
    TransferType.online => 'Transfer Online',
    TransferType.skn => 'Transfer SKN',
    TransferType.rtgs => 'Transfer RTGS',
    TransferType.terjadwal => 'Transfer Terjadwal',
    TransferType.proxy => 'Transfer Proxy',
    TransferType.va => 'Virtual Account',
  };

  /// false = tampil, tapi membuka sheet "sedang dikembangkan".
  bool get available => kind != null;

  TransferKind? get kind => switch (this) {
    TransferType.onUs => TransferKind.onUs,
    TransferType.biFast || TransferType.online || TransferType.skn || TransferType.rtgs => TransferKind.offUs,
    _ => null,
  };

  TransferMethod? get method => switch (this) {
    TransferType.biFast => TransferMethod.biFast,
    TransferType.online => TransferMethod.online,
    TransferType.skn => TransferMethod.skn,
    TransferType.rtgs => TransferMethod.rtgs,
    _ => null,
  };
}
