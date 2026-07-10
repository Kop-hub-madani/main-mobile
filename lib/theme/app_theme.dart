import 'package:flutter/material.dart';

/// Tema aplikasi Koperasi Desa.
///
/// Prinsip desain untuk pengguna dengan literasi rendah:
/// - Tombol besar (mudah ditekan)
/// - Teks besar dan kontras tinggi
/// - Satu aksi utama per layar
/// - Ikon/emoji besar sebagai penunjuk visual
class AppTheme {
  AppTheme._();

  // Warna utama
  static const Color hijau = Color(0xFF2E7D32); // hijau koperasi
  static const Color hijauMuda = Color(0xFFE8F5E9);
  static const Color kuning = Color(0xFFF9A825); // aksen telur/panen
  static const Color krem = Color(0xFFFFFDF6); // latar lembut
  static const Color merah = Color(0xFFC62828);
  static const Color abu = Color(0xFF616161);

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: hijau,
        primary: hijau,
        secondary: kuning,
      ),
      scaffoldBackgroundColor: krem,
      fontFamily: null,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: hijau,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(64),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: hijau,
          minimumSize: const Size.fromHeight(64),
          side: const BorderSide(color: hijau, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: hijau,
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
    );
  }
}
