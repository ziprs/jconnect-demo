/// Sapaan sesuai jam (WIB perangkat).
String greetingFor(DateTime t) {
  final h = t.hour;
  if (h >= 4 && h < 11) return 'Selamat Pagi';
  if (h >= 11 && h < 15) return 'Selamat Siang';
  if (h >= 15 && h < 18) return 'Selamat Sore';
  return 'Selamat Malam';
}
