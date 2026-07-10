import 'package:flutter/material.dart';

import 'config/env.dart';
import 'pages/splash_page.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Env.load();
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
      home: const SplashPage(),
      builder: (context, child) {
        return Container(
          color: const Color(0xFFF8F9FA), // Latar belakang abu-abu sangat lembut di luar frame desktop
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Container(
                decoration: const BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: child!,
              ),
            ),
          ),
        );
      },
    );
  }
}
