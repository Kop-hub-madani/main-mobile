import 'package:google_sign_in/google_sign_in.dart';

/// Pengguna yang sedang masuk.
class AppUser {
  const AppUser({
    required this.nama,
    required this.email,
    this.fotoUrl,
    this.koperasi = 'KUD Tani Makmur',
  });

  final String nama;
  final String email;
  final String? fotoUrl;
  final String koperasi;
}

/// Dilempar saat email/password tidak valid.
class AuthException implements Exception {
  AuthException(this.pesan);
  final String pesan;
}

/// Layanan autentikasi.
///
/// Mendukung tiga cara masuk:
/// 1. Google Sign-In (butuh konfigurasi Google Cloud Console / Firebase:
///    SHA-1 untuk Android, clientId untuk iOS).
/// 2. Email & Password — saat ini disimpan di memori sebagai simulasi.
///    TODO(backend): ganti dengan panggilan API/Firebase Auth sungguhan.
/// 3. Mode Tamu — agar demo tetap berjalan sebelum backend/Google siap.
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

  /// Penyimpanan sementara akun email/password (khusus demo, bukan aman).
  final Map<String, String> _akunTerdaftar = {};

  AppUser? currentUser;

  /// Masuk dengan akun Google. Mengembalikan `null` bila dibatalkan pengguna.
  /// Melempar exception bila konfigurasi Google belum siap.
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

  /// Daftar akun baru dengan nama, email, dan password.
  Future<AppUser> registerWithEmail({
    required String nama,
    required String email,
    required String password,
  }) async {
    final emailBersih = email.trim().toLowerCase();
    if (_akunTerdaftar.containsKey(emailBersih)) {
      throw AuthException('Email ini sudah terdaftar. Silakan masuk.');
    }
    _akunTerdaftar[emailBersih] = password;
    currentUser = AppUser(nama: nama.trim(), email: emailBersih);
    return currentUser!;
  }

  /// Masuk dengan email & password yang sudah terdaftar.
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final emailBersih = email.trim().toLowerCase();
    final sandi = _akunTerdaftar[emailBersih];
    if (sandi == null || sandi != password) {
      throw AuthException('Email atau password salah.');
    }
    currentUser = AppUser(nama: 'Anggota Koperasi', email: emailBersih);
    return currentUser!;
  }

  /// Mode tamu untuk demo / pengguna tanpa akun.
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
      // abaikan — mungkin masuk sebagai tamu / email
    }
    currentUser = null;
  }
}
