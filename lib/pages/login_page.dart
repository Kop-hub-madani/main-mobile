import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/google_button.dart';
import 'home_page.dart';
import 'register_page.dart';

/// Halaman Masuk — satu aksi utama: masuk dengan Google.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _loading = false;

  Future<void> _masukGoogle() async {
    setState(() => _loading = true);
    try {
      final user = await AuthService.instance.signInWithGoogle();
      if (!mounted) return;
      if (user != null) {
        _keBeranda();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Google Sign-In belum dikonfigurasi. Gunakan "Masuk sebagai Tamu" untuk demo.',
            style: TextStyle(fontSize: 16),
          ),
          backgroundColor: AppTheme.merah,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _masukTamu() {
    AuthService.instance.signInAsGuest();
    _keBeranda();
  }

  void _keBeranda() {
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const HomePage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.hijau,
      body: SafeArea(
        child: Column(
          children: [
            // Bagian atas: logo & nama aplikasi
            Expanded(
              flex: 4,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 130,
                      height: 130,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Text('🐔', style: TextStyle(fontSize: 64)),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Koperasi Desa',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Lapor setoran cukup dengan suara',
                      style: TextStyle(fontSize: 17, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
            // Bagian bawah: kartu masuk
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const Text(
                        'Selamat Datang! 👋',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      GoogleButton(
                        label: 'Masuk dengan Google',
                        loading: _loading,
                        onPressed: _masukGoogle,
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: _loading ? null : _masukTamu,
                        icon: const Icon(Icons.person_outline, size: 28),
                        label: const Text('Masuk sebagai Tamu'),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Belum punya akun?',
                            style: TextStyle(fontSize: 16),
                          ),
                          TextButton(
                            onPressed: _loading
                                ? null
                                : () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const RegisterPage(),
                                    ),
                                  ),
                            child: const Text('Daftar'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
