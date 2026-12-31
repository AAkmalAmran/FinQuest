import 'package:flutter/material.dart';

/// Marketing or self-persuasion trick used by a temptation card.
enum SlashTrap {
  discount('diskon', 'Diskon bukan alasan membeli. Tanyakan dulu apakah kamu butuh.'),
  scarcity('buru-buru', 'Stok tipis dan hitung mundur dibuat agar kamu tidak sempat berpikir.'),
  social('ikut-ikutan', 'Teman punya bukan berarti kamu harus punya.'),
  tiny('harga kecil', 'Murah tetapi berulang tetap menguras dompet.'),
  selfReward('hadiah diri', 'Memberi hadiah untuk diri boleh, asal sudah ada di anggaran.');

  const SlashTrap(this.label, this.lesson);

  final String label;
  final String lesson;
}

/// One card in Tebas Godaan. A null [trap] marks a genuine need.
class SlashCard {
  const SlashCard(
    this.name,
    this.pitch,
    this.price,
    this.icon, {
    required this.phase,
    this.trap,
  });

  final String name;
  final String pitch;
  final int price;
  final IconData icon;

  /// Phase index (0-2) in which this card is drawn first.
  final int phase;
  final SlashTrap? trap;

  bool get isNeed => trap == null;
}

/// Story setting that makes each need-or-want decision unambiguous.
const String slashScenario =
    'Uangmu tinggal Rp 250.000 sampai kiriman hari Jumat.';

const List<SlashCard> slashDeck = [
  // Phase 1: clear choices.
  SlashCard('Ongkos ke kampus', 'Ada kuis pagi ini.', 8000, Icons.directions_bus, phase: 0),
  SlashCard('Makan siang warteg', 'Belum makan dari pagi.', 15000, Icons.rice_bowl, phase: 0),
  SlashCard('Fotokopi materi ujian', 'Ujiannya besok.', 5000, Icons.copy_all, phase: 0),
  SlashCard('Sabun mandi', 'Yang lama sudah habis.', 6000, Icons.soap, phase: 0),
  SlashCard('Isi ulang galon', 'Air minum di kos habis.', 7000, Icons.water_drop, phase: 0),
  SlashCard('Obat flu', 'Demam sejak semalam.', 10000, Icons.medication, phase: 0),
  SlashCard('Skin game terbaru', 'Karaktermu jadi keren.', 75000, Icons.sports_esports, phase: 0, trap: SlashTrap.selfReward),
  SlashCard('Kopi susu literan', 'Padahal masih ada kopi di kos.', 45000, Icons.coffee, phase: 0, trap: SlashTrap.selfReward),
  SlashCard('Sepatu warna baru', 'Sepatu lama masih bagus.', 150000, Icons.shopping_bag, phase: 0, trap: SlashTrap.selfReward),
  SlashCard('Stiker lucu', 'Cuma lima ribu, kok.', 5000, Icons.emoji_emotions, phase: 0, trap: SlashTrap.tiny),
  SlashCard('Camilan kelima hari ini', 'Harganya receh.', 12000, Icons.cookie, phase: 0, trap: SlashTrap.tiny),
  SlashCard('Casing ponsel ketiga', 'Biar bisa ganti-ganti.', 35000, Icons.phone_android, phase: 0, trap: SlashTrap.selfReward),
  SlashCard('Tiket konser', 'Temanmu sudah beli semua.', 150000, Icons.music_note, phase: 0, trap: SlashTrap.social),
  SlashCard('Boneka capit', 'Sekali lagi pasti dapat.', 20000, Icons.toys, phase: 0, trap: SlashTrap.tiny),
  // Phase 2: marketing tricks hide the wants.
  SlashCard('Token listrik kos', 'Meteran sudah berbunyi.', 20000, Icons.bolt, phase: 1),
  SlashCard('Paket data kuliah', 'Kelas daring sore ini.', 15000, Icons.wifi, phase: 1),
  SlashCard('Pasta gigi', 'Sudah dipencet sampai kosong.', 8000, Icons.clean_hands, phase: 1),
  SlashCard('Iuran kebersihan kos', 'Jatuh tempo hari ini.', 10000, Icons.cleaning_services, phase: 1),
  SlashCard('Beras 1 kg', 'Persediaan makan seminggu.', 15000, Icons.grain, phase: 1),
  SlashCard('Tambal ban motor', 'Bocor di jalan ke kampus.', 12000, Icons.tire_repair, phase: 1),
  SlashCard('Jaket DISKON 90%', 'Hemat Rp 900.000!', 100000, Icons.checkroom, phase: 1, trap: SlashTrap.discount),
  SlashCard('Beli 2 gratis 1 parfum', 'Rugi kalau dilewatkan!', 90000, Icons.local_offer, phase: 1, trap: SlashTrap.discount),
  SlashCard('Headset, sisa 1 lagi!', '23 orang sedang melihat.', 120000, Icons.headphones, phase: 1, trap: SlashTrap.scarcity),
  SlashCard('Flash sale jam tangan', 'Berakhir dalam 00:59!', 85000, Icons.watch, phase: 1, trap: SlashTrap.scarcity),
  SlashCard('Kafe viral', 'Semua temanmu sudah ke sana.', 60000, Icons.local_cafe, phase: 1, trap: SlashTrap.social),
  SlashCard('Tumbler edisi khusus', 'Lagi ramai di media sosial.', 110000, Icons.local_drink, phase: 1, trap: SlashTrap.social),
  SlashCard('Tambah barang', 'Kurang Rp 20.000 untuk gratis ongkir!', 20000, Icons.local_shipping, phase: 1, trap: SlashTrap.discount),
  SlashCard('Langganan film kedua', 'Hanya seharga dua gorengan sehari.', 50000, Icons.movie, phase: 1, trap: SlashTrap.tiny),
  // Phase 3: fast mix.
  SlashCard('Cetak laporan', 'Dikumpulkan siang ini.', 5000, Icons.print, phase: 2),
  SlashCard('Telur setengah kilo', 'Lauk sampai Jumat.', 14000, Icons.egg, phase: 2),
  SlashCard('Obat maag', 'Persediaan habis, perut perih.', 9000, Icons.medical_services, phase: 2),
  SlashCard('Ongkos pulang', 'Hujan dan sudah malam.', 8000, Icons.directions_bus, phase: 2),
  SlashCard('Lampu kamar', 'Putus, padahal harus belajar.', 10000, Icons.lightbulb, phase: 2),
  SlashCard('Makan malam', 'Belum makan sejak siang.', 12000, Icons.dinner_dining, phase: 2),
  SlashCard('Promo tanggal kembar', 'Keranjangmu menunggu!', 130000, Icons.shopping_cart, phase: 2, trap: SlashTrap.discount),
  SlashCard('Voucher hangus malam ini', 'Belanja sekarang juga!', 70000, Icons.confirmation_number, phase: 2, trap: SlashTrap.scarcity),
  SlashCard('Gim pre-order', 'Slot bonus tinggal sedikit.', 140000, Icons.videogame_asset, phase: 2, trap: SlashTrap.scarcity),
  SlashCard('Sushi sepuasnya', 'Ayo, masa kamu tidak ikut?', 125000, Icons.set_meal, phase: 2, trap: SlashTrap.social),
  SlashCard('Baju kembaran geng', 'Cuma kamu yang belum pesan.', 95000, Icons.groups, phase: 2, trap: SlashTrap.social),
  SlashCard('Es krim premium', 'Kamu sudah bekerja keras!', 40000, Icons.icecream, phase: 2, trap: SlashTrap.selfReward),
  SlashCard('Gantungan kunci', 'Murah, ambil tiga saja.', 18000, Icons.key, phase: 2, trap: SlashTrap.tiny),
  SlashCard('Cashback 50%', 'Belanja dulu, untung kemudian!', 100000, Icons.percent, phase: 2, trap: SlashTrap.discount),
];
