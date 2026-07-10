/// Wilayah suatu koperasi dari daftar publik
/// `GET /api/v1/auth/koperasi/{ref}/wilayah` (khusus untuk Daftar).
class Wilayah {
  const Wilayah({
    required this.kodeWilayah,
    this.provinsi,
    this.kabKota,
    this.kecamatan,
    this.desaKelurahan,
  });

  factory Wilayah.fromJson(Map<String, dynamic> json) => Wilayah(
    kodeWilayah: json['kode_wilayah'] as String,
    provinsi: json['provinsi'] as String?,
    kabKota: json['kab_kota'] as String?,
    kecamatan: json['kecamatan'] as String?,
    desaKelurahan: json['desa_kelurahan'] as String?,
  );

  final String kodeWilayah;
  final String? provinsi;
  final String? kabKota;
  final String? kecamatan;
  final String? desaKelurahan;

  /// Label mudah dibaca, mis. "Banjarwangi, Ciawi" — jatuh ke kode mentah
  /// bila data desa/kecamatan kosong.
  String get label {
    final bagian = [
      desaKelurahan,
      kecamatan,
    ].whereType<String>().where((s) => s.trim().isNotEmpty);
    return bagian.isNotEmpty ? bagian.join(', ') : kodeWilayah;
  }
}
