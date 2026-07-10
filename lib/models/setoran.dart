/// Data setoran hasil dari input suara peternak.
class Setoran {
  Setoran({
    required this.jumlah,
    required this.barang,
    required this.waktu,
    this.fotoPath,
  });

  final int jumlah;
  final String barang; // contoh: telur, ayam, susu
  final DateTime waktu;
  String? fotoPath;

  /// Emoji besar sebagai penanda visual untuk pengguna literasi rendah.
  String get emoji => _emojiBarang[barang] ?? '📦';

  /// Satuan yang umum dipakai untuk barang tersebut.
  String get satuan => _satuanBarang[barang] ?? 'buah';

  Map<String, dynamic> toJson() => {
    'jumlah': jumlah,
    'barang': barang,
    'satuan': satuan,
    'waktu': waktu.toIso8601String(),
    'foto': fotoPath,
  };

  static const Map<String, String> _emojiBarang = {
    'telur': '🥚',
    'ayam': '🐔',
    'bebek': '🦆',
    'susu': '🥛',
    'ikan': '🐟',
    'beras': '🌾',
    'jagung': '🌽',
    'sayur': '🥬',
    'kambing': '🐐',
    'sapi': '🐄',
  };

  static const Map<String, String> _satuanBarang = {
    'telur': 'butir',
    'ayam': 'ekor',
    'bebek': 'ekor',
    'susu': 'liter',
    'ikan': 'kg',
    'beras': 'kg',
    'jagung': 'kg',
    'sayur': 'ikat',
    'kambing': 'ekor',
    'sapi': 'ekor',
  };

  /// Daftar barang yang dikenali (dipakai parser & tombol bantuan).
  static List<String> get daftarBarang => _emojiBarang.keys.toList();
}
