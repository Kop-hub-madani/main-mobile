import 'package:google_sign_in/google_sign_in.dart';

import 'api_client.dart';
import 'token_store.dart';

/// Pengguna yang sedang masuk.
class AppUser {
  const AppUser({
    required this.nama,
    this.email,
    this.fotoUrl,
    this.koperasi = 'Koperasi Saya',
    this.nik,
    this.koperasiRef,
    this.anggotaRef,
    this.penggunaRef,
    this.statusKeanggotaan,
    this.statusAkun,
    this.pekerjaan,
    this.jenisKelamin,
    this.kodeWilayah,
  });

  final String nama;
  final String? email; // hanya terisi untuk akun Google (demo, tanpa backend)
  final String? fotoUrl;
  final String koperasi; // nama koperasi (atau koperasi_ref bila nama tak ada)

  // Data dari akun NIK+koperasi sungguhan (POST /auth/login|signup, GET /auth/me).
  final String? nik;
  final String? koperasiRef;
  final String? anggotaRef;
  final String? penggunaRef;
  final String? statusKeanggotaan;
  final String? statusAkun;
  final String? pekerjaan;
  final String? jenisKelamin;
  final String? kodeWilayah;
}

/// Layanan autentikasi.
///
/// Login, daftar, dan sesi ("Get Me") memakai API sungguhan Kop-Hub Madani
/// (NIK + koperasi_ref + password, JWT bearer).
///
/// Google Sign-In & mode tamu tetap tersedia sebagai jalur demo lokal saja
/// (tidak terhubung ke backend, karena backend tidak menyediakan endpoint
/// untuk keduanya).
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

  AppUser? currentUser;

  /// `POST /api/v1/auth/signup`.
  Future<AppUser> signup({
    required String koperasiRef,
    required String nik,
    required String password,
    required String nama,
    required String kodeWilayah,
    required String jenisKelamin,
    String? pekerjaan,
  }) async {
    final json = await ApiClient.instance.postJson('/api/v1/auth/signup', {
      'koperasi_ref': koperasiRef,
      'nik': nik,
      'password': password,
      'nama': nama,
      'kode_wilayah': kodeWilayah,
      'jenis_kelamin': jenisKelamin,
      if (pekerjaan != null && pekerjaan.isNotEmpty) 'pekerjaan': pekerjaan,
    });
    return _sesudahMasuk(json);
  }

  /// `POST /api/v1/auth/login`.
  Future<AppUser> login({
    required String nik,
    required String password,
    required String koperasiRef,
  }) async {
    final json = await ApiClient.instance.postJson('/api/v1/auth/login', {
      'nik': nik,
      'password': password,
      'koperasi_ref': koperasiRef,
    });
    return _sesudahMasuk(json);
  }

  /// Simpan token dari respons login/signup, lalu ambil profil lengkap.
  Future<AppUser> _sesudahMasuk(Map<String, dynamic> json) async {
    final token = json['access_token'] as String;
    await TokenStore.instance.save(token);
    final user = await _ambilProfil();
    currentUser = user;
    return user;
  }

  /// `GET /api/v1/auth/me`, dilengkapi nama koperasi bila tersedia.
  Future<AppUser> _ambilProfil() async {
    final json = await ApiClient.instance.getJson('/api/v1/auth/me');
    final koperasiRef = json['koperasi_ref'] as String;

    String? namaKoperasi;
    try {
      final kop = await ApiClient.instance.getJson(
        '/api/v1/koperasi/$koperasiRef',
      );
      namaKoperasi = kop['nama_koperasi'] as String?;
    } catch (_) {
      // Tidak fatal — tampilkan koperasi_ref saja bila gagal diambil.
    }

    return AppUser(
      nama: json['nama'] as String? ?? 'Anggota Koperasi',
      koperasi: namaKoperasi ?? koperasiRef,
      nik: json['nik'] as String?,
      koperasiRef: koperasiRef,
      anggotaRef: json['anggota_ref'] as String?,
      penggunaRef: json['pengguna_ref'] as String?,
      statusKeanggotaan: json['status_keanggotaan'] as String?,
      statusAkun: json['status_akun'] as String?,
      pekerjaan: json['pekerjaan'] as String?,
      jenisKelamin: json['jenis_kelamin'] as String?,
      kodeWilayah: json['kode_wilayah'] as String?,
    );
  }

  /// Dipanggil sekali saat aplikasi dibuka: cek token tersimpan, lalu
  /// validasi ke server lewat `GET /auth/me`. Mengembalikan `null` bila
  /// tidak ada sesi tersimpan atau token sudah tidak valid/kedaluwarsa.
  Future<AppUser?> tryRestoreSession() async {
    final token = await TokenStore.instance.restore();
    if (token == null || token.isEmpty) return null;
    try {
      final user = await _ambilProfil();
      currentUser = user;
      return user;
    } catch (_) {
      await TokenStore.instance.clear();
      return null;
    }
  }

  /// Masuk dengan akun Google — demo lokal, belum terhubung ke backend.
  /// Mengembalikan `null` bila dibatalkan pengguna.
  Future<AppUser?> signInWithGoogle() async {
    final account = await _googleSignIn.signIn();
    if (account == null) return null; // dibatalkan pengguna

    currentUser = AppUser(
      nama: account.displayName ?? 'Anggota Koperasi',
      email: account.email,
      fotoUrl: account.photoUrl,
    );
    return currentUser;
  }

  /// Mode tamu untuk demo — juga belum terhubung ke backend.
  AppUser signInAsGuest() {
    currentUser = const AppUser(
      nama: 'Anggota Koperasi',
      email: 'tamu@koperasi.desa',
    );
    return currentUser!;
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // abaikan — mungkin masuk sebagai tamu / NIK
    }
    await TokenStore.instance.clear();
    currentUser = null;
  }
}
