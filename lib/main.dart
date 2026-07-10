import 'package:flutter/material.dart';

import 'pages/login_page.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const KoperasiDesaApp());
}

/// Aplikasi Koperasi Desa.
///
/// Alur utama (dirancang untuk anggota dengan literasi rendah,
/// daerah minim sinyal, dan proses yang cepat & visual):
/// 1. Masuk / Daftar dengan Google (atau mode tamu untuk demo)
/// 2. Beranda: satu tombol besar "LAPOR SETORAN"
/// 3. Bicara: "Setoran 200 telur" -> NLP mengubahnya menjadi JSON (offline)
/// 4. Konfirmasi visual (emoji + angka besar), bisa diulang
/// 5. Foto tumpukan barang sebagai bukti
/// 6. Kirim ke koperasi -> centang hijau besar
class KoperasiDesaApp extends StatelessWidget {
  const KoperasiDesaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Koperasi Desa',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const LoginPage(),
    );
  }
}
