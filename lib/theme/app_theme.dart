import 'package:flutter/material.dart';

/// Tema aplikasi Koperasi Desa.
///
/// Prinsip desain untuk pengguna dengan literasi rendah:
/// - Tombol besar (mudah ditekan)
/// - Teks jelas dan kontras tinggi
/// - Satu aksi utama per layar
/// - Ikon/emoji besar sebagai penunjuk visual
///
/// Font: Poppins, di-bundle secara lokal (assets/fonts) agar aplikasi tetap
/// tampil konsisten tanpa perlu koneksi internet di daerah minim sinyal.
class AppTheme {
  AppTheme._();

  static const String fontFamily = 'Poppins';

  // Warna utama — diubah menjadi merah untuk menyatukan tema
  static const Color hijau = Color(0xFFD32F2F); // merah koperasi
  static const Color hijauMuda = Color(0xFFFFEBEE); // merah koperasi muda
  static const Color kuning = Color(0xFFF9A825); // aksen telur/panen
  static const Color krem = Color(0xFFFFFDF6); // latar lembut
  static const Color merah = Color(0xFFC62828);
  static const Color abu = Color(0xFF616161);

  // Warna khusus halaman Masuk & Daftar (base merah)
  static const Color merahAuth = Color(0xFFD32F2F);
  static const Color merahAuthGelap = Color(0xFFB71C1C);
  static const Color merahAuthMuda = Color(0xFFFFEBEE);

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: hijau,
        primary: hijau,
        secondary: kuning,
      ),
      scaffoldBackgroundColor: krem,
      fontFamily: fontFamily,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: hijau,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: hijau,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: hijau, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: hijau,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
      ),
      textTheme: base.textTheme.apply(
        fontFamily: fontFamily,
        // Cadangan agar emoji tetap tampil (bukan kotak "tofu") walau
        // font utama (Poppins) tidak memiliki glyph emoji berwarna.
        fontFamilyFallback: const [
          'Noto Color Emoji',
          'Apple Color Emoji',
          'Segoe UI Emoji',
        ],
      ),
    );
  }
}
