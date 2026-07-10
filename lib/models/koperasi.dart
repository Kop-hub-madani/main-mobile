/// Koperasi dari daftar publik `GET /api/v1/auth/koperasi` (khusus untuk
/// Masuk/Daftar, sebelum pengguna punya token).
class Koperasi {
  const Koperasi({required this.koperasiRef, required this.namaKoperasi});

  factory Koperasi.fromJson(Map<String, dynamic> json) => Koperasi(
    koperasiRef: json['koperasi_ref'] as String,
    namaKoperasi:
        (json['nama_koperasi'] as String?) ?? (json['koperasi_ref'] as String),
  );

  final String koperasiRef;
  final String namaKoperasi;
}
