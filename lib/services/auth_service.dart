import 'package:google_sign_in/google_sign_in.dart';

/// Pengguna yang sedang masuk.
class AppUser {
  const AppUser({required this.nama, required this.email, this.fotoUrl});

  final String nama;
  final String email;
  final String? fotoUrl;
}

/// Layanan autentikasi dengan Google Sign-In.
///
/// Catatan: agar Google Sign-In berfungsi penuh, daftarkan aplikasi di
/// Google Cloud Console / Firebase (SHA-1 untuk Android, clientId untuk iOS).
/// Tombol "Masuk sebagai Tamu" disediakan agar demo tetap berjalan
/// sebelum konfigurasi selesai.
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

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

  /// Mode tamu untuk demo / pengguna tanpa akun Google.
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
      // abaikan — mungkin masuk sebagai tamu
    }
    currentUser = null;
  }
}
