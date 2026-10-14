// Gaya Hidup — Tiket Wisata. Destinasi sekitar Batu (lokasi stage Jatim Park);
// harga & jam operasional ILUSTRASI untuk demo, bukan harga resmi.

class TicketType {
  const TicketType(this.name, this.price, {this.note});
  final String name;
  final int price;
  final String? note;
}

class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.city,
    required this.hours,
    required this.tagline,
    required this.description,
    required this.tickets,
    required this.accent,
    required this.iconName,
  });
  final String id, name, city, hours, tagline, description;
  final List<TicketType> tickets;
  final int accent; // indeks AppPalette.accents
  final String iconName; // dipetakan ke IconData di UI
}

const wisataTerms = [
  'Tiket berlaku untuk 1 orang pada tanggal kunjungan yang dipilih.',
  'Tiket yang sudah dibeli tidak dapat dibatalkan atau diuangkan kembali.',
  'Tunjukkan QR e-tiket di loket masuk.',
  'Harga dalam aplikasi demo ini adalah ilustrasi.',
];

const destinations = <Destination>[
  Destination(
    id: 'jp1',
    name: 'Jatim Park 1',
    city: 'Kota Batu, Jawa Timur',
    hours: '08.30 – 16.30 WIB',
    tagline: 'Taman edukasi & rekreasi keluarga',
    description: 'Taman rekreasi edukatif dengan galeri sains, wahana permainan, dan kolam renang raksasa.',
    tickets: [TicketType('Tiket Masuk Weekday', 100000), TicketType('Tiket Masuk Weekend', 120000)],
    accent: 4,
    iconName: 'park',
  ),
  Destination(
    id: 'jp2',
    name: 'Jatim Park 2',
    city: 'Kota Batu, Jawa Timur',
    hours: '08.30 – 16.30 WIB',
    tagline: 'Kebun binatang & museum satwa',
    description: 'Kebun binatang modern dan museum satwa dengan koleksi hewan dari berbagai benua.',
    tickets: [TicketType('Tiket Masuk Weekday', 110000), TicketType('Tiket Masuk Weekend', 135000)],
    accent: 2,
    iconName: 'pets',
  ),
  Destination(
    id: 'jp3',
    name: 'Jatim Park 3',
    city: 'Kota Batu, Jawa Timur',
    hours: '11.00 – 20.00 WIB',
    tagline: 'Dunia dinosaurus & wahana malam',
    description: 'Kawasan wisata bertema dinosaurus dengan wahana interaktif dan pertunjukan malam.',
    tickets: [TicketType('Tiket Terusan', 125000), TicketType('Tiket Dino Park', 85000)],
    accent: 5,
    iconName: 'dino',
  ),
  Destination(
    id: 'angkut',
    name: 'Museum Angkut',
    city: 'Kota Batu, Jawa Timur',
    hours: '12.00 – 20.00 WIB',
    tagline: 'Museum transportasi dunia',
    description: 'Museum transportasi dengan ratusan koleksi kendaraan klasik dan zona tematik dunia.',
    tickets: [TicketType('Tiket Masuk', 120000), TicketType('Tiket Masuk + Pasar Apung', 150000)],
    accent: 0,
    iconName: 'car',
  ),
  Destination(
    id: 'bns',
    name: 'Batu Night Spectacular',
    city: 'Kota Batu, Jawa Timur',
    hours: '15.00 – 23.00 WIB',
    tagline: 'Taman hiburan malam',
    description: 'Taman hiburan malam dengan lampion warna-warni, wahana, dan kuliner.',
    tickets: [TicketType('Tiket Masuk', 50000), TicketType('Tiket Terusan Wahana', 90000)],
    accent: 3,
    iconName: 'night',
  ),
  Destination(
    id: 'eco',
    name: 'Eco Green Park',
    city: 'Kota Batu, Jawa Timur',
    hours: '08.30 – 16.30 WIB',
    tagline: 'Taman edukasi lingkungan',
    description: 'Taman edukasi lingkungan hidup dengan koleksi burung, kebun, dan wahana bertema alam.',
    tickets: [TicketType('Tiket Masuk Weekday', 85000), TicketType('Tiket Masuk Weekend', 100000)],
    accent: 1,
    iconName: 'eco',
  ),
];

const wisataServiceFee = 2500;

Destination destinationById(String id) => destinations.firstWhere((d) => d.id == id, orElse: () => destinations.first);

/// Kode booking fiktif, mis. "JCW-7K3P9Q".
String bookingCode(String seed) {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  var h = 0;
  for (var i = 0; i < seed.length; i++) {
    h = (h * 31 + seed.codeUnitAt(i)) & 0x7fffffff;
  }
  final b = StringBuffer('JCW-');
  for (var i = 0; i < 6; i++) {
    h = (h * 1103515245 + 12345) & 0x7fffffff;
    b.write(chars[(h >> 8) % chars.length]);
  }
  return b.toString();
}

class WisataOrder {
  const WisataOrder({required this.destination, required this.ticket, required this.date, required this.visitors});
  final Destination destination;
  final TicketType ticket;
  final DateTime date;
  final int visitors;
  int get subtotal => ticket.price * visitors;
}
