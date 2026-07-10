import 'package:flutter/material.dart';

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

  /// Icon sebagai penanda visual yang bersih dan modern (tanpa emoji).
  IconData get iconData => _iconBarang[barang] ?? Icons.inventory_2_rounded;

  /// Emoji besar sebagai penanda visual untuk pengguna.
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

  static const Map<String, IconData> _iconBarang = {
    'telur': Icons.egg_rounded,
    'ayam': Icons.pets_rounded,
    'bebek': Icons.pets_rounded,
    'susu': Icons.local_drink_rounded,
    'ikan': Icons.set_meal_rounded,
    'beras': Icons.grain_rounded,
    'jagung': Icons.grain_rounded,
    'sayur': Icons.eco_rounded,
    'kambing': Icons.pets_rounded,
    'sapi': Icons.pets_rounded,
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
