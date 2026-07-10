import '../models/setoran.dart';

/// Parser sederhana: mengubah ucapan peternak menjadi data terstruktur (JSON).
///
/// Contoh: "setoran 200 telur"  ->  { jumlah: 200, barang: "telur" }
///
/// Berjalan sepenuhnya offline sehingga tetap bekerja di daerah minim sinyal.
class NlpParser {

  NlpParser._();

  /// Angka dalam kata bahasa Indonesia yang sering diucapkan.
  static const Map<String, int> _angkaKata = {
    'satu': 1,
    'dua': 2,
    'tiga': 3,
    'empat': 4,
    'lima': 5,
    'enam': 6,
    'tujuh': 7,
    'delapan': 8,
    'sembilan': 9,
    'sepuluh': 10,
    'sebelas': 11,
    'dua puluh': 20,
    'tiga puluh': 30,
    'lima puluh': 50,
    'seratus': 100,
    'dua ratus': 200,
    'tiga ratus': 300,
    'lima ratus': 500,
    'seribu': 1000,
  };

  /// Mengembalikan [Setoran] bila jumlah dan jenis barang ditemukan,
  /// atau `null` bila ucapan tidak dapat dipahami.
  static Setoran? parse(String ucapan) {
    final teks = ucapan.toLowerCase().trim();
    if (teks.isEmpty) return null;

    // 1. Cari jumlah: angka digit ("200") lebih diutamakan.
    int? jumlah;
    final digit = RegExp(r'(\d+)').firstMatch(teks);
    if (digit != null) {
      jumlah = int.tryParse(digit.group(1)!);
    } else {
      // Coba angka dalam bentuk kata, frasa terpanjang dicek dulu.
      final kataUrut = _angkaKata.keys.toList()
        ..sort((a, b) => b.length.compareTo(a.length));
      for (final kata in kataUrut) {
        if (teks.contains(kata)) {
          jumlah = _angkaKata[kata];
          break;
        }
      }
    }
    if (jumlah == null || jumlah <= 0) return null;

    // 2. Cari jenis barang yang dikenali.
    String? barang;
    for (final b in Setoran.daftarBarang) {
      if (teks.contains(b)) {
        barang = b;
        break;
      }
    }
    if (barang == null) return null;

    return Setoran(jumlah: jumlah, barang: barang, waktu: DateTime.now());
  }
}
