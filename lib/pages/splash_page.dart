import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'home_page.dart';
import 'login_page.dart';

/// Cek sesi tersimpan (token JWT) sebelum menampilkan Beranda/Masuk,
/// supaya pengguna tidak perlu login ulang setiap buka aplikasi.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _cekSesi();
  }

  Future<void> _cekSesi() async {
    final user = await AuthService.instance.tryRestoreSession();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => user != null ? const HomePage() : const LoginPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppTheme.hijau,
      body: Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );
  }
}
